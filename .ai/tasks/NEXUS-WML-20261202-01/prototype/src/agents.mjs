import { visibleObstacle, visibleObstacleCells } from "./observation.mjs";
import {
  createAgentMemory,
  observedCoverage,
  updateMemory,
} from "./memory.mjs";
import {
  DIRECTIONS,
  isKnownFree,
  legalVisibleActions,
  manhattan,
  planToGoalOrFrontier,
} from "./planner.mjs";
import { actionBetween } from "./world.mjs";

const AGENT_LABELS = {
  reactive: "Reactive",
  memory: "Memory",
  predictive: "Predictive",
};

export function createAgent(kind, options = {}) {
  if (kind === "reactive") return new ReactiveAgent(options);
  if (kind === "memory") return new MemoryAgent(options);
  if (kind === "predictive") return new PredictiveAgent(options);
  throw new Error(`Unknown agent: ${kind}`);
}

export class ReactiveAgent {
  constructor(options = {}) {
    this.kind = "reactive";
    this.label = AGENT_LABELS.reactive;
    this.seed = Number(options.seed ?? 0);
    this.lastReason = "等待第一回合观察";
    this.lastPlan = [];
    this.lastForecast = [];
  }

  observe() {
    // Reactive intentionally keeps no cross-step map, visits, or transition model.
  }

  decide(observation, context) {
    const blocked = new Set(visibleObstacleCells(observation).map(cellKey));
    const ranked = legalVisibleActions(
      observation,
      context.target,
      this.seed,
      context.step,
      blocked,
    );
    const passable = ranked.filter((candidate) => candidate.passable);
    const choice = passable[0];
    this.lastPlan = [];
    this.lastForecast = [];
    this.lastReason = choice
      ? `当前视野内选择 ${choice.action}，Manhattan 距离 ${choice.distance}`
      : "当前视野没有已知可通行方向，原地等待";
    return choice?.action ?? "wait";
  }

  snapshot() {
    return {
      kind: this.kind,
      label: this.label,
      memory: null,
      coverage: null,
      visits: null,
      transitionModel: null,
      forecasts: [],
      predictionSamples: null,
      predictionAccuracy: null,
      modelUpdates: 0,
      lastReason: this.lastReason,
      lastPlan: [],
      lastForecast: [],
    };
  }
}

export class MemoryAgent {
  constructor(options = {}) {
    this.kind = "memory";
    this.label = AGENT_LABELS.memory;
    this.seed = Number(options.seed ?? 0);
    this.width = Number(options.width);
    this.height = Number(options.height);
    this.memory = createAgentMemory(this.width, this.height);
    this.lastReason = "等待第一回合观察";
    this.lastPlan = [];
    this.lastPlanDestination = null;
    this.lastForecast = [];
  }

  observe(observation) {
    updateMemory(this.memory, observation);
  }

  decide(observation, context) {
    const visibleBlocked = new Set(visibleObstacleCells(observation).map(cellKey));
    const plan = planToGoalOrFrontier(
      this.memory.grid,
      observation.agent,
      context.target,
      visibleBlocked,
      this.seed + context.step,
    );
    let action = "wait";
    if (plan.path.length) {
      action = actionBetween(observation.agent, plan.path[0]);
    } else {
      action = fallbackVisibleAction(observation, context, this.seed, visibleBlocked);
    }
    this.lastPlan = plan.path;
    this.lastPlanDestination = plan.destination;
    this.lastForecast = [];
    this.lastReason = plan.path.length
      ? `记忆地图规划至${plan.destination === "goal" ? "终点" : "探索前沿"}，执行 ${action}`
      : "记忆地图中没有可达前沿，按当前视野保守移动";
    return action;
  }

  snapshot(scenario) {
    return {
      kind: this.kind,
      label: this.label,
      memory: this.memory.grid.map((row) => [...row]),
      visits: this.memory.visits.map((row) => [...row]),
      coverage: observedCoverage(this.memory, scenario),
      transitionModel: null,
      forecasts: [],
      predictionSamples: null,
      predictionAccuracy: null,
      modelUpdates: 0,
      lastReason: this.lastReason,
      lastPlan: this.lastPlan.map((cell) => ({ ...cell })),
      lastForecast: [],
    };
  }
}

export class PredictiveAgent extends MemoryAgent {
  constructor(options = {}) {
    super(options);
    this.kind = "predictive";
    this.label = AGENT_LABELS.predictive;
    this.transitions = new Map();
    this.previousObstacle = null;
    this.forecastsByStep = new Map();
    this.forecastHistory = [];
    this.comparisonHits = 0;
    this.comparisonMisses = 0;
    this.modelUpdates = 0;
    this.agentEvents = [];
    this.lastForecast = [];
    this.lastComparison = null;
  }

