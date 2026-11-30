#!/usr/bin/env node
// mcp_cli.mjs — 最小 MCP STDIO 客户端（用于 mcpfabric-mcp-server 的本机验证）
// 通用工具：不包含任何 token、用户名、世界名或私有路径。
//
// 用法:
//   node mcp_cli.mjs list                      列出工具
//   node mcp_cli.mjs call <toolName> ['{"k":"v"}']   调用工具
//
// 环境变量:
//   MCP_SERVER_CMD   服务端启动命令（默认 npx.cmd）
//   MCP_SERVER_ARGS  服务端参数（默认 -y mcpfabric-mcp-server@1.0.3）
//   MCPFABRIC_TOOLSETS  工具组（默认 play）
//   MCP_CALL_TIMEOUT_MS 单次调用超时（默认 20000）

import { spawn } from "node:child_process";

const cmd = process.env.MCP_SERVER_CMD || "npx.cmd";
const argStr = process.env.MCP_SERVER_ARGS || "-y mcpfabric-mcp-server@1.0.3";
const args = argStr.match(/(?:[^\s"]+|"[^"]*")+/g).map((s) => s.replace(/^"|"$/g, ""));
const timeoutMs = Number(process.env.MCP_CALL_TIMEOUT_MS || 20000);

// Windows 上 spawn *.cmd 必须走 shell（Node 22 的 CVE 缓解要求显式 shell:true）
const cmdline =
  `"${cmd}" ` + args.map((a) => (/[\s&^()]/.test(a) ? `"${a}"` : a)).join(" ");
const child = spawn(cmdline, {
  env: { ...process.env, MCPFABRIC_TOOLSETS: process.env.MCPFABRIC_TOOLSETS || "play" },
  stdio: ["pipe", "pipe", "pipe"],
  windowsHide: true,
  shell: true,
});

let buf = "";
const pending = new Map();
let nextId = 1;

child.stdout.on("data", (d) => {
  buf += d.toString("utf8");
  let idx;
  while ((idx = buf.indexOf("\n")) >= 0) {
    const line = buf.slice(0, idx).trim();
    buf = buf.slice(idx + 1);
    if (!line) continue;
    let msg;
    try { msg = JSON.parse(line); } catch { continue; }
    if (msg.id !== undefined && pending.has(msg.id)) {
      const { resolve, reject, timer } = pending.get(msg.id);
      clearTimeout(timer);
      pending.delete(msg.id);
      msg.error ? reject(new Error(JSON.stringify(msg.error))) : resolve(msg.result);
    }
  }
});

let stderrTail = "";
child.stderr.on("data", (d) => { stderrTail = (stderrTail + d.toString("utf8")).slice(-2000); });
child.on("exit", (code) => {
  for (const [, p] of pending) { clearTimeout(p.timer); p.reject(new Error(`server exited ${code}; stderr tail: ${stderrTail}`)); }
});

function rpc(method, params, isNotification = false) {
  return new Promise((resolve, reject) => {
    const id = isNotification ? undefined : nextId++;
    const msg = { jsonrpc: "2.0", method, ...(params !== undefined ? { params } : {}), ...(id !== undefined ? { id } : {}) };
    child.stdin.write(JSON.stringify(msg) + "\n");
    if (isNotification) return resolve(undefined);
    const timer = setTimeout(() => {
      pending.delete(id);
      reject(new Error(`timeout after ${timeoutMs}ms calling ${method}`));
    }, timeoutMs);
    pending.set(id, { resolve, reject, timer });
  });
}

function sanitize(v) {
  const s = typeof v === "string" ? v : JSON.stringify(v);
  return s.replace(/([A-Fa-f0-9]{32,})/g, "<REDACTED-HEX>")
          .replace(/([A-Za-z0-9_\-]{24,})/g, (m) => (/[A-Za-z]/.test(m) && /\d/.test(m) ? "<REDACTED-ID>" : m));
}

async function main() {
  const [mode, toolName, toolArgsJson] = process.argv.slice(2);
  await rpc("initialize", {
    protocolVersion: "2024-11-05",
    capabilities: {},
    clientInfo: { name: "aihub-mcp-cli", version: "0.1.0" },
  });
  await rpc("notifications/initialized", undefined, true);

  if (mode === "list") {
    const res = await rpc("tools/list", {});
    const tools = (res.tools || []).map((t) => `${t.name}${t.description ? " — " + t.description.slice(0, 120) : ""}`);
    console.log(`TOOLS ${tools.length}`);
    for (const t of tools) console.log("  " + t);
  } else if (mode === "schema" && toolName) {
    const res = await rpc("tools/list", {});
    const t = (res.tools || []).find((x) => x.name === toolName);
    console.log(t ? JSON.stringify(t.inputSchema) : `tool ${toolName} not found`);
  } else if (mode === "call" && toolName) {
    const args = toolArgsJson ? JSON.parse(toolArgsJson) : {};
    const res = await rpc("tools/call", { name: toolName, arguments: args });
    console.log(sanitize(res));
  } else {
    console.error("usage: node mcp_cli.mjs list | call <toolName> ['json-args']");
    process.exitCode = 2;
  }
  child.kill();
}

main().catch((e) => {
  console.error("ERROR: " + e.message.slice(0, 800));
  child.kill();
  process.exitCode = 1;
});
