# DSH-AUTOSTART-20261212-01

- Scope: stop unsolicited starts of a Windows desktop app; keep manual launch and current session.
- Observed: a logon entry, three deferred restart tasks, and an active watchdog could start or re-enable unattended launch. Five related scheduled tasks were disabled; the active watchdog process exited.
- Direct verification: all five task settings read disabled; app process set was unchanged; manual executable remained present; the independent bridge's scheduled entry remained enabled.
- Not tested: a reboot/new sign-in. The bridge's own entry is preserved; the disabled watchdog no longer provides secondary recovery.
- No secrets, host paths, process identifiers, or user content included. No merge to main.
