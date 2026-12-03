from __future__ import annotations

import argparse
from datetime import datetime
import json

from .models import PermissionContext
from .planner import plan, sensitivity_report
from .state import load_profile


def _evaluation(item) -> dict[str, object]:
    return {
        "action_id": item.candidate.action_id,
        "title": item.candidate.title,
        "action_class": item.candidate.action_class.value,
        "utility": round(item.utility, 2) if item.utility is not None else None,
        "permission": item.permission.status,
        "deadline_band": item.deadline_band,
        "opportunity_cost": round(item.opportunity_cost, 2),
        "displaced_by": item.displaced_by,
        "bounded_runs": item.candidate.bounded_runs,
        "expected_result": item.candidate.expected_result,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", required=True)
    parser.add_argument("--now")
    parser.add_argument("--tier", type=int, default=3)
    parser.add_argument("--no-lease", action="store_true")
    parser.add_argument("--controller-busy", action="store_true")
    args = parser.parse_args()

    profile, candidates, config = load_profile(args.profile)
    now = datetime.fromisoformat(args.now) if args.now else profile.observed_at
    context = PermissionContext(
        tier=args.tier,
        lease_active=not args.no_lease,
        controller_clear=not args.controller_busy,
        state_fingerprint=profile.state_fingerprint(),
        now=now,
    )
    result = plan(profile, candidates, config, context, now)
    sensitivity = sensitivity_report(profile, candidates, config, context, now)
    payload = {
        "profile_id": profile.profile_id,
        "synthetic": profile.synthetic,
        "now": now.isoformat(),
        "execution_status": result.execution_status,
        "approvals_required": result.approvals_required,
        "explanation": result.explanation,
        "selected": _evaluation(result.selected) if result.selected else None,
        "alternatives": [_evaluation(item) for item in result.alternatives],
        "rejected": [
            {
                "action_id": item.candidate.action_id,
                "reasons": item.feasibility_reasons,
            }
            for item in result.rejected
        ],
        "sensitivity": sensitivity,
    }
    print(json.dumps(payload, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
