#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$project_dir"
module_cache="$project_dir/.build/task-check-module-cache"
mkdir -p "$module_cache"
export CLANG_MODULE_CACHE_PATH="$module_cache"

swiftc -module-cache-path "$module_cache" \
  Sources/CodexIsland/TaskSideChatTitle.swift \
  Sources/CodexIsland/TaskActivityDecoder.swift \
  Sources/CodexIsland/TaskActivityClient.swift \
  Sources/CodexIsland/TaskActivityStore.swift \
  Sources/CodexIsland/TaskNavigator.swift \
  Sources/CodexIsland/TaskTerminalNavigator.swift \
  Sources/CodexIsland/TaskVSCodeNavigator.swift \
  Sources/CodexIsland/TaskSideChatNavigator.swift \
  Tests/TaskActivityChecks.swift \
  -o .build/task-activity-checks

.build/task-activity-checks