  observe(observation, context = {}) {
    const step = Number(context.step ?? observation.step);
    const currentObstacle = visibleObstacle(observation);
    const priorForecast = this.forecastsByStep.get(step);

    if (priorForecast && currentObstacle) {
      const hit = priorForecast.x === currentObstacle.x && priorForecast.y === currentObstacle.y;
      if (hit) this.comparisonHits += 1;
      else this.comparisonMisses += 1;
      const comparison = {
        step,
        predicted: { x: priorForecast.x, y: priorForecast.y },
        actual: { ...currentObstacle },
        hit,
        confidence: priorForecast.confidence,
      };
      this.lastComparison = comparison;
      this.forecastHistory.push(comparison);
      this.agentEvents.push({
        type: hit ? "prediction-hit" : "prediction-miss",
        step,
        message: hit ? "预测位置与观察一致" : "预测误差已记录",
        data: comparison,
      });
    }
    for (const key of this.forecastsByStep.keys()) {
      if (key <= step) this.forecastsByStep.delete(key);
    }

    if (
      this.previousObstacle
      && currentObstacle
      && this.previousObstacle.step + 1 === step
    ) {
      this.learnTransition(this.previousObstacle, currentObstacle);
    }

    updateMemory(this.memory, observation);
    if (currentObstacle) {
      this.previousObstacle = { ...currentObstacle, step };
    } else {
      this.previousObstacle = null;
    }

    this.lastForecast = this.predictForward(currentObstacle, step, 4);
    for (const forecast of this.lastForecast) {
      this.forecastsByStep.set(forecast.step, forecast);
    }
  }

  learnTransition(from, to) {
    const fromKey = cellKey(from);
    const toKey = `${to.x},${to.y}`;
    if (!this.transitions.has(fromKey)) this.transitions.set(fromKey, new Map());
    const counts = this.transitions.get(fromKey);
    counts.set(toKey, (counts.get(toKey) ?? 0) + 1);
    this.modelUpdates += 1;
    this.agentEvents.push({
      type: "model-update",
      step: to.step,
      message: "连续观察形成 transition 样本",
      data: { from: { x: from.x, y: from.y }, to: { x: to.x, y: to.y } },
    });
  }

  predictForward(origin, step, horizon = 4) {
    if (!origin) return [];
    const predictions = [];
    let current = { ...origin };
    for (let offset = 1; offset <= horizon; offset += 1) {
      const counts = this.transitions.get(cellKey(current));
      if (!counts || !counts.size) break;
      const ranked = [...counts.entries()]
        .map(([key, count]) => {
          const [x, y] = key.split(",").map(Number);
          return { x, y, count };
        })
        .sort((a, b) => b.count - a.count || a.y - b.y || a.x - b.x);
      const total = ranked.reduce((sum, entry) => sum + entry.count, 0);
      const next = ranked[0];
      predictions.push({
        step: step + offset,
        x: next.x,
        y: next.y,
        confidence: next.count / total,
        sampleCount: total,
        horizon: offset,
      });
      current = { x: next.x, y: next.y };
    }
    return predictions;
  }

  decide(observation, context) {
    const visibleBlocked = new Set(visibleObstacleCells(observation).map(cellKey));
    const basePlan = planToGoalOrFrontier(
      this.memory.grid,
      observation.agent,
      context.target,
      visibleBlocked,
      this.seed + context.step,
    );
    const baseAction = basePlan.path.length
      ? actionBetween(observation.agent, basePlan.path[0])
      : fallbackVisibleAction(observation, context, this.seed, visibleBlocked);
    const forecast = this.lastForecast;
    const candidates = this.scoreCandidateActions(
      observation,
      context,
      visibleBlocked,
      forecast,
    );
    const baseCandidate = candidates.find((candidate) => candidate.action === baseAction);
    const best = candidates.sort(compareCandidate)[0];
    const action = best?.action ?? baseAction;
    const predictionChanged = Boolean(
      best
      && action !== baseAction
      && baseCandidate
      && baseCandidate.risk > 0
      && best.score < baseCandidate.score,
    );

    this.lastPlan = best?.followUpPath ?? basePlan.path;
    this.lastPlanDestination = best?.destination ?? basePlan.destination;
    this.lastReason = predictionChanged
      ? `预测占用改变动作：${baseAction} → ${action}（风险 ${best.risk.toFixed(2)}）`
      : forecast.length
        ? `短期预测未改变首选动作，执行 ${action}（风险 ${(best?.risk ?? 0).toFixed(2)}）`
        : `模型样本不足，退回记忆规划并执行 ${action}`;
    if (predictionChanged) {
      this.agentEvents.push({
        type: "prediction-changed-action",
        step: context.step,
        message: this.lastReason,
        data: {
          fromAction: baseAction,
          toAction: action,
          forecast,
          baseRisk: baseCandidate.risk,
          chosenRisk: best.risk,
        },
      });
    }
    return action;
  }

