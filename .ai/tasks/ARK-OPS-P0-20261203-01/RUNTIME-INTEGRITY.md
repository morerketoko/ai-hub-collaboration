# Runtime integrity: three different baselines

**Upstream disposition (2026-12-04):** use the pinned publisher release as the distribution control and the hash-identical reconstruction as the installed manifest's *isolated* reference. Reject both a one-file production rollback and a manifest refresh of unknown provenance. The repeated source experiment again returned **0 / 2 / 0** (published / installed overlay / reconstruction) and **0** for non-probing preflight, verified 597 publisher entries, compared the four installed inputs unchanged, and removed scratch. This resolves which baselines to use; it does not assign authorship to the later edits or certify the deployed runtime. A separately authorized source change would need a reviewed patch set covering the extra imported helper as well as the main file.

**Decision: PARTIAL.** Release identity, installed manifest identity, expected local runtime bytes and the entire expected→observed source delta are established. The author, review, deployment intent and authorization for the two local revisions are not established. The installed source fails its own check. Do not refresh the manifest, roll back just one live file, or deploy the proposed controller.

## Reproducible evidence

| Object | Bytes | SHA-256 | Time / origin |
|---|---:|---|---|
| Cached publisher ZIP | 1946563 | `b97119e69136fad09c1fede118f749e9ec6f9a9e2d6df5f74f09be2cb32ec3d3` | local mtime 2026-11-12 04:39:04.098743 UTC |
| ZIP manifest | 98574 | `6ea149dff03cc8fe9d08ce1a7ba91a5d76f63e254739e9aa649886c67e8e2600` | ZIP member timestamp 2026-11-11 00:00 (zone unspecified) |
| ZIP runtime | 1066199 | `d1e9a9779a9b7d3495f9ea8f23030e1445c443dfbbe871b2dda62858b8f17d67` | same ZIP timestamp |
| Installed manifest, v1.2.5 | 98574 | `5230a51dd53f4834975169ec117ddc5f96851861866625caafde73a1a2c3b53e` | 2026-11-12 08:56:58.614429 UTC |
| Expected runtime reconstructed in RAM | 1073960 | `eb2322e707480d4041393460a3c6645ff1b2e7e33c4544afb601baf99cc1cdba` | installed manifest row; no original file mtime or author inferred |
| Installed runtime | 1078736 | `20d6b691ffc351f3085b5e813b800b2d2ad51c256b3b3804aa1eab040beb7dd1` | 2026-12-03 05:33:04.987354 UTC |

`<PACKAGE>/release.json` identified [publisher release v1.2.5](https://github.com/EagleRanger/maa-arknights-ai-automation/releases/tag/v1.2.5). GitHub release asset size and digest match the complete cached ZIP. The tag resolves to commit `d6ca597923430b38e353ed98699d833e29396e5a`. File hashes establish identity with that distribution, not a signature by the author of the installed changes.

**Bounded search:** package and runtime roots, adjacent ZIP, package temporary area, source-named entries in the known update/config/resource backup locations and download/temp roots. No separately stored expected file was identified there. No whole-disk search, session-history mining or reading account assets. A cache containing MaaCore is not a release of the Python controller. The local package has no established authoring commit.

Both manifests enumerate the same 597 paths. Apart from the runtime, only `daily_home_state_v1.py` (1396→1857 bytes, installed digest `f801a2b72a890f5970d88ee812318017f9f53dcd6f71ba1ab71b369986644e1e`) and `maa_portable_runtime_v1.py` (2695→3237 bytes, `22f797b1215e0fb264a5b92332be10803f75613a4531bdd23e8eb88598150458`) have changed manifest entries. A source-only audit of all **582** manifest-listed Python files found exactly one mismatch against the installed manifest: the large runtime. This is not a claim about private configuration or generated files.

## Exact reconstruction and semantic comparison

The ZIP runtime mixes LF/CRLF (22331 CRLF in 23592 newlines); the observed source uses 23827 CRLF in 23827 newlines. After normalizing both to CRLF, `SequenceMatcher(autojunk=False)` gives 24 change regions. Select old/new bytes for each region, filter combinations by expected length, then compare the **full** SHA-256. The matching selection of new regions is `0,1,5,6,7,8,9,10,11,14,15,16` (zero-based, equal regions excluded). `source_lab.py` replays that selection and refuses any other input digest. This reconstructs the *contents* referenced by the local manifest; it does not recover a missing commit or make this a publisher baseline. All three sources parse as Python. No local runtime source is included in Git.

The earlier local baseline already includes OCR normalization, proxy/transport and text handling in the data fetch path, and changes in weekly-progress recognition. Those are **not** part of the subsequent 4776-byte mismatch. The remaining 12 regions in the observed file group as follows (line numbers refer to the pinned observed bytes):

| Regions | Location | Behavioral difference and risk |
|---|---|---|
| 2–4 | 3368–3374, 3479 | Re-observe the sign-in overlay after dismissal and propagate unverified closure as failure. Avoids blindly tapping again but may reject a slow/completely blank result. |
| 12–13 | 6508–6523, 6574–6581 | For the annihilation job class, select/verify a GUI category and require an observed running queue after start. Missing queue evidence stops; it does not prove no command was sent. |
| 17–18 | 14397, 14449–14470 | Add an SSS job lookup candidate and a local formation profile. This changes which job/formation can be chosen; private values omitted. |
| 19 | 14699 | Replace the page-six completion-text matcher with a digit-bounded whitespace-tolerant expression. A page marker alone is not a settlement receipt. |
| 20–23 | 15435, 15501, 15945–15966, 15998–16001 | Route formation validation/build through a job-dependent profile, optionally transform a job via a non-manifest helper, cap excessive per-stage retries at two and write a derived job under a digest-based name. Hashing only the main file cannot attest that helper. |

**Classification:** strong evidence for layered local edits with functional changes, not just newline conversion or a truncated file. No evidence establishes malware, a failed installer, who made the edits or whether they were approved. Timestamps alone cannot establish causation. A stale manifest is a symptom if the edits were intentional, not authorization to replace it.

## Decision tree and experiment

1. Publisher ZIP matches its own manifest → use it only as a distribution control. Replacing today's file with that ZIP member would still fail today's local manifest.
2. Reconstructed local bytes match both expected size and digest → test those bytes **only** in scratch, keeping the installed manifest unchanged. With the observed bytes the actual `ark.py check --task sss` returns 2, identifies the runtime and sets `game_completion_claimed=false`. With reconstructed bytes it returns 0. Non-probing preflight also returns 0; see `ISOLATED-PROTOTYPE.md`.
3. No review/authoring provenance for the observed edits → stop before ratification or deployment. Preserve the original; next request should review the local functional delta and helper as separate patches against a pinned source baseline. If future bytes change or reconstruction does not match exactly, abort, do not approximate or regenerate. No attempt was made to prove actual battle behavior.
