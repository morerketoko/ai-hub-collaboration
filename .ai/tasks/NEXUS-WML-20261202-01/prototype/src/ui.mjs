import { listScenarios } from "./scenarios.mjs";
import { visibleObstacleCells } from "./observation.mjs";
import { FREE, WALL, temporaryObservationMap } from "./memory.mjs";
import {
  AGENT_KINDS,
  advanceSimulation,
  createSimulation,
  runBatch,
  summarizeSession,
} from "./simulation.mjs";
import { exportCsv, exportJson } from "./exporter.mjs";

const BASE_WIDTH = 768;
const BASE_HEIGHT = 576;
const CELL_SIZE = 48;
const scenarios = listScenarios();

const elements = {
  scenarioSelect: document.querySelector("#scenarioSelect"),
  seedInput: document.querySelector("#seedInput"),
  agentSelect: document.querySelector("#agentSelect"),
  stepButton: document.querySelector("#stepButton"),
  playButton: document.querySelector("#playButton"),
  resetButton: document.querySelector("#resetButton"),
  speedInput: document.querySelector("#speedInput"),
  speedOutput: document.querySelector("#speedOutput"),
  observerToggle: document.querySelector("#observerToggle"),
  batchButton: document.querySelector("#batchButton"),
  jsonButton: document.querySelector("#jsonButton"),
  csvButton: document.querySelector("#csvButton"),
  scenarioQuestion: document.querySelector("#scenarioQuestion"),
  statusBadge: document.querySelector("#statusBadge"),
  viewModeBadge: document.querySelector("#viewModeBadge"),
  canvas: document.querySelector("#worldCanvas"),
  metricSteps: document.querySelector("#metricSteps"),
  metricLimit: document.querySelector("#metricLimit"),
  metricCoverage: document.querySelector("#metricCoverage"),
  metricSamples: document.querySelector("#metricSamples"),
  metricUpdates: document.querySelector("#metricUpdates"),
  metricAccuracy: document.querySelector("#metricAccuracy"),
  eventCount: document.querySelector("#eventCount"),
  eventBody: document.querySelector("#eventBody"),
  batchCount: document.querySelector("#batchCount"),
  batchBody: document.querySelector("#batchBody"),
  agentCoordinate: document.querySelector("#agentCoordinate"),
  observationGrid: document.querySelector("#observationGrid"),
  agentKindBadge: document.querySelector("#agentKindBadge"),
  agentReason: document.querySelector("#agentReason"),
  memoryProgress: document.querySelector("#memoryProgress"),
  memoryProgressValue: document.querySelector("#memoryProgressValue"),
  planSummary: document.querySelector("#planSummary"),
  planDestination: document.querySelector("#planDestination"),
  transitionCount: document.querySelector("#transitionCount"),
  forecastBadge: document.querySelector("#forecastBadge"),
  forecastList: document.querySelector("#forecastList"),
  lastComparison: document.querySelector("#lastComparison"),
  hypothesisInput: document.querySelector("#hypothesisInput"),
  liveStatus: document.querySelector("#liveStatus"),
};

let session;
let batch = null;
let timer = null;
let context = null;

initialize();

function initialize() {
  for (const scenario of scenarios) {
    const option = document.createElement("option");
    option.value = scenario.id;
    option.textContent = scenario.name;
    elements.scenarioSelect.append(option);
  }
  elements.scenarioSelect.value = "hidden-detour";
  elements.stepButton.setAttribute("aria-keyshortcuts", "S");
  elements.playButton.setAttribute("aria-keyshortcuts", "Space");
  elements.resetButton.setAttribute("aria-keyshortcuts", "R");
  elements.batchButton.setAttribute("aria-keyshortcuts", "B");
  resetSession();

  elements.scenarioSelect.addEventListener("change", resetSession);
  elements.seedInput.addEventListener("change", resetSession);
  elements.agentSelect.addEventListener("change", resetSession);
  elements.resetButton.addEventListener("click", resetSession);
  elements.stepButton.addEventListener("click", stepOnce);
  elements.playButton.addEventListener("click", togglePlayback);
  elements.batchButton.addEventListener("click", runComparison);
  elements.jsonButton.addEventListener("click", () => downloadJson());
  elements.csvButton.addEventListener("click", () => downloadCsv());
  elements.speedInput.addEventListener("input", () => {
    elements.speedOutput.value = `${elements.speedInput.value} ms`;
  });
  elements.observerToggle.addEventListener("change", render);
  window.addEventListener("resize", renderCanvas);
  document.addEventListener("keydown", handleKeyboard);
  elements.csvButton.disabled = true;
}

