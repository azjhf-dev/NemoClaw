#!/usr/bin/env bash
# All-in-one beginner installer: Hermes Agent + NVIDIA NIM (hosted) + guardrails.
# Thin wrapper around NVIDIA's official NemoClaw installer.
# Fork of NVIDIA/NemoClaw, pinned release v0.1.0. See FORK.md.
set -euo pipefail

SANDBOX_NAME="${NEMOCLAW_SANDBOX_NAME:-my-hermes}"
INSTALL_TAG="${NEMOCLAW_INSTALL_TAG:-v0.1.0}"

say() { printf '%s\n' "$*"; }

say "Hermes Agent + NVIDIA NIM + guardrails, one setup"
say ""
say "What you get:"
say "  - Hermes Agent (Nous Research) running inside a sandboxed OpenShell container"
say "  - NVIDIA Endpoints as the model provider (hosted NIM on build.nvidia.com)"
say "  - Guardrails: sandbox isolation plus a network policy tier you pick during setup"
say ""
say "You need:"
say "  - Linux (Ubuntu 24.04 is the validated path) or macOS on Apple Silicon"
say "  - Minimum 4 vCPU, 8 GB RAM, 20 GB free disk (from the NemoClaw prerequisites)"
say "  - Docker and Node.js 22.19 or later (the installer can install Docker for you)"
say "  - A free NVIDIA API key from https://build.nvidia.com"
say "    Enter it only into the installer's secure credential prompt, never into chat or a file."
say ""

warn=0
cpus=$(nproc 2>/dev/null || echo 0)
if [ "$cpus" -lt 4 ]; then
  say "WARNING: $cpus vCPU detected, minimum is 4."
  warn=1
fi
mem_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)
if [ "${mem_kb:-0}" -lt 8000000 ]; then
  say "WARNING: under 8 GB RAM detected. The sandbox image build can be killed below 8 GB."
  say "         Documented workaround: add at least 8 GB of swap (slower builds)."
  warn=1
fi
free_gb=$(df -BG --output=avail . 2>/dev/null | tail -1 | tr -dc '0-9')
if [ "${free_gb:-0}" -lt 20 ]; then
  say "WARNING: under 20 GB free disk in this directory."
  warn=1
fi
if [ "$warn" -eq 1 ]; then
  say ""
  read -r -p "Machine is below the documented minimums. Continue anyway? [y/N] " ans
  case "$ans" in y|Y) ;; *) say "Stopped. Nothing was installed."; exit 1;; esac
fi

say ""
say "Starting the official NemoClaw installer (Hermes pre-selected, release $INSTALL_TAG)."
say "When it asks:"
say "  1. Provider: choose 'NVIDIA Endpoints'. That is hosted NIM."
say "  2. API key: the installer opens a secure local form. Paste your build.nvidia.com key there."
say "  3. Network policy: accept the suggested tier (Balanced) on a first run."
say "  4. Web search and messaging: skip on a first run, add later with 'nemohermes channels add'."
say ""
say "Tip: export NEMOCLAW_DISABLE_TELEMETRY=1 first if you want to opt out of NVIDIA's"
say "     anonymous operation telemetry."
say ""

curl -fsSL https://www.nvidia.com/nemoclaw.sh | NEMOCLAW_AGENT=hermes NEMOCLAW_SANDBOX_NAME="$SANDBOX_NAME" NEMOCLAW_INSTALL_TAG="$INSTALL_TAG" bash

say ""
say "Install finished. Verify it works:"
say "  nemohermes $SANDBOX_NAME status                  # sandbox should be ready"
say "  nemohermes $SANDBOX_NAME dashboard-url --quiet   # open the web dashboard"
say "  nemohermes launch $SANDBOX_NAME                  # chat from the terminal"
say ""
say "Optional extra: content-safety guardrails that block harmful prompts are in"
say "hermes-nim-noob/guardrails/. See the README there."
