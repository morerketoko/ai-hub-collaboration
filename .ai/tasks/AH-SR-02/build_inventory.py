# -*- coding: utf-8 -*-
"""AH-SR-02: 生成豆包端 Skills 只读盘点（公开脱敏）。
只读 SKILL.md 与既有 AI-Hub 注册表；不安装、不修改、不分发、不联网。
"""
import hashlib
import json
import pathlib
import re
from datetime import datetime, timezone, timedelta

TZ = timezone(timedelta(hours=8))
NOW = datetime.now(TZ).replace(microsecond=0).isoformat()

SKILL_ROOT = pathlib.Path(r"C:\Users\DIY\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.skills")
USER_ROOT = pathlib.Path(r"C:\Users\DIY\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills")
HUB = pathlib.Path(r"F:\AI-Hub")
HUB_REGISTRY = HUB / "skills" / "_registry.json"
OUT = pathlib.Path(r"F:\AI-Hub\collab\ai-hub-collaboration\.ai\tasks\AH-SR-02\skills-inventory.json")

PLUGINS = {"github-remote", "openapi-tools", "jianying-create", "qcc-legal", "doubao-map-moa", "tencent-meeting-cli"}

CATALOG_LISTED = {
    # 本会话系统目录显式列出的内置技能
    "browser-use-automation", "byted-mediakit-image", "byted-mediakit-shared", "byted-mediakit-video",
    "computer-use-automation", "doubao-creative-design", "doubao-creative-video", "doubao-cron-scheduler",
    "doubao-enterprise-search", "doubao-interpretation", "doubao-pc-optimizer", "doubao-record",
    "gift-card-redemption", "html", "lark-approval", "lark-base", "lark-calendar", "lark-contact",
    "lark-doc", "lark-drive", "lark-im", "lark-mail", "lark-markdown", "lark-meeting",
    "lark-meeting-realtime", "lark-okr", "lark-openapi-explorer", "lark-task", "lark-whiteboard",
    "lark-wiki", "lark-workflow-standup-report", "pdf", "ppt", "seedance-25", "seedream-55", "sheet",
    "skill-creator-for-work", "word",
    # 用户技能
    "data-storyteller", "doubao-book-writer", "doubao-official-doc", "ebook-to-obsidian",
    "excel-structured-analysis", "find-skills", "fitness-diet-planner", "frontend-design",
    "github-checkpoint-sync", "health-coach", "humanizer-zh", "jiaozimianshi-jiaoan",
    "job-modeling-and-selection-design", "json-canvas", "obsidian-bases", "obsidian-markdown",
    "pdf-processing", "podcast-ielts-critique", "presentation-change-control", "prompt-workflow-design",
    "textbook-annotation", "verified-image-ocr", "video-note-exporter", "video-to-srt",
    "word-document-processing",
    # 插件技能
    "github-remote", "openapi-tools", "jianying-create", "qcc-legal", "doubao-map-moa", "tencent-meeting-cli",
}

PATH_RE = re.compile(r"[A-Za-z]:\\[^\s，。；)）\"']*|/(?:Users|home)/[^\s，。；)）\"']*")


def sanitize(text: str, limit: int = 220) -> str:
    if not text:
        return ""
    text = PATH_RE.sub("<private-path>", text.replace("\n", " "))
    text = re.sub(r"\s+", " ", text).strip()
    return text[:limit]


def frontmatter(path: pathlib.Path):
    raw = path.read_text(encoding="utf-8", errors="replace")
    meta = {}
    if raw.startswith("---"):
        end = raw.find("\n---", 3)
        if end > 0:
            block = raw[3:end]
            for line in block.splitlines():
                m = re.match(r"^([A-Za-z_][\w-]*):\s*(.*)$", line)
                if m:
                    key, val = m.group(1), m.group(2).strip().strip('"').strip("'")
                    meta[key] = val
    if "description" not in meta:
        for line in raw.splitlines():
            s = line.strip()
            if s and not s.startswith("#") and not s.startswith("---"):
                meta["description"] = s
                break
    return meta, raw


