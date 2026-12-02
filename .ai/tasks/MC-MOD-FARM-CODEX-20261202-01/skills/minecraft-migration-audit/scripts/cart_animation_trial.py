import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['cartanim'] = ('CartAnimationProbe', 'cart_animation_audit', 'CART_ANIM_WORLD', ['icys-better-horses-*.jar', 'geckolib-*.jar'], ['CART_LID_TRACKS_VERIFIED'])
    trial.main()
