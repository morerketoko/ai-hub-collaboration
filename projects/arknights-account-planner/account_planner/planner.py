from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta

from .economics import resource_shortfalls
from .models import (
    Candidate,
    GoalWeights,
    PermissionContext,
    PlannerConfig,
    Profile,
)
from .permissions import PermissionDecision, evaluate_permission
from .scoring import (
    WeightedBenefit,
    deadline_benefit,
    opportunity_cost,
    pre_score,
)


@dataclass(frozen=True)
class CandidateEvaluation:
    candidate: Candidate
    feasible: bool
    feasibility_reasons: tuple[str, ...]
    permission: PermissionDecision
    benefit: WeightedBenefit | None
    utility: float | None
    opportunity_cost: float
    displaced_by: str | None
    deadline_band: str


@dataclass(frozen=True)
class PlanResult:
    now: datetime
    selected: CandidateEvaluation | None
    alternatives: tuple[CandidateEvaluation, ...]
    rejected: tuple[CandidateEvaluation, ...]
    explanation: str
    execution_status: str
    approvals_required: tuple[str, ...]


def _deadline_band(
    candidate: Candidate,
    benefit: WeightedBenefit,
    config: PlannerConfig,
) -> str:
    if benefit.remaining_hours is None:
        return "none"
    if (
        benefit.remaining_hours <= config.critical_deadline_hours
        and candidate.loss_if_missed >= 0.5
    ):
        return "critical"
    if benefit.remaining_hours <= config.deadline_horizon_hours:
        return "approaching"
    return "distant"


def evaluate_candidates(
    profile: Profile,
    candidates: list[Candidate],
    config: PlannerConfig,
    context: PermissionContext,
    now: datetime,
) -> tuple[list[CandidateEvaluation], list[CandidateEvaluation]]:
    for candidate in candidates:
        candidate.validate()
    feasible_candidates: list[Candidate] = []
    preliminary: dict[str, CandidateEvaluation] = {}
    for candidate in candidates:
        reasons = resource_shortfalls(profile, candidate, now)
        if candidate.training_slot_required and profile.training_operator_id:
            reasons.append(
                f"training_slot:OCCUPIED:{profile.training_operator_id}"
            )
        if candidate.deadline_sensitive and candidate.deadline_at is None:
            reasons.append("deadline:UNKNOWN")
        if candidate.deadline_at is not None:
            completion = now + timedelta(
                hours=candidate.wall_time_hours + config.deadline_safety_hours
            )
            if completion > candidate.deadline_at:
                reasons.append(
                    "deadline:INFEASIBLE:expected completion after deadline"
                )
        permission = evaluate_permission(candidate, context, now)
        if permission.status == "BLOCKED":
            reasons.extend(permission.reasons)
        if reasons:
            preliminary[candidate.action_id] = CandidateEvaluation(
                candidate=candidate,
                feasible=False,
                feasibility_reasons=tuple(reasons),
                permission=permission,
                benefit=None,
                utility=None,
                opportunity_cost=0.0,
                displaced_by=None,
                deadline_band="blocked",
            )
        else:
            feasible_candidates.append(candidate)

    prescores = {
        candidate.action_id: pre_score(candidate, now, config)
        for candidate in feasible_candidates
    }
    feasible_evaluations: list[CandidateEvaluation] = []
    for candidate in feasible_candidates:
        raw, benefit = prescores[candidate.action_id]
        opportunity, displaced_by = opportunity_cost(
            candidate, feasible_candidates, prescores, config
        )
        utility = raw - opportunity
        feasible_evaluations.append(
            CandidateEvaluation(
                candidate=candidate,
                feasible=True,
                feasibility_reasons=(),
                permission=evaluate_permission(candidate, context, now),
                benefit=benefit,
                utility=utility,
                opportunity_cost=opportunity,
                displaced_by=displaced_by,
                deadline_band=_deadline_band(candidate, benefit, config),
            )
        )
    feasible_evaluations.sort(
        key=lambda item: (
            item.deadline_band == "critical",
            item.utility if item.utility is not None else float("-inf"),
            item.benefit.deadline_points if item.benefit else 0.0,
            -sum(item.candidate.resources.values()),
        ),
        reverse=True,
    )
    rejected = sorted(
        preliminary.values(),
        key=lambda item: item.candidate.action_id,
    )
    return feasible_evaluations, rejected