def skill_md_hash(d: pathlib.Path) -> str:
    f = d / "SKILL.md"
    return hashlib.sha256(f.read_bytes()).hexdigest() if f.exists() else ""


def load_registry():
    if not HUB_REGISTRY.exists():
        return {}
    data = json.loads(HUB_REGISTRY.read_text(encoding="utf-8"))
    return {s.get("name"): s for s in data.get("skills", []) if s.get("name")}


def hub_copy_hash(name: str) -> str:
    for sub in ("shared", "adapted", "platform"):
        d = HUB / "skills" / sub / name
        if (d / "SKILL.md").exists():
            return hashlib.sha256((d / "SKILL.md").read_bytes()).hexdigest()
    return ""


def derive_trigger(desc: str) -> str:
    if not desc:
        return "UNKNOWN"
    for sent in re.split(r"(?<=[。；;.!?])", desc):
        st = sent.strip()
        if not st:
            continue
        low = st.lower()
        if low.startswith("use when"):
            return sanitize(desc[desc.lower().index("use when"):], 160)
        if st.startswith("当") or "时使用" in st:
            return sanitize(st, 160)
    return sanitize(desc.split("。")[0], 120)


OVERLAP_MAP = [
    {"a": "doubao.user.pdf-processing", "b": "doubao.builtin.pdf", "kind": "duplicate-capability",
     "note": "PDF 读取/创建/编辑能力重叠；保留各自入口，不自动合并"},
    {"a": "doubao.user.video-note-exporter", "b": "doubao.user.video-to-srt", "kind": "complementary",
     "note": "前者把字幕/纪要结构化入 Obsidian，后者只做语音转 SRT"},
    {"a": "doubao.user.jiaozimianshi-jiaoan", "b": "doubao.builtin.doubao-lesson-plan", "kind": "related",
     "note": "初中语文三题型备课 vs 通用教案生成，题型结构不同，保留补充关系"},
    {"a": "doubao.builtin.computer-use-automation", "b": "doubao.builtin.browser-use-automation", "kind": "related",
     "note": "桌面控制 vs 浏览器控制，执行面不同"},
    {"a": "doubao.user.github-checkpoint-sync", "b": "doubao.plugin.github-remote", "kind": "related",
     "note": "协议执行/检查点固化 vs GitHub 远端读写，职责不同"},
]


def collect():
    items = []
    roots = [
        (SKILL_ROOT, "builtin"),
        (USER_ROOT, "user"),
    ]
    for root, origin in roots:
        if not root.exists():
            continue
        for d in sorted(p for p in root.iterdir() if p.is_dir()):
            meta, raw = frontmatter(d / "SKILL.md") if (d / "SKILL.md").exists() else ({}, "")
            name = meta.get("name") or d.name
            origin_eff = "plugin" if d.name in PLUGINS else origin
            items.append({
                "id": f"doubao.{origin_eff}.{d.name}",
                "name": name,
                "dir": d.name,
                "origin": origin_eff,
                "description": sanitize(meta.get("description", "")),
                "version": sanitize(meta.get("version", "")) or "UNKNOWN",
                "hash_sha256": skill_md_hash(d),
                "files": sum(1 for p in d.rglob("*") if p.is_file()),
                "has_skill_md": (d / "SKILL.md").exists(),
            })
    return items