  scoreCandidateActions(observation, context, visibleBlocked, forecast) {
    const actions = [
      ...DIRECTIONS.map((direction) => ({
        action: direction.id,
        next: {
          x: observation.agent.x + direction.dx,
          y: observation.agent.y + direction.dy,
        },
      })),
      { action: "wait", next: { ...observation.agent } },
    ];
    return actions
      .filter((candidate) => (
        isKnownFree(this.memory.grid, candidate.next.x, candidate.next.y)
        && !visibleBlocked.has(cellKey(candidate.next))
      ))
      .map((candidate) => {
        const followUp = planToGoalOrFrontier(
          this.memory.grid,
          candidate.next,
          context.target,
          visibleBlocked,
          this.seed + context.step + 1,
        );
        const path = [candidate.next, ...followUp.path];
        const risk = predictionRisk(path, forecast, context.step);
        return {
          ...candidate,
          followUpPath: followUp.path,
          destination: followUp.destination,
          pathLength: path.length,
          risk,
          score: path.length + risk * 6,
        };
      });
  }

  consumeEvents() {
    return this.agentEvents.splice(0, this.agentEvents.length);
  }

  snapshot(scenario) {
    const base = super.snapshot(scenario);
    const comparisons = this.comparisonHits + this.comparisonMisses;
    return {
      ...base,
      kind: this.kind,
      label: this.label,
      transitionModel: transitionSummary(this.transitions),
      forecasts: this.lastForecast.map((forecast) => ({ ...forecast })),
      lastForecast: this.lastForecast.map((forecast) => ({ ...forecast })),
      predictionSamples: comparisons,
      predictionAccuracy: comparisons ? this.comparisonHits / comparisons : null,
      comparisonHits: this.comparisonHits,
      comparisonMisses: this.comparisonMisses,
      modelUpdates: this.modelUpdates,
      lastComparison: this.lastComparison ? structuredCloneSafe(this.lastComparison) : null,
    };
  }
}

function predictionRisk(path, forecast, currentStep) {
  let risk = 0;
  for (let index = 0; index < path.length && index < 4; index += 1) {
    const arrivalStep = currentStep + index + 1;
    const prediction = forecast.find((entry) => entry.step === arrivalStep);
    if (!prediction || prediction.x !== path[index].x || prediction.y !== path[index].y) {
      continue;
    }
    risk += prediction.confidence * 4 + (prediction.confidence >= 0.67 ? 12 : 0);
  }
  return risk;
}

function compareCandidate(a, b) {
  return a.score - b.score
    || a.risk - b.risk
    || a.pathLength - b.pathLength
    || a.action.localeCompare(b.action);
}

function fallbackVisibleAction(observation, context, seed, blocked) {
  const ranked = legalVisibleActions(
    observation,
    context.target,
    seed,
    context.step,
    blocked,
  );
  return ranked.find((candidate) => candidate.passable)?.action ?? "wait";
}

function cellKey(cell) {
  return `${cell.x},${cell.y}`;
}

function transitionSummary(transitions) {
  return [...transitions.entries()]
    .map(([from, counts]) => ({
      from,
      transitions: [...counts.entries()].map(([to, count]) => ({ to, count })),
    }))
    .sort((a, b) => a.from.localeCompare(b.from));
}

function structuredCloneSafe(value) {
  return JSON.parse(JSON.stringify(value));
}

export function validMemoryFrontierCount(agent, target) {
  if (!agent.memory) return 0;
  let count = 0;
  for (let y = 0; y < agent.memory.grid.length; y += 1) {
    for (let x = 0; x < agent.memory.grid[0].length; x += 1) {
      if (!isKnownFree(agent.memory.grid, x, y)) continue;
      if (manhattan({ x, y }, target) >= 0 && hasUnknownNeighbor(agent.memory.grid, x, y)) {
        count += 1;
      }
    }
  }
  return count;
}

function hasUnknownNeighbor(grid, x, y) {
  return DIRECTIONS.some(({ dx, dy }) => {
    const nx = x + dx;
    const ny = y + dy;
    return ny >= 0 && ny < grid.length && nx >= 0 && nx < grid[0].length && grid[ny][nx] === 0;
  });
}
