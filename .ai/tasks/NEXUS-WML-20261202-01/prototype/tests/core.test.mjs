import test from "node:test";
import assert from "node:assert/strict";

import {
  SCENARIO_IDS,
  getScenario,
  isWalkable,
  shortestPathLength,
} from "../src/scenarios.mjs";
import { createWorld } from "../src/world.mjs";
import { observeWorld } from "../src/observation.mjs";
import {
  FREE,
  UNKNOWN,
  WALL,
  createAgentMemory,
  updateMemory,
} from "../src/memory.mjs";
import {
  planShortestPath,
  planToGoalOrFrontier,
} from "../src/planner.mjs";
import { createAgent } from "../src/agents.mjs";

test("T-01 deterministic world reconstruction", () => {
  const first = createWorld("crossing-gate", 7);
  const second = createWorld("crossing-gate", 7);
  assert.deepEqual(first.scenario.map, second.scenario.map);
  assert.deepEqual(first.obstacle, second.obstacle);
  assert.deepEqual(first.agent, second.agent);
  assert.deepEqual(first.goal, second.goal);
});

test("T-02 seed changes obstacle phase or deterministic ties", () => {
  const phases = new Set(
    [0, 1, 2, 3, 4, 5].map((seed) => createWorld("risk-choice", seed).obstacleIndex),
  );
  assert.ok(phases.size > 1);
});

test("T-03 all scenarios are dimensionally valid and reachable", () => {
  assert.ok(SCENARIO_IDS.length >= 3);
  for (const id of SCENARIO_IDS) {
    const scenario = getScenario(id);
    assert.equal(scenario.map.length, 12);
    assert.ok(scenario.map.every((row) => row.length === 16));
    assert.ok(isWalkable(scenario, scenario.start.x, scenario.start.y));
    assert.ok(isWalkable(scenario, scenario.goal.x, scenario.goal.y));
    assert.ok(shortestPathLength(scenario) > 0);
    assert.ok(scenario.patrol.every((cell) => isWalkable(scenario, cell.x, cell.y)));
    assert.equal(scenario.map.flat().filter((cell) => cell === "S").length, 0);
    assert.equal(scenario.map.flat().filter((cell) => cell === "G").length, 0);
  }
});

test("T-04 observation is bounded to 5x5 and hides distant truth", () => {
  const world = createWorld("hidden-detour", 2);
  const observation = observeWorld(world);
  assert.equal(observation.cells.length, 5);
  assert.ok(observation.cells.every((row) => row.length === 5));
  const center = observation.cells[2][2];
  assert.equal(center.kind, "self");
  assert.ok(
    observation.cells.flat().every((cell) => Math.abs(cell.dx) <= 2 && Math.abs(cell.dy) <= 2),
  );
  assert.ok(!observation.cells.flat().some((cell) => cell.kind === "unknown"));
});

test("T-05 memory updates only cells present in current observation", () => {
  const world = createWorld("crossing-gate", 1);
  const observation = observeWorld(world);
  const memory = createAgentMemory(world.scenario.width, world.scenario.height);
  updateMemory(memory, observation);
  const known = memory.grid.flat().filter((cell) => cell !== UNKNOWN).length;
  assert.ok(known > 0);
  assert.ok(known < world.scenario.width * world.scenario.height);
  assert.equal(memory.grid[10][10], UNKNOWN);
});

test("T-06 reactive agent has no map, visits, or transition model", () => {
  const agent = createAgent("reactive", { seed: 1, width: 16, height: 12 });
  const snapshot = agent.snapshot();
  assert.equal(snapshot.memory, null);
  assert.equal(snapshot.visits, null);
  assert.equal(snapshot.transitionModel, null);
});

test("T-07 BFS does not cross remembered walls and chooses a frontier", () => {
  const grid = [
    [FREE, FREE, FREE, FREE],
    [WALL, WALL, FREE, FREE],
    [FREE, FREE, FREE, FREE],
  ];
  const path = planShortestPath(grid, { x: 0, y: 0 }, { x: 3, y: 2 });
  assert.ok(path.length > 0);
  assert.ok(path.every((cell) => grid[cell.y][cell.x] === FREE));

  const frontierGrid = [
    [FREE, UNKNOWN, UNKNOWN],
    [FREE, UNKNOWN, UNKNOWN],
  ];
  const result = planToGoalOrFrontier(
    frontierGrid,
    { x: 0, y: 0 },
    { x: 2, y: 1 },
  );
  assert.equal(result.destination, "frontier");
  assert.ok(result.path.length > 0);
});