def _format_evaluation(item: CandidateEvaluation) -> str:
    utility = float("-inf") if item.utility is None else item.utility
    return (
        f"{item.candidate.action_id} ({item.candidate.title}): "
        f"utility={utility:.1f}, class={item.candidate.action_class.value}, "
        f"permission={item.permission.status}, deadline={item.deadline_band}"
    )


def plan(
    profile: Profile,
    candidates: list[Candidate],
    config: PlannerConfig,
    context: PermissionContext,
    now: datetime,
) -> PlanResult:
    if not profile.synthetic:
        raise ValueError("this prototype refuses non-synthetic profiles")
    context = PermissionContext(
        tier=context.tier,
        lease_active=context.lease_active,
        controller_clear=context.controller_clear,
        supervisor_present=context.supervisor_present,
        approvals=context.approvals,
        state_fingerprint=context.state_fingerprint or profile.state_fingerprint(),
        now=context.now or now,
    )
    feasible, rejected = evaluate_candidates(
        profile, candidates, config, context, now
    )
    if not feasible:
        return PlanResult(
            now=now,
            selected=None,
            alternatives=(),
            rejected=tuple(rejected),
            explanation="No candidate passed hard feasibility and permission gates.",
            execution_status="BLOCKED",
            approvals_required=(),
        )

    selected = feasible[0]
    alternatives = tuple(feasible[1:3])
    if alternatives:
        alt = alternatives[0]
        explanation = (
            f"Selected {selected.candidate.action_id} because its final utility "
            f"{selected.utility:.1f} exceeds the best credible alternative "
            f"{alt.candidate.action_id} at {alt.utility:.1f}. The selected action "
            f"keeps the deadline band {selected.deadline_band} and uses "
            f"{sum(selected.candidate.resources.values()):g} total resource units "
            f"in {selected.candidate.bounded_runs} bounded run(s)."
        )
    else:
        explanation = (
            f"Selected {selected.candidate.action_id}; no second feasible candidate "
            "was available for comparison."
        )
    approvals = tuple(
        item.candidate.action_id
        for item in feasible
        if item.permission.status == "APPROVAL_REQUIRED"
    )
    execution_status = (
        "APPROVAL_REQUIRED"
        if selected.permission.status == "APPROVAL_REQUIRED"
        else selected.permission.status
    )
    return PlanResult(
        now=now,
        selected=selected,
        alternatives=alternatives,
        rejected=tuple(rejected),
        explanation=explanation,
        execution_status=execution_status,
        approvals_required=approvals,
    )


def sensitivity_report(
    profile: Profile,
    candidates: list[Candidate],
    config: PlannerConfig,
    context: PermissionContext,
    now: datetime,
) -> list[dict[str, object]]:
    base = config.weights.normalized()
    rows: list[dict[str, object]] = []
    for dimension in base.as_dict():
        for direction, delta in (("down", -0.10), ("up", 0.10)):
            values = base.as_dict()
            values[dimension] += delta
            if any(value < 0 for value in values.values()):
                continue
            adjusted = GoalWeights(**values).normalized()
            scenario_config = PlannerConfig(
                weights=adjusted,
                sanity_budget=config.sanity_budget,
                wall_time_budget_hours=config.wall_time_budget_hours,
                sanity_cost_points=config.sanity_cost_points,
                wall_time_cost_points=config.wall_time_cost_points,
                uncertainty_cost_points=config.uncertainty_cost_points,
                opportunity_cost_points=config.opportunity_cost_points,
                deadline_bonus_points=config.deadline_bonus_points,
                deadline_horizon_hours=config.deadline_horizon_hours,
                deadline_safety_hours=config.deadline_safety_hours,
                critical_deadline_hours=config.critical_deadline_hours,
                resource_shadow_points=config.resource_shadow_points,
                scarce_resources=config.scarce_resources,
                major_approval_thresholds=config.major_approval_thresholds,
            )
            scenario = plan(profile, candidates, scenario_config, context, now)
            rows.append(
                {
                    "dimension": dimension,
                    "direction": direction,
                    "selected": (
                        scenario.selected.candidate.action_id
                        if scenario.selected
                        else None
                    ),
                    "stable": bool(
                        scenario.selected
                        and scenario.selected.candidate.action_id
                        == plan(profile, candidates, config, context, now)
                        .selected.candidate.action_id
                    ),
                }
            )
    return rows
