# Codex skill sync and Mist Glass theme
Result: PARTIAL. Local copies and theme-library import verified, live theme application failed before injection. No startup changes or forced restart.

## Local skill inventory
All 15 Doubao-installed skill directories were accounted for. All 40 payload files verified by SHA-256 after copying: 32 new, 7 identical, 1 previous file backed up before replacement. Git internals were excluded; no source scripts were executed. File parity is not runtime acceptance.

## Redistributable exports
17 files across six bundles. Source is installation provenance, not authorship. Five bundles use the installed skill content; the sixth is explicitly a different licensed upstream revision.
- frontend-design: anthropics/skills 2235be7c60b551f5de82ade908fd3816455afcda (Apache-2.0).
- humanizer-zh: op7418/humanizer-zh 91f3d394db8419c20d67ebe22a96cf8fee0a404b (MIT); skill and license only.
- json-canvas, obsidian-bases, obsidian-markdown: kepano/obsidian-skills 9c9560a870fd490b0e1a847f2c8401a50e2d931d (MIT).
- find-skills: local matches vercel-labs/skills 0b8fb22aaa7f82447d4befe1b6a95d30a5b279b8. Export uses licensed revision e173b8c88f2581cfdaa1b6767c6519a08155790e instead; the two entries differ.
- Local only (redistribution rights not verified): ebook-to-obsidian, github-checkpoint-sync, jiaozimianshi-jiaoan, minecraft-agent, podcast-ielts-critique, quiet-execution-routing, textbook-annotation, video-note-exporter, video-to-srt.

## Theme evidence
Studio 1.3.6 imported Mist Glass and read back its panel alpha and blur (14); the library showed the card. The installed desktop version 26.1120.6357.0 is absent from the bundled verified list. Multiple status probes reported protocolRejected / invalid_response. Later cancelled events do not establish the root cause. The user-provided screenshot confirms no injection and no application; raw diagnostics and screenshots are not included.

Mist-Glass-native.txt is an optional native dark palette with opaque windows disabled. It has no injected background or custom blur. It has not been applied. No self-acceptance.
