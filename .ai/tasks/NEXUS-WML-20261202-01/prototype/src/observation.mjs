import { OBSERVATION_RADIUS } from "./world.mjs";

export function observeWorld(world, radius = OBSERVATION_RADIUS) {
  const cells = [];
  const diameter = radius * 2 + 1;
  for (let dy = -radius; dy <= radius; dy += 1) {
    const row = [];
    for (let dx = -radius; dx <= radius; dx += 1) {
      const x = world.agent.x + dx;
      const y = world.agent.y + dy;
      let kind = "unknown";
      if (x < 0 || y < 0 || x >= world.scenario.width || y >= world.scenario.height) {
        kind = "edge";
      } else if (!insideView(dx, dy, radius)) {
        kind = "unknown";
      } else if (x === world.agent.x && y === world.agent.y) {
        kind = "self";
      } else if (x === world.obstacle.x && y === world.obstacle.y) {
        kind = "obstacle";
      } else if (x === world.goal.x && y === world.goal.y) {
        kind = "goal";
      } else if (world.scenario.map[y][x] === "#") {
        kind = "wall";
      } else {
        kind = "free";
      }
      row.push({ x, y, dx, dy, kind });
    }
    cells.push(row);
  }
  return {
    step: world.step,
    agent: { ...world.agent },
    radius,
    diameter,
    cells,
  };
}

function insideView(dx, dy, radius) {
  return Math.abs(dx) <= radius && Math.abs(dy) <= radius;
}

export function visibleObstacle(observation) {
  for (const row of observation.cells) {
    for (const cell of row) {
      if (cell.kind === "obstacle") return { x: cell.x, y: cell.y };
    }
  }
  return null;
}

export function visibleObstacleCells(observation) {
  return observation.cells.flat().filter((cell) => cell.kind === "obstacle");
}
