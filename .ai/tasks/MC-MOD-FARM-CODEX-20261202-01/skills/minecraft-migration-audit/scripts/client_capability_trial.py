import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import threading
import zipfile

EXTRA_OBSERVERS = {}


PROFILES = {
    'arch': ('ConsumerHandshakeProbe', 'consumer_link_audit', 'ARCH_TEST_WORLD', ['architectury-*.jar','Quick Skin*.jar'], ['ARCH_CONSUMER_NEGOTIATED']),
    'jade': ('JadeTargetProbe', 'jade_target_audit', 'JADE_TEST_WORLD', ['Jade-*.jar'], ['JADE_BLOCK_ENTITY_BLOCK_VERIFIED']),
    'waystone': ('WaystoneTripProbe', 'waystone_trip_audit', 'WAYSTONE_TEST_WORLD', ['waystones-*.jar','balm-*.jar'], ['WAYSTONE_ROUND_TRIP_VERIFIED']),
    'ender': ('EnderStorageProbe', 'ender_storage_audit', 'ENDER_TEST_WORLD', ['simple_ender_backpack-*.jar'], ['ENDER_BACKPACK_SHARED_STORAGE_VERIFIED']),
    'artifact': ('CrystalHeartProbe', 'heart_effect_audit', 'HEART_TEST_WORLD', ['curios-*.jar'], ['CRYSTAL_HEART_EQUIP_REMOVE_VERIFIED']),
    'mouse': ('DragInventoryProbe', 'drag_inventory_audit', 'DRAG_TEST_WORLD', ['MouseTweaks-*.jar'], ['DRAG_SLOT_COUNTS_VERIFIED']),
    'hotbar': ('DoubleBarProbe', 'double_bar_audit', 'HOTBAR_TEST_WORLD', ['double_hotbar-*.jar','cloth-config-*.jar'], ['DOUBLE_BAR_THROW_AND_RESTORE']),
    'cloth': ('ClothSettingsProbe', 'cloth_settings_audit', 'CLOTH_TEST_WORLD', ['cloth-config-*.jar', 'BetterF3-*.jar'], ['CLOTH_PHASE_VERIFIED']),
    'debug': ('DebugInfoProbe', 'debug_info_audit', 'DEBUG_TEST_WORLD', ['BetterF3-*.jar'], ['DEBUG_FPS_VISIBLE_HIDDEN_RESTORED']),
    'apple': ('FoodPreviewProbe', 'food_preview_audit', 'FOOD_TEST_WORLD', ['appleskin-*.jar'], ['FOOD_PREVIEW_CONTROLS_CONFIRMED']),
    'light': ('HeldLightProbe', 'held_light_audit', 'LIGHT_TEST_WORLD', ['lambdynamiclights-*.jar'], ['HELD_LIGHT_MOVED_AND_CLEARED']),
    'shulker': ('ShulkerPreviewProbe', 'shulker_preview_audit', 'SHULKER_TEST_WORLD', ['shulkerboxtooltip-*.jar'], ['SHULKER_CONTROL_VERIFIED', 'SHULKER_PREVIEW_VERIFIED']),
    'camera': ('CameraModeProbe', 'camera_mode_audit', 'CAMERA_TEST_WORLD', ['freecam-*.jar', 'ShoulderSurfing-*.jar'], ['CAMERA_FREECAM_VERIFIED', 'CAMERA_SHOULDER_AIM_VERIFIED']),
    'jei': ('JeiClientProbe', 'jei_local_audit', 'JEI_TRIAL_WORLD', ['jei-*.jar'], ['JEI_STICK_OUTPUT_CONFIRMED', 'JEI_STICK_TORCH_USE_CONFIRMED']),
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('profile', choices=PROFILES)
    for key in ('client', 'libraries', 'javac', 'java'):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    if args.profile == 'cloth' and 'CLOTH_PHASE_FILE' not in os.environ:
        client = args.client.resolve()
        if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1') or (client/'config').resolve() != client/'config':
            raise ValueError('Isolated test configuration required')
        files = [client/'config'/('betterf3.'+ext) for ext in ('toml','json')]
        if any(path.exists() or path.is_symlink() for path in files):
            raise ValueError('Refusing to change existing BetterF3 configuration')
        with tempfile.TemporaryDirectory(dir=client.parent, prefix='trial-cloth-') as temp:
            os.environ['CLOTH_PHASE_FILE'] = str(Path(temp)/'original')
            try:
                main()
                if sum(path.is_file() for path in files) != 1 or not Path(os.environ['CLOTH_PHASE_FILE']).is_file():
                    raise ValueError('Expected saved setting and comparison value')
                main()
            finally:
                del os.environ['CLOTH_PHASE_FILE']
                for path in files:
                    path.unlink(missing_ok=True)
        print('Both fresh client processes verified; original no-file configuration restored')
        return
    client = args.client.resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    source = client.parent / 'server-source-iron/rollback-test-combined-v2/restored-world'
    classname, mod, variable, patterns, markers = PROFILES[args.profile]
    with tempfile.TemporaryDirectory(dir=client.parent, prefix='trial-build-') as temp, tempfile.TemporaryDirectory(dir=client/'saves', prefix='trial-'+args.profile+'-') as saved:
        build, world = Path(temp), Path(saved)
        dependencies = []
        for pattern in patterns:
            dependency, = (client/'mods').glob(pattern)
            dependencies.append(dependency)
        front = args.libraries/'net/neoforged/neoforge/21.1.267/neoforge-21.1.267-client.jar'
        classpath = os.pathsep.join(path.as_posix() for path in [front, *dependencies, *args.libraries.rglob('*.jar')])
        probe = Path(__file__).resolve().parents[1]/'probe'/(classname+'.java')
        argfile = build/'compile.args'
        argfile.write_text(f'-proc:none\n-encoding UTF-8\n-classpath "{classpath}"\n-d "{build.as_posix()}"\n"{probe.as_posix()}"', 'utf8')
        observer = {'apple': 'FoodDrawObserver', 'debug': 'DebugTextObserver', 'arch': 'ConsumerWireObserver'}.get(args.profile)
        observer = observer or EXTRA_OBSERVERS.get(args.profile)
        extra = [probe.with_name(observer+'.java')] if observer else []
        subprocess.run([args.javac, '@'+str(argfile), *extra], check=True)
        shutil.copytree(source, world, dirs_exist_ok=True)
        target = client/'mods'/(mod+'-local.jar')
        with target.open('xb') as handle:
            try:
                with zipfile.ZipFile(handle, 'w') as jar:
                    for entry in build.glob('audit/**/*.class'):
                        jar.write(entry, entry.relative_to(build).as_posix())
                    mixins = ''
                    if observer:
                        jar.writestr('hud_audit.mixins.json', '{"required":true,"minVersion":"0.8","package":"audit.hudmix","compatibilityLevel":"JAVA_21","client":["'+observer+'"]}')
                        mixins = '[[mixins]]\nconfig="hud_audit.mixins.json"\n'
                    jar.writestr('META-INF/neoforge.mods.toml', f'modLoader="javafml"\nloaderVersion="[4,)"\nlicense="All Rights Reserved"\n[[mods]]\nmodId="{mod}"\nversion="1.0"\ndisplayName="Local capability audit"\n'+mixins)
                handle.close()
                proc = subprocess.Popen([args.java, '@test-launch.args'], cwd=client, env=dict(os.environ, **{variable: str(world)}), stdout=-1, stderr=-2, text=True, encoding='utf8', errors='replace')
                remaining = set([*markers, 'All dimensions are saved'])
                def drain():
                    for line in proc.stdout:
                        for marker in tuple(remaining):
                            if marker in line:
                                remaining.remove(marker)
                                print(marker, flush=True)
                thread = threading.Thread(target=drain, daemon=True)
                thread.start()
                try:
                    code = proc.wait(240)
                finally:
                    if proc.poll() is None:
                        proc.terminate()
                        proc.wait(30)
                thread.join(10)
                if code or remaining:
                    raise RuntimeError(f'Exit {code}; missing {sorted(remaining)}')
            finally:
                handle.close()
                target.unlink()
    assert not world.exists() and not build.exists() and not target.exists()
    print('Temporary world, compiler output and mod removed')


if __name__ == '__main__':
    main()
