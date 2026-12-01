import test from "node:test";
import assert from "node:assert/strict";

import { createAgent, PredictiveAgent } from "../src/agents.mjs";
import { FREE, createAgentMemory } from "../src/memory.mjs";
import { createWorld, advanceWorld } from "../src/world.mjs";
import { observeWorld } from "../src/observation.mjs";
import { advanceSimulation, createSimulation, runBatch } from "../src/simulation.mjs";

test("T-08 only consecutive observed obstacle positions become transitions", () => {
  const agent = createAgent("predictive", { seed: 0, width: 16, height: 12 });
  agent.observe(syntheticObservation({ x: 4, y: 5 }, { x: 5, y: 5 }, 0), { step: 0 });
  agent.observe(syntheticObservation({ x: 4, y: 5 }, { x: 6, y: 5 }, 1), { step: 1 });
  assert.equal(agent.modelUpdates, 1);
  assert.equal(agent.transitions.get("5,5").get("6,5"), 1);

  agent.observe(syntheticObservation({ x: 4, y: 5 }, { x: 6, y: 5 }, 3), { step: 3 });
  assert.equal(agent.modelUpdates, 1);
});

test("T-09 confidence is frequency-based and unknown transitions stay absent", () => {
  const agent = createAgent("predictive", { seed: 0, width: 16, height: 12 });
  agent.transitions.set("4,4", new Map([["5,4", 3], ["4,5", 1]]));
  const forecasts = agent.predictForward({ x: 4, y: 4 }, 10, 1);
  assert.equal(forecasts.length, 1);
  assert.deepEqual(
    { x: forecasts[0].x, y: forecasts[0].y, confidence: forecasts[0].confidence },
    { x: 5, y: 4, confidence: 0.75 },
  );
  assert.deepEqual(agent.predictForward({ x: 12, y: 2 }, 10, 2), []);
});

test("T-10 prediction error is recorded only when actual position is observed", () => {
  const agent = createAgent("predictive", { seed: 0, width: 16, height: 12 });
  agent.transitions.set("5,5", new Map([["6,5", 5]]));
  agent.observe(syntheticObservation({ x: 4, y: 5 }, { x: 5, y: 5 }, 0), { step: 0 });
  agent.observe(syntheticObservation({ x: 4, y: 5 }, { x: 5, y: 6 }, 1), { step: 1 });
  assert.equal(agent.comparisonMisses, 1);
  assert.equal(agent.comparisonHits, 0);
  assert.equal(agent.lastComparison.actual.y, 6);
});

test("T-11 learned occupancy can change the planned next action", () => {
  const agent = new PredictiveAgent({ seed: 3, width: 7, height: 5 });
  for (const row of agent.memory.grid) row.fill(FREE);
  agent.memory.visits = agent.memory.grid.map((row) => row.map(() => 1));
  agent.transitions.set("1,4", new Map([["2,2", 20]]));
  const observation = syntheticObservation({ x: 1, y: 2 }, { x: 1, y: 4 }, 0);
  agent.observe(observation, { step: 0 });
  const action = agent.decide(observation, {
    step: 0,
    target: { x: 6, y: 2 },
  });
  const changed = agent.consumeEvents().find((event) => event.type === "prediction-changed-action");
  assert.ok(changed, `expected prediction event, action=${action}`);
  assert.notEqual(changed.data.fromAction, changed.data.toAction);
});

test("T-11b fixed scenario-seed logs a natural prediction-driven action change", () => {
  const session = createSimulation("prediction-junction", 18, "predictive");
  for (let step = 0; step < 60 && session.world.status === "running"; step += 1) {
    advanceSimulation(session);
  }
  const changed = session.events.find((event) => event.type === "prediction-changed-action");
  assert.ok(changed);
  assert.equal(changed.step, 12);
  assert.equal(changed.data.fromAction, "up");
  assert.equal(changed.data.toAction, "right");
  assert.equal(session.world.status, "success");
});

test("T-12 collision precedence covers both collision phases", () => {
  const entered = createWorld("crossing-gate", 0);
  entered.agent = { x: 3, y: 5 };
  entered.obstacle = { x: 4, y: 5 };
  const first = advanceWorld(entered, "right");
  assert.equal(first.outcome.collisionPhase, "agent-entered-obstacle");

  const struck = createWorld("crossing-gate", 0);
  const patrol = struck.scenario.patrol;
  const index = patrol.findIndex((cell, i) => (
    i > 0
    && cell.x === 5
    && patrol[i - 1].x === 4
    && cell.y === 5
  ));
  assert.ok(index > 0);
  struck.obstacleIndex = index - 1;
  struck.obstacle = { ...patrol[index - 1] };
  struck.agent = { ...patrol[index] };
  const second = advanceWorld(struck, "wait");
  assert.equal(second.outcome.collisionPhase, "obstacle-entered-agent");
});

test("T-13 batch uses identical scenario-seed sets for every agent", () => {
  const batch = runBatch(["crossing-gate"], [0, 1], ["reactive", "memory", "predictive"]);
  assert.equal(batch.episodes.length, 6);
  for (const summary of batch.summaries) assert.equal(summary.total, 2);
  for (const seed of [0, 1]) {
    const kinds = batch.episodes
      .filter((episode) => episode.seed === seed)
      .map((episode) => episode.agentKind)
      .sort();
    assert.deepEqual(kinds, ["memory", "predictive", "reactive"]);
  }
});

test("simulation exposes only observation-derived agent input", () => {
  const session = createSimulation("hidden-detour", 1, "memory");
  assert.equal(session.currentObservation.cells.length, 5);
  assert.equal(session.agent.memory.grid[10][10], 0);
  assert.ok(!("world" in session.agent));
});

function syntheticObservation(agent, obstacle, step, width = 16, height = 12) {
  const cells = [];
  for (let dy = -2; dy <= 2; dy += 1) {
    const row = [];
    for (let dx = -2; dx <= 2; dx += 1) {
      const x = agent.x + dx;
      const y = agent.y + dy;
      let kind = "unknown";
      if (x < 0 || y < 0 || x >= width || y >= height) kind = "edge";
      else if (dx === 0 && dy === 0) kind = "self";
      else if (obstacle && x === obstacle.x && y === obstacle.y) kind = "obstacle";
      else kind = "free";
      row.push({ x, y, dx, dy, kind });
    }
    cells.push(row);
  }
  return { step, agent: { ...agent }, radius: 2, diameter: 5, cells };
}
