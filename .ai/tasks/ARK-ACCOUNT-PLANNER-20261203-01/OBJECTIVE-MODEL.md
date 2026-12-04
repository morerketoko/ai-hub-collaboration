# Objective and economics — compare actions, not account power

**Preference (given):** balanced development. **Parameters (proposed, not calibrated):** story/permanent 25, finite event 25, tactical coverage 25, collection/development 15, routine efficiency 10. Reject negative or non-finite weights and normalize to unit sum. Each session exposes the weight vector; change it only on user instruction. Sensitivity re-ranks with each component shifted up/down by 0.10 before normalization. Stability describes one fixture, not an optimal strategy.

## Objective, feasibility and explanations

`U = 100*sum(w_i*delta_i) + avoided_deadline_loss - native_resource_cost_points - time_points - displaced_alternative_points - uncertainty_points`.

| Normalized marginal delta [0,1] | Interpretation and denominator |
|---|---|
| Story | Newly secured first-clear milestones / scoped chapter objective; repeats earn no first-clear delta. |
| Event | Portion of the remaining finite reward basket secured, capped at the outstanding need. No infinite stock masquerading as a deadline. |
| Tactical | Incremental mechanic gain × relevance to a named stage/mode × uncovered fraction after verified substitutes. Reject undiagnosed recognition/timing failures as reasons for investment. |
| Development | One newly completed incremental step / explicitly scoped development objective. Collection is opt-in, not an inferred invitation to pull. |
| Routine | Newly closed daily/weekly or production deficit / remaining scoped target. Cap at the remaining reward; starting a task does not prove completion. |

Reject missing/stale/conflicting required values, impossible budgets, occupied/unknown training or `now + duration + safety > deadline`. Keep battle, exchange and refresh times separate. Critical finite losses take precedence (remaining ≤24 h and loss ≥0.5); otherwise rank by utility, deadline points, confidence, then stable ID. Urgency `clamp((72 - remaining_hours)/(72 - 2),0,1)`, avoidance `30 * urgency * loss_if_missed * (1 if irreversible else 0.7)`. A high score **never** grants permission. A blocked recommendation remains visible as a proposal, never an executable fallback.

Resource shadow prices and time coefficients are configurable *synthetic* units: sanity costs up to 20 points per 200-sanity window; LMD 0.00004/ea, chip 3, rare material 8, module block 20, composite direct cost capped at 100. Time costs up to 12 per 24 h. Uncertainty costs `20*(1-confidence)`. Show native quantities and actual target; do not add LMD, materials and sanity together as if commensurable.

## Resource ledger and farming

`available[r] = observed_balance[r] - existing_reservations[r]`; protected floors may be represented as reservations. Unknown or inconsistent ledger blocks consumption. For an upgrade subtract the available inventory from its recipe by material, floor at zero. Only posted receipts increase balances. On a craft/exchange, atomically debit inputs, credit the *realized* outputs once, release its reservation. Do not count unopened random boxes, expected byproducts, unclaimed rewards or projected purchases as settled inventory. Idempotency key proposal: local action/settlement ID. No persistent settlement writer is shipped.

| Class | Economic treatment |
|---|---|
| Natural sanity | Non-premium budget, preserve regeneration; never assume a refresh. |
| Free expiring medicine / food | Distinct batches. Rank eligible batches by earliest expiry **after** a useful target exists. Model restored sanity, lost overflow and useful runs. Do not apply restoration before a confirmed consumption. |
| Non-expiring medicine | Separate stock with future option value; do not silently substitute for expiring stock. Both medicine types require confirmation. |
| Event currency / finite stock | Only in its own event. Single-row gap `max(0,stock*price - available_currency)`; batch `min(ceil(gap/yield), verified cap, floor(available_sanity/cost), requested cap)`. No farm for a fully funded row. Compare battle and shop deadlines. |
| Farmable material | Require stage, region, drop sample definition, source version/date and uncertainty. With yield in [lo,hi], expected-equivalent runs span `ceil(gap/hi)` through `ceil(gap/lo)` when lo>0. A stochastic drop has no guaranteed finite completion: stop at approved cap and re-observe. Without verified data report UNKNOWN, not a fabricated rate. |
| Rare / module materials | Show reserve consumed and best displaced incremental upgrade. Scarcity adds cost, regardless of availability; approval remains mandatory. |
| Premium, paid or gacha | Never converted automatically to sanity or missing materials. Default prohibited; a proposal is not fresh explicit consent. |

Synthetic example only: need 5 materials with assumed yield 0.5–1 per run at 18 sanity → 5–10 expected-equivalent runs, 90–180 sanity. This is not a measured rate, worst-case bound or permission to run 10 times. No live drop source is used in this task.

## Upgrade steps and displacement

One candidate per level/elite **step**, skill rank or mastery step, module unlock or level. Each carries starting/target state, verified prerequisites, resource vector, unknowns/shortfalls, time range/occupancy, mode-specific effect, substitutes and evidence. Level/elite changes must show whether a threshold is crossed; mastery occupies a training slot until verified completion; module unlock additionally requires task prerequisites. An expensive material does not fix operator recognition. Check positioning/timing and substitutes first.

For the synthetic module 0→1: 48 sanity, 80,000 LMD and one module block; the proposed tactical delta of 0.60 becomes 0.45 after 25% substitute coverage. Fully covered or unowned is not a reason to build. Synthetic projection is not verified game mechanics; installed module and eligibility require subsequent observation in any future integration.

Compute each feasible alternative's pre-score without opportunity cost. Simulate doing A first. B is displaced if the two actions cannot fit the net shared inventory/sanity window, joint active time, or B's deadline. `opportunity(A) = 0.15 * max(0, best displaced pre-score)`; no displaced action → zero. This is a tunable one-step approximation, not the cost of simply sharing a material. Serial time is conservative; parallel portfolios and long-horizon returns are deferred.

In the checked-in fixture, event (6 × 21 sanity) and story (72) fit the 200 budget together; neither displaces the other. Event scores **22.09**, story **9.95**, module **−15.28**, with fresh explicit confirmation still required for the module. Lowering net budget can displace a previously affordable alternative. Increasing the already-held event currency to 255 reduces the event plan to two runs; at 300 the event farm disappears. These are predictions, not account gains.

For incomparable alternatives retain each on the design's Pareto frontier (no worse in every goal/cost/time/confidence/deadline, strictly better in one to dominate). Do not suppress a time-critical action or an unapproved option by combining unrelated units. Present which objective each favors; when uncertainty intervals overlap, label unstable, surface both and prefer observation over major spend. MVP implements ranking and alternatives, not a full frontier or confidence-interval UI.

## Replan without churn

Invalidate on ownership/inventory/reservation changes, rewards settled, training or workshop completion, deadline/stock changes, unlock/failure or newly diagnosed tactical gap, conflicting/stale facts, or user preference changes. Refresh inputs, generate a small candidate set, filter feasibility, rank, show best alternative, then gate the bounded action. Keep the current plan while inputs, deadline band and permission state have not materially changed; do not interrupt an active job. On completion observe result, actual costs and discrepancy before advancing. MVP is a pure one-shot simulation, not a timer or a scheduling service.
