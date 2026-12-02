from immediate_abba_trial import run_abba


if __name__ == '__main__':
    run_abba('BadOptimizations-*.jar', 'badopt', ('SkyFrameProbe', 'sky_frame_audit', 'BADOPT_WORLD', [], ['SKY_FRAME_SERIES_VERIFIED']), 'world frame median/p95 ms')
