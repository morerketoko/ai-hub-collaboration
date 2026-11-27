# AH-GPT-01 — GitHub connector round-trip verification

Result: PASS for small UTF-8 text and ZIP byte integrity; HTML browser execution and larger file limits not tested.
Artifact commit: 976074115453562148eb59439bfa6622b69faac2
Previous Markdown smoke commit: 0ab1396ae30e95cf3349c33207f6bb96060b03a4
Review publication commit: 5a1962de4e0feab26336a89dee2e4ce45b8d0dff

- Markdown: fetched prior smoke file, UTF-8 content and expected blob SHA c4dca3c7c7d30bd473035f94ff8b03785cf34d6e.
- HTML: 225 bytes, exact UTF-8 readback, blob SHA 6e2e953241696ef40cbebc5b2cd1033b795be5a1, SHA-256 63acadbc1357ee5da3d712283193b16b0351a08cc53c6a447340e9468924fb38.
- ZIP: Python zipfile generated 441 bytes; GitHub create_blob(base64), tree, commit and non-force ref update succeeded. Remote fetch_file(base64) matched original encoded bytes after whitespace normalization. Python decoded the returned content and independently recomputed SHA-256 37168710fbe9f7ef2db306eca3fd556683f2d756b772f985000a5a54f2314dd0; zipfile.testzip() returned None; README.txt content and embedded demo.html SHA-256 matched.
- No merge or main write requested or performed. Main baseline: 0c803610e3194ab359fa7877750206950064fba0.
- Scope: synthetic public-safe fixtures only. No local executor invoked. No claims about large files or actual browser execution.
