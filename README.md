# ArcKit Core Lab Repository

Runnable environment for the **ArcKit Core** training course (6 half-days online). Learners clone this repo and run labs locally using `make` targets.

## Quick Start

```bash
# 1. Clone and enter
git clone https://github.com/majlisofai/arckit-core-lab.git
cd arckit-core-lab

# 2. One-time setup (installs ArcKit CLI, configures AI assistant)
make setup

# 3. Start the lab stack (no Docker services required for ArcKit Core)
make up

# 4. Verify environment
make urls

# 5. Run first lab
make init-project
make principles
make plan
make validate
```

## Component Table

| Component | Role | Port | Credentials |
|-----------|------|------|-------------|
| ArcKit CLI | Architecture governance harness | — | Configured per platform |
| Python Generator | Synthetic data for Benefits Platform | — | `--seed 42` |
| Git | Version control for artifacts | — | Your GitHub/GitLab |

> **Note**: ArcKit Core labs run entirely on the host — no Docker Compose stack required. The `docker-compose.yml` is a placeholder for courses that need services.

## Data Flow

```mermaid
flowchart LR
    A[Lab 1: Project Init] --> B[Lab 2: Discovery]
    B --> C[Lab 3: Requirements & Data]
    C --> D[Lab 4: Strategy & Design]
    D --> E[Lab 5: Procurement & Backlog]
    E --> F[Lab 6: Compliance & Ops]
    C --> G[Generator: Synthetic Data]
    G --> C
    G --> F
```

## Lab Commands (Make Targets)

| Lab | Make Targets | Description |
|-----|--------------|-------------|
| **Lab 1** | `make init-project`, `make principles`, `make plan` | Project setup, principles, GDS plan |
| **Lab 2** | `make stakeholders`, `make risk`, `make sobc` | Stakeholder map, risk register, SOBC |
| **Lab 3** | `make requirements`, `make data-model`, `make dpia`, `make research`, `make gov-reuse` | Typed reqs, data model, DPIA, MCP research |
| **Lab 4** | `make wardley`, `make adrs`, `make diagrams` | Wardley maps, ADRs, C4/DFD diagrams |
| **Lab 5** | `make sow`, `make evaluate`, `make score`, `make hld-review`, `make dld-review`, `make backlog`, `make trello` | SOW, eval, scoring, reviews, backlog |
| **Lab 6** | `make compliance`, `make uae-compliance`, `make operationalize`, `make story`, `make presentation`, `make pages`, `make export-okf`, `make overlay-scaffold` | Compliance, ops, reporting, OKF, overlay |

## Common Targets

```bash
make setup           # Install ArcKit CLI, configure AI assistant
make generate        # Generate synthetic data (seed=42)
make traceability    # Run /arckit:traceability --full
make validate        # Run grader checks for current lab
make clean           # Reset project artifacts
make help            # List all targets with descriptions
```

## Platform Setup

The `make setup` target detects your platform and runs the appropriate installation:

| Platform | Setup Action |
|----------|--------------|
| **Claude Code** | Installs `arckit` + `arckit-uae` plugins via marketplace |
| **Codex CLI** | Runs `arckit init --ai codex` in project directory |
| **Gemini CLI** | Installs ArcKit extension via `gemini extensions` |
| **Other** | Scaffolds project with `arckit init --ai <platform>` |

## Requirements

- **Host**: Git, Python 3.11+, terminal
- **AI Assistant** (one): Claude Code, Codex CLI, Gemini CLI, OpenCode, Copilot, Mistral Vibe, Kimi, Paperclip
- **Docker**: Not required (no services)
- **Memory**: ~2 GB for generator + AI assistant

## Troubleshooting

| Issue | Resolution |
|-------|------------|
| `make setup` fails on Claude Code | Ensure `claude` CLI ≥ v2.1.319; run `claude install latest` |
| `make setup` fails on Codex CLI | Ensure `codex` CLI installed; run `pip install -U git+https://github.com/tractorjuice/arc-kit.git` |
| Generator fails | Check Python 3.11+ and `requirements.txt` installed |
| ArcKit command not found | Re-run `make setup`; verify AI assistant is running |
| Traceability shows missing links | Ensure previous lab artifacts exist; run `make validate` |

## Validation

```bash
# Full validation suite (run after each lab)
make test              # Unit tests (no Docker)
make smoke             # Smoke checks (generator, traceability)
make validate          # Grader for current lab
```

See `VALIDATION.md` for recorded validation results.

## License

MIT — see `LICENSE` file.