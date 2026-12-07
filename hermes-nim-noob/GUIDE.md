# Hermes Agent + NVIDIA NIM + guardrails: beginner guide

One installer, three things set up together:

1. **Hermes Agent** (Nous Research's self-hosted agent, browser and terminal UI).
2. **NVIDIA NIM** as its brain, hosted on build.nvidia.com so no GPU is needed.
3. **Guardrails**: the agent runs inside a sandboxed container with a network policy, so it can only reach what the policy allows. An optional content-safety layer that blocks harmful prompts is in `guardrails/`.

All of this rides on NVIDIA's official NemoClaw installer. This repo is a pinned fork of it, so the steps below match release v0.1.0.

## Before you start

- A machine with **4 vCPU, 8 GB RAM, 20 GB free disk** minimum. Linux (Ubuntu 24.04 is the validated path) or macOS on Apple Silicon. Windows works through WSL2 with extra steps in the upstream docs.
- Docker and Node.js 22.19+. If Docker is missing the installer can install it (it will ask for sudo).
- A free **NVIDIA API key**: make an account at <https://build.nvidia.com> and generate a key. Keep it for the installer's secure prompt.

A 2 vCPU / 4 GB RAM VPS (like a small budget Singapore box) is **below the minimum**. The RAM shortage has a documented workaround (add 8 GB of swap, slower builds), but the CPU count stays under spec. It may limp through; a 4 vCPU / 8 GB box is the safe target.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/azjhf-dev/NemoClaw/main/hermes-nim-noob/install.sh | bash
```

The script checks your machine, warns if it is below spec, then runs NVIDIA's official installer with Hermes pre-selected. Answer its prompts like this:

1. **Provider**: choose **NVIDIA Endpoints**. That is hosted NIM.
2. **API key**: the installer opens a secure local form (a one-time localhost URL). Paste your build.nvidia.com key there. If you are on SSH, it tells you one `ssh -N -L` command to run on your own laptop so the form stays private.
3. **Network policy**: accept the suggested **Balanced** tier on a first run.
4. **Web search and messaging**: skip for now. Add them later with `nemohermes channels add`.

To opt out of NVIDIA's anonymous operation telemetry, run `export NEMOCLAW_DISABLE_TELEMETRY=1` before the installer.

## Check it works

```bash
nemohermes my-hermes status                  # sandbox should report ready
nemohermes my-hermes dashboard-url --quiet   # prints the web UI URL
nemohermes launch my-hermes                  # chat from the terminal
```

On a remote server, open the dashboard through an SSH tunnel (`ssh -N -L <port>:127.0.0.1:<port> user@server`) rather than exposing it publicly. The dashboard controls the machine's files and terminal; never put it on an open URL.

## What "NIM" means here

NVIDIA Inference Microservices package models behind an OpenAI-compatible API. Two ways to use it:

| | Hosted (this guide) | Self-hosted |
| --- | --- | --- |
| Runs on | build.nvidia.com | Your own GPU box |
| You need | An API key | GPUs, drivers, container runtime |
| Hermes config | `nvidia` provider | Same provider plus `NVIDIA_BASE_URL=http://localhost:8000/v1` |

Start hosted. If you later stand up a NIM container on a GPU machine (a 5090 box, a DGX Spark), the only change is the `NVIDIA_BASE_URL` line.

## The guardrails, in layers

- **Always on**: the OpenShell sandbox (the agent's container is isolated from your host) and the network policy tier you picked during setup. Secrets are held by OpenShell and injected only for the exact hosts that need them.
- **Optional add-on** (`guardrails/` in this directory): NVIDIA's NeMo Guardrails library with the Nemotron 3.5 Content Safety NIM, which checks each user input and each agent reply for harmful content in multiple languages. This is a separate Python layer you can run in front of the agent; see `guardrails/README.md`.

## Uninstall

Upstream ships `uninstall.sh` at the repo root. It removes the sandbox, the gateway, and the NemoClaw CLI.

## Sources

- NemoClaw quickstart with Hermes: <https://docs.nvidia.com/nemoclaw/latest/user-guide/hermes/get-started/quickstart.md>
- Prerequisites (hardware, software, platforms): <https://docs.nvidia.com/nemoclaw/v0/user-guide/hermes/get-started/prerequisites.md>
- Hermes NVIDIA NIM provider docs: <https://hermes-agent.nousresearch.com/docs/integrations/providers>
- NeMo Guardrails content-safety tutorial: <https://docs.nvidia.com/nemo/guardrails/get-started/tutorials/nemotron-safety-guard-deployment>
