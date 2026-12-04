"""Offline broker: trusted Planner fixture, byte-only IPC and a SQLite-only actuator."""
import base64
from contextlib import closing
from datetime import timedelta
import hashlib
import hmac
import json
import sys

from lease import Denied, acquire, connect, device_key
from payload_review import effective_payload
from readback import Observation, reconcile


DEVICE = 'synthetic-conformance'
MAX_FRAME = 16384


def packed(value):
    return json.dumps(value, sort_keys=True, separators=(',', ':'), allow_nan=False).encode('ascii')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(condition, message):
    if not condition:
        raise Denied(message)


def send(pipe, record):
    pipe.send_bytes(packed(record))


def receive(pipe):
    def unique(pairs):
        record = dict(pairs)
        require(len(record) == len(pairs), 'ambiguous frame')
        return record
    value = json.loads(pipe.recv_bytes(MAX_FRAME), object_pairs_hook=unique)
    require(type(value) is dict, 'invalid frame')
    return value


def simulate(world, job, fault):
    target = job['stages'][0]['target']
    runs = job['runs']
    facts = world.bundle['profile']['facts']
    stage = facts['stage/' + target]
    currency = facts['shop/' + target]['currency_id']['value']
    balances = {name: qty.value for name, qty in world.before.inventory.items() if qty.value is not None
                and qty.provenance.decision_state(world.before.observed_at) == 'FRESH'}
    balances['sanity'] -= runs * stage['sanity_per_run']['value']
    balances[currency] += runs * stage['yield_per_run']['value'] - int(fault == 'short')
    if fault == 'protected':
        balances['material:module-block'] -= 1
    return dict(synthetic=True, operation=world.operation, target=target, runs=runs, balances=balances,
                result='settled', source='game_screen', verification='verified',
                observed_at=(world.before.observed_at + timedelta(minutes=1)).isoformat())


def observed_world(db):
    from account_planner.state import load_payload
    row = db.execute('SELECT bundle FROM fixture_world WHERE slot=1').fetchone()
    require(row is not None, 'no simulated observation')
    bundle = json.loads(row[0])
    require(bundle['synthetic'] is True and bundle['profile']['synthetic'] is True, 'not synthetic')
    return bundle, load_payload(bundle)[0].state_fingerprint()


def consume(owner, frame, world, role, fault):
    require(set(frame) == {'op','token','device','role','payload'}, 'wrong frame fields')
    require((frame['op'], frame['token'], frame['device'], frame['role']) ==
            (world.operation, owner.token, DEVICE, role), 'wrong dispatch binding')
    wire = base64.b64decode(frame['payload'], validate=True)
    with owner.db:
        owner.db.execute('BEGIN IMMEDIATE')
        owner.check(fault != 'manual')
        require(not owner.db.execute('SELECT 1 FROM holds LIMIT 1').fetchone(), 'device held')
        row = owner.db.execute('SELECT o.token,o.digest,o.result,g.payload_digest FROM ops o '
            'JOIN wire_grants g ON o.op=g.op WHERE o.op=?', (world.operation,)).fetchone()
        bundle, fresh_state = observed_world(owner.db)
        require(row == (owner.token, fresh_state, None, sha(wire)), 'unbound bytes/state')
        require(not owner.db.execute('SELECT 1 FROM fixture_effects WHERE op=?', (world.operation,)).fetchone(), 'already consumed')
        observation = simulate(world, json.loads(wire), fault)
        profile = bundle['profile']
        profile['observed_at'] = observation['observed_at']
        for name, balance in observation['balances'].items():
            fact = profile['facts']['inventory/' + name]['balance']
            fact['value'] = balance
            fact['provenance'].update(observed_at=profile['observed_at'], source='game_screen', verification='verified')
        owner.db.execute('UPDATE fixture_world SET bundle=? WHERE slot=1', (packed(bundle),))
        owner.db.execute('INSERT INTO fixture_effects VALUES(?,?,?)', (world.operation, wire, packed(observation)))
        owner.event('fixture_consumed', sha(wire))


def broker(pipe, root, snapshot, role, key, boundary, scenario):
    sys.path.insert(0, str(snapshot))
    try:
        from account_planner.models import PermissionContext
        from account_planner.rehearsal import EventRehearsal
        with acquire(root, DEVICE, role, 'fixture-run', ttl=45, duration=60, clear=True) as owner:
            bundle, initial = observed_world(owner.db)
            world = EventRehearsal(bundle, PermissionContext(0 if scenario == 'no-permission' else 3, True, True))
            require(world.begin() == 'SIMULATED_ONLY', 'planner refused')
            action = world.action
            require(action.bounded_runs == 1 or role == 'receiver', 'batch not supported by this fixture adapter')
            state = world.before.state_fingerprint()
            digest, wire = effective_payload(dict(version='fixture/v1', action=action.fingerprint(), state=state,
                runs=action.bounded_runs, resources=dict(action.resources), stages=[dict(target=action.target, retry_times=0)]))
            owner.reserve(world.operation, state, initial, admitted=True, clear=True, payload_digest=digest)
            frame = dict(op=world.operation, token=owner.token, role=role, device=DEVICE,
                         payload=base64.b64encode(wire).decode('ascii'))
            send(pipe, {'status':'RESERVED','frame':frame,'digest':digest})
            incoming = receive(pipe)
            if scenario == 'cancel':
                owner.cancel()
            boundary.run(role, lambda: consume(owner, incoming, world, role, scenario))
            send(pipe, {'status':'CONSUMED'})
            require(receive(pipe) == {'observe':True}, 'observation not requested')
            with closing(connect(root, device_key(DEVICE))) as observer:
                stored, = observer.execute('SELECT observation FROM fixture_effects WHERE op=?', (world.operation,)).fetchone()
                _, observed_after = observed_world(observer)
            verdict = world.reconcile(json.loads(stored))
            if verdict['status'] != 'RECONCILED':
                send(pipe, {'status':'STOP','verdict':verdict})
                return
            receipt = sha(stored)
            require(verdict['after_fingerprint'] == observed_after, 'planner and observed world disagree')
            owner.settle(world.operation, receipt)
            if scenario == 'unsigned':
                send(pipe, {'status':'AWAITING_CORROBORATION'})
                return
            evidence = Observation(device_key(DEVICE), owner.token, world.operation, state, 'synthetic-observer', receipt)
            audit = reconcile(root, DEVICE, evidence, hmac.digest(key, evidence.message(), 'sha256'), verifier_key=key)
            require(audit == 'corroborated', 'readback quarantined')
        send(pipe, {'status':'RELEASED','audit':audit,'verdict':verdict})
    except (Denied, ValueError, EOFError, OSError) as error:
        try:
            send(pipe, {'status':'DENIED','reason':type(error).__name__})
        except (BrokenPipeError, EOFError, OSError):
            pass
    finally:
        pipe.close()
