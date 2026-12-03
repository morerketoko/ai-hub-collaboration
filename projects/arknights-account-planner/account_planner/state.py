from __future__ import annotations

from datetime import datetime
import json
from pathlib import Path

from .models import (
    Candidate,
    GoalWeights,
    PlannerConfig,
    Profile,
    Provenance,
    Quantity,
    Verification,
)
from .generation import generate_candidates


def parse_time(value: str | None) -> datetime | None:
    if value is None:
        return None
    return datetime.fromisoformat(value)


def load_provenance(raw: dict) -> Provenance:
    return Provenance(
        source=raw["source"],
        observed_at=parse_time(raw["observed_at"]),
        verification=Verification(raw["verification"]),
        confidence=raw.get("confidence"),
        valid_until=parse_time(raw.get("valid_until")),
    )


def load_profile(path: str | Path) -> tuple[Profile, list[Candidate], PlannerConfig]:
    payload = json.loads(Path(path).read_text(encoding="utf-8"))
    if not payload.get("synthetic", False):
        raise ValueError("prototype accepts synthetic profiles only")
    profile_raw = payload["profile"]
    inventory = {
        key: Quantity(
            value=item.get("value"),
            unit=item["unit"],
            provenance=load_provenance(item["provenance"]),
        )
        for key, item in profile_raw["inventory"].items()
    }
    training = profile_raw.get("training")
    profile = Profile(
        profile_id=profile_raw["profile_id"],
        observed_at=parse_time(profile_raw["observed_at"]),
        inventory=inventory,
        training_operator_id=training.get("operator_id") if training else None,
        training_completes_at=parse_time(training.get("completes_at")) if training else None,
        training_provenance=load_provenance(training["provenance"]) if training else None,
        synthetic=True,
    )
    candidates = generate_candidates(payload["candidates"])
    weights_raw = payload.get("weights", GoalWeights().as_dict())
    config = PlannerConfig(weights=GoalWeights(**weights_raw).normalized())
    return profile, candidates, config
