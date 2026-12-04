from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from math import isfinite

from .models import Candidate, Profile, PlannerConfig


@dataclass(frozen=True)
class ResourceSnapshot:
    resource_id: str
    value: float | None
    decision_state: str
    reason: str


def resource_snapshot(
    profile: Profile,
    resource_id: str,
    now: datetime,
) -> ResourceSnapshot:
    quantity = profile.inventory.get(resource_id)
    if quantity is None:
        return ResourceSnapshot(resource_id, None, "UNKNOWN", "not observed")
    state = quantity.provenance.decision_state(now)
    if quantity.value is None or not isfinite(quantity.value) or quantity.value < 0:
        return ResourceSnapshot(resource_id, None, "UNKNOWN", "value is null")
    if state in {"UNKNOWN", "STALE"}:
        return ResourceSnapshot(resource_id, None, state, "provenance unusable")
    if state == "UNVERIFIED":
        return ResourceSnapshot(resource_id, quantity.value, state, "unverified provenance")
    reserved = profile.reserved.get(resource_id, 0)
    if reserved is None or not isfinite(reserved) or not 0 <= reserved <= quantity.value:
        return ResourceSnapshot(resource_id, None, "UNKNOWN", "inconsistent reservation")
    return ResourceSnapshot(resource_id, quantity.value - reserved, state, "net of reservations")


def resource_shortfalls(
    profile: Profile,
    candidate: Candidate,
    now: datetime,
) -> list[str]:
    reasons: list[str] = []
    for resource_id, required in sorted(candidate.resources.items()):
        snapshot = resource_snapshot(profile, resource_id, now)
        if snapshot.decision_state in {"UNKNOWN", "STALE", "UNVERIFIED"}:
            reasons.append(f"{resource_id}:{snapshot.decision_state}:{snapshot.reason}")
        elif snapshot.value is not None and snapshot.value < required:
            reasons.append(
                f"{resource_id}:SHORTFALL:need={required:g};have={snapshot.value:g}"
            )
    return reasons


def direct_resource_cost(candidate: Candidate, config: PlannerConfig) -> float:
    sanity = candidate.resources.get("sanity", 0.0)
    sanity_component = config.sanity_cost_points * min(
        1.0, sanity / max(config.sanity_budget, 1.0)
    )
    shadow_component = sum(
        config.resource_shadow_points.get(resource_id, 0.0) * amount
        for resource_id, amount in candidate.resources.items()
        if resource_id != "sanity"
    )
    return min(100.0, sanity_component + shadow_component)


def time_cost(candidate: Candidate, config: PlannerConfig) -> float:
    return config.wall_time_cost_points * min(
        1.0, candidate.wall_time_hours / max(config.wall_time_budget_hours, 1.0)
    )


def uncertainty_cost(candidate: Candidate, config: PlannerConfig) -> float:
    return config.uncertainty_cost_points * (1.0 - candidate.confidence)
