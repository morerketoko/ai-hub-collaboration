"""Windows-only synthetic lease. No device, game, network or command adapter."""
import ctypes as win
from ctypes import wintypes
import hashlib
import os
from pathlib import Path
import re
import sqlite3
import time
import uuid
from contextlib import closing, contextmanager


class Denied(RuntimeError):
    pass


kernel = win.WinDLL('kernel32', use_last_error=True)


def api(name, result, *args):
    func = getattr(kernel, name)
    func.argtypes, func.restype = args, result
    return func


handle, word, ptr = wintypes.HANDLE, wintypes.DWORD, win.c_void_p
open_file = api('CreateFileW', handle, wintypes.LPCWSTR, word, word, ptr, word, word, handle)
close = api('CloseHandle', wintypes.BOOL, handle)
open_process = api('OpenProcess', handle, word, wintypes.BOOL, word)
times = api('GetProcessTimes', wintypes.BOOL, handle, ptr, ptr, ptr, ptr)
wait = api('WaitForSingleObject', word, handle, word)


def identity(pid):
    process = open_process(0x101000, False, pid)
    if not process:
        if win.get_last_error() == 87:
            return None
        raise Denied('process identity unknown')
    try:
        stamps = [win.c_ulonglong() for _ in range(4)]
        if not times(process, *(win.byref(stamp) for stamp in stamps)):
            raise Denied('process time unknown')
        status = wait(process, 0)
        if status == 0:
            return None
        if status != 258:
            raise Denied('process liveness unknown')
        return str(stamps[0].value)
    finally:
        close(process)


def device_key(alias):
    if not re.fullmatch(r'synthetic-[a-z0-9-]{1,48}', alias):
        raise Denied('synthetic device required')
    return hashlib.sha256(('lab/v1/' + alias).encode()).hexdigest()


@contextmanager
def guard(root, key):
    resource = open_file(str(Path(root) / (key + '.guard')), 0xc0000000, 0, None, 4, 0x80, None)
    if resource == win.c_void_p(-1).value:
        raise Denied('guard busy or unavailable')
    try:
        yield
    finally:
        if not close(resource):
            raise Denied('guard close failed')


def connect(root, key):
    return sqlite3.connect((Path(root) / (key + '.db')).resolve().as_uri() + '?mode=rw', uri=True)


def unresolved(db):
    return db.execute('SELECT op FROM ops WHERE result IS NULL UNION ALL SELECT op FROM holds '
        'UNION ALL SELECT g.op FROM wire_grants g WHERE NOT EXISTS '
        "(SELECT 1 FROM readbacks r WHERE r.op=g.op AND r.verdict='corroborated') LIMIT 1").fetchone()


def provision(root, alias, *, readback_key=None):
    key = device_key(alias)
    if readback_key is not None and (type(readback_key) is not bytes or len(readback_key) != 32):
        raise Denied('expected a 32-byte synthetic readback key')
    with guard(root, key):
        path = Path(root) / (key + '.db')
        with path.open('xb'):
            pass
        with closing(sqlite3.connect(path)) as db:
            db.executescript('''CREATE TABLE owner (slot INTEGER PRIMARY KEY CHECK(slot=1),
                token TEXT, pid INTEGER, birth TEXT, entry TEXT, run TEXT, beat REAL);
                CREATE TABLE ops (op TEXT PRIMARY KEY, token TEXT, digest TEXT, result TEXT);
                CREATE TABLE wire_grants (op TEXT PRIMARY KEY, payload_digest TEXT NOT NULL);
                CREATE TABLE fixture_effects (op TEXT PRIMARY KEY, payload BLOB NOT NULL, observation TEXT NOT NULL);
                CREATE TABLE fixture_world (slot INTEGER PRIMARY KEY CHECK(slot=1), bundle BLOB NOT NULL);
                CREATE TABLE holds (op TEXT PRIMARY KEY);
                CREATE TABLE readback_source (pin TEXT PRIMARY KEY);
                CREATE TABLE readbacks (fingerprint TEXT PRIMARY KEY, evidence_id TEXT NOT NULL,
                    op TEXT NOT NULL, original_interval TEXT NOT NULL, state_digest TEXT NOT NULL,
                    observed TEXT NOT NULL, verdict TEXT NOT NULL);
                CREATE INDEX readback_evidence_id ON readbacks(evidence_id);
                CREATE TABLE events (seq INTEGER PRIMARY KEY, kind TEXT, token TEXT, detail TEXT);''')
            if readback_key is not None:
                with db:
                    db.execute('INSERT INTO readback_source VALUES(?)', (hashlib.sha256(readback_key).hexdigest(),))


