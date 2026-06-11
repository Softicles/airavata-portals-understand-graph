#!/usr/bin/env bash
#
# Start the Understand Anything dashboard to visualize this project's knowledge graph.
#
# Usage: ./start-understand-dashboard.sh [project-dir]
#   project-dir defaults to the directory containing this script.
#
set -euo pipefail

# --- Resolve the project directory (must contain .understand-anything/knowledge-graph.json) ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${1:-$SCRIPT_DIR}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

if [ ! -f "$PROJECT_DIR/.understand-anything/knowledge-graph.json" ]; then
  echo "No knowledge graph found at $PROJECT_DIR/.understand-anything/knowledge-graph.json"
  echo "Run /understand first to analyze this project."
  exit 1
fi

# --- Find the understand-anything plugin root (contains packages/dashboard) ---
SKILL_REAL=$(realpath ~/.agents/skills/understand-dashboard 2>/dev/null || readlink -f ~/.agents/skills/understand-dashboard 2>/dev/null || echo "")
SELF_RELATIVE=$([ -n "$SKILL_REAL" ] && cd "$SKILL_REAL/../.." 2>/dev/null && pwd || echo "")

# Newest versioned install under the Claude Code plugin cache, if present.
CACHE_LATEST=$(ls -d "$HOME"/.claude/plugins/cache/understand-anything/understand-anything/*/ 2>/dev/null | sort -V | tail -1)
CACHE_LATEST="${CACHE_LATEST%/}"

PLUGIN_ROOT=""
for candidate in \
  "${CLAUDE_PLUGIN_ROOT:-}" \
  "$HOME/.understand-anything-plugin" \
  "$SELF_RELATIVE" \
  "$CACHE_LATEST" \
  "$HOME/.claude/plugins/marketplaces/understand-anything/understand-anything-plugin" \
  "$HOME/understand-anything/understand-anything-plugin"; do
  if [ -n "$candidate" ] && [ -d "$candidate/packages/dashboard" ]; then
    PLUGIN_ROOT="$candidate"; break
  fi
done

if [ -z "$PLUGIN_ROOT" ]; then
  echo "Error: Cannot find the understand-anything plugin root (packages/dashboard)."
  echo "Make sure the understand-anything plugin is installed."
  exit 1
fi

DASHBOARD_DIR="$PLUGIN_ROOT/packages/dashboard"
echo "Plugin root:  $PLUGIN_ROOT"
echo "Project dir:  $PROJECT_DIR"

# --- Install deps and build the core package the dashboard depends on ---
cd "$DASHBOARD_DIR"
pnpm install --frozen-lockfile 2>/dev/null || pnpm install
cd "$PLUGIN_ROOT" && pnpm --filter @understand-anything/core build

# --- Launch the Vite dev server pointed at this project's knowledge graph ---
cd "$DASHBOARD_DIR"
echo
echo "Starting dashboard... watch for the tokenized 'Dashboard URL' line below."
echo
exec env GRAPH_DIR="$PROJECT_DIR" npx vite --host 127.0.0.1