def main():
    reg = load_registry()
    items = collect()
    hashes = {}
    for it in items:
        hashes.setdefault(it["hash_sha256"], []).append(it["id"])

    out_items = []
    for it in items:
        r = reg.get(it["name"]) or {}
        canon = ""
        overlap = []
        if r.get("hub"):
            canon = f"ai-hub:{r['hub']}"
            hh = hub_copy_hash(it["name"])
            if hh and it["hash_sha256"]:
                overlap.append("same-content-as-hub" if hh == it["hash_sha256"] else "same-name-different-content-vs-hub")
            elif not hh:
                overlap.append("hub-copy-missing")
        elif r:
            canon = "private:pending-authorization"
            overlap.append("registry-entry-without-hub-copy")
        else:
            canon = f"doubao:{it['origin']}"

        if len(hashes.get(it["hash_sha256"], [])) > 1:
            overlap.append("shared-content-with:" + ",".join(x for x in hashes[it["hash_sha256"]] if x != it["id"]))

        listed = it["name"] in CATALOG_LISTED
        out_items.append({
            "id": it["id"],
            "name": it["name"],
            "description": it["description"] or "UNKNOWN",
            "executor": "doubao",
            "origin": it["origin"],
            "category": r.get("cat") or "unmapped",
            "trigger": derive_trigger(it["description"]) if listed else "UNKNOWN (not disclosed in this session)",
            "inputs": "UNKNOWN",
            "outputs": "UNKNOWN",
            "version": it["version"],
            "hash_sha256": it["hash_sha256"] or "MISSING",
            "dependencies": r.get("deps") or "UNKNOWN",
            "availability": "installed+listed" if listed else "installed_not_listed",
            "validation_level": "L0-declared (SKILL.md read; not executed in this task)",
            "validation_time": NOW,
            "evidence_ref": f".ai/evidence/AH-SR-02-validation.log#{it['id']}",
            "canonical_source_ref": canon,
            "overlap": overlap,
            "visibility": "catalog-listed" if listed else "installed-only",
            "file_count": it["files"],
            "has_skill_md": it["has_skill_md"],
        })

    by_origin = {}
    for it in out_items:
        by_origin[it["origin"]] = by_origin.get(it["origin"], 0) + 1
    listed_n = sum(1 for it in out_items if it["availability"] == "installed+listed")

    inv = {
        "schema_version": "ah-skills-inventory-v1",
        "task_id": "AH-SR-02",
        "generated_at": NOW,
        "executor": "doubao",
        "scope": "read-only inventory of skills installed on the doubao desktop runtime",
        "source_of_truth": "ai-hub:skills/_registry.json remains the single master registry; this file is a read-only projection, not a second source",
        "reuse": {
            "master_registry_ref": "ai-hub:skills/_registry.json",
            "sync_script_ref": "ai-hub:scripts/Sync-Skills.ps1 (dry-run default; not executed)",
            "history_reports": ["ai-hub:docs/phase1/SKILLS_COMPATIBILITY.md", "ai-hub:docs/collab/CAPABILITY_MATRIX.md"],
        },
        "counts": {
            "total": len(out_items),
            "by_origin": by_origin,
            "catalog_listed": listed_n,
            "installed_not_listed": len(out_items) - listed_n,
            "with_skill_md": sum(1 for it in out_items if it["has_skill_md"]),
            "unmapped_in_registry": sum(1 for it in out_items if it["category"] == "unmapped"),
        },
        "skills": out_items,
        "overlap_map": OVERLAP_MAP,
        "unknowns": [
            "平台路由匹配器与触发优先级未公开：trigger 记录为 UNKNOWN，不做推断。",
            "inputs/outputs 仅少数 SKILL.md 显式声明，其余标 UNKNOWN。",
            "未执行任何技能来证明可运行；validation_level 一律 L0-declared（本任务只读）。",
            "validator/verifier 等内部实现细节不导出。",
        ],
        "drift_plan": {
            "method": "对比本文件 hash_sha256 与各端 SKILL.md 实测哈希；新增/变更/删除分别报告",
            "entry": "按需执行只读盘点脚本，不注册定时任务",
            "cadence": "manual / on-demand only",
        },
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(inv, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    print("items", len(out_items), "listed", listed_n, "origins", by_origin)
    print("out", OUT)


if __name__ == "__main__":
    main()
