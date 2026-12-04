"""One-command offline P0 acceptance using only pinned code and synthetic profiles."""
import argparse
import base64
from contextlib import closing, contextmanager
import hashlib
import hmac
import io
import json
import multiprocessing
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zipfile

from conformance_lab import Boundary, ROLES
from flow_transport import DEVICE, broker, packed, receive, send, sha
from lease import acquire, connect, device_key, provision
from readback import Observation, reconcile


HERE = Path(__file__).resolve().parent
REVISION = '90f3a15d8fb9e638570ab21b135486a83185acc9'
PROJECT = 'projects/arknights-account-planner/'


def export_planner(root):
    names = ['account_planner/' + name + '.py' for name in
             ('__init__', 'economics', 'generation', 'models', 'permissions', 'planner', 'rehearsal', 'scoring', 'state', 'cli')]
    names += ['tests/' + name + '.py' for name in ('test_planner', 'test_recheck', 'test_rehearsal')]
    names += ['schema/account-state.schema.json', 'data/synthetic_account.json', 'data/synthetic_settlements.json']
    paths = [PROJECT + name for name in names]
    repository = subprocess.check_output(['git','rev-parse','--show-toplevel'], cwd=HERE, text=True).strip()
    process = subprocess.run(['git', 'archive', '--format=zip', REVISION, '--', *paths], cwd=repository, capture_output=True, check=True)
    listing = subprocess.check_output(['git','ls-tree','-r',REVISION,'--',*paths], cwd=repository).decode().splitlines()
    oids = {line.split('\t')[1]:line.split()[2] for line in listing}
    with zipfile.ZipFile(io.BytesIO(process.stdout)) as archive:
        for name, path in zip(names, paths):
            data = archive.read(path)
            if hashlib.sha1(b'blob ' + str(len(data)).encode() + b'\0' + data).hexdigest() != oids[path]:
                raise ValueError('Planner source pin mismatch')
            output = root / name
            output.parent.mkdir(exist_ok=True, parents=True)
            output.write_bytes(data)


