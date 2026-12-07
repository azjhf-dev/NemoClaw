# Optional: content-safety guardrails (NeMo Guardrails + Nemotron Content Safety NIM)

The sandbox and network policy from the main installer are always on. This directory adds a second,
optional layer: a content filter that checks every user input and every agent reply for harmful
content (multilingual), using NVIDIA's hosted Nemotron 3.5 Content Safety NIM. No GPU needed; it
calls build.nvidia.com with the same kind of API key.

This is a standalone Python layer from NVIDIA's official tutorial. Run it to prove the safety NIM,
or put it in front of an app that talks to Hermes. This repo does not wire it into Hermes's own
pipeline.

## Run it

```bash
pip install "nemoguardrails[nvidia]"
export NVIDIA_API_KEY="nvapi-..."   # your build.nvidia.com key
nemoguardrails chat --config content-safety
```

Try an unsafe prompt and a safe one; the unsafe one is refused.

Files (from the NVIDIA tutorial linked in ../GUIDE.md):

- `content-safety/config.yml` - main model plus the content_safety NIM, with input and output rails
- `content-safety/prompts.yml` - the safety check prompts and output parsers
