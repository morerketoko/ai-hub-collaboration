from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from .models import ActionClass, ApprovalToken, Candidate, PermissionContext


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
        and token.action_fingerprint == candidate.fingerprint()
        and token.state_fingerprint == context.state_fingerprint
        and now <= token.expires_at
    )


def evaluate_permission(
    candidate: Candidate,
    context: PermissionContext,
    now: datetime,
) -> PermissionDecision:
    context.validate()
    if candidate.action_class in {ActionClass.READ_ONLY, ActionClass.RESEARCH}:
        if context.tier < 1:
            return PermissionDecision("BLOCKED", ("tier 0 is observe-only",), False)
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

    if _approval_valid(candidate, context, now):
        return PermissionDecision(
            "ALLOWED", ("matching, unexpired, state-bound approval",), False
        )

    if candidate.action_class == ActionClass.ROUTINE_SANITY:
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
