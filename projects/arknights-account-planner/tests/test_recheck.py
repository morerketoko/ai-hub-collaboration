import json
from dataclasses import replace
from datetime import timedelta
import unittest

from jsonschema import Draft202012Validator, ValidationError
from account_planner.models import ActionClass, ApprovalToken, PlannerConfig, Verification
from account_planner.planner import plan, simulate_start
from account_planner.state import load_payload
from test_planner import ROOT, NOW, candidate, context, profile, provenance, quantity


class RecheckTests(unittest.TestCase):
    def setUp(self):
        self.payload = json.loads((ROOT / 'data/synthetic_account.json').read_text('utf-8'))
        self.facts = self.payload['profile']['facts']

    def fixture(self, **changes):
        state, options, config = load_payload(self.payload)
        return plan(state, options, config, replace(context(), **changes), NOW)

    def test_schema_and_provenance_on_individual_fields(self):
        schema = json.loads((ROOT / 'schema/account-state.schema.json').read_text('utf-8'))
        Draft202012Validator.check_schema(schema)
        self.fixture()
        del self.facts['operator/SYN-OP-BETA']['level']['provenance']
        with self.assertRaises(ValidationError): self.fixture()

    def test_reject_bad_rarity_and_timestamp(self):
        self.facts['operator/SYN-OP-BETA']['rarity']['value'] = 7
        with self.assertRaises(ValidationError): self.fixture()
        self.facts['operator/SYN-OP-BETA']['rarity']['value'] = None
        self.payload['profile']['observed_at'] = '2026-12-03'
        with self.assertRaises(ValidationError): self.fixture()

    def test_synthetic_flags_are_not_truthiness_checks(self):
        self.payload['profile']['synthetic'] = False
        with self.assertRaises(ValidationError): self.fixture()
        self.payload['synthetic'] = 'true'
        with self.assertRaises(ValueError): self.fixture()

    def test_smaller_tail_and_finite_shop_already_covered(self):
        wallet = self.facts['inventory/event-currency']['balance']
        wallet['value'] = 255
        self.assertEqual(self.fixture().selected.candidate.bounded_runs, 2)
        wallet['value'] = 300
        self.assertEqual(self.fixture().selected.candidate.action_id, 'story-stage-gamma')

    def test_unknown_shop_never_generates_farm(self):
        self.facts['shop/SYN-EVENT-07']['stock']['value'] = None
        self.assertEqual(self.fixture().selected.candidate.action_id, 'story-stage-gamma')

    def test_verified_substitute_reduces_marginal_gain(self):
        def module(): return next(item for item in load_payload(self.payload)[1] if item.action_id == 'module-upgrade-beta')
        before = module().goal_deltas['tactical']
        self.facts['operator/SYN-OP-BETA/module-1']['capability_coverage']['value'] = 1
        self.assertGreater(before, module().goal_deltas['tactical'])
        self.facts['operator/SYN-OP-BETA']['owned']['value'] = None
        self.assertFalse(any(item.action_id == 'module-upgrade-beta' for item in load_payload(self.payload)[1]))

    def test_recommendation_without_lease_or_promoted_tier(self):
        result = self.fixture(tier=1, lease_active=False)
        self.assertTrue(result.alternatives)
        self.assertEqual(result.execution_status, 'BLOCKED')
        self.assertEqual(result.selected.candidate.action_id, 'event-farm-page1')

    def test_only_spend_free_observation_or_navigation(self):
        for kind, tier in ((ActionClass.READ_ONLY, 0), (ActionClass.FREE_UI, 3)):
            target = replace(candidate(action_class=kind), resources={})
            self.assertEqual(plan(profile(), [target], PlannerConfig(), context(tier=tier), NOW).execution_status, 'ALLOWED')
            mislabeled = replace(target, resources={'material:module-block': 1})
            self.assertEqual(plan(profile(), [mislabeled], PlannerConfig(), context(), NOW).execution_status, 'BLOCKED')

    def test_routine_does_not_inherit_spending_authority(self):
        state, options, config = load_payload(self.payload)
        action = next(item for item in options if item.action_id == 'event-farm-page1')
        for override in ({'bounded_runs':0}, {'bounded_runs':7,'resources':{'sanity':147}}, {'resources':{'sanity':1}}, {'target':'SYN-UNKNOWN'}, {'resources':{'material:module-block':1}}, {'training_slot_required':True}):
            with self.subTest(override=override):
                self.assertEqual(plan(state, [replace(action, **override)], config, context(), NOW).execution_status, 'BLOCKED')
        self.assertEqual(plan(state, [action], replace(config, major_approval_thresholds={'sanity':120}), context(), NOW).execution_status, 'APPROVAL_REQUIRED')

    def test_reservations_and_true_displacement(self):
        left, right = candidate('one'), candidate('two', goal_deltas={'tactical':1})
        base = profile({'sanity':quantity(110)})
        def score(reserved): return plan(replace(base, reserved={'sanity':reserved}), [left,right], PlannerConfig(), context(), NOW)
        self.assertEqual(score(0).selected.opportunity_cost, 0)
        self.assertGreater(score(20).alternatives[0].opportunity_cost, 0)
        self.assertIsNone(score(70).selected)
        self.assertIsNone(score(None).selected)

    def test_stale_training_and_inference_cannot_spend(self):
        for prov in (None, provenance(seconds_fresh=-1), provenance(verification=Verification.INFERRED)):
            state = replace(profile(), training_provenance=prov)
            self.assertIsNone(plan(state,[candidate(training=True)],PlannerConfig(),context(),NOW).selected)
        inferred = profile({'sanity':quantity(55, provenance(verification=Verification.INFERRED))})
        self.assertIsNone(plan(inferred,[candidate()],PlannerConfig(),context(),NOW).selected)

    def test_changed_state_approval_replay_and_class_binding(self):
        item = candidate('step', ActionClass.SCARCE_MATERIAL, {'material:module-block':1})
        state = profile()
        token = ApprovalToken(item.action_id,item.fingerprint(),state.state_fingerprint(),NOW+timedelta(minutes=10))
        ctx = replace(context(approvals={item.action_id:token}),state_fingerprint=state.state_fingerprint())
        def start(current, action, time=NOW): return simulate_start(current, action, PlannerConfig(), ctx, time)
        self.assertEqual(start(replace(state,reserved={'material:module-block':1}),item),'APPROVAL_REQUIRED')
        self.assertEqual(start(state,replace(item,action_class=ActionClass.IRREVERSIBLE)),'APPROVAL_REQUIRED')
        self.assertEqual(start(state,item,token.expires_at),'APPROVAL_REQUIRED')
        self.assertEqual(start(state,item),'SIMULATED_ONLY')
        self.assertEqual(start(state,item),'APPROVAL_REQUIRED')

    def test_changed_snapshot_requires_new_proposals(self):
        state, options, config = load_payload(self.payload)
        self.assertIsNone(plan(replace(state,reserved={'sanity':1}),options,config,context(),NOW).selected)

    def test_same_routine_cannot_restart_without_readback(self):
        state, options, config = load_payload(self.payload)
        action = next(item for item in options if item.action_id == 'event-farm-page1')
        ctx = context()
        self.assertEqual(simulate_start(state,action,config,ctx,NOW),'SIMULATED_ONLY')
        self.assertEqual(simulate_start(state,action,config,ctx,NOW),'BLOCKED')

    def test_medicine_and_irreversible_require_confirmation(self):
        for kind in (ActionClass.ORDINARY_CONSUMABLE, ActionClass.IRREVERSIBLE, ActionClass.PREMIUM):
            target = replace(candidate(action_class=kind), resources={})
            self.assertEqual(plan(profile(),[target],PlannerConfig(),context(),NOW).execution_status,'APPROVAL_REQUIRED')

    def test_user_weights_can_reverse_the_order(self):
        self.payload['weights'] = dict(story=1,events=0,tactical=0,collection=0,routine=0)
        self.assertEqual(self.fixture().selected.candidate.action_id, 'story-stage-gamma')

    def test_critical_band_explained_even_when_score_lower(self):
        urgent = replace(candidate('finite', deadline_at=NOW+timedelta(hours=12)), confidence=0.1)
        best = candidate('permanent',goal_deltas={key:1 for key in ('story','events','collection','routine','tactical')})
        decision = plan(profile(),[best,urgent],PlannerConfig(),context(),NOW)
        self.assertLess(decision.selected.utility,decision.alternatives[0].utility)
        self.assertIn('takes precedence',decision.explanation)
