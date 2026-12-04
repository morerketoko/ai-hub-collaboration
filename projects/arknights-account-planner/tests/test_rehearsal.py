from copy import deepcopy
from dataclasses import replace
import json
from pathlib import Path
import unittest

from account_planner.models import PermissionContext
from account_planner.planner import simulate_start
from account_planner.rehearsal import EventRehearsal


FIXTURES = Path(__file__).resolve().parents[1] / 'data'


class RehearsalTests(unittest.TestCase):
    def setUp(self):
        self.bundle = json.loads((FIXTURES / 'synthetic_account.json').read_text('utf-8'))
        self.receipts = json.loads((FIXTURES / 'synthetic_settlements.json').read_text('utf-8'))
        self.success = self.receipts['finite_rewards_funded']
        self.context = PermissionContext(3, True, True)
        self.exercise = EventRehearsal(self.bundle, self.context)

    def test_funded_shop_replans_but_cannot_chain_another_start(self):
        original = deepcopy(self.bundle)
        self.assertEqual(self.exercise.begin(), 'SIMULATED_ONLY')
        result = self.exercise.reconcile(self.success)
        self.assertEqual((result['status'], result['sanity_delta'], result['event_currency_delta']), ('RECONCILED', -126, 180))
        self.assertEqual((result['next_action'], result['next_admission']), ('story-stage-gamma', 'BLOCKED'))
        self.assertFalse(self.exercise.context.lease_active)
        self.assertFalse(self.context.pending_snapshots)
        self.assertEqual(self.exercise.begin(), 'BLOCKED')
        self.assertEqual(self.bundle, original)

    def test_second_target_or_new_observation_does_not_clear_in_flight(self):
        self.assertEqual(self.exercise.begin(), 'SIMULATED_ONLY')
        self.assertEqual(EventRehearsal(self.bundle, self.context).begin(), 'BLOCKED')
        other = next(item for item in self.exercise.options if item.action_id == 'story-stage-gamma')
        self.assertEqual(simulate_start(self.exercise.before, other, self.exercise.config, self.context, self.exercise.before.observed_at), 'BLOCKED')
        updated = deepcopy(self.bundle)
        updated['profile']['observed_at'] = '2026-12-03T20:05:00+08:00'
        self.assertEqual(EventRehearsal(updated, self.context).begin(), 'BLOCKED')

    def test_observed_short_reward_downgrades_and_stops(self):
        self.exercise.begin()
        result = self.exercise.reconcile(self.receipts['short_reward'])
        self.assertEqual((result['status'], result['tier'], result['next_action']), ('STOP', 2, None))
        self.assertTrue(self.context.pending_snapshots)
        self.assertEqual(result, self.exercise.reconcile(self.receipts['short_reward']))

    def test_protected_deduction_wins_over_positive_event_result(self):
        self.exercise.begin()
        result = self.exercise.reconcile(self.receipts['unbudgeted_module_block'])
        self.assertEqual((result['status'], result['tier']), ('STOP', 0))

    def test_partial_bounded_batch_is_not_reported_as_full_completion(self):
        self.exercise.begin()
        record = deepcopy(self.success)
        record['runs'] = 2
        record['balances'].update({'sanity':168, 'event-currency':180})
        result = self.exercise.reconcile(record)
        self.assertEqual((result['status'], result['runs'], result['next_action']), ('RECONCILED', 2, 'event-farm-page1'))
        self.assertEqual(result['next_admission'], 'BLOCKED')

    def test_duplicate_and_conflicting_receipts(self):
        self.exercise.begin()
        result = self.exercise.reconcile(self.success)
        self.assertEqual(result, self.exercise.reconcile(deepcopy(self.success)))
        conflict = self.exercise.reconcile(dict(self.success, runs=5))
        self.assertEqual((conflict['status'], conflict['tier']), ('STOP', 2))
        self.assertEqual(conflict, self.exercise.reconcile(self.success))

    def test_late_verified_resource_incident_is_not_hidden_by_prior_receipt(self):
        self.exercise.begin()
        self.exercise.reconcile(self.success)
        result = self.exercise.reconcile(self.receipts['unbudgeted_module_block'])
        self.assertEqual((result['status'], result['tier'], result['next_action']), ('STOP', 0, None))
        self.assertEqual(self.exercise.reconcile(self.success), result)

    def test_unbound_stale_or_incomplete_evidence_stops(self):
        for update in ({'operation':'wrong'}, {'synthetic':False}, {'runs':7}, {'runs':True}, {'target':'wrong'},
                       {'observed_at':'2026-12-03T19:00:00+08:00'}, {'observed_at':'2026-12-04T02:00:00+08:00'},
                       {'verification':'inferred'}, {'source':'historical_inference'}, {'balances':{'sanity':84}},
                       {'balances':dict(self.success['balances'], sanity=float('nan'))}):
            with self.subTest(update=update):
                exercise = EventRehearsal(self.bundle, PermissionContext(3, True, True))
                self.assertEqual(exercise.begin(), 'SIMULATED_ONLY')
                self.assertEqual(exercise.reconcile(dict(self.success, **update))['status'], 'STOP')

    def test_no_receipt_without_authorized_simulated_start(self):
        for ctx in (replace(self.context,tier=1), replace(self.context,lease_active=False), replace(self.context,controller_clear=False)):
            exercise = EventRehearsal(self.bundle, ctx)
            self.assertEqual(exercise.begin(), 'BLOCKED')
            self.assertEqual(exercise.reconcile(self.success)['status'], 'NOT_STARTED')
