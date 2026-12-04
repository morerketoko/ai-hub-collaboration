import hmac
import os
import subprocess
import sys
import tempfile
import threading
import unittest
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from dataclasses import replace
from pathlib import Path
from unittest.mock import patch

from lease import Denied, acquire, connect, device_key, provision, recover
from readback import Observation, reconcile


ALIAS = 'synthetic-review'
DIGEST = 'b' * 64


class ReadbackLab(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.secret = os.urandom(32)
        provision(self.root, ALIAS, readback_key=self.secret)
        with self.owner() as first:
            self.reserve(first, 'old')
            first.settle('old', 'original')
            self.old = Observation(device_key(ALIAS), first.token, 'old', DIGEST, 'frame-1', 'original')

    def owner(self):
        return acquire(self.root, ALIAS, 'receiver', 'fixture', clear=True)

    def reserve(self, owner, op):
        owner.reserve(op, DIGEST, DIGEST, admitted=True, clear=True)

    def verify(self, observation, *, secret=None, tag=None, alias=ALIAS):
        key = self.secret if secret is None else secret
        signature = hmac.digest(key, observation.message(), 'sha256') if tag is None else tag
        return reconcile(self.root, alias, observation, signature, verifier_key=key)

    def query(self, sql):
        with closing(connect(self.root, device_key(ALIAS))) as db:
            return db.execute(sql).fetchall()

    def test_identical_across_intervals_is_idempotent_and_not_a_grant(self):
        with self.owner() as second:
            for _ in range(2):
                self.assertEqual(self.verify(self.old), 'corroborated')
            with self.assertRaises(Denied):
                second.reserve('new', DIGEST, DIGEST, admitted=False, clear=True)
            self.reserve(second,'new')
            second.settle('new','close')
        self.assertEqual(self.query('SELECT verdict FROM readbacks'), [('corroborated',)])
        self.assertEqual(self.query("SELECT count(*) FROM events WHERE kind='readback_corroborated'"), [(1,)])
        self.assertEqual(self.query('SELECT * FROM holds'), [])

    def test_conflict_between_intervals_survives_a_new_process(self):
        conflict = replace(self.old, result='different')
        self.assertEqual(self.verify(conflict), 'quarantined')
        self.assertEqual(self.verify(conflict), 'quarantined')
        self.assertEqual(self.query("SELECT result FROM ops WHERE op='old'"), [('original',)])
        self.assertEqual(self.query('SELECT evidence_id,observed,verdict FROM readbacks'), [('frame-1','different','quarantined')])
        command = "from lease import acquire, Denied\nimport sys\ntry:\n with acquire(sys.argv[1],sys.argv[2],'cli','fresh',clear=True): pass\nexcept Denied as exc:\n print(exc);sys.exit(9)"
        child = subprocess.run([sys.executable,'-B','-c',command,str(self.root),ALIAS],cwd=Path(__file__).parent,
                               capture_output=True,text=True,timeout=12)
        self.assertEqual(child.returncode,9,child.stderr)
        self.assertIn('prior interval needs review',child.stdout)
        self.assertEqual(self.verify(replace(self.old,evidence_id='frame-2')), 'corroborated')
        self.assertEqual(self.query('SELECT op FROM holds'), [('old',)])

    def test_invalid_or_misbound_input_cannot_amend_or_hold(self):
        forged_key = os.urandom(32)
        original_tag = hmac.digest(self.secret,self.old.message(),'sha256')
        with self.assertRaises(Denied): self.verify(self.old,secret=forged_key)
        with self.assertRaises(Denied): self.verify(replace(self.old,result='altered'),tag=original_tag)
        for changes in (dict(original_interval='e'*32), dict(state_digest='d'*64), dict(operation='unknown'),
                        dict(target=device_key('synthetic-other'))):
            with self.subTest(changes=changes), self.assertRaises(Denied): self.verify(replace(self.old,**changes))
        with self.owner() as second:
            with self.assertRaises(Denied): second.settle('old','different')
            self.reserve(second,'new')
            with self.assertRaises(Denied): self.verify(replace(self.old,original_interval=second.token,operation='new'))
            second.settle('new','close')
        self.assertEqual(self.query('SELECT * FROM holds'), [])
        self.assertEqual(self.query('SELECT * FROM readbacks'), [])

    def test_pin_is_per_device_and_unenrolled_mutations_refused(self):
        other = 'synthetic-other'
        provision(self.root,other,readback_key=os.urandom(32))
        with acquire(self.root,other,'cli','other',clear=True) as owner:
            self.reserve(owner,'old'); owner.settle('old','original')
            swapped = replace(self.old,target=device_key(other),original_interval=owner.token,result='bad')
            with self.assertRaisesRegex(Denied,'not enrolled'): self.verify(swapped,alias=other)
        bare = 'synthetic-no-authority'
        provision(self.root,bare)
        with acquire(self.root,bare,'cli','bare',clear=True) as owner:
            with self.assertRaisesRegex(Denied,'no unique readback'): self.reserve(owner,'unprotected')

    def test_evidence_id_equivocation_is_durable_and_auditable(self):
        self.assertEqual(self.verify(self.old),'corroborated')
        forged = replace(self.old,result='changed')
        self.assertEqual(self.verify(forged),'quarantined')
        self.assertEqual(self.query('SELECT observed FROM readbacks ORDER BY rowid'),[('original',),('changed',)])
        self.assertEqual(self.query('SELECT op FROM holds'),[('old',)])

    def ordered_race(self, review_first):
        winner_locked, contender_at_begin = threading.Event(), threading.Event()
        timed_out = []
        def trace(sql, reviewing):
            statement = sql.upper()
            if reviewing == review_first and statement.startswith('INSERT INTO ' + ('READBACKS' if reviewing else 'OPS')):
                winner_locked.set()
                if not contender_at_begin.wait(3): timed_out.append('contender')
            elif reviewing != review_first and statement.startswith('BEGIN IMMEDIATE'):
                contender_at_begin.set()
        def reviewed_connect(root, key):
            db = connect(root,key)
            db.set_trace_callback(lambda sql: trace(sql,True))
            return db
        def review():
            if not review_first and not winner_locked.wait(3): raise RuntimeError('writer did not reach insert')
            return self.verify(replace(self.old,result='conflict'))
        with self.owner() as second, patch('readback.connect',side_effect=reviewed_connect), ThreadPoolExecutor(1) as pool:
            future = pool.submit(review)
            second.db.set_trace_callback(lambda sql: trace(sql,False))
            if review_first:
                self.assertTrue(winner_locked.wait(3))
                with self.assertRaises(Denied): self.reserve(second,'new')
            else:
                self.reserve(second,'new')
            self.assertEqual(future.result(6),'quarantined')
            second.db.set_trace_callback(None)
            self.assertEqual(timed_out,[])
            self.assertEqual(self.query("SELECT result FROM ops WHERE op='new'"),[] if review_first else [(None,)])
            if not review_first:
                second.settle('new','readback-after-hold')
            with self.assertRaises(Denied): self.reserve(second,'another')
            with self.assertRaises(Denied): second.renew(clear=True)
        self.assertEqual(self.query('SELECT op FROM holds'),[('old',)])
        with self.assertRaises(Denied): recover(self.root,ALIAS,second.token,manual_clear=True,queue_idle=True,evidence='not-clearance')

    def test_hold_orders_before_admission(self):
        self.ordered_race(True)

    def test_admission_orders_before_hold_and_can_only_close_out(self):
        self.ordered_race(False)


if __name__ == '__main__':
    unittest.main()
