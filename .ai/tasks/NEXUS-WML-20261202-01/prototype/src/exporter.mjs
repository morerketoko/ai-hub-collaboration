import { summarizeSession } from "./simulation.mjs";

export function buildJsonExport(session, batch = null, hypothesis = "") {
  return {
    schema: "nexus-world-model-lab/v1",
    boundary: "Teaching toy model; not a neural world model or a general intelligence benchmark.",
    hypothesis: String(hypothesis ?? ""),
    episode: {
      summary: summarizeSession(session),
      scenario: {
        id: session.world.scenario.id,
        name: session.world.scenario.name,
        width: session.world.scenario.width,
        height: session.world.scenario.height,
      },
      terminalReason: session.world.terminationReason,
      events: session.events,
    },
    batch: batch ? sanitizeBatch(batch) : null,
  };
}

export function exportJson(session, batch = null, hypothesis = "") {
  return JSON.stringify(buildJsonExport(session, batch, hypothesis), null, 2);
}

export function exportCsv(batch) {
  const columns = [
    "scenario",
    "seed",
    "agent",
    "status",
    "steps",
    "success",
    "collision",
    "timeout",
    "coverage",
    "prediction_samples",
    "prediction_accuracy",
    "model_updates",
  ];
  const rows = batch.episodes.map((episode) => [
    episode.scenarioId,
    episode.seed,
    episode.agentKind,
    episode.status,
    episode.result.steps,
    episode.result.success,
    episode.result.collision,
    episode.result.timeout,
    round(episode.result.coverage),
    episode.result.predictionSamples ?? "",
    episode.result.predictionAccuracy == null ? "" : round(episode.result.predictionAccuracy),
    episode.result.modelUpdates,
  ]);
  return [columns, ...rows].map((row) => row.map(csvEscape).join(",")).join("\r\n");
}

export function parseCsv(csv) {
  const rows = [];
  let row = [];
  let field = "";
  let quoted = false;
  for (let index = 0; index < csv.length; index += 1) {
    const character = csv[index];
    if (quoted) {
      if (character === '"' && csv[index + 1] === '"') {
        field += '"';
        index += 1;
      } else if (character === '"') {
        quoted = false;
      } else {
        field += character;
      }
    } else if (character === '"') {
      quoted = true;
    } else if (character === ",") {
      row.push(field);
      field = "";
    } else if (character === "\r" && csv[index + 1] === "\n") {
      row.push(field);
      rows.push(row);
      row = [];
      field = "";
      index += 1;
    } else {
      field += character;
    }
  }
  if (field || row.length) {
    row.push(field);
    rows.push(row);
  }
  return rows;
}

function sanitizeBatch(batch) {
  return {
    scenarioIds: batch.scenarioIds,
    seeds: batch.seeds,
    agentKinds: batch.agentKinds,
    episodes: batch.episodes,
    summaries: batch.summaries,
  };
}

function csvEscape(value) {
  const text = String(value ?? "");
  return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function round(value) {
  return Number(Number(value).toFixed(4));
}
