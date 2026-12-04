"""Synthetic broker bookkeeping only: verify evidence, never dispatch or clear a hold."""
from contextlib import closing
from dataclasses import dataclass
import hashlib
import hmac
import json
import re

from lease import Denied, connect, device_key


@dataclass(frozen=True)
class Observation:
    target: str
    original_interval: str
    operation: str
    state_digest: str
    evidence_id: str
    result: str

    def message(self):
        fields = (self.target, self.original_interval, self.operation, self.state_digest, self.evidence_id, self.result)
        if not all(type(field) is str and 0 < len(field) <= 512 for field in fields):
            raise Denied('invalid synthetic observation')
        if not re.fullmatch('[0-9a-f]{32}', self.original_interval) or not re.fullmatch('[0-9a-f]{64}', self.state_digest):
            raise Denied('invalid observation binding')
        return json.dumps(('p0/readback/v1', *fields), ensure_ascii=True, separators=(',', ':')).encode('ascii')


def reconcile(root, alias, observation, tag, *, verifier_key):
    target = device_key(alias)
    if type(observation) is not Observation or observation.target != target:
        raise Denied('wrong evidence target')
    if type(verifier_key) is not bytes or len(verifier_key) != 32 or type(tag) is not bytes or len(tag) != 32:
        raise Denied('invalid readback credentials')
    message = observation.message()
    if not hmac.compare_digest(hmac.digest(verifier_key, message, 'sha256'), tag):
        raise Denied('unverified readback')
    fingerprint = hashlib.sha256(message).hexdigest()
    pin = hashlib.sha256(verifier_key).hexdigest()
    with closing(connect(root, target)) as db, db:
        db.execute('BEGIN IMMEDIATE')
        if db.execute('SELECT pin FROM readback_source').fetchall() != [(pin,)]:
            raise Denied('source not enrolled for device')
        row = db.execute('SELECT token,digest,result FROM ops WHERE op=?', (observation.operation,)).fetchone()
        if not row or row[:2] != (observation.original_interval, observation.state_digest) or row[2] is None:
            raise Denied('observation does not bind a settled operation')
        prior = db.execute('SELECT verdict FROM readbacks WHERE fingerprint=?', (fingerprint,)).fetchone()
        if prior:
            return prior[0]
        reused_id = db.execute('SELECT 1 FROM readbacks WHERE evidence_id=?', (observation.evidence_id,)).fetchone()
        verdict = 'quarantined' if reused_id or row[2] != observation.result else 'corroborated'
        db.execute('INSERT INTO readbacks VALUES(?,?,?,?,?,?,?)',
                   (fingerprint, observation.evidence_id, observation.operation, observation.original_interval,
                    observation.state_digest, observation.result, verdict))
        if verdict == 'quarantined':
            db.execute('INSERT OR IGNORE INTO holds VALUES(?)', (observation.operation,))
        db.execute('INSERT INTO events(kind,token,detail) VALUES(?,?,?)',
                   ('readback_' + verdict, observation.original_interval, fingerprint))
        return verdict
