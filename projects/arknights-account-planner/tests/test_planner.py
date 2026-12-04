from __future__ import annotations

from dataclasses import replace
from datetime import datetime, timedelta
import sys
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from account_planner.models import (  # noqa: E402
    ActionClass,
    ApprovalToken,
    Candidate,
    PermissionContext,
    PlannerConfig,
    Profile,
    Provenance,
    Quantity,
    Verification,
)
from account_planner.planner import plan, sensitivity_report  # noqa: E402
from account_planner.state import load_profile  # noqa: E402


NOW = datetime.fromisoformat("2026-12-03T20:00:00+08:00")


def provenance(
    seconds_fresh: int = 3600,
    verification: Verification = Verification.VERIFIED,
    confidence: float | None = 0.99,
) -> Provenance:
    return Provenance(
        source="synthetic_test",
        observed_at=NOW - timedelta(seconds=10),
        verification=verification,
        confidence=confidence,
        valid_until=NOW + timedelta(seconds=seconds_fresh),
    )


def quantity(value: float | None, prov: Provenance | None = None) -> Quantity:
    return Quantity(value=value, unit="count", provenance=prov or provenance())


def profile(
    inventory: dict[str, Quantity] | None = None,
    training: str | None = None,
) -> Profile:
    return Profile(
        profile_id="synthetic-test",
        observed_at=NOW,
        inventory=inventory
        or {
            "sanity": quantity(200),
            "lmd": quantity(500000),
            "material:module-block": quantity(2),
            "material:rare": quantity(3),
        },
        training_operator_id=training,
        training_completes_at=NOW + timedelta(hours=4) if training else None,
        training_provenance=provenance() if training else None,
        synthetic=True,
    )


def context(
    tier: int = 3,
    lease: bool = True,
    controller: bool = True,
    approvals: dict[str, ApprovalToken] | None = None,
) -> PermissionContext:
    return PermissionContext(
        tier=tier,
        lease_active=lease,
        controller_clear=controller,
        supervisor_present=False,
        approvals=approvals or {},
        state_fingerprint="",
        now=NOW,
    )


def candidate(
    action_id: str = "routine",
    action_class: ActionClass = ActionClass.ROUTINE_SANITY,
    resources: dict[str, float] | None = None,
    goal_deltas: dict[str, float] | None = None,
    deadline_at: datetime | None = None,
    training: bool = False,
) -> Candidate:
    return Candidate(
        action_id=action_id,
        title=action_id,
        action_class=action_class,
        goal_deltas=goal_deltas or {"routine": 0.5},
        resources=resources or {"sanity": 50},
        wall_time_hours=1.0,
        expected_result="synthetic expected result",
        target=f"target-{action_id}",
        bounded_runs=1,
        evidence_ref="synthetic-evidence",
        confidence=0.9,
        deadline_at=deadline_at,
        deadline_sensitive=deadline_at is not None,
        loss_if_missed=0.8 if deadline_at else 0.0,
        training_slot_required=training,
    )


