# MiniMax Code (mcode) backend

This is a community adaptation of [NVlabs/Skill2Env](https://github.com/NVlabs/Skill2Env) (base commit `a99ad513b438021ed384c60b0a6bdf650afe0a2a`, v0.3.0) that adds a **MiniMax Code** agent backend as an alternative to the upstream OpenAI Codex backend.

## What changed

- `skill2env/generator-mcode.Dockerfile` (new): builds `skill2env-mcode:<MCODE_VERSION>` from `node:22-bookworm-slim` with `@minimax-ai/code@${MCODE_VERSION}` (default `0.8.9`).
- `skill2env/generator.py`: adds `backend="codex"|"mcode"` and `mcode_data_dir`; prepares/builds/verifies the MCode image, and runs `mcode exec` inside the isolated container.
- `skill2env/cli.py`:
  - `--agent-backend {mcode,codex}` (default: `mcode` in this fork; pass `codex` for upstream behavior)
  - `--mcode-version` (default `0.8.9`)
  - `--mcode-data-dir` (default `~/.minimax`)
  - `--model` is optional for mcode (uses MCode's configured default model, or pass e.g. `minimax/MiniMax-M4`)
  - `--auth-json` remains Codex-only; `--generator-image` works for both backends.

The upstream prompts, task schema, validation, Harbor integration and Codex backend remain unchanged.

## Requirements

- Linux (tested in WSL2 Ubuntu 24.04) with Docker running.
- `mcode` CLI `0.8.9` installed and logged in (`mcode login --region cn`), profile at `~/.minimax`.
- Python 3.12+ with `uv` (for `uv sync` / `uv run`).
- The MCode OAuth record key hashes `<dataDir>/auth` and the client id, so the host profile must be mounted inside the container at the **same absolute path** (`/root/.minimax` → `/root/.minimax`, `MINIMAX_DATA_DIR=/root/.minimax`). Mounting it at a different path yields `Sign in to MiniMax`.

## Usage

```bash
cd Skill2Env
uv sync --frozen
uv run --frozen skill2env generate \
  --input-root SkillHub/test_samples/pdf-extractor \
  --out output/mcode-smoke-m4 \
  --max-tasks-per-skill 1 \
  --max-parallel-workers 1 \
  --creator-timeout-sec 1800 \
  --reasoning-effort medium \
  --model minimax/MiniMax-M4
```

Use `--agent-backend codex --auth-json ~/.codex/auth.json --model gpt-5.6-sol` to use the original upstream Codex path.

## Verification (2026-12-19)

- First smoke test with the MCode default lightweight model (`MiniMax-M3.1-Flash`) completed analysis, task creation and Harbor Oracle execution, but failed final acceptance because the generated `verify.py` wrote `reward.json` as a nested `{"metrics": {...}}` object; Harbor expects a flat `{metric: number}` mapping.
- Retry with `--model minimax/MiniMax-M4 --reasoning-effort medium --creator-timeout-sec 1800` passed:
  - `acceptance_gate.passed = true` (`all_retained_tasks_host_accepted = true`, `no_generation_failures = true`)
  - `retained_tasks = 1`, exit code 0
  - Retained task: `task_pdf-extractor_kyi50v85` (archetype `audit_report`, verifier pattern `evidence_traceability`)
  - Harbor Oracle `Cell_Fidelity = 1.000`, NOP `0.000`

## Limitations / notes

- Concurrent workers sharing one MCode profile (SQLite/OAuth refresh) have not been validated; start with `--max-parallel-workers 1`.
- The default MCode backend needs a Linux/WSL host; the Windows `.venv` can still run CLI help/offline checks.
- Using `--model minimax/MiniMax-M4` is recommended for better adherence to Harbor's verifier/reward contract.

## Attribution and license

Based on [NVlabs/Skill2Env](https://github.com/NVlabs/Skill2Env) (`a99ad513`, Apache-2.0). Upstream copyright and license notices are preserved. This adaptation adds the files/edits listed above; the repository remains under Apache-2.0.
