from __future__ import annotations

from datetime import datetime
from dataclasses import replace
import json
from pathlib import Path
import re
from jsonschema import Draft202012Validator, FormatChecker

from .models import (
    Candidate,
    GoalWeights,
    PlannerConfig,
    Profile,
    Provenance,
    Quantity,
    Verification,
    digest,
)
from .generation import generate_candidates, module_step, size_event_batch


def parse_time(value: str | None) -> datetime | None:
    if value is None:
        return None
    instant = datetime.fromisoformat(value)
    if instant.utcoffset() is None:
        raise ValueError('timezone offset required')
    return instant


FORMATS = FormatChecker()


@FORMATS.checks('date-time', raises=ValueError)
def valid_timestamp(value):
    if not isinstance(value, str):
        return True
    return bool(re.fullmatch(r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})', value) and parse_time(value))


def load_provenance(raw: dict) -> Provenance:
    return Provenance(
        source=raw["source"],
        observed_at=parse_time(raw["observed_at"]),
        verification=Verification(raw["verification"]),
        confidence=raw.get("confidence"),
        valid_until=parse_time(raw.get("valid_until")),
    )


def load_profile(path: str | Path) -> tuple[Profile, list[Candidate], PlannerConfig]:
    return load_payload(json.loads(Path(path).read_text(encoding="utf-8")))


def load_payload(payload: dict) -> tuple[Profile, list[Candidate], PlannerConfig]:
    if payload.get("synthetic") is not True:
        raise ValueError("prototype accepts synthetic profiles only")
    profile_raw = payload["profile"]
    schema = json.loads((Path(__file__).resolve().parents[1] / 'schema/account-state.schema.json').read_text('utf-8'))
    Draft202012Validator(schema, format_checker=FORMATS).validate(profile_raw)
    facts = profile_raw['facts']
    now = parse_time(profile_raw['observed_at'])
    def fresh_value(fields, name):
        fact = fields.get(name)
        if fact and load_provenance(fact['provenance']).decision_state(now) == 'FRESH':
            return fact['value']
        return None
    inventory, reserved, windows = {}, {}, {}
    for subject, fields in facts.items():
        category, _, key = subject.partition('/')
        if category == 'inventory' and 'balance' in fields:
            item = fields['balance']
            inventory[key] = Quantity(item['value'], item.get('unit', 'count'), load_provenance(item['provenance']))
            if 'reserved' in fields:
                reserved[key] = fresh_value(fields, 'reserved')
        if category == 'stage':
            names = ('max_runs', 'sanity_per_run', 'battle_closes_at')
            limit, unit_cost, cutoff = (fresh_value(fields, name) for name in names)
            if None not in (limit, unit_cost, cutoff):
                evidence = [load_provenance(fields[name]['provenance']) for name in names]
                deadline = min([parse_time(cutoff)] + [entry.valid_until for entry in evidence if entry.valid_until])
                windows[key] = (limit, unit_cost, deadline, evidence[0])
    training = facts.get('training/slot', {})
    occupied = fresh_value(training, 'training_occupied')
    profile = Profile(
        profile_id=profile_raw["profile_id"],
        observed_at=parse_time(profile_raw["observed_at"]),
        inventory=inventory,
        training_operator_id=(fresh_value(training, 'training_target') or 'unidentified occupant') if occupied else None,
        training_completes_at=parse_time(fresh_value(training, 'finishes_at')),
        training_provenance=load_provenance(training['training_occupied']['provenance']) if occupied is not None else None,
        synthetic=True,
        reserved=reserved, stage_windows=windows, source_revision=digest(profile_raw),
    )
    candidates = []
    cutoffs = [parse_time(item['provenance'].get('valid_until')) for fields in facts.values() for item in fields.values()]
    expiry = min((cutoff for cutoff in cutoffs if cutoff is not None), default=None)
    for proposed in generate_candidates(payload['candidates']):
        if proposed.action_id == 'event-farm-page1':
            proposed = size_event_batch(proposed, facts, fresh_value, profile, now)
        elif proposed.action_id == 'module-upgrade-beta':
            proposed = module_step(proposed, facts, fresh_value)
        if proposed is not None:
            candidates.append(replace(proposed, snapshot=profile.state_fingerprint(), evidence_until=expiry))
    weights_raw = payload.get("weights", GoalWeights().as_dict())
    config = PlannerConfig(weights=GoalWeights(**weights_raw).normalized())
    return profile, candidates, config
