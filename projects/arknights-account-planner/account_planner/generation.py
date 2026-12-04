from __future__ import annotations

from datetime import datetime
from dataclasses import replace
from math import ceil

from .models import ActionClass, Candidate
from .economics import resource_snapshot


def _parse_time(value: str | None) -> datetime | None:
    return datetime.fromisoformat(value) if value else None


def size_event_batch(template, facts, fresh_value, profile, now):
    shop = facts.get('shop/' + template.target, {})
    stage = facts.get('stage/' + template.target, {})
    stock, price, currency, finite, shop_end = (fresh_value(shop, name) for name in ('stock', 'price', 'currency_id', 'finite', 'shop_closes_at'))
    yield_per_run = fresh_value(stage, 'yield_per_run')
    window = profile.routine_windows(now).get(template.target)
    if finite is not True or None in (stock, price, currency, shop_end) or not yield_per_run or not window:
        return None
    balance = resource_snapshot(profile, currency, now)
    sanity = resource_snapshot(profile, 'sanity', now)
    if any(item.decision_state != 'FRESH' for item in (balance, sanity)):
        return None
    limit, cost, _ = window
    if not cost:
        return None
    gap = max(0, stock * price - balance.value)
    runs = min(ceil(gap / yield_per_run), limit, int(sanity.value // cost), template.bounded_runs)
    if not runs:
        return None
    deadline = min(_parse_time(fresh_value(stage, 'battle_closes_at')), _parse_time(shop_end))
    goals = dict(template.goal_deltas)
    goals['events'] *= min(1, runs * yield_per_run / gap)
    return replace(template, resources={'sanity': runs * cost}, bounded_runs=runs, goal_deltas=goals,
                   deadline_at=deadline, wall_time_hours=template.wall_time_hours * runs / template.bounded_runs,
                   expected_result=f'{runs} run(s); {runs * yield_per_run} synthetic event currency')


def module_step(template, facts, fresh_value):
    operator, _, branch = template.target.partition('/')
    owner = facts.get('operator/' + operator, {})
    state = facts.get('operator/' + template.target, {})
    level, overlap, mode, mechanic, substitute = (fresh_value(state, key) for key in ('module_level', 'capability_coverage', 'mode', 'mechanic', 'substitute'))
    if fresh_value(owner, 'owned') is not True or not branch or level != 0 or None in (overlap, mode, mechanic, substitute):
        return None
    goals = dict(template.goal_deltas)
    goals['tactical'] *= 1 - overlap
    return replace(template, goal_deltas=goals, expected_result=f'{branch} 0 -> 1: {mechanic}; {mode}, substitute {substitute}, overlap {overlap:g}')


def generate_candidates(proposals: list[dict]) -> list[Candidate]:
    """Normalize LLM/rule proposals into deterministic candidate records.

    This is intentionally an intake boundary, not tactical reasoning. Duplicate
    action IDs are rejected so a later score cannot silently choose between two
    different actions sharing one approval identity.
    """
    candidates: list[Candidate] = []
    seen: set[str] = set()
    for item in proposals:
        action_id = item["action_id"]
        if action_id in seen:
            raise ValueError(f"duplicate action_id: {action_id}")
        seen.add(action_id)
        candidate = Candidate(
            action_id=action_id,
            title=item["title"],
            action_class=ActionClass(item["action_class"]),
            goal_deltas=item["goal_deltas"],
            resources=item["resources"],
            wall_time_hours=item["wall_time_hours"],
            expected_result=item["expected_result"],
            target=item["target"],
            bounded_runs=item["bounded_runs"],
            evidence_ref=item["evidence_ref"],
            confidence=item["confidence"],
            deadline_at=_parse_time(item.get("deadline_at")),
            deadline_sensitive=item.get("deadline_sensitive", False),
            loss_if_missed=item.get("loss_if_missed", 0.0),
            irreversible_loss=item.get("irreversible_loss", True),
            training_slot_required=item.get("training_slot_required", False),
        )
        candidate.validate()
        candidates.append(candidate)
    return candidates
