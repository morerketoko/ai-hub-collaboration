import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['subsidycmd'] = ('SubsidyCommandProbe', 'subsidy_command_audit', 'SUBSIDY_COMMAND_WORLD', [], ['SUBSIDY_COMMAND_ABSENCE_VERIFIED'])
    trial.main()