function resetSession() {
  stopTimer();
  const scenarioId = elements.scenarioSelect.value || scenarios[0].id;
  const seed = readSeed();
  const agentKind = elements.agentSelect.value;
  session = createSimulation(scenarioId, seed, agentKind);
  context = {
    scenario: session.world.scenario,
    seed,
    agentKind,
  };
  batch = null;
  elements.csvButton.disabled = true;
  elements.liveStatus.textContent = `${context.scenario.name} / seed ${seed} / ${agentKind} 已重置。`;
  render();
}

function stepOnce() {
  if (session.world.status !== "running") {
    elements.liveStatus.textContent = "当前回合已结束；请重置或切换参数。";
    return;
  }
  advanceSimulation(session);
  if (session.world.status !== "running") stopTimer();
  render();
}

function togglePlayback() {
  if (timer) {
    stopTimer();
    render();
    return;
  }
  if (session.world.status !== "running") resetSession();
  scheduleNextTick();
  elements.playButton.textContent = "暂停";
  elements.playButton.classList.add("primary");
  elements.liveStatus.textContent = "自动播放中。";
}

function scheduleNextTick() {
  stopTimer(false);
  timer = window.setTimeout(() => {
    if (session.world.status !== "running") {
      stopTimer();
      render();
      return;
    }
    advanceSimulation(session);
    render();
    if (session.world.status === "running") scheduleNextTick();
    else stopTimer();
  }, Number(elements.speedInput.value));
}

function stopTimer(updateButton = true) {
  if (timer) {
    window.clearTimeout(timer);
    timer = null;
  }
  if (updateButton) {
    elements.playButton.textContent = "播放";
  }
}

function runComparison() {
  stopTimer();
  elements.batchButton.disabled = true;
  elements.liveStatus.textContent = "正在对三种 Agent 运行相同 seed 集。";
  const scenarioId = elements.scenarioSelect.value;
  const startSeed = readSeed();
  const seeds = Array.from({ length: 5 }, (_, index) => startSeed + index);
  batch = runBatch([scenarioId], seeds, AGENT_KINDS);
  elements.csvButton.disabled = false;
  elements.batchButton.disabled = false;
  elements.liveStatus.textContent = `批量完成：${scenarioId}，${seeds.length} 个 seed，共 ${batch.episodes.length} 回合。`;
  render();
}

function downloadJson() {
  const content = exportJson(session, batch, elements.hypothesisInput.value);
  download(
    content,
    `nexus-${session.world.scenario.id}-seed${session.world.seed}-${session.agentKind}.json`,
    "application/json",
  );
  elements.liveStatus.textContent = "JSON 已在本地生成。";
}

function downloadCsv() {
  if (!batch) {
    elements.liveStatus.textContent = "先生成批量对照，再导出 CSV。";
    return;
  }
  download(
    exportCsv(batch),
    `nexus-batch-${elements.scenarioSelect.value}-seed${readSeed()}.csv`,
    "text/csv",
  );
  elements.liveStatus.textContent = "CSV 已在本地生成。";
}

function download(content, filename, type) {
  const blob = new Blob([content], { type: `${type};charset=utf-8` });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download = filename;
  document.body.append(anchor);
  anchor.click();
  anchor.remove();
  window.setTimeout(() => URL.revokeObjectURL(url), 0);
}

function render() {
  if (!session) return;
  const snapshot = session.agent.snapshot(session.world.scenario);
  const summary = summarizeSession(session);
  renderControls();
  renderMetrics(summary, snapshot);
  renderCanvas(snapshot);
  renderObservation();
  renderAgentState(snapshot);
  renderForecast(snapshot);
  renderEvents();
  renderBatch();
}

function renderControls() {
  const running = session.world.status === "running";
  elements.stepButton.disabled = !running;
  elements.playButton.textContent = timer ? "暂停" : "播放";
  elements.statusBadge.dataset.status = session.world.status;
  elements.statusBadge.textContent = session.world.status.toUpperCase();
  elements.scenarioQuestion.textContent = session.world.scenario.question;
  elements.agentKindBadge.textContent = session.agentKind.toUpperCase();
  elements.viewModeBadge.dataset.observer = String(elements.observerToggle.checked);
  elements.viewModeBadge.textContent = elements.observerToggle.checked
    ? "OBSERVER TRUTH · 展示层"
    : "AGENT BELIEF";
}

