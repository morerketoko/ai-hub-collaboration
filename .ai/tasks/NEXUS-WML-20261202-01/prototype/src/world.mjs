import { getScenario, isWalkable } from "./scenarios.mjs";
import { hashString } from "./rng.mjs";

export const MAX_STEPS = 90;
export const OBSERVATION_RADIUS = 2;

export function createWorld(scenarioId, seed = 0) {
  const scenario = getScenario(scenarioId);
  const phase = hashString(`${scenarioId}:${seed}`) % scenario.patrol.length;
  return {
    scenario,
    seed: Number(seed),
    step: 0,
    maxSteps: MAX_STEPS,
    agent: { ...scenario.start },
    goal: { ...scenario.goal },
    obstacle: { ...scenario.patrol[phase] },
    obstacleIndex: phase,
    status: "running",
    lastAction: null,
    terminationReason: null,
  };
}

export function advanceWorld(world, action) {
  if (world.status !== "running") {
    return { world, outcome: { terminal: true, status: world.status } };
  }

  const normalizedAction = normalizeAction(action);
  const direction = directionFor(normalizedAction);
  const target = {
    x: world.agent.x + direction.dx,
    y: world.agent.y + direction.dy,
  };

  let blocked = false;
  if (normalizedAction === "wait") {
    blocked = false;
  } else if (!isWalkable(world.scenario, target.x, target.y)) {
    blocked = true;
  } else {
    world.agent = target;
  }

  let collisionPhase = null;
  if (sameCell(world.agent, world.obstacle)) {
    collisionPhase = "agent-entered-obstacle";
  }

  if (!collisionPhase) {
    world.obstacleIndex = (world.obstacleIndex + 1) % world.scenario.patrol.length;
    world.obstacle = { ...world.scenario.patrol[world.obstacleIndex] };
    if (sameCell(world.agent, world.obstacle)) {
      collisionPhase = "obstacle-entered-agent";
    }
  }

  world.step += 1;
  world.lastAction = normalizedAction;

  if (collisionPhase) {
    world.status = "collision";
    world.terminationReason = collisionPhase;
  } else if (sameCell(world.agent, world.goal)) {
    world.status = "success";
    world.terminationReason = "goal-reached";
  } else if (world.step >= world.maxSteps) {
    world.status = "timeout";
    world.terminationReason = "step-limit";
  }

  return {
    world,
    outcome: {
      action: normalizedAction,
      blocked,
      collisionPhase,
      terminal: world.status !== "running",
      status: world.status,
      obstacleMoved: !collisionPhase,
    },
  };
}

export function normalizeAction(action) {
  return ["up", "right", "down", "left", "wait"].includes(action) ? action : "wait";
}

export function directionFor(action) {
  return {
    up: { dx: 0, dy: -1 },
    right: { dx: 1, dy: 0 },
    down: { dx: 0, dy: 1 },
    left: { dx: -1, dy: 0 },
    wait: { dx: 0, dy: 0 },
  }[normalizeAction(action)];
}

export function sameCell(a, b) {
  return a.x === b.x && a.y === b.y;
}

export function actionBetween(from, to) {
  if (!from || !to) return "wait";
  const dx = to.x - from.x;
  const dy = to.y - from.y;
  if (dx === 1 && dy === 0) return "right";
  if (dx === -1 && dy === 0) return "left";
  if (dx === 0 && dy === 1) return "down";
  if (dx === 0 && dy === -1) return "up";
  return "wait";
}

export function worldObservationContext(world) {
  return {
    step: world.step,
    target: { ...world.goal },
    radius: OBSERVATION_RADIUS,
  };
}
