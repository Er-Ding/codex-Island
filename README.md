# Codex Island

A lightweight macOS Dynamic Island utility for monitoring your Codex token usage and remaining quota in real time—without breaking flow.

## Why I Built This

When running long autonomous coding sessions with AI agents, hitting rate limits or losing track of remaining token budgets mid-task breaks momentum. **Codex Island** lives right in the macOS notch so you can track usage at a glance while staying in your editor or terminal.

## Highlights

- **Live Notch Indicator** — Keeps remaining Codex token quota visible in a compact Dynamic Island overlay without cluttering your workspace.
- **Native Swift Architecture** — Built with Swift Package Manager (`Package.swift`) for low CPU and memory overhead.
- **Tested & Modular** — Structured across dedicated `Sources/`, `Tests/`, and build `scripts/`, with version history tracked in `CHANGELOG.md`.
- **Cross-Platform Exploration** — Includes a `windows/` workspace alongside the primary macOS client.

## Quick Start

### Requirements

- macOS with Swift toolchain / Xcode installed
- Codex CLI / local Codex environment

### Build & Test

```bash
git clone [https://github.com/Er-Ding/codex-Island.git](https://github.com/Er-Ding/codex-Island.git)
cd codex-Island
swift build
swift test
