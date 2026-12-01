export function hashString(value) {
  let hash = 2166136261;
  for (const character of String(value)) {
    hash ^= character.codePointAt(0);
    hash = Math.imul(hash, 16777619);
  }
  return hash >>> 0;
}

export function stableRank(seed, step, label) {
  return hashString(`${seed}:${step}:${label}`);
}

export function pickStable(items, seed, step, label = "") {
  if (!items.length) return undefined;
  return [...items].sort((a, b) => {
    const rankA = stableRank(seed, step, `${label}:${String(a)}`);
    const rankB = stableRank(seed, step, `${label}:${String(b)}`);
    return rankA - rankB || String(a).localeCompare(String(b));
  })[0];
}