class Flow(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(dir=self.scratch)
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.key = os.urandom(32)
        provision(self.root, DEVICE, readback_key=self.key)

    def rows(self, sql):
        with closing(connect(self.root, device_key(DEVICE))) as db:
            return db.execute(sql).fetchall()

    @contextmanager
    def channel(self, role, scenario):
        with closing(connect(self.root, device_key(DEVICE))) as db, db:
            if not db.execute('SELECT 1 FROM fixture_world').fetchone():
                bundle = json.loads((self.snapshot / 'data/synthetic_account.json').read_bytes())
                if scenario != 'batch':
                    bundle['profile']['facts']['inventory/event-currency']['balance']['value'] = 270
                db.execute('INSERT INTO fixture_world VALUES(1,?)', (packed(bundle),))
        ctx = multiprocessing.get_context('spawn')
        queue, child = ctx.Pipe()
        proc = ctx.Process(target=broker, args=(child, self.root, self.snapshot, role, self.key, self.boundary, scenario))
        proc.start()
        child.close()
        try:
            yield queue
        finally:
            queue.close()
            proc.join(15)
            if proc.is_alive():
                proc.terminate()
                proc.join(5)
                self.fail('broker did not stop')
            self.assertEqual(proc.exitcode, 0)
            proc.close()

    def response(self, pipe, expected):
        self.assertTrue(pipe.poll(15), 'broker response timeout')
        result = receive(pipe)
        self.assertEqual(result['status'], expected, result)
        return result

    def finish(self, role, scenario='one'):
        with self.channel(role, scenario) as pipe:
            grant = self.response(pipe, 'RESERVED')
            frame = grant['frame']
            wire = base64.b64decode(frame['payload'])
            self.assertEqual(sha(wire), grant['digest'])
            self.assertEqual(self.rows('SELECT payload_digest FROM wire_grants ORDER BY rowid DESC LIMIT 1'), [(grant['digest'],)])
            send(pipe, frame)
            self.response(pipe, 'CONSUMED')
            self.assertEqual(self.rows('SELECT result FROM ops ORDER BY rowid DESC LIMIT 1'), [(None,)])
            self.assertEqual(self.rows('SELECT payload FROM fixture_effects ORDER BY rowid DESC LIMIT 1'), [(wire,)])
            send(pipe, {'observe':True})
            verdict = self.response(pipe, 'RELEASED')
        self.assertEqual(verdict['audit'], 'corroborated')
        outcome = verdict['verdict']
        runs = 6 if scenario == 'batch' else 1
        self.assertEqual((outcome['status'],outcome['runs'],outcome['sanity_delta'],outcome['event_currency_delta']),
                         ('RECONCILED',runs,-21*runs,30*runs))
        self.assertEqual((outcome['next_action'],outcome['next_admission']), ('story-stage-gamma','BLOCKED'))
        self.assertEqual(self.rows('SELECT count(*) FROM owner'), [(0,)])
        self.assertEqual([row[0] for row in self.rows('SELECT kind FROM events ORDER BY seq DESC LIMIT 6')][::-1],
                         ['acquire','reserve','fixture_consumed','settle','readback_corroborated','release'])
        if self.report and role not in self.reported:
            self.reported.add(role)
            print(json.dumps(dict(synthetic=True, role=role, runs=runs, admitted_digest=grant['digest'],
                sanity_delta=outcome['sanity_delta'], event_currency_delta=outcome['event_currency_delta'],
                readback=verdict['audit'], after=outcome['after_fingerprint'], released=True,
                next_action=outcome['next_action'], next_admission=outcome['next_admission']), sort_keys=True), flush=True)
        return frame

    def test_receiver_batch_to_replan(self):
        self.finish('receiver','batch')

    def test_cli_to_replan(self):
        self.finish('cli')

    def test_companion_to_replan(self):
        self.finish('companion')

    def test_denied_by_planner_or_adapter_has_no_reservation(self):
        for role, scenario in [('cli','batch'),('companion','batch'),('receiver','no-permission')]:
            with self.channel(role, scenario) as pipe:
                self.response(pipe, 'DENIED')
        self.assertEqual(self.rows('SELECT * FROM ops'), [])
        self.assertEqual(self.rows('SELECT * FROM fixture_effects'), [])

    def rejection(self, mutate, scenario='one'):
        with self.channel('receiver', scenario) as pipe:
            frame = self.response(pipe, 'RESERVED')['frame']
            mutate(frame)
            send(pipe, frame)
            self.response(pipe, 'DENIED')
        self.assertEqual(self.rows('SELECT * FROM fixture_effects'), [])
        self.assertEqual(self.rows('SELECT result FROM ops'), [(None,)])
        with self.channel('companion','one') as pipe:
            self.response(pipe,'DENIED')

    def test_changed_but_well_formed_bytes(self):
        def swap(frame):
            job = json.loads(base64.b64decode(frame['payload']))
            job['runs'] += 1
            frame['payload'] = base64.b64encode(packed(job)).decode('ascii')
        self.rejection(swap)

    def test_same_job_different_wire_bytes(self):
        self.rejection(lambda frame: frame.update(payload=base64.b64encode(base64.b64decode(frame['payload']) + b' ').decode()))

    def test_interval_substitution(self):
        self.rejection(lambda frame: frame.update(token='0'*32))

    def test_path_is_not_a_payload(self):
        self.rejection(lambda frame: frame.update(payload='fixture.json'))

    def test_stale_state(self):
        def new_observation(frame):
            with closing(connect(self.root, device_key(DEVICE))) as db, db:
                bundle = json.loads(db.execute('SELECT bundle FROM fixture_world').fetchone()[0])
                bundle['profile']['facts']['inventory/sanity']['balance']['value'] -= 1
                db.execute('UPDATE fixture_world SET bundle=?', (packed(bundle),))
        self.rejection(new_observation)

    def test_cancelled_interval(self):
        self.rejection(lambda frame: None, 'cancel')

    def test_manual_occupation(self):
        self.rejection(lambda frame: None, 'manual')

    def test_lost_readback_is_not_success_or_retry(self):
        with self.channel('cli','one') as pipe:
            send(pipe, self.response(pipe,'RESERVED')['frame'])
            self.response(pipe,'CONSUMED')
        with self.channel('companion','one') as pipe:
            self.response(pipe,'DENIED')
        self.assertEqual(self.rows('SELECT count(*) FROM fixture_effects'), [(1,)])
        self.assertEqual(self.rows('SELECT result FROM ops'), [(None,)])

    def stopped(self, scenario, tier):
        with self.channel('receiver',scenario) as pipe:
            send(pipe, self.response(pipe,'RESERVED')['frame'])
            self.response(pipe,'CONSUMED')
            send(pipe, {'observe':True})
            verdict = self.response(pipe,'STOP')['verdict']
            self.assertEqual((verdict['tier'],verdict['next_action']), (tier,None))
        self.assertEqual(self.rows('SELECT result FROM ops'), [(None,)])
        with self.channel('cli','one') as pipe:
            self.response(pipe,'DENIED')

    def test_unbudgeted_spend_stops(self):
        self.stopped('protected',0)

    def test_short_reward_stops(self):
        self.stopped('short',2)

    def test_restart_replans_from_funded_world(self):
        self.finish('receiver')
        bundle = json.loads(self.rows('SELECT bundle FROM fixture_world')[0][0])
        self.assertEqual(bundle['profile']['facts']['inventory/event-currency']['balance']['value'],300)
        with self.channel('cli','one') as pipe:
            self.response(pipe,'DENIED')
        self.assertEqual(self.rows('SELECT count(*) FROM fixture_effects'), [(1,)])

    def test_unsigned_settlement_blocks_restart(self):
        with self.channel('receiver','unsigned') as pipe:
            send(pipe,self.response(pipe,'RESERVED')['frame'])
            self.response(pipe,'CONSUMED')
            send(pipe,{'observe':True})
            self.response(pipe,'AWAITING_CORROBORATION')
        self.assertEqual(self.rows('SELECT count(*) FROM ops WHERE result IS NOT NULL'),[(1,)])
        self.assertEqual(self.rows('SELECT count(*) FROM owner'),[(1,)])
        self.assertEqual(self.rows('SELECT count(*) FROM readbacks'),[(0,)])
        with self.channel('cli','one') as pipe:
            self.response(pipe,'DENIED')
        self.assertEqual(self.rows('SELECT count(*) FROM fixture_effects'),[(1,)])

    def test_conflict_before_consumption(self):
        before = 'a' * 64
        with acquire(self.root,DEVICE,'cli','earlier',clear=True) as owner:
            token = owner.token
            owner.reserve('previous',before,before,admitted=True,clear=True)
            owner.settle('previous','original')
        with self.channel('receiver','batch') as pipe:
            frame = self.response(pipe,'RESERVED')['frame']
            evidence = Observation(device_key(DEVICE),token,'previous',before,'late-fixture','different-result')
            tag = hmac.digest(self.key,evidence.message(),'sha256')
            self.assertEqual(reconcile(self.root,DEVICE,evidence,tag,verifier_key=self.key),'quarantined')
            send(pipe, frame)
            self.response(pipe,'DENIED')
        self.assertEqual(self.rows('SELECT count(*) FROM fixture_effects'), [(0,)])


def main():
    parser = argparse.ArgumentParser()
    for name in ('runtime','skill','companion','scratch'):
        parser.add_argument('--'+name, type=Path, required=True)
    parser.add_argument('--full', type=Path, metavar='PUBLISHER_ZIP')
    args = parser.parse_args()
    if any(args.scratch.resolve().is_relative_to(location.resolve()) for location in (args.runtime,args.skill,args.companion,HERE)):
        parser.error('scratch must be outside source inputs and the lab')
    with tempfile.TemporaryDirectory(dir=args.scratch) as scratch:
        Flow.scratch = Path(scratch)
        Flow.snapshot = Flow.scratch / 'planner'
        export_planner(Flow.snapshot)
        Flow.boundary = Boundary(args.runtime,args.skill,args.companion)
        Flow.report, Flow.reported = bool(args.full), set()
        if args.full:
            def run(folder, *argv):
                subprocess.run([sys.executable,'-B',*map(str,argv)],cwd=folder,check=True)
            run(Flow.snapshot,'-m','unittest','discover','-s','tests','-q')
            run(HERE,'-m','unittest','-q','test_lease','test_readback')
            run(HERE,'conformance_lab.py','--runtime',args.runtime,'--companion',args.companion,'--skill',args.skill)
            run(HERE,'payload_review.py','--runtime',args.runtime)
            run(HERE,'entrypoints.py',args.full)
            run(HERE,'source_lab.py','--archive',args.full,'--runtime',args.runtime,'--scratch',Flow.scratch)
        result = unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(Flow))
    return 0 if result.wasSuccessful() else 1


if __name__ == '__main__':
    sys.exit(main())
