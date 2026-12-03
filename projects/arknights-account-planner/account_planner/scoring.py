from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from .economics import direct_resource_cost, time_cost, uncertainty_cost
from .models import Candidate, GoalWeights, PlannerConfig


@dataclass(frozen=True)
class WeightedBenefit:
    goal_points: float
    deadline_points: float
    urgency: float
    remaining_hours: float | None

    @property
    def total(self) -> float:
        return self.goal_points + self.deadline_points


def clamp(value: float, low: float = 0.0, high: float = 1.0) -> float:
    return max(low, min(high, value))


def weighted_goal_delta(candidate: Candidate, weights: GoalWeights) -> float:
    normalized = weights.normalized().as_dict()
    return 100.0 * sum(
        normalized[dimension] * candidate.goal_deltas.get(dimension, 0.0)
        for dimension in normalized
    )


def deadline_benefit(
    candidate: Candidate,
    now: datetime,
    config: PlannerConfig,
) -> WeightedBenefit:
    goal_points = weighted_goal_delta(candidate, config.weights)
    if candidate.deadline_at is None:
        return WeightedBenefit(goal_points, 0.0, 0.0, None)
    remaining_hours = max(
        0.0, (candidate.deadline_at - now).total_seconds() / 3600.0
    )
    span = max(
        0.001,
        config.deadline_horizon_hours - config.deadline_safety_hours,
    )
    urgency = clamp(
        (config.deadline_horizon_hours - remaining_hours) / span
    )
    deadline_points = (
        config.deadline_bonus_points
        * candidate.loss_if_missed
        * urgency
        * (1.0 if candidate.irreversible_loss else 0.7)
    )
    return WeightedBenefit(
        goal_points,
        deadline_points,
        urgency,
        remaining_hours,
    )


def pre_score(
    candidate: Candidate,
    now: datetime,
    config: PlannerConfig,
) -> tuple[float, WeightedBenefit]:
    benefit = deadline_benefit(candidate, now, config)
    score = (
        benefit.total
        - direct_resource_cost(candidate, config)
        - time_cost(candidate, config)
        - uncertainty_cost(candidate, config)
    )
    return score, benefit


def conflict_ratio(left: Candidate, right: Candidate) -> float:
    shared = set(left.resources) & set(right.resources)
    if not shared:
        return 0.0
    ratios = []
    for resource_id in shared:
        left_amount = left.resources[resource_id]
        right_amount = right.resources[resource_id]
        denominator = max(left_amount, right_amount, 1.0)
        ratios.append(min(left_amount, right_amount) / denominator)
    time_overlap = min(left.wall_time_hours, right.wall_time_hours) / max(
        left.wall_time_hours, right.wall_time_hours, 1.0
    )
    return clamp(max(ratios) * 0.7 + time_overlap * 0.3)


def opportunity_cost(
    candidate: Candidate,
    competing: list[Candidate],
    prescores: dict[str, tuple[float, WeightedBenefit]],
    config: PlannerConfig,
) -> tuple[float, str | None]:
    best_id: str | None = None
    best_value = 0.0
    for other in competing:
        if other.action_id == candidate.action_id:
            continue
        conflict = conflict_ratio(candidate, other)
        if conflict <= 0:
            continue
        raw = max(0.0, prescores[other.action_id][0])
        displaced = conflict * raw / 100.0
        if displaced > best_value:
            best_value = displaced
            best_id = other.action_id
    return config.opportunity_cost_points * best_value, best_id
