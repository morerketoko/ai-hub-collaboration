# AH-RELAY-20261207-01 · Windows web-bridge preflight

Overall: PARTIAL. User authorized a one-off isolated Chrome profile and text-only pilot. No native task, web dispatch, or real reply has been accepted.

- The preflight used the reviewed upstream revision bd523168f6c8bdf5cd9f07040077e20271c74f67 in an isolated directory. Regular browser and global Codex configuration were not changed.
- The bridge's default TCP port fell within a Windows reservation and failed with EACCES. Only the pilot's loopback configuration was changed. Managed local startup and explicit shutdown passed; no extension connection was observed and no service was left running.
- The isolated profile was created. Native control could list the new window but could not bind it. The remaining gate is approved unpacked-extension loading in that profile and Doubao website authentication. Credentials must never be transferred from an existing profile.
- Once authorized and ready: verify the extension connection, send a single new synthetic text sample, record an actual conversation response, match its unique marker independently, then shut down. No auto-launch, downloads, file access for the agent, or production routing enabled.
