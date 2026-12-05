# OpenClaude Portable 2.0

Major engine update: the OpenClaude npm package moved and now requires a newer Node.js runtime. Both changes are handled automatically — existing portable installations are migrated on the next start, no manual `npm` commands needed.

## Highlights

- **New engine package** — `@gitlawb/openclaude` → `@twigpine/openclaude` (v0.34.0)
- **New bundled runtime** — Node.js 22.14.0 → 24.22.2 (required by the new engine, Node ≥ 24.22.1)
- **Automatic migration** — old engine files, lockfile entries, and dependencies are cleaned up on first launch
- **Zero manual steps** — `git pull` (or copy the launcher) and start as usual

## Engine & launchers

- `START.bat` and `start.sh` now handle every state: fresh install, legacy `@gitlawb` migration, incomplete-install repair, and regular updates.
- Legacy installs are detected via the engine folder, `package.json`, and `package-lock.json`, then migrated to `@twigpine/openclaude` before the new engine is installed.
- The update check queries the new package; a second safety net migrates leftovers if a previous cleanup was blocked by locked files.
- Windows: `tools/install-openclaude-engine.ps1` performs the migration and writes a clean UTF-8 `package.json` (no BOM).
- Windows: `RESUME.bat` uses the new engine path, with a fallback to the old one.

## Runtime

- Bundled Node.js is upgraded automatically when the installed version does not match 24.22.2.
- Stale `node-v*` extraction folders are cleaned up before a new runtime is installed.

## Dashboard

- Version and update endpoints read and install `@twigpine/openclaude`.
- Uses the bundled `npm`, so updates work without a system-wide Node.js installation.
- The dashboard's update button migrates legacy engine files before installing.

## Documentation

- New README chapter **“Resuming a Session”** documenting `RESUME.bat` parameters (`<session-id>`, `--resume <session-id>`, `--cwd <directory>`) with examples.
- New README section **“Launcher flags”** documenting `--offline` and `--quick`.
- README corrected for repository link, download and disk sizes, project structure, and troubleshooting (migration notice, `EBADENGINE`, leftover legacy files).

## Upgrading

1. Close OpenClaude.
2. Update the launcher files (`git pull` or copy the new files over the old ones).
3. Start `START.bat` (Windows) or `./start.sh` (Linux/macOS).

The first launch after the update downloads Node.js (~35 MB) and the engine (~20 MB). On USB 2.0 drives this one-time step is noticeably faster from internal storage or a USB 3.x port.

## Compatibility

- `data/` — sessions, agent memory, and API keys — is untouched and remains shared across Windows, Linux, and macOS.
- `engine/` and `data/` stay git-ignored; runtimes and engines are installed into them on first start.
- No changes to provider configuration, API keys, or CLI flags are required.
