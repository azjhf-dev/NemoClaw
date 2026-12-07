# Fork notes (azjhf-dev)

- Upstream: [NVIDIA/NemoClaw](https://github.com/NVIDIA/NemoClaw) (Apache-2.0, maintained by NVIDIA, ~23k stars at fork time).
- Pinned upstream release: **v0.1.0** (published 2026-12-04). The installer in `hermes-nim-noob/` passes `NEMOCLAW_INSTALL_TAG=v0.1.0`.
- Forked at upstream `main` commit `f5b7920` (2026-12-07).
- What this fork adds: `hermes-nim-noob/`, an all-in-one beginner installer and guide for Hermes Agent with NVIDIA NIM (hosted) plus guardrails. Nothing upstream was changed except a notice at the top of README.md.
- Rule: never push to upstream. Pull future upstream updates by fetching the upstream URL and merging into this fork only.
