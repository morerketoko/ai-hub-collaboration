from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from hashlib import sha256
import json
from typing import Mapping


GOAL_NAMES = (
    "story",
    "events",
    "tactical",
    "collection",
    "routine",
)


class Verification(str, Enum):
    VERIFIED = "verified"
    UNVERIFIED = "unverified"
    INFERRED = "inferred"
    CONFLICTING = "conflicting"
    UNKNOWN = "unknown"


class ActionClass(str, Enum):
    READ_ONLY = "read_only"
    RESEARCH = "research"
    FREE_UI = "free_ui"
    ROUTINE_SANITY = "routine_sanity"
    ORDINARY_CONSUMABLE = "ordinary_consumable"
    SCARCE_MATERIAL = "scarce_material"
    PREMIUM = "premium"
    IRREVERSIBLE = "irreversible"


@dataclass(frozen=True)
class Provenance:
    source: str
    observed_at: datetime
    verification: Verification
    confidence: float | None
    valid_until: datetime | None = None

    def decision_state(self, now: datetime) -> str:
        if self.verification in {Verification.UNKNOWN, Verification.CONFLICTING}:
            return "UNKNOWN"
        if self.confidence is None:
            return "UNKNOWN"
        if self.observed_at > now:
            return "UNKNOWN"
        if self.valid_until is not None and now > self.valid_until:
            return "STALE"
        if self.verification == Verification.UNVERIFIED:
            return "UNVERIFIED"
        return "FRESH"


@dataclass(frozen=True)
class Quantity:
    value: float | None
    unit: str
    provenance: Provenance


@dataclass(frozen=True)
class GoalWeights:
    story: float = 0.25
    events: float = 0.25
    tactical: float = 0.25
    collection: float = 0.15
    routine: float = 0.10

    def as_dict(self) -> dict[str, float]:
        return {
            "story": self.story,
            "events": self.events,
            "tactical": self.tactical,
            "collection": self.collection,
            "routine": self.routine,
        }

    def normalized(self) -> "GoalWeights":
        values = self.as_dict()
        if any(value < 0 for value in values.values()):
            raise ValueError("goal weights must be non-negative")
        total = sum(values.values())
        if total <= 0:
            raise ValueError("goal weight sum must be positive")
        return GoalWeights(**{key: value / total for key, value in values.items()})


@dataclass(frozen=True)
class PlannerConfig:
    weights: GoalWeights = field(default_factory=GoalWeights)
    sanity_budget: float = 200.0
    wall_time_budget_hours: float = 24.0
    sanity_cost_points: float = 20.0
    wall_time_cost_points: float = 12.0
    uncertainty_cost_points: float = 20.0
    opportunity_cost_points: float = 15.0
    deadline_bonus_points: float = 30.0
    deadline_horizon_hours: float = 72.0
    deadline_safety_hours: float = 2.0
    critical_deadline_hours: float = 24.0
    resource_shadow_points: Mapping[str, float] = field(
        default_factory=lambda: {
            "lmd": 0.00004,
            "material:rare": 8.0,
            "material:module-block": 20.0,
            "material:chip": 3.0,
            "event-currency": 0.0,
        }
    )
    scarce_resources: frozenset[str] = frozenset(
        {"material:rare", "material:module-block"}
    )
    major_approval_thresholds: Mapping[str, float] = field(
        default_factory=lambda: {
            "material:rare": 1.0,
            "material:module-block": 1.0,
            "lmd": 200000.0,
        }
    )


@dataclass(frozen=True)
class Candidate:
    action_id: str
    title: str
    action_class: ActionClass
    goal_deltas: Mapping[str, float]
    resources: Mapping[str, float]
    wall_time_hours: float
    expected_result: str
    target: str
    bounded_runs: int
    evidence_ref: str
    confidence: float
    deadline_at: datetime | None = None
    deadline_sensitive: bool = False
    loss_if_missed: float = 0.0
    irreversible_loss: bool = True
    training_slot_required: bool = False

    def validate(self) -> None:
        unknown_goals = set(self.goal_deltas) - set(GOAL_NAMES)
        if unknown_goals:
            raise ValueError(f"unknown goal dimensions: {sorted(unknown_goals)}")
        if any(value < 0 or value > 1 for value in self.goal_deltas.values()):
            raise ValueError("goal deltas must be in [0, 1]")
        if any(value < 0 for value in self.resources.values()):
            raise ValueError("resource requirements must be non-negative")
        if self.wall_time_hours < 0 or self.bounded_runs < 0:
            raise ValueError("time and run bounds must be non-negative")
        if not 0 <= self.confidence <= 1:
            raise ValueError("confidence must be in [0, 1]")
        if not 0 <= self.loss_if_missed <= 1:
            raise ValueError("loss_if_missed must be in [0, 1]")
        # A missing deadline is preserved as UNKNOWN and rejected by the planner.

    def fingerprint(self) -> str:
        payload = {
            "action_id": self.action_id,
            "target": self.target,
            "resources": dict(sorted(self.resources.items())),
            "deadline_at": self.deadline_at.isoformat() if self.deadline_at else None,
            "bounded_runs": self.bounded_runs,
        }
        return sha256(
            json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
        ).hexdigest()


@dataclass(frozen=True)
class ApprovalToken:
    action_id: str
    action_fingerprint: str
    state_fingerprint: str
    expires_at: datetime
    approved_by: str = "user"


@dataclass(frozen=True)
class PermissionContext:
    tier: int
    lease_active: bool
    controller_clear: bool
    supervisor_present: bool = False
    approvals: Mapping[str, ApprovalToken] = field(default_factory=dict)
    state_fingerprint: str = ""
    now: datetime | None = None

    def validate(self) -> None:
        if self.tier not in {0, 1, 2, 3}:
            raise ValueError("tier must be one of 0, 1, 2, 3")


@dataclass(frozen=True)
class Profile:
    profile_id: str
    observed_at: datetime
    inventory: Mapping[str, Quantity]
    training_operator_id: str | None
    training_completes_at: datetime | None
    training_provenance: Provenance | None
    synthetic: bool = True

    def state_fingerprint(self) -> str:
        inventory_state = {
            key: quantity.value
            for key, quantity in sorted(self.inventory.items())
        }
        payload = {
            "profile_id": self.profile_id,
            "inventory": inventory_state,
            "training_operator_id": self.training_operator_id,
            "training_completes_at": (
                self.training_completes_at.isoformat()
                if self.training_completes_at
                else None
            ),
        }
        return sha256(
            json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
        ).hexdigest()
