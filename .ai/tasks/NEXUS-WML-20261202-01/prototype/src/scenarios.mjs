const MAPS = {
  "hidden-detour": {
    id: "hidden-detour",
    name: "A · 隐藏墙体",
    question: "记忆能否把一次绕行变成可重复使用的地图？",
    map: [
      "################",
      "#S....#.......G#",
      "#.....#..#.....#",
      "#..#####.#####.#",
      "#.....#..#.....#",
      "#.....#..#.....#",
      "#.....####.....#",
      "#..............#",
      "#####.##.#.....#",
      "#......#.#.....#",
      "#..............#",
      "################",
    ],
    patrol: makeHorizontalPatrol(2, 13, 7),
  },
  "crossing-gate": {
    id: "crossing-gate",
    name: "B · 通道穿越",
    question: "局部看见障碍后，短期预测能否改变穿越通道的时机？",
    map: [
      "################",
      "#S.............#",
      "#.###########..#",
      "#.###########..#",
      "#.###########..#",
      "#.............G#",
      "#.###########..#",
      "#.###########..#",
      "#.###########..#",
      "#..............#",
      "#..............#",
      "################",
    ],
    patrol: makeHorizontalPatrol(4, 11, 5),
  },
  "risk-choice": {
    id: "risk-choice",
    name: "C · 风险路线",
    question: "学习到的占位规律，能否让 Agent 避开高风险捷径？",
    map: [
      "################",
      "#.............G#",
      "#..##.....##...#",
      "#..##.....##...#",
      "#..............#",
      "#..##.....##...#",
      "#..##.....##...#",
      "#..............#",
      "#..##.....##...#",
      "#..##.....##...#",
      "#S.............#",
      "################",
    ],
    patrol: makeHorizontalPatrol(4, 11, 4),
  },
  "prediction-junction": {
    id: "prediction-junction",
    name: "D · 预测岔口",
    question: "连续看见障碍后，学到的转移能否在岔口改变路线？",
    map: [
      "################",
      "#..............#",
      "#..............#",
      "#..............#",
      "#..............#",
      "#S............G#",
      "#..............#",
      "#..............#",
      "#..............#",
      "#..............#",
      "#..............#",
      "################",
    ],
    patrol: makeHorizontalPatrol(4, 11, 5),
  },
};

function makeHorizontalPatrol(startX, endX, y) {
  const outbound = [];
  const inbound = [];
  for (let x = startX; x <= endX; x += 1) outbound.push({ x, y });
  for (let x = endX; x >= startX; x -= 1) inbound.push({ x, y });
  return [...outbound, ...inbound];
}

export const SCENARIO_IDS = Object.freeze(Object.keys(MAPS));

export function getScenario(id) {
  const source = MAPS[id];
  if (!source) throw new Error(`Unknown scenario: ${id}`);
  const map = source.map.map((row) => [...row]);
  const start = findMarker(map, "S");
  const goal = findMarker(map, "G");
  map[start.y][start.x] = ".";
  map[goal.y][goal.x] = ".";
  return {
    ...source,
    map,
    start,
    goal,
    patrol: source.patrol.map((cell) => ({ ...cell })),
    width: map[0].length,
    height: map.length,
  };
}

export function listScenarios() {
  return SCENARIO_IDS.map((id) => {
    const scenario = getScenario(id);
    return {
      id: scenario.id,
      name: scenario.name,
      question: scenario.question,
      width: scenario.width,
      height: scenario.height,
      start: scenario.start,
      goal: scenario.goal,
    };
  });
}

function findMarker(map, marker) {
  for (let y = 0; y < map.length; y += 1) {
    const x = map[y].indexOf(marker);
    if (x !== -1) return { x, y };
  }
  throw new Error(`Marker ${marker} not found`);
}

export function isWalkable(scenario, x, y) {
  return y >= 0
    && y < scenario.height
    && x >= 0
    && x < scenario.width
    && scenario.map[y][x] !== "#";
}

export function shortestPathLength(scenario, start = scenario.start, goal = scenario.goal) {
  const queue = [{ ...start, distance: 0 }];
  const seen = new Set([`${start.x},${start.y}`]);
  for (let index = 0; index < queue.length; index += 1) {
    const cell = queue[index];
    if (cell.x === goal.x && cell.y === goal.y) return cell.distance;
    for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1]]) {
      const x = cell.x + dx;
      const y = cell.y + dy;
      const key = `${x},${y}`;
      if (!seen.has(key) && isWalkable(scenario, x, y)) {
        seen.add(key);
        queue.push({ x, y, distance: cell.distance + 1 });
      }
    }
  }
  return null;
}
