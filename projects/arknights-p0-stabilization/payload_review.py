"""Pinned source slices, synthetic plain JSON, no installed modules or real jobs."""
import argparse
import ast
import dis
import hashlib
import json
from pathlib import Path, PurePosixPath
from types import SimpleNamespace

from source_lab import OBSERVED, RUNTIME


HELPER_PIN = 'a573dea6e8cc9fd23fac7baa46417529a7fcb4c0116a9ce9ba6289ef2769367c'


def check(condition, description):
    if not condition:
        raise ValueError(description)


def source(path, digest):
    data = path.read_bytes()
    check(hashlib.sha256(data).hexdigest() == digest, 'input pin mismatch: ' + path.name)
    return ast.parse(data)


def definition(tree, name):
    found, = [node for node in tree.body if isinstance(node, ast.FunctionDef) and node.name == name]
    return found


def compiled(function, bindings, optimize=0):
    space = dict(bindings)
    exec(compile(ast.Module(body=[function], type_ignores=[]), '<pinned-function>', 'exec', optimize=optimize), space)
    return space[function.name]


def effective_payload(config):
    clean = json.loads(json.dumps(config, allow_nan=False))
    for stage in clean['stages']:
        retry = stage.get('retry_times', 0)
        if type(retry) is not int or retry < 0:
            raise ValueError('invalid retry count')
        if retry > 2:
            stage['retry_times'] = 2
    data = json.dumps(clean, sort_keys=True, separators=(',', ':'), allow_nan=False).encode()
    return hashlib.sha256(data).hexdigest(), data


def review(runtime):
    tree = source(runtime / RUNTIME, OBSERVED)
    helper = source(runtime / 'sss_park_mudrock_trial.py', HELPER_PIN)
    transform = definition(helper, 'prepare')
    assertions = sum(isinstance(node, ast.Assert) for node in ast.walk(transform))
    for level, expected in [(0, assertions), (2, 0)]:
        compiled_helper = compiled(transform, {'__builtins__': {}}, optimize=level)
        check(sum(ins.opname == 'LOAD_ASSERTION_ERROR' for ins in dis.get_instructions(compiled_helper)) == expected,
              'helper assertion evidence changed (CPython 3.12 required)')
    check(assertions == 3, 'expected three assertion guards')
    caller = definition(tree, 'run_sss_copilot')
    def named_calls(name):
        return sorted(node.lineno for node in ast.walk(caller) if isinstance(node, ast.Call)
                      and isinstance(node.func, ast.Name) and node.func.id == name)
    prep, = named_calls('prepare'); bound, = named_calls('_sss_bounded_job')
    sends = [node for node in ast.walk(caller) if isinstance(node, ast.Call) and isinstance(node.func, ast.Name)
             and node.func.id == 'run_maa_copilot' and any(isinstance(arg, ast.Name) and arg.id == 'job_path' for arg in node.args)]
    check(len(sends) == 3 and all(prep < bound < node.lineno for node in sends), 'expected downstream path consumers')
    store = {}
    fake_os = SimpleNamespace(path=SimpleNamespace(join=lambda *items: str(PurePosixPath(*items))),
                              makedirs=lambda *args, **kwargs: None)
    def modules(name, *unused):
        check(name == 'hashlib', 'unexpected import')
        return hashlib
    old = compiled(definition(tree, '_sss_bounded_job'), {'__builtins__': {'any': any, 'dict': dict, '__import__': modules},
        'SSS_FORMATION_BRIDGE_DIR': 'fixture', 'os': fake_os, 'json': json,
        '_atomic_write_json': lambda path, obj: store.update({path: json.dumps(obj).encode()})})
    for retries in (0, 2, 3):
        original = {'label': 'original', 'stages': [{'retry_times': retries}]}
        changed = {**original, 'label': 'synthetic-transform'}
        store['original.json'] = json.dumps(original).encode()
        path = old('original.json', changed)
        observed = json.loads(store[path]); expected = {'label': 'synthetic-transform', 'stages': [{'retry_times': min(retries, 2)}]}
        check((observed == expected) == (retries > 2), 'legacy characterization')
        digest, payload = effective_payload(changed)
        check(json.loads(payload) == expected and hashlib.sha256(payload).hexdigest() == digest, 'effective payload binding')
        check(effective_payload(original)[0] != digest and changed['stages'][0]['retry_times'] == retries, 'identity or input mutation')
    for bad in (-1, True, '2'):
        try:
            effective_payload({'stages': [{'retry_times': bad}]})
        except ValueError:
            continue
        raise ValueError('invalid retry accepted')
    print('Pinned source review: 3 helper assert guards -> 0 under optimization; 3 path consumers.')
    print('Legacy transformed artifact mismatch at retries 0 and 2; positive materialization control at 3.')
    print('Reference payload: 3 valid, 3 invalid fixtures verified. No real job, transport or filesystem output.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--runtime', required=True, type=Path)
    review(parser.parse_args().runtime)
