from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta

from .models import ActionClass, ApprovalToken, Candidate, PermissionContext, PlannerConfig


@dataclass(frozen=True)
class PermissionDecision:
    status: str
    reasons: tuple[str, ...]
    approval_required: bool


def _approval_valid(
    candidate: Candidate,
    context: PermissionContext,
    now: datetime,
) -> bool:
    token: ApprovalToken | None = context.approvals.get(candidate.action_id)
    return bool(
        token
        and token.approved_by == "user"
        and token.action_id == candidate.action_id
        and token not in context.consumed_approvals
        and token.action_fingerprint == candidate.fingerprint()
        and token.state_fingerprint == context.state_fingerprint
        and now < token.expires_at
    )


def evaluate_permission(
    candidate: Candidate,
    context: PermissionContext,
    now: datetime,
    config: PlannerConfig,
) -> PermissionDecision:
    context.validate()
    if candidate.action_class in {ActionClass.READ_ONLY, ActionClass.RESEARCH}:
        if any(candidate.resources.values()) or candidate.training_slot_required:
            return PermissionDecision("BLOCKED", ("observation cannot spend or start training",), False)
        return PermissionDecision("ALLOWED", ("read/research class",), False)

    if context.tier < 2:
        return PermissionDecision(
            "BLOCKED", ("game mutations require supervised tier 2 or above",), False
        )
    if not context.lease_active:
        return PermissionDecision(
            "BLOCKED", ("P0 single-controller lease is not active",), False
        )
    if not context.controller_clear:
        return PermissionDecision(
            "BLOCKED", ("another controller or battle may be active",), False
        )
    if context.tier == 2 and not context.supervisor_present:
        return PermissionDecision(
            "BLOCKED", ("tier 2 requires the user to supervise the run",), False
        )

    if candidate.action_class == ActionClass.FREE_UI:
        if any(candidate.resources.values()) or candidate.training_slot_required:
            return PermissionDecision("BLOCKED", ("free navigation cannot spend or start training",), False)
        return PermissionDecision("ALLOWED", ("non-spending navigation under simulated ownership",), False)

    if not (candidate.target.strip() and candidate.evidence_ref.strip() and candidate.bounded_runs > 0):
        return PermissionDecision("BLOCKED", ("missing target, evidence or positive run bound",), False)
    if candidate.action_class == ActionClass.ROUTINE_SANITY:
        if candidate.training_slot_required or set(candidate.resources) != {"sanity"}:
            return PermissionDecision("BLOCKED", ("routine class is not authority for other resources or training",), False)
        limit = context.routine_limits.get(candidate.target)
        if not limit:
            return PermissionDecision("BLOCKED", ("target has no verified routine window",), False)
        max_runs, unit_cost, cutoff = limit
        cost = candidate.resources['sanity']
        if (unit_cost <= 0 or cost != candidate.bounded_runs * unit_cost or cost > config.sanity_budget
                or candidate.bounded_runs > max_runs or now >= cutoff
                or now + timedelta(hours=candidate.wall_time_hours) > cutoff):
            return PermissionDecision("BLOCKED", ("routine target, budget, run cap or cutoff mismatch",), False)

    needs_premium = any(amount > 0 and (key.startswith('premium:') or key in {'originium', 'orundum', 'gacha-ticket', 'cash'}) for key, amount in candidate.resources.items())
    if needs_premium and candidate.action_class != ActionClass.PREMIUM:
        return PermissionDecision('BLOCKED', ('premium resource requires explicit premium action class',), False)
    if _approval_valid(candidate, context, now):
        return PermissionDecision(
            "ALLOWED", ("matching, unexpired, state-bound approval",), False
        )

    if candidate.action_class == ActionClass.ROUTINE_SANITY:
        if any(candidate.resources.get(key, 0) >= threshold for key, threshold in config.major_approval_thresholds.items()):
            return PermissionDecision('APPROVAL_REQUIRED', ('major resource threshold reached',), True)
        if context.tier >= 3:
            return PermissionDecision(
                "ALLOWED",
                ("bounded routine sanity class under tier 3 and active lease",),
                False,
            )
        return PermissionDecision(
            "APPROVAL_REQUIRED",
            ("tier 2 needs action-specific approval for sanity consumption",),
            True,
        )

    if candidate.action_class in {
        ActionClass.ORDINARY_CONSUMABLE,
        ActionClass.SCARCE_MATERIAL,
        ActionClass.IRREVERSIBLE,
    }:
        return PermissionDecision(
            "APPROVAL_REQUIRED",
            ("resource or consequence requires fresh action-specific confirmation",),
            True,
        )

    if candidate.action_class == ActionClass.PREMIUM:
        return PermissionDecision(
            "APPROVAL_REQUIRED",
            ("premium action is prohibited by default; exact fresh authorization required",),
            True,
        )

    return PermissionDecision("BLOCKED", ("unclassified action class",), False)
