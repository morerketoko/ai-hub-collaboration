from __future__ import annotations

from dataclasses import dataclass, replace
from datetime import datetime, timedelta

from .economics import resource_shortfalls
from .models import (
    ActionClass,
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
        if candidate.snapshot and candidate.snapshot != context.state_fingerprint:
            reasons.append('snapshot:CHANGED:regenerate candidates')
        if candidate.evidence_until is not None and now >= candidate.evidence_until:
            reasons.append('snapshot:STALE:refresh facts')
        if candidate.resources.get('sanity', 0) > config.sanity_budget or candidate.wall_time_hours > config.wall_time_budget_hours:
            reasons.append('budget:EXCEEDED')
        if candidate.training_slot_required and (not profile.training_provenance or profile.training_provenance.decision_state(now) != 'FRESH'):
            reasons.append('training_slot:UNKNOWN_OR_STALE')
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
        permission = evaluate_permission(candidate, context, now, config)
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
            candidate, feasible_candidates, prescores, config, profile, now
        )
        utility = raw - opportunity
        feasible_evaluations.append(
            CandidateEvaluation(
                candidate=candidate,
                feasible=True,
                feasibility_reasons=(),
                permission=evaluate_permission(candidate, context, now, config),
                benefit=benefit,
                utility=utility,
                opportunity_cost=opportunity,
                displaced_by=displaced_by,
                deadline_band=_deadline_band(candidate, benefit, config),
            )
        )
    feasible_evaluations.sort(key=lambda item: item.candidate.action_id)
    feasible_evaluations.sort(
        key=lambda item: (
            item.deadline_band == "critical",
            item.utility if item.utility is not None else float("-inf"),
            item.benefit.deadline_points if item.benefit else 0.0,
            item.candidate.confidence,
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
    context = replace(context, state_fingerprint=profile.state_fingerprint(), now=now, routine_limits=profile.routine_windows(now))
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
        if selected.deadline_band == 'critical' and alt.deadline_band != 'critical':
            reason = 'the critical deadline takes precedence over utility'
        elif selected.utility == alt.utility:
            reason = 'equal utility; deadline points, confidence and stable action ID break ties'
        else:
            reason = 'its utility exceeds the best credible alternative'
        explanation = (
            f"Recommended {selected.candidate.action_id} over {alt.candidate.action_id}: {reason}. "
            f"Utilities {selected.utility:.2f} vs {alt.utility:.2f}; costs {dict(selected.candidate.resources)} "
            f"vs {dict(alt.candidate.resources)}; at most {selected.candidate.bounded_runs} run(s). "
            f"Execution gate: {selected.permission.status}."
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
    baseline = plan(profile, candidates, config, context, now).selected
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
                    "stable": (scenario.selected.candidate.action_id if scenario.selected else None) == (baseline.candidate.action_id if baseline else None),
                }
            )
    return rows


def simulate_start(profile, candidate, config, context, now) -> str:
    """Single-threaded, in-memory admission rehearsal; no adapter or real action."""
    decision = plan(profile, [candidate], config, context, now)
    if decision.execution_status != 'ALLOWED':
        return decision.execution_status
    if candidate.action_class in {ActionClass.READ_ONLY, ActionClass.RESEARCH}:
        return 'SIMULATED_ONLY'
    key = profile.state_fingerprint()
    if context.pending_snapshots or key in context.started_snapshots:
        return 'BLOCKED'
    context.started_snapshots.add(key)
    context.pending_snapshots.add(key)
    approval = context.approvals.get(candidate.action_id)
    if approval is not None:
        context.consumed_approvals.add(approval)
    return 'SIMULATED_ONLY'
