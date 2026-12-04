from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta

from .economics import direct_resource_cost, resource_snapshot, time_cost, uncertainty_cost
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


def displaces(first, other, profile, config, now) -> bool:
    hours = first.wall_time_hours + other.wall_time_hours
    if hours > config.wall_time_budget_hours:
        return True
    if other.deadline_at and now + timedelta(hours=hours + config.deadline_safety_hours) > other.deadline_at:
        return True
    for resource in first.resources.keys() & other.resources.keys():
        available = resource_snapshot(profile, resource, now).value
        if resource == 'sanity':
            available = min(available, config.sanity_budget)
        if first.resources[resource] + other.resources[resource] > available:
            return True
    return False


def opportunity_cost(
    candidate: Candidate,
    competing: list[Candidate],
    prescores: dict[str, tuple[float, WeightedBenefit]],
    config: PlannerConfig,
    profile,
    now: datetime,
) -> tuple[float, str | None]:
    best_id: str | None = None
    best_value = 0.0
    for other in competing:
        if other.action_id == candidate.action_id:
            continue
        if not displaces(candidate, other, profile, config, now):
            continue
        raw = max(0.0, prescores[other.action_id][0])
        displaced = raw / 100.0
        if displaced > best_value:
            best_value = displaced
            best_id = other.action_id
    return config.opportunity_cost_points * best_value, best_id
