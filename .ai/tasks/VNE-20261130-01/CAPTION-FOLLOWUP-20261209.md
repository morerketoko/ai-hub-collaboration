# Caption acquisition follow-up / 2026-12-09

Status: local Skill rules updated and read back; original captions not acquired.

- Distinguish anonymous empty or missing track list (unconfirmed), present track with empty body, HTTP access restrictions, and DNS/TLS/network errors. Binary responses require a compatible decoder; undecoded data is not evidence of an absent track.
- Require matched video part, nonempty caption text, and valid timestamp bounds before labeling a note as caption-derived. An authorized player may confirm track availability but that is not a transcript. Prefer lawful exported captions and avoid collecting session credentials or sending audio to a third party without specific authorization.
- Verified readback of the active Skill and standalone prompt, with static checks for the updated decision rules and absence of the obsolete credential request. Original files backed up. No claim of successful full media acquisition or ASR regression.
- Live public sample: metadata readable, anonymous player returned no tracks, another route was binary, and a cloud request was rejected. An independent authorized local search found no existing source transcript. Local Codex CLI startup/model attempts did not complete the investigation; the independent Windows check did. Existing note left unchanged. Signed-in player availability is unverified.
