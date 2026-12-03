from __future__ import annotations

from datetime import datetime

from .models import ActionClass, Candidate


def _parse_time(value: str | None) -> datetime | None:
    return datetime.fromisoformat(value) if value else None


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
