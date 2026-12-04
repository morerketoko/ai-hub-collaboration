"""Offline event settlement exercise; accepts fixture observations, not execution commands."""

from copy import deepcopy
from dataclasses import replace
import json
from pathlib import Path

from .models import ActionClass, PermissionContext, digest
from .planner import plan, simulate_start
from .state import load_payload, load_provenance, parse_time


class EventRehearsal:
    def __init__(self, bundle, context):
        self.bundle = deepcopy(bundle)
        self.before, self.options, self.config = load_payload(self.bundle)
        self.context = context
        self.action = None
        self.operation = None
        self.outcome = None
        self.receipt_hash = None

    def begin(self):
        if self.operation or self.outcome:
            return 'BLOCKED'
        decision = plan(self.before, self.options, self.config, self.context, self.before.observed_at)
        if not decision.selected or decision.execution_status != 'ALLOWED':
            return 'BLOCKED'
        action = decision.selected.candidate
        if action.action_class != ActionClass.ROUTINE_SANITY or action.action_id != 'event-farm-page1':
            return 'OUTSIDE_FIXTURE'
        admitted = simulate_start(self.before, action, self.config, self.context, self.before.observed_at)
        if admitted == 'SIMULATED_ONLY':
            self.action = action
            self.operation = digest({'action': action.fingerprint(), 'snapshot': self.before.state_fingerprint()})
        return admitted

    def _hold(self, reason, critical=False):
        tier = 0 if critical else min(self.context.tier, max(1, self.context.tier - 1))
        self.context = replace(self.context, tier=tier, lease_active=False, approvals={})
        return {'status':'STOP', 'reason':reason, 'tier':tier, 'next_action':None}

    def reconcile(self, receipt):
        if not self.operation:
            return {'status':'NOT_STARTED', 'next_action':None}
        try:
            if not isinstance(receipt, dict):
                raise ValueError('object required')
            fingerprint = digest(receipt)
        except (TypeError, ValueError):
            if self.outcome is None or self.outcome['status'] != 'STOP':
                self.outcome = self._hold('malformed settlement')
            return dict(self.outcome)
        if self.outcome is not None:
            if fingerprint != self.receipt_hash:
                if self._protected_deduction(receipt):
                    self.outcome = self._hold('observed unbudgeted resource deduction', critical=True)
                elif self.outcome['status'] != 'STOP':
                    self.outcome = self._hold('conflicting replay')
            return dict(self.outcome)
        self.receipt_hash = fingerprint
        self.outcome = self._evaluate(receipt)
        return dict(self.outcome)

    def _protected_deduction(self, receipt):
        if (receipt.get('synthetic') is not True or receipt.get('operation') != self.operation
                or receipt.get('source') != 'game_screen' or receipt.get('verification') != 'verified'):
            return False
        try:
            observed = parse_time(receipt['observed_at'])
            if not observed or observed <= self.before.observed_at or not isinstance(receipt['balances'], dict):
                return False
        except (KeyError, ValueError, TypeError):
            return False
        return any(key != 'sanity' and type(value) is int and 0 <= value < quantity.value
                   for key, value in receipt['balances'].items() if (quantity := self.before.inventory.get(key)) is not None
                   and quantity.value is not None and quantity.provenance.decision_state(self.before.observed_at) == 'FRESH')

    def _evaluate(self, receipt):
        if receipt.get('synthetic') is not True or receipt.get('operation') != self.operation:
            return self._hold('unbound settlement')
        try:
            settled = parse_time(receipt['observed_at'])
            if settled is None or settled <= self.before.observed_at:
                return self._hold('missing newer observation')
            updates = receipt['balances']
            if not isinstance(updates, dict) or any(type(value) is not int or value < 0 for value in updates.values()):
                return self._hold('invalid balance evidence')
            if receipt['verification'] != 'verified' or receipt['source'] != 'game_screen':
                return self._hold('unverified settlement')
            deltas = {key: updates[key] - quantity.value for key, quantity in self.before.inventory.items()
                      if key in updates and quantity.value is not None and quantity.provenance.decision_state(self.before.observed_at) == 'FRESH'}
            if self._protected_deduction(receipt):
                return self._hold('observed unbudgeted resource deduction', critical=True)
            verified = {key for key, quantity in self.before.inventory.items()
                        if quantity.value is not None and quantity.provenance.decision_state(self.before.observed_at) == 'FRESH'}
            if set(updates) != verified:
                return self._hold('incomplete or unrecognized balance evidence')
            runs = receipt['runs']
            if (receipt['target'] != self.action.target or receipt['result'] != 'settled'
                    or type(runs) is not int or not 1 <= runs <= self.action.bounded_runs):
                return self._hold('stage, run count or result mismatch')
            facts = self.bundle['profile']['facts']
            stage = facts['stage/' + self.action.target]
            shop = facts['shop/' + self.action.target]
            for fact in (stage['yield_per_run'], stage['sanity_per_run'], shop['currency_id']):
                if load_provenance(fact['provenance']).decision_state(settled) != 'FRESH':
                    return self._hold('expired settlement reference')
            currency = shop['currency_id']['value']
            if deltas['sanity'] != -runs * stage['sanity_per_run']['value'] or deltas[currency] != runs * stage['yield_per_run']['value']:
                return self._hold('unexpected net sanity or finite reward')
        except (KeyError, ValueError, TypeError, AttributeError):
            return self._hold('incomplete or malformed settlement')

        observed = deepcopy(self.bundle)
        observed['profile']['observed_at'] = receipt['observed_at']
        for key, value in updates.items():
            fact = observed['profile']['facts']['inventory/' + key]['balance']
            fact['value'] = value
            fact['provenance'] = dict(fact['provenance'], observed_at=receipt['observed_at'], source='game_screen', verification='verified')
        after, options, config = load_payload(observed)
        self.context.pending_snapshots.discard(self.before.state_fingerprint())
        self.context = replace(self.context, lease_active=False, approvals={})
        next_plan = plan(after, options, config, self.context, settled)
        return {'status':'RECONCILED', 'tier':self.context.tier, 'runs':runs, 'sanity_delta':deltas['sanity'],
                'event_currency_delta':deltas[currency], 'next_action':next_plan.selected.candidate.action_id if next_plan.selected else None,
                'next_admission':next_plan.execution_status, 'after_fingerprint':after.state_fingerprint()}


def main():
    fixtures = Path(__file__).resolve().parents[1] / 'data'
    bundle = json.loads((fixtures / 'synthetic_account.json').read_text('utf-8'))
    records = json.loads((fixtures / 'synthetic_settlements.json').read_text('utf-8'))
    output = {}
    for scenario, record in records.items():
        exercise = EventRehearsal(bundle, PermissionContext(3, True, True))
        admission = exercise.begin()
        output[scenario] = {'simulation_only':True, 'admission':admission, 'settlement':exercise.reconcile(record)}
    print(json.dumps(output, indent=2))


if __name__ == '__main__':
    main()