@contextmanager
def acquire(root, alias, entry, run, *, ttl=5.0, duration=30.0, clear=False, clock=time.monotonic):
    if clear is not True or not (0 < ttl <= duration <= 300) or entry not in ('receiver', 'cli', 'companion') or not run:
        raise Denied('invalid bounds or occupation')
    key = device_key(alias)
    with guard(root, key), closing(connect(root, key)) as db:
        interval = Lease(db, clock, ttl, duration)
        with db:
            db.execute('BEGIN IMMEDIATE')
            if db.execute('SELECT 1 FROM owner').fetchone() or interval.pending():
                raise Denied('prior interval needs review')
            db.execute('INSERT INTO owner VALUES(1,?,?,?,?,?,?)',
                       (interval.token, os.getpid(), identity(os.getpid()), entry, run, clock()))
            interval.event('acquire', run)
        try:
            yield interval
        finally:
            interval.cancelled = True
            with db:
                db.execute('BEGIN IMMEDIATE')
                if interval.pending():
                    interval.event('hold', 'unsettled')
                else:
                    db.execute('DELETE FROM owner WHERE token=?', (interval.token,))
                    interval.event('release', '')


class Lease:
    def __init__(self, db, clock, ttl, duration):
        self.db, self.clock, self.ttl = db, clock, ttl
        now = clock()
        self.end, self.until = now + duration, now + ttl
        self.token, self.cancelled = uuid.uuid4().hex, False

    def event(self, kind, detail):
        self.db.execute('INSERT INTO events(kind,token,detail) VALUES(?,?,?)', (kind, self.token, detail))

    def pending(self):
        return unresolved(self.db)

    def check(self, clear):
        now = self.clock()
        if self.cancelled or clear is not True or now >= min(self.until, self.end):
            self.cancelled = True
            raise Denied('interval closed, expired or occupation unknown')
        if self.db.execute('SELECT token FROM owner WHERE slot=1').fetchone() != (self.token,):
            self.cancelled = True
            raise Denied('owner mismatch')
        return now

    def renew(self, *, clear):
        if self.cancelled:
            raise Denied('interval closed')
        with self.db:
            self.db.execute('BEGIN IMMEDIATE')
            stamp = self.check(clear)
            if self.db.execute('SELECT 1 FROM holds LIMIT 1').fetchone():
                self.cancelled = True
                raise Denied('device quarantined')
            self.until = min(stamp + self.ttl, self.end)
            self.db.execute('UPDATE owner SET beat=? WHERE token=?', (stamp, self.token))
            self.event('renew', '')

    def cancel(self):
        self.cancelled = True
        with self.db:
            self.event('cancel', '')

    def reserve(self, op, bound_digest, observed_digest, *, admitted, clear, payload_digest=None):
        if self.cancelled:
            raise Denied('interval closed')
        if admitted is not True or not re.fullmatch('[a-f0-9]{64}', bound_digest) or bound_digest != observed_digest:
            raise Denied('missing simulated policy admission or stale state')
        with self.db:
            self.db.execute('BEGIN IMMEDIATE')
            self.check(clear)
            if self.db.execute('SELECT count(*) FROM readback_source').fetchone() != (1,):
                raise Denied('no unique readback source enrolled')
            if not op or self.pending() or self.db.execute('SELECT 1 FROM ops WHERE op=?', (op,)).fetchone():
                raise Denied('unsettled or duplicate operation')
            self.db.execute('INSERT INTO ops VALUES(?,?,?,NULL)', (op, self.token, bound_digest))
            if payload_digest is not None:
                if type(payload_digest) is not str or not re.fullmatch('[a-f0-9]{64}', payload_digest):
                    raise Denied('invalid payload digest')
                self.db.execute('INSERT INTO wire_grants VALUES(?,?)', (op, payload_digest))
            self.event('reserve', op)

    def settle(self, op, receipt):
        if not receipt:
            raise Denied('missing observation')
        with self.db:
            self.db.execute('BEGIN IMMEDIATE')
            row = self.db.execute('SELECT token,result FROM ops WHERE op=?', (op,)).fetchone()
            if not row or row[0] != self.token:
                raise Denied('wrong operation or interval')
            if row[1] not in (None, receipt):
                self.cancelled = True
                self.db.execute('INSERT OR IGNORE INTO holds VALUES(?)', (op,))
                self.event('conflict', op)
                self.db.commit()
                raise Denied('conflicting receipt: quarantine')
            if row[1] is None:
                self.db.execute('UPDATE ops SET result=? WHERE op=?', (receipt, op))
                self.event('settle', op)


def recover(root, alias, token, *, manual_clear, queue_idle, evidence):
    if manual_clear is not True or queue_idle is not True or not evidence:
        raise Denied('missing independent recovery evidence')
    key = device_key(alias)
    with guard(root, key), closing(connect(root, key)) as db, db:
        db.execute('BEGIN IMMEDIATE')
        row = db.execute('SELECT token,pid,birth FROM owner').fetchone()
        if not row or row[0] != token or identity(row[1]) == row[2]:
            raise Denied('wrong interval or prior process live')
        if unresolved(db):
            raise Denied('unresolved action: quarantine, never replay')
        db.execute('DELETE FROM owner WHERE token=?', (token,))
        db.execute("INSERT INTO events(kind,token,detail) VALUES('recovered',?,?)", (token, evidence))
