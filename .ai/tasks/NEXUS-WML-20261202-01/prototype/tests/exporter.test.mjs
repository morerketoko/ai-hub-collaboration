import test from "node:test";
import assert from "node:assert/strict";

import { createSimulation, runBatch, runEpisode, summarizeAgentEpisodes } from "../src/simulation.mjs";
import { exportCsv, exportJson, parseCsv } from "../src/exporter.mjs";

test("T-14 metric boundaries stay internally consistent", () => {
  const batch = runBatch(["crossing-gate"], [0], ["reactive", "memory", "predictive"]);
  for (const summary of batch.summaries) {
    assert.equal(summary.success + summary.collision + summary.timeout, summary.total);
    if (summary.predictionSamples === 0) assert.equal(summary.predictionAccuracy, null);
  }
  const reactive = summarizeAgentEpisodes("reactive", batch.episodes);
  assert.equal(reactive.predictionAccuracy, null);
});

test("T-15 JSON parses and CSV row/column counts match batch", () => {
  const session = createSimulation("risk-choice", 2, "predictive");
  const batch = runBatch(["risk-choice"], [2, 3], ["reactive", "memory", "predictive"]);
  const json = JSON.parse(exportJson(session, batch, "测试假设, with comma"));
  assert.equal(json.schema, "nexus-world-model-lab/v1");
  assert.equal(json.batch.episodes.length, 6);
  assert.equal(json.episode.summary.seed, 2);

  const csv = exportCsv(batch);
  const rows = parseCsv(csv);
  assert.equal(rows.length, 7);
  assert.equal(rows[0].length, 12);
  assert.ok(rows.slice(1).every((row) => row.length === 12));
});

test("finished episode reports one terminal status", () => {
  const session = runEpisode("crossing-gate", 0, "memory");
  assert.ok(["success", "collision", "timeout"].includes(session.world.status));
  assert.ok(session.world.step > 0);
});
