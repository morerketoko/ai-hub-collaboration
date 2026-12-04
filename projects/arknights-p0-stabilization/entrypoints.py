"""Static release census: list runnable candidates and control-surface evidence, not reachability proof."""
import argparse
import ast
from collections import Counter
from pathlib import Path
import re
import zipfile

from source_lab import PREFIX, ZIP_HASH, digest, require


SIGNALS = {
    'owner': r'\b(?:EnvironmentOwner|acquire_single_instance)\b',
    'session': r'\breceiver_session_v1\b|\bowned_session\b',
    'queue': r'\b(?:run_maa_\w+|_maa_task_queue_running|wait_maa_complete|AsstStart|AsstAppendTask)\b',
    'input': r'\b(?:tap|swipe|adb_tap|click_input|Click|SendKeys)\s*\(|\bshell.{0,12}\binput\b',
    'launch': r'\b(?:subprocess\.|Popen\(|startfile\(|MAA\.exe|maa\.exe)',
    'dispatch': r'\b(?:daily_dispatch_v1|run_daily\w*|run_sami\w*|selected_scope|run_composed)\b',
}


def main_guard(node):
    return (isinstance(node, ast.If) and isinstance(node.test, ast.Compare)
            and '__name__' in ast.unparse(node.test) and '__main__' in ast.unparse(node.test))


def top_cli(node):
    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)) or main_guard(node):
        return False
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr == 'parse_args':
        return True
    return any(top_cli(child) for child in ast.iter_child_nodes(node))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--list', action='store_true')
    args = parser.parse_args()
    require(digest(args.archive.read_bytes()) == ZIP_HASH, 'unrecognized source release')
    counts = Counter()
    with zipfile.ZipFile(args.archive) as archive:
        for name in sorted(archive.namelist()):
            if not name.startswith(PREFIX) or not name.endswith('.py'):
                continue
            relative = name[len(PREFIX):]
            source = archive.read(name).decode('utf-8-sig')
            tree = ast.parse(source)
            counts['python'] += 1
            runnable = any(main_guard(node) for node in tree.body)
            cli = top_cli(tree)
            if cli:
                counts['top_cli'] += 1
            if runnable:
                counts['main_guard'] += 1
            flags = [key for key, pattern in SIGNALS.items() if re.search(pattern, source)]
            for flag in flags:
                counts[flag] += 1
            if args.list:
                print(relative, 'main' if runnable else 'top-cli' if cli else 'module', ','.join(flags) or '-', sep='\t')
    print(' '.join(f'{key}={value}' for key, value in sorted(counts.items())))


if __name__ == '__main__':
    main()
