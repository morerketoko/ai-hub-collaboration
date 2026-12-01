import { FREE } from "./memory.mjs";
import { hashString } from "./rng.mjs";

export const DIRECTIONS = Object.freeze([
  { id: "up", dx: 0, dy: -1 },
  { id: "right", dx: 1, dy: 0 },
  { id: "down", dx: 0, dy: 1 },
  { id: "left", dx: -1, dy: 0 },
]);

export function isKnownFree(grid, x, y) {
  return y >= 0 && y < grid.length && x >= 0 && x < grid[0].length && grid[y][x] === FREE;
}

export function planShortestPath(grid, start, target, blocked = new Set()) {
  if (!isKnownFree(grid, target.x, target.y) || blocked.has(`${target.x},${target.y}`)) return [];
  const queue = [{ ...start, path: [] }];
  const seen = new Set([`${start.x},${start.y}`]);
  for (let index = 0; index < queue.length; index += 1) {
    const current = queue[index];
    if (current.x === target.x && current.y === target.y) return current.path;
    for (const direction of DIRECTIONS) {
      const x = current.x + direction.dx;
      const y = current.y + direction.dy;
      const key = `${x},${y}`;
      if (seen.has(key) || blocked.has(key) || !isKnownFree(grid, x, y)) continue;
      seen.add(key);
      queue.push({ x, y, path: [...current.path, { x, y }] });
    }
  }
  return [];
}

export function planToGoalOrFrontier(grid, start, target, blocked = new Set(), tieSeed = 0) {
  if (
    start.x === target.x
    && start.y === target.y
    && isKnownFree(grid, target.x, target.y)
    && !blocked.has(`${target.x},${target.y}`)
  ) {
    return { path: [], destination: "goal", destinationCell: { ...target } };
  }
  if (isKnownFree(grid, target.x, target.y) && !blocked.has(`${target.x},${target.y}`)) {
    const goalPath = planShortestPath(grid, start, target, blocked);
    if (goalPath.length) return { path: goalPath, destination: "goal", destinationCell: target };
  }

  const candidates = reachableFrontiers(grid, start, blocked);
  if (!candidates.length) return { path: [], destination: "none", destinationCell: null };
  const ranked = candidates.sort((a, b) => {
    const distanceA = manhattan(a.cell, target);
    const distanceB = manhattan(b.cell, target);
    const rankA = hashString(`${tieSeed}:${a.cell.x},${a.cell.y}:frontier`);
    const rankB = hashString(`${tieSeed}:${b.cell.x},${b.cell.y}:frontier`);
    return distanceA - distanceB || rankA - rankB || a.path.length - b.path.length;
  });
  return {
    path: ranked[0].path,
    destination: "frontier",
    destinationCell: ranked[0].cell,
  };
}

export function reachableFrontiers(grid, start, blocked = new Set()) {
  const queue = [{ ...start, path: [] }];
  const seen = new Set([`${start.x},${start.y}`]);
  const candidates = [];
  for (let index = 0; index < queue.length; index += 1) {
    const current = queue[index];
    for (const direction of DIRECTIONS) {
      const x = current.x + direction.dx;
      const y = current.y + direction.dy;
      if (y < 0 || y >= grid.length || x < 0 || x >= grid[0].length) continue;
      if (grid[y][x] !== 0) continue;
      candidates.push({ cell: { x: current.x, y: current.y }, path: current.path });
      break;
    }
    for (const direction of DIRECTIONS) {
      const x = current.x + direction.dx;
      const y = current.y + direction.dy;
      const key = `${x},${y}`;
      if (seen.has(key) || blocked.has(key) || !isKnownFree(grid, x, y)) continue;
      seen.add(key);
      queue.push({ x, y, path: [...current.path, { x, y }] });
    }
  }
  const deduped = new Map();
  for (const candidate of candidates) {
    const key = `${candidate.cell.x},${candidate.cell.y}`;
    if (!deduped.has(key)) deduped.set(key, candidate);
  }
  return [...deduped.values()];
}

export function manhattan(a, b) {
  return Math.abs(a.x - b.x) + Math.abs(a.y - b.y);
}

export function legalVisibleActions(observation, target, seed, step, visibleBlocked = new Set()) {
  const candidates = DIRECTIONS.map((direction) => {
    const next = {
      x: observation.agent.x + direction.dx,
      y: observation.agent.y + direction.dy,
    };
    const cell = observation.cells.flat().find((item) => item.x === next.x && item.y === next.y);
    const passable = cell
      && !["wall", "obstacle", "edge"].includes(cell.kind)
      && !visibleBlocked.has(`${next.x},${next.y}`);
    return {
      action: direction.id,
      next,
      passable,
      distance: manhattan(next, target),
      rank: hashString(`${seed}:${step}:${direction.id}:${target.x},${target.y}`),
    };
  });
  return candidates.sort((a, b) => Number(b.passable) - Number(a.passable)
    || a.distance - b.distance
    || a.rank - b.rank
    || a.action.localeCompare(b.action));
}
