export const UNKNOWN = 0;
export const FREE = 1;
export const WALL = 2;

export function createMemoryGrid(width, height) {
  return Array.from({ length: height }, () => Array(width).fill(UNKNOWN));
}

export function createAgentMemory(width, height) {
  return {
    grid: createMemoryGrid(width, height),
    visits: createMemoryGrid(width, height),
    observedCells: new Set(),
  };
}

export function updateMemory(memory, observation) {
  for (const row of observation.cells) {
    for (const cell of row) {
      if (!isMappable(cell)) continue;
      const previous = memory.grid[cell.y][cell.x];
      if (cell.kind === "wall") {
        memory.grid[cell.y][cell.x] = WALL;
      } else {
        memory.grid[cell.y][cell.x] = FREE;
        memory.visits[cell.y][cell.x] += 1;
      }
      memory.observedCells.add(`${cell.x},${cell.y}`);
      if (previous === UNKNOWN && cell.kind !== "wall") {
        memory.visits[cell.y][cell.x] = Math.max(1, memory.visits[cell.y][cell.x]);
      }
    }
  }
  return memory;
}

function isMappable(cell) {
  return cell.x >= 0
    && cell.y >= 0
    && ["self", "free", "goal", "obstacle", "wall"].includes(cell.kind);
}

export function observedCoverage(memory, scenario) {
  let observed = 0;
  let walkable = 0;
  for (let y = 0; y < scenario.height; y += 1) {
    for (let x = 0; x < scenario.width; x += 1) {
      if (scenario.map[y][x] === "#") continue;
      walkable += 1;
      if (memory.grid[y][x] === FREE) observed += 1;
    }
  }
  return walkable ? observed / walkable : 0;
}

export function cloneMemoryGrid(memory) {
  return memory.grid.map((row) => [...row]);
}

export function temporaryObservationMap(observation, width, height) {
  const grid = createMemoryGrid(width, height);
  for (const row of observation.cells) {
    for (const cell of row) {
      if (!isMappable(cell)) continue;
      grid[cell.y][cell.x] = cell.kind === "wall" ? WALL : FREE;
    }
  }
  return grid;
}
