import { createAgent } from "./agents.mjs";
import { observeWorld } from "./observation.mjs";
import { advanceWorld, createWorld, worldObservationContext } from "./world.mjs";

export const AGENT_KINDS = Object.freeze(["reactive", "memory", "predictive"]);

export function createSimulation(scenarioId, seed = 0, agentKind = "memory") {
  const world = createWorld(scenarioId, seed);
  const agent = createAgent(agentKind, {
    seed,
    width: world.scenario.width,
    height: world.scenario.height,
  });
  const observation = observeWorld(world);
  agent.observe(observation, worldObservationContext(world));
  const session = {
    world,
    agent,
    agentKind,
    currentObservation: observation,
    lastDecision: null,
    lastOutcome: null,
    events: [],
    evaluatorObserved: new Set(),
    startedAt: world.step,
  };
  recordEvaluatorObservation(session, observation);
  collectAgentEvents(session);
  addEvent(session, "reset", "实验已重置", {
    scenarioId,
    seed,
    agentKind,
  });
  return session;
}

export function advanceSimulation(session) {
  if (session.world.status !== "running") {
    return session;
  }
  const context = worldObservationContext(session.world);
  const action = session.agent.decide(session.currentObservation, context);
  const before = { ...session.world.agent };
  const result = advanceWorld(session.world, action);
  session.lastDecision = {
    step: session.world.step,
    agentBefore: before,
    agentAfter: { ...session.world.agent },
    action,
    reason: session.agent.lastReason,
    plan: session.agent.lastPlan.map((cell) => ({ ...cell })),
  };
  session.lastOutcome = result.outcome;
  addEvent(session, "action", `${session.agent.label} 执行 ${action}`, session.lastDecision);

  if (result.outcome.blocked) {
    addEvent(session, "blocked", "动作被静态墙体阻挡", { action });
  }
  if (result.outcome.collisionPhase) {
    addEvent(session, "collision", "Agent 与动态障碍发生碰撞", {
      action,
      phase: result.outcome.collisionPhase,
    });
  } else if (session.world.status === "success") {
    addEvent(session, "success", "Agent 到达终点", {
      action,
      steps: session.world.step,
    });
  } else if (session.world.status === "timeout") {
    addEvent(session, "timeout", "达到步数上限", {
      action,
      steps: session.world.step,
    });
  }

  if (session.world.status === "running") {
    session.currentObservation = observeWorld(session.world);
    session.agent.observe(session.currentObservation, worldObservationContext(session.world));
    recordEvaluatorObservation(session, session.currentObservation);
    collectAgentEvents(session);
  }
  return session;
}

export function runEpisode(scenarioId, seed, agentKind, maximumSteps = 180) {
  const session = createSimulation(scenarioId, seed, agentKind);
  for (let index = 0; index < maximumSteps && session.world.status === "running"; index += 1) {
    advanceSimulation(session);
  }
  return session;
}

export function runBatch(scenarioIds, seeds, agentKinds = AGENT_KINDS) {
  const episodes = [];
  for (const scenarioId of scenarioIds) {
    for (const seed of seeds) {
      for (const agentKind of agentKinds) {
        const session = runEpisode(scenarioId, seed, agentKind);
        episodes.push({
          scenarioId,
          seed: Number(seed),
          agentKind,
          status: session.world.status,
          steps: session.world.step,
          result: summarizeSession(session),
        });
      }
    }
  }
  return {
    scenarioIds: [...scenarioIds],
    seeds: seeds.map(Number),
    agentKinds: [...agentKinds],
    episodes,
    summaries: agentKinds.map((agentKind) => summarizeAgentEpisodes(agentKind, episodes)),
  };
}

export function summarizeSession(session) {
  const snapshot = session.agent.snapshot(session.world.scenario);
  return {
    scenarioId: session.world.scenario.id,
    seed: session.world.seed,
    agentKind: session.agentKind,
    status: session.world.status,
    steps: session.world.step,
    success: session.world.status === "success",
    collision: session.world.status === "collision",
    timeout: session.world.status === "timeout",
    coverage: session.evaluatorObserved.size / walkableCount(session.world.scenario),
    predictionSamples: snapshot.predictionSamples,
    predictionAccuracy: snapshot.predictionAccuracy,
    modelUpdates: snapshot.modelUpdates,
    eventCount: session.events.length,
  };
}

export function summarizeAgentEpisodes(agentKind, episodes) {
  const selected = episodes.filter((episode) => episode.agentKind === agentKind);
  const total = selected.length;
  const success = selected.filter((episode) => episode.result.success).length;
  const collision = selected.filter((episode) => episode.result.collision).length;
  const timeout = selected.filter((episode) => episode.result.timeout).length;
  const predictionSamples = selected.reduce(
    (sum, episode) => sum + (episode.result.predictionSamples ?? 0),
    0,
  );
  const predictionHits = selected.reduce((sum, episode) => {
    const samples = episode.result.predictionSamples ?? 0;
    const accuracy = episode.result.predictionAccuracy;
    return sum + (accuracy == null ? 0 : accuracy * samples);
  }, 0);
  return {
    agentKind,
    total,
    success,
    collision,
    timeout,
    successRate: total ? success / total : 0,
    collisionRate: total ? collision / total : 0,
    timeoutRate: total ? timeout / total : 0,
    averageSteps: average(selected.map((episode) => episode.result.steps)),
    averageCoverage: average(selected.map((episode) => episode.result.coverage)),
    predictionSamples,
    predictionAccuracy: predictionSamples ? predictionHits / predictionSamples : null,
  };
}

function recordEvaluatorObservation(session, observation) {
  for (const row of observation.cells) {
    for (const cell of row) {
      if (["self", "free", "goal", "obstacle"].includes(cell.kind)) {
        session.evaluatorObserved.add(`${cell.x},${cell.y}`);
      }
    }
  }
}

function collectAgentEvents(session) {
  if (typeof session.agent.consumeEvents !== "function") return;
  for (const event of session.agent.consumeEvents()) {
    addEvent(session, event.type, event.message, event.data);
  }
}

function addEvent(session, type, message, data = null) {
  session.events.push({
    index: session.events.length + 1,
    step: session.world.step,
    type,
    message,
    data,
  });
  if (session.events.length > 240) session.events.shift();
}

function walkableCount(scenario) {
  return scenario.map.flat().filter((cell) => cell !== "#").length;
}

function average(values) {
  if (!values.length) return null;
  return values.reduce((sum, value) => sum + value, 0) / values.length;
}