class PlannerTests(unittest.TestCase):
    def test_synthetic_plan_selects_deadline_action_and_alternative(self) -> None:
        p, candidates, config = load_profile(ROOT / "data" / "synthetic_account.json")
        result = plan(p, candidates, config, replace(context(), routine_limits=p.routine_windows(NOW)), NOW)
        self.assertIsNotNone(result.selected)
        self.assertEqual(result.selected.candidate.action_id, "event-farm-page1")
        self.assertGreaterEqual(len(result.alternatives), 1)
        self.assertEqual(result.execution_status, "ALLOWED")
        self.assertIn("exceeds the best credible alternative", result.explanation)
        self.assertTrue(
            any(
                "training_slot" in reason
                for row in result.rejected
                for reason in row.feasibility_reasons
            )
        )

    def test_unknown_inventory_is_hard_block(self) -> None:
        p = profile({"sanity": quantity(None)})
        result = plan(p, [candidate()], PlannerConfig(), context(), NOW)
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("sanity:UNKNOWN", result.rejected[0].feasibility_reasons[0])

    def test_unverified_inventory_is_hard_block_for_consumption(self) -> None:
        p = profile(
            {
                "sanity": quantity(
                    200,
                    provenance(verification=Verification.UNVERIFIED),
                )
            }
        )
        result = plan(p, [candidate()], PlannerConfig(), context(), NOW)
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("sanity:UNVERIFIED", result.rejected[0].feasibility_reasons[0])

    def test_stale_inventory_is_hard_block(self) -> None:
        p = profile({"sanity": quantity(200, provenance(seconds_fresh=-10))})
        result = plan(p, [candidate()], PlannerConfig(), context(), NOW)
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("sanity:STALE", result.rejected[0].feasibility_reasons[0])

    def test_resource_shortfall_is_hard_block(self) -> None:
        p = profile({"sanity": quantity(10)})
        result = plan(
            p,
            [candidate(resources={"sanity": 50})],
            PlannerConfig(),
            context(),
            NOW,
        )
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("SHORTFALL", result.rejected[0].feasibility_reasons[0])

    def test_deadline_urgency_breaks_equal_goal_scores(self) -> None:
        p = profile({"sanity": quantity(500)})
        urgent = candidate(
            action_id="urgent",
            deadline_at=NOW + timedelta(hours=12),
        )
        distant = candidate(
            action_id="distant",
            deadline_at=NOW + timedelta(hours=71),
        )
        result = plan(p, [distant, urgent], PlannerConfig(), context(), NOW)
        self.assertEqual(result.selected.candidate.action_id, "urgent")
        self.assertEqual(result.selected.deadline_band, "critical")

    def test_unknown_deadline_is_hard_block(self) -> None:
        p = profile()
        unknown_deadline = replace(
            candidate(action_id="event-unknown"),
            deadline_sensitive=True,
            deadline_at=None,
        )
        result = plan(p, [unknown_deadline], PlannerConfig(), context(), NOW)
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("deadline:UNKNOWN", result.rejected[0].feasibility_reasons)

    def test_scarce_material_requires_matching_state_bound_approval(self) -> None:
        p = profile()
        scarce = candidate(
            action_id="module",
            action_class=ActionClass.SCARCE_MATERIAL,
            resources={"sanity": 30, "material:module-block": 1},
            goal_deltas={"tactical": 0.8},
        )
        first = plan(p, [scarce], PlannerConfig(), context(), NOW)
        self.assertEqual(first.execution_status, "APPROVAL_REQUIRED")

        token = ApprovalToken(
            action_id=scarce.action_id,
            action_fingerprint=scarce.fingerprint(),
            state_fingerprint=p.state_fingerprint(),
            expires_at=NOW + timedelta(minutes=20),
        )
        approved = plan(
            p,
            [scarce],
            PlannerConfig(),
            context(approvals={scarce.action_id: token}),
            NOW,
        )
        self.assertEqual(approved.execution_status, "ALLOWED")

        wrong_state = ApprovalToken(
            action_id=scarce.action_id,
            action_fingerprint=scarce.fingerprint(),
            state_fingerprint="different-state",
            expires_at=NOW + timedelta(minutes=20),
        )
        blocked = plan(
            p,
            [scarce],
            PlannerConfig(),
            context(approvals={scarce.action_id: wrong_state}),
            NOW,
        )
        self.assertEqual(blocked.execution_status, "APPROVAL_REQUIRED")

    def test_premium_is_not_available_by_default(self) -> None:
        p = profile({"originium": quantity(10), "sanity": quantity(200)})
        premium = candidate(
            action_id="premium",
            action_class=ActionClass.PREMIUM,
            resources={"originium": 1},
        )
        result = plan(p, [premium], PlannerConfig(), context(), NOW)
        self.assertEqual(result.execution_status, "APPROVAL_REQUIRED")
        self.assertIn("prohibited by default", result.selected.permission.reasons[0])

    def test_tier3_requires_p0_lease(self) -> None:
        p = profile()
        result = plan(p, [candidate()], PlannerConfig(), context(lease=False), NOW)
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn("lease", result.selected.permission.reasons[0])

    def test_tier1_cannot_mutate_free_ui(self) -> None:
        p = profile()
        result = plan(
            p,
            [candidate(action_id="navigate", action_class=ActionClass.FREE_UI)],
            PlannerConfig(),
            context(tier=1),
            NOW,
        )
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertIn(
            "tier 2",
            result.selected.permission.reasons[0],
        )

    def test_occupied_training_slot_blocks_new_training(self) -> None:
        p = profile(training="SYN-OP-ALPHA")
        result = plan(
            p,
            [candidate(training=True)],
            PlannerConfig(),
            context(),
            NOW,
        )
        self.assertEqual(result.execution_status, "BLOCKED")
        self.assertTrue(
            any("training_slot:OCCUPIED" in reason for reason in result.rejected[0].feasibility_reasons)
        )

    def test_sensitivity_report_is_reproducible(self) -> None:
        p, candidates, config = load_profile(ROOT / "data" / "synthetic_account.json")
        rows = sensitivity_report(p, candidates, config, context(), NOW)
        self.assertEqual(len(rows), 10)
        self.assertEqual({row["dimension"] for row in rows}, {
            "story", "events", "tactical", "collection", "routine"
        })
        self.assertTrue(all(isinstance(row["stable"], bool) for row in rows))


if __name__ == "__main__":
    unittest.main()