function renderMetrics(summary, snapshot) {
  elements.metricSteps.textContent = String(summary.steps);
  elements.metricLimit.textContent = `上限 ${session.world.maxSteps}`;
  elements.metricCoverage.textContent = formatPercent(summary.coverage);
  elements.metricSamples.textContent = summary.predictionSamples == null
    ? "N/A"
    : String(summary.predictionSamples);
  elements.metricUpdates.textContent = `模型更新 ${snapshot.modelUpdates}`;
  elements.metricAccuracy.textContent = summary.predictionAccuracy == null
    ? "N/A"
    : formatPercent(summary.predictionAccuracy);
}

function renderCanvas(snapshot) {
  const canvas = elements.canvas;
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.round(BASE_WIDTH * dpr);
  canvas.height = Math.round(BASE_HEIGHT * dpr);
  const ctx = canvas.getContext("2d");
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.clearRect(0, 0, BASE_WIDTH, BASE_HEIGHT);

  const scenario = session.world.scenario;
  const observer = elements.observerToggle.checked;
  const beliefGrid = snapshot.memory
    ?? temporaryObservationMap(session.currentObservation, scenario.width, scenario.height);

  for (let y = 0; y < scenario.height; y += 1) {
    for (let x = 0; x < scenario.width; x += 1) {
      const left = x * CELL_SIZE;
      const top = y * CELL_SIZE;
      if (observer) {
        ctx.fillStyle = scenario.map[y][x] === "#" ? "#25312d" : "#d7e8df";
      } else if (beliefGrid[y][x] === WALL) {
        ctx.fillStyle = "#25312d";
      } else if (beliefGrid[y][x] === FREE) {
        ctx.fillStyle = "#d7e8df";
      } else {
        ctx.fillStyle = "#c8d0cb";
      }
      ctx.fillRect(left, top, CELL_SIZE, CELL_SIZE);

      if (!observer && snapshot.visits?.[y]?.[x] > 0) {
        ctx.fillStyle = `rgba(45, 107, 105, ${Math.min(0.22, snapshot.visits[y][x] * 0.035)})`;
        ctx.fillRect(left, top, CELL_SIZE, CELL_SIZE);
      }
    }
  }

  drawGrid(ctx, scenario.width, scenario.height);
  drawPlan(ctx, snapshot.lastPlan);
  drawForecasts(ctx, snapshot.forecasts);
  drawGoal(ctx, session.world.goal);
  drawAgent(ctx, session.world.agent);

  if (observer || visibleObstacleCells(session.currentObservation).length) {
    drawObstacle(ctx, session.world.obstacle);
  }
  drawAperture(ctx, session.world.agent);
  drawCornerLabels(ctx, snapshot);
}

function drawGrid(ctx, width, height) {
  ctx.strokeStyle = "rgba(23, 33, 30, 0.15)";
  ctx.lineWidth = 1;
  for (let x = 0; x <= width; x += 1) {
    ctx.beginPath();
    ctx.moveTo(x * CELL_SIZE + 0.5, 0);
    ctx.lineTo(x * CELL_SIZE + 0.5, height * CELL_SIZE);
    ctx.stroke();
  }
  for (let y = 0; y <= height; y += 1) {
    ctx.beginPath();
    ctx.moveTo(0, y * CELL_SIZE + 0.5);
    ctx.lineTo(width * CELL_SIZE, y * CELL_SIZE + 0.5);
    ctx.stroke();
  }
}

function drawPlan(ctx, path) {
  if (!path?.length) return;
  ctx.strokeStyle = "#2d6b69";
  ctx.lineWidth = 5;
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  ctx.beginPath();
  ctx.moveTo(center(session.world.agent).x, center(session.world.agent).y);
  for (const cell of path) {
    ctx.lineTo(center(cell).x, center(cell).y);
  }
  ctx.stroke();
  ctx.fillStyle = "#2d6b69";
  for (const cell of path.slice(0, -1)) {
    const point = center(cell);
    ctx.beginPath();
    ctx.arc(point.x, point.y, 4, 0, Math.PI * 2);
    ctx.fill();
  }
}

function drawForecasts(ctx, forecasts) {
  for (const forecast of forecasts ?? []) {
    const left = forecast.x * CELL_SIZE;
    const top = forecast.y * CELL_SIZE;
    ctx.fillStyle = `rgba(225, 88, 50, ${0.16 + forecast.confidence * 0.38})`;
    ctx.fillRect(left + 3, top + 3, CELL_SIZE - 6, CELL_SIZE - 6);
    ctx.strokeStyle = "#e15832";
    ctx.lineWidth = 2 + forecast.confidence * 2;
    ctx.strokeRect(left + 3, top + 3, CELL_SIZE - 6, CELL_SIZE - 6);
    ctx.fillStyle = "#fff7f2";
    ctx.font = "700 11px Cascadia Mono, Consolas, monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText(`T+${forecast.horizon}`, left + CELL_SIZE / 2, top + CELL_SIZE / 2);
  }
}

