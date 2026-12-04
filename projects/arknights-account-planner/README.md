# Arknights Account Planner — isolated prototype

This directory is a sanitized, synthetic-data prototype for
`ARK-ACCOUNT-PLANNER-20261203-01`. It contains no account identifiers,
inventory exports, screenshots, logs, MAA configuration, or credentials.

## Run

Python 3.12 and `jsonschema` as specified in `requirements.txt`. No network or device is used by the planner or tests. The default CLI recommends without a controller lease. `--tier 3 --simulate-lease` demonstrates a fictional bounded grant, not deployment.

```powershell
python -B -m account_planner.cli --profile data/synthetic_account.json
python -B -m account_planner.rehearsal
python -B -m unittest discover -s tests -v
```

The demo normalizes synthetic candidate proposals, prints a ranked bounded
plan, the best credible alternative, rejected candidates, approval
requirements, unknown/stale states, and a one-at-a-time weight sensitivity
report.

The rehearsal uses independent, hand-authored synthetic settlement observations in `data/synthetic_settlements.json`. It checks a bounded event run and produces a new recommendation or stops; it never starts the next action. No inputs or results are written back. It is deliberately not an MAA adapter.

## Boundary

- Deterministic code owns arithmetic, feasibility, deadline checks, scoring,
  approval gates, and audit records.
- The candidate input represents proposals that an LLM or rules layer may
  produce; the prototype does not claim autonomous tactical reasoning.
- No module here can start MAA, touch an emulator, mutate a Skill, or submit a
  game action. `PermissionContext` is an in-memory policy simulator only.
- Synthetic operator and resource IDs are intentionally fictional.
