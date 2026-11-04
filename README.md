# OpenClaude — Portable AI Coding Agent

> **Run a full-featured AI coding agent from a USB drive or any folder — no installation required.**
> Plug in. Launch. Code. Take it anywhere.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey.svg)]()


**🎥 Watch the Setup & Demo Video:** [https://youtu.be/9Dh3kKWFFjg](https://youtu.be/9Dh3kKWFFjg)

[![OpenClaude Portable Demo](https://img.youtube.com/vi/9Dh3kKWFFjg/maxresdefault.jpg)](https://youtu.be/9Dh3kKWFFjg)

---

## What Is This?

**OpenClaude Multi-Platform** is a fully portable AI coding agent powered by the open-source [OpenClaude](https://github.com/Twigpine/openclaude) engine. It bundles a self-contained Node.js runtime, a smart system-prompt proxy for local models, and a web-based dashboard — all configurable from a single `START.bat` (Windows) or `start.sh` (Linux/macOS).

Everything runs strictly inside the project folder. No files are written to the host machine.

---

## Key Features

| Feature | Details |
|---|---|
| **9 AI Providers** | NVIDIA NIM · DeepSeek · OpenRouter · Google Gemini · Anthropic Claude · OpenAI · Ollama (offline) · LM Studio · Custom OpenAI-compatible API |
| **Zero Footprint** | All data, keys, and logs stay inside `data/` — nothing touches the host system |
| **Local Speed Proxy** | Trims system prompts by up to 90% before sending to Ollama, dramatically improving response time on CPU-only hardware |
| **Update Check** | `START.bat` checks for engine updates once per day (repeat launches skip the network call); `start.sh` checks on every launch |
| **Session Resume** | Resume any interrupted session with `RESUME.bat` — see [Resuming a Session](#resuming-a-session-resumebat-windows) |
| **Web Dashboard** | ChatGPT-style browser UI with agent mode, tool cards, and thinking visualisation |
| **Limitless Mode** | Optional full-autonomy mode — the agent runs without asking for approval |
| **Cross-Platform** | Shared `data/` folder works across Windows, Linux, and macOS |

---

## Quick Start

### Windows
```
.\START.bat
```
On first run it automatically downloads Node.js (~35 MB) and the OpenClaude engine (~20 MB download), then walks you through provider selection. Every subsequent launch skips setup and goes straight to the menu; the engine and the bundled Node.js runtime are updated automatically when needed (the current engine requires Node.js 24.22.2 or newer). Existing installations that still use the old `@gitlawb/openclaude` package are migrated automatically.

### Linux / macOS
```bash
chmod +x start.sh
./start.sh
```

> **First-time setup requires internet.** After that, only API calls need a connection (or none at all if you use Ollama offline mode).

### Launcher flags

Both entry points accept these optional flags:

| Flag | Effect |
|---|---|
| `--offline` | Skips the engine update check (useful without internet, e.g. Ollama offline mode) |
| `--quick` | Skips the action menu and launches immediately in **Limitless Mode** (no approval prompts) |

```bat
.\START.bat --offline
.\START.bat --quick
```

```bash
./start.sh --offline
./start.sh --quick
```

---

## Project Structure

```
OpenClaude-Multi-Platform/
│
├── START.bat                  Windows entry point — handles everything
├── start.sh                   Linux/macOS entry point
├── RESUME.bat                 Resume a previous session by ID (Windows)
│
├── data/                      All persistent data (shared across platforms)
│   ├── ai_settings.env        Active provider, model, and API key
│   ├── openclaude/            Session history, projects, and agent memory
│   ├── ollama/                Local Ollama binary and model storage (created by the offline setup)
│   ├── npm-cache/             npm cache for engine installs and updates
│   └── proxy.log              Speed proxy activity log (created when the Ollama proxy runs)
│
├── engine/                    Bundled runtime + OpenClaude npm package
│   ├── node-win-x64/          Bundled Node.js (Windows; node-linux-x64 / node-darwin-arm64 elsewhere)
│   ├── git-win-x64/           Git for Windows incl. Git Bash (Windows only, used by the agent's shell tool)
│   └── node_modules/
│       └── @twigpine/openclaude/
│
├── tools/                     Helper scripts
│   ├── local-proxy.js         System-prompt trimming proxy for local models
│   ├── install-openclaude-engine.ps1  Engine install / migration helper (Windows)
│   ├── setup_local_models.ps1 Ollama model downloader (Windows)
│   ├── setup_local_models.sh  Ollama model downloader (Linux/macOS)
│   ├── Change_Provider.bat    Switch AI provider or API key (Windows)
│   ├── change_provider.sh     Switch AI provider or API key (Linux/macOS)
│   ├── Open_Dashboard.bat     Launch web dashboard (Windows)
│   ├── open_dashboard.sh      Launch web dashboard (Linux/macOS)
│   └── Setup_Local_Models.bat Wrapper launcher for local model setup
│
└── dashboard/                 Web dashboard UI
    ├── server.mjs             Dashboard Node.js server
    └── index.html             Chat interface
```

---

## Main Menu Options

When you run `START.bat` or `start.sh`, you are presented with:

```
1) Launch AI       — Normal Mode      (asks before writing files or running commands)
2) Limitless Mode  — Auto-executes    (fully autonomous, no approval prompts)
3) Open Dashboard  — Web UI at http://localhost:3000
4) Change Provider — Switch model or API key
5) Setup Offline   — Download local Ollama models
```

The menu auto-selects **Normal Mode** after 10 seconds if no key is pressed.

---

## Resuming a Session (`RESUME.bat`, Windows)

`RESUME.bat` starts OpenClaude directly in an existing session, bypassing the launcher menu and the provider setup screen. It loads the saved provider, model, and API key from `data/ai_settings.env` and always runs in **Limitless Mode** (commands and file writes execute without approval prompts).

```bat
RESUME.bat [<session-id>] [--resume <session-id>] [--cwd <directory>]
```

| Parameter | Description |
|---|---|
| `<session-id>` | Session ID to resume (a UUID such as `11ed2a6e-3b31-4535-8f47-25fcba70bede`). If no ID is given, the most recent session for the working directory is continued. |
| `--resume <session-id>` | Explicit form of the session ID — use either this or the positional ID, not both. |
| `--cwd <directory>` | Working directory for the resumed session. Defaults to the `engine\` folder. A directory passed positionally is accepted as well. The session list is scoped to this directory, so pass the project folder the session originally ran in. |

Session IDs and transcripts live under `data\openclaude\projects\<encoded-working-directory>\<session-id>.jsonl`; the file name without `.jsonl` is the ID to pass. The directory part is derived from the folder the session ran in — that is why `--cwd` matters when resuming a project session.

Examples:

```bat
REM Continue the most recent session for the default working directory (engine\)
RESUME.bat

REM Resume a specific session by its ID
RESUME.bat 11ed2a6e-3b31-4535-8f47-25fcba70bede

REM Resume a session that belongs to a specific project folder
RESUME.bat --resume 11ed2a6e-3b31-4535-8f47-25fcba70bede --cwd "D:\Projects\my-app"

REM Continue the most recent session for a project folder
RESUME.bat --cwd "D:\Projects\my-app"
```

Notes:

- Run `START.bat` at least once first — `RESUME.bat` expects the bundled Node.js, Git Bash, and the OpenClaude engine to be installed and prints a clear error if any of them is missing.
- Session ID and working directory can be combined in any order; duplicate `--resume` / `--cwd` values, unknown `--flags`, and malformed session IDs are rejected with an error.
- `RESUME.bat` is Windows-only. On Linux/macOS, start OpenClaude normally and use the CLI's own resume command.

---

## Supported AI Providers

| Provider | Cost | API Key |
|---|---|---|
| **NVIDIA NIM** | Free tier (1 000 credits/month) | [build.nvidia.com](https://build.nvidia.com) |
| **DeepSeek** | Paid API | [platform.deepseek.com](https://platform.deepseek.com) |
| **OpenRouter** | Free + paid models | [openrouter.ai](https://openrouter.ai) |
| **Google Gemini** | Free tier available | [aistudio.google.com](https://aistudio.google.com) |
| **Anthropic Claude** | Paid | [console.anthropic.com](https://console.anthropic.com) |
| **OpenAI** | Paid | [platform.openai.com](https://platform.openai.com) |
| **Ollama** | Free, fully offline | [ollama.com](https://ollama.com) |
| **LM Studio** | Free, local server | [lmstudio.ai](https://lmstudio.ai) |
| **Custom OpenAI-compatible API** | Depends on provider | Provider base URL + optional API key |

---

## LM Studio Setup

LM Studio works through its OpenAI-compatible local server. In LM Studio:

1. Download or select a model.
2. Load the model.
3. Open **Developer > Local Server**.
4. Start the server.
5. Keep the default base URL unless you changed it: `http://localhost:1234/v1`.

Then select **LM Studio** in `START.bat`, `start.sh`, or the dashboard setup wizard. The setup will check `GET /v1/models` and list the loaded model identifiers. If the check fails, confirm the LM Studio server is running and a model is loaded.

## Custom OpenAI-Compatible Provider

Use **Custom API** for any provider that exposes OpenAI-style endpoints. The setup asks for:

- Base URL, usually ending in `/v1`
- API key, or blank for local providers that do not require one
- Model name, fetched from `/models` when available or entered manually

The saved config uses `AI_PROVIDER=openai`, `CLAUDE_CODE_USE_OPENAI=1`, `OPENAI_BASE_URL`, `OPENAI_API_FORMAT=chat_completions`, `OPENAI_API_KEY`, and `OPENAI_MODEL`. The launcher does not pass `--provider openai` for these providers; it lets the endpoint and model environment variables select the OpenAI-compatible backend so saved Codex/OpenAI profiles do not take over.

---

## Local Model Performance (Ollama)

Running a local model on CPU or USB 2.0 is inherently slower than a cloud API. The built-in **speed proxy** (`tools/local-proxy.js`) intercepts every request and trims the OpenClaude system prompt from ~10 000 tokens down to ~300 tokens before it reaches Ollama.

**Typical result:** first-token latency drops from 60–120 s to 5–20 s on CPU-only hardware.

Proxy activity is logged silently to `data/proxy.log` — it never writes to the terminal.

**Recommended models for CPU inference:**

| Model | Size | Speed |
|---|---|---|
| `gemma3:1b` | ~800 MB | Fastest |
| `qwen2.5:1.5b` | ~1 GB | Fast |
| `phi3:mini` | ~2.3 GB | Moderate |

> For best performance, copy `data/ollama/` to your local SSD if USB 2.0 read speeds are the bottleneck.

---

## Security & Privacy

- **Zero Footprint** — `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, and `CLAUDE_CONFIG_DIR` are all redirected to `data/`, keeping the host system clean.
- **No Telemetry** — Nothing is sent anywhere except your chosen AI provider.
- **API Key Safety** — Keys are stored only in `data/ai_settings.env` on your drive.
- **Approval Mode** — In Normal Mode the agent asks before any file write or shell command.
- **Resume Mode** — `RESUME.bat` always launches with approvals disabled (Limitless Mode); use `START.bat` → *Launch AI* when you want to be asked before every write or command.

---

## System Requirements

| Platform | Requirement |
|---|---|
| **Windows** | Windows 10 or later — Node.js is bundled, nothing else needed |
| **Linux** | `curl` (pre-installed on most distros) |
| **macOS** | `curl` (pre-installed) |

**Disk space:** ~150 MB on Linux/macOS (Node.js + engine) and ~550 MB on Windows (Node.js ~100 MB, engine ~40 MB, bundled Git for Windows ~390 MB). Local Ollama models require additional space (800 MB–8 GB depending on model).

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Node.js not found` | Run `START.bat` first — it downloads Node automatically |
| `Automatic Node.js download failed` | Check `engine/node-download.log`, allow `curl` through antivirus/firewall, or install Node.js manually from [nodejs.org/download](https://nodejs.org/en/download) and restart OpenClaude Portable |
| Stuck at `Installing OpenClaude Engine` on USB | Wait at least 10-15 minutes on slow USB media and check `engine/openclaude-engine-install.log`. For first-time setup, a USB 3.x port/drive or running the first install on internal storage and copying the completed folder back to USB is much faster |
| `EADDRINUSE: port 11435` | The speed proxy from a previous session is still running. Restart `START.bat` — it kills it automatically |
| `openclaude: dist/cli.mjs not found` | The engine install was interrupted. Pull the latest launcher and run `START.bat` again; it will repair incomplete installs automatically |
| `OpenClaude has moved to @twigpine/openclaude` | Run `START.bat` (or `./start.sh`) once — it migrates the old `@gitlawb/openclaude` engine to `@twigpine/openclaude` and upgrades the bundled Node.js to the required version automatically |
| `EBADENGINE` / the engine needs a newer Node.js | Delete the bundled runtime folder (`engine/node-win-x64`, `engine/node-linux-*`, or `engine/node-darwin-*`) and restart. The launcher downloads Node.js 24.22.2+ automatically; if that download fails, check `engine/node-download.log` |
| Old `@gitlawb\openclaude` folder persists after updating | Some files were locked (e.g. by a running instance). Close all OpenClaude windows and run `START.bat` again — leftover files are retried and removed on the next start |
| `npm error could not determine executable to run` | Pull the latest launcher. The app now runs the verified bundled OpenClaude binary instead of falling back to `npx` |
| `Claude Code on Windows requires git-bash` | Pull the latest launcher and run `START.bat` again; it installs/repairs bundled GitPortable and adds Git Bash to the launch environment |
| `'D_ARGS' is not recognized` | Old version of START.bat with nested if-blocks. Pull the latest version |
| Ollama response is very slow | Use a smaller model (`gemma3:1b`), or copy models to a local SSD |
| API key rejected | Verify your key at the provider's website; re-run option 4 to update it |
| Port 3000 already in use | The dashboard is already running — open `http://localhost:3000` directly |
| `openclaude` not found in PowerShell | Use `.\RESUME.bat <session-id>` instead of calling `openclaude` directly — see [Resuming a Session](#resuming-a-session-resumebat-windows) |

---

## License

MIT — use it, fork it, ship it.