function drawGoal(ctx, goal) {
  const point = center(goal);
  ctx.fillStyle = "#2d6b69";
  ctx.beginPath();
  ctx.arc(point.x, point.y, 16, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "#f7fbf8";
  ctx.lineWidth = 2;
  ctx.stroke();
  ctx.fillStyle = "#f7fbf8";
  ctx.font = "700 14px Bahnschrift, Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText("G", point.x, point.y + 1);
}

function drawAgent(ctx, agent) {
  const point = center(agent);
  ctx.fillStyle = "#17211e";
  ctx.beginPath();
  ctx.arc(point.x, point.y, 15, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = "#f2f6f3";
  ctx.font = "700 12px Bahnschrift, Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText("A", point.x, point.y + 1);
}

function drawObstacle(ctx, obstacle) {
  const left = obstacle.x * CELL_SIZE;
  const top = obstacle.y * CELL_SIZE;
  ctx.fillStyle = "#e15832";
  ctx.beginPath();
  ctx.moveTo(left + 10, top + 12);
  ctx.lineTo(left + 38, top + 12);
  ctx.lineTo(left + 29, top + 35);
  ctx.lineTo(left + 19, top + 35);
  ctx.closePath();
  ctx.fill();
  ctx.fillStyle = "#fff8f4";
  ctx.font = "700 11px Bahnschrift, Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText("O", left + 24, top + 23);
}

function drawAperture(ctx, agent) {
  const left = (agent.x - 2) * CELL_SIZE;
  const top = (agent.y - 2) * CELL_SIZE;
  ctx.strokeStyle = "#f5f8f4";
  ctx.lineWidth = 4;
  ctx.setLineDash([9, 5]);
  ctx.strokeRect(left - 1, top - 1, CELL_SIZE * 5 + 2, CELL_SIZE * 5 + 2);
  ctx.setLineDash([]);
}

function drawCornerLabels(ctx, snapshot) {
  ctx.fillStyle = "rgba(23, 33, 30, 0.78)";
  ctx.font = "700 10px Cascadia Mono, Consolas, monospace";
  ctx.textAlign = "left";
  ctx.textBaseline = "top";
  ctx.fillText(
    `STEP ${String(session.world.step).padStart(2, "0")} / SEED ${session.world.seed}`,
    8,
    8,
  );
  ctx.textAlign = "right";
  ctx.fillText(
    String(snapshot.label ?? session.agentKind).toUpperCase(),
    BASE_WIDTH - 8,
    BASE_HEIGHT - 16,
  );
}

function center(cell) {
  return {
    x: cell.x * CELL_SIZE + CELL_SIZE / 2,
    y: cell.y * CELL_SIZE + CELL_SIZE / 2,
  };
}

function renderObservation() {
  const symbols = {
    unknown: "?",
    edge: "·",
    free: "·",
    wall: "#",
    goal: "G",
    self: "A",
    obstacle: "O",
  };
  elements.agentCoordinate.textContent = `x${session.world.agent.x} / y${session.world.agent.y}`;
  elements.observationGrid.replaceChildren();
  for (const cell of session.currentObservation.cells.flat()) {
    const item = document.createElement("span");
    item.className = "observation-cell";
    item.dataset.kind = cell.kind;
    item.setAttribute("role", "gridcell");
    item.textContent = symbols[cell.kind] ?? "?";
    item.title = `x${cell.x} / y${cell.y} · ${cell.kind}`;
    elements.observationGrid.append(item);
  }
}

function renderAgentState(snapshot) {
  elements.agentReason.textContent = snapshot.lastReason;
  const coverage = snapshot.coverage ?? 0;
  elements.memoryProgress.style.width = `${coverage * 100}%`;
  elements.memoryProgressValue.value = snapshot.coverage == null ? "N/A" : formatPercent(coverage);
  if (snapshot.lastPlan.length) {
    const first = snapshot.lastPlan[0];
    const last = snapshot.lastPlan.at(-1);
    elements.planSummary.textContent = `${first.x},${first.y} → ${last.x},${last.y} (${snapshot.lastPlan.length})`;
  } else {
    elements.planSummary.textContent = snapshot.kind === "reactive" ? "无持久计划" : "无";
  }
  elements.planDestination.textContent = snapshot.kind === "reactive"
    ? "即时动作"
    : (snapshot.lastPlan?.length ? "当前计划" : "—");
  const transitions = (snapshot.transitionModel ?? [])
    .flatMap((entry) => entry.transitions)
    .reduce((sum, entry) => sum + entry.count, 0);
  elements.transitionCount.textContent = snapshot.kind === "predictive"
    ? String(transitions)
    : "N/A";
}

function renderForecast(snapshot) {
  const forecasts = snapshot.forecasts ?? [];
  elements.forecastList.replaceChildren();
  elements.forecastBadge.textContent = forecasts.length ? `${forecasts.length} STEPS` : "UNKNOWN";
  if (!forecasts.length) {
    const item = document.createElement("li");
    item.className = "empty-forecast";
    item.textContent = snapshot.kind === "predictive"
      ? "样本不足：下一位置未知。"
      : "当前策略不做动态预测。";
    elements.forecastList.append(item);
  } else {
    for (const forecast of forecasts) {
      const item = document.createElement("li");
      const label = document.createElement("span");
      label.textContent = `T+${forecast.horizon} · ${forecast.x},${forecast.y}`;
      const track = document.createElement("span");
      track.className = "confidence-track";
      const fill = document.createElement("i");
      fill.style.width = `${forecast.confidence * 100}%`;
      track.append(fill);
      const confidence = document.createElement("output");
      confidence.textContent = formatPercent(forecast.confidence);
      item.append(label, track, confidence);
      elements.forecastList.append(item);
    }
  }

  const comparison = snapshot.lastComparison;
  elements.lastComparison.className = "comparison-box";
  if (!comparison) {
    elements.lastComparison.textContent = "预测误差：尚无可核对结果。";
  } else {
    elements.lastComparison.classList.add(comparison.hit ? "hit" : "miss");
    elements.lastComparison.textContent = comparison.hit
      ? `预测命中：T${comparison.step} 实际位置 ${comparison.actual.x},${comparison.actual.y}。`
      : `预测误差：预期 ${comparison.predicted.x},${comparison.predicted.y}，实际 ${comparison.actual.x},${comparison.actual.y}。`;
  }
}

function renderEvents() {
  elements.eventCount.textContent = `${session.events.length} EVENTS`;
  elements.eventBody.replaceChildren();
  const events = session.events.slice(-80);
  if (!events.length) {
    const row = document.createElement("tr");
    const cell = document.createElement("td");
    cell.colSpan = 3;
    cell.className = "empty-cell";
    cell.textContent = "尚无事件。";
    row.append(cell);
    elements.eventBody.append(row);
    return;
  }
  for (const event of events) {
    const row = document.createElement("tr");
    const step = document.createElement("td");
    const type = document.createElement("td");
    const message = document.createElement("td");
    step.textContent = String(event.step);
    type.textContent = event.type;
    message.textContent = event.message;
    row.append(step, type, message);
    elements.eventBody.append(row);
  }
}

function renderBatch() {
  if (!batch) {
    elements.batchCount.textContent = "未运行";
    elements.batchBody.innerHTML = '<tr><td colspan="7" class="empty-cell">运行批量对照后显示统计。</td></tr>';
    return;
  }
  elements.batchCount.textContent = `${batch.episodes.length} EPISODES`;
  elements.batchBody.replaceChildren();
  for (const summary of batch.summaries) {
    const row = document.createElement("tr");
    appendCells(row, [
      summary.agentKind,
      String(summary.total),
      formatPercent(summary.successRate),
      formatPercent(summary.collisionRate),
      summary.averageSteps == null ? "N/A" : summary.averageSteps.toFixed(1),
      summary.averageCoverage == null ? "N/A" : formatPercent(summary.averageCoverage),
      summary.predictionAccuracy == null ? "N/A" : formatPercent(summary.predictionAccuracy),
    ]);
    elements.batchBody.append(row);
  }
}

function appendCells(row, values) {
  for (const value of values) {
    const cell = document.createElement("td");
    cell.textContent = value;
    row.append(cell);
  }
}

function handleKeyboard(event) {
  const tag = event.target.tagName;
  if (["INPUT", "SELECT", "TEXTAREA", "BUTTON"].includes(tag)) return;
  if (event.code === "Space") {
    event.preventDefault();
    togglePlayback();
  } else if (event.key.toLowerCase() === "s") {
    stepOnce();
  } else if (event.key.toLowerCase() === "r") {
    resetSession();
  } else if (event.key.toLowerCase() === "b") {
    runComparison();
  }
}

function readSeed() {
  const parsed = Number.parseInt(elements.seedInput.value, 10);
  const safe = Number.isFinite(parsed) ? Math.max(0, Math.min(2147483647, parsed)) : 0;
  elements.seedInput.value = String(safe);
  return safe;
}

function formatPercent(value) {
  return `${Math.round(Number(value) * 100)}%`;
}
