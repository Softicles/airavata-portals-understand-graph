# airavata-portals — Understand Anything Knowledge Graph

A snapshot of the [Understand Anything](https://github.com/anthropics) knowledge graph
generated for the [`airavata-portals`](https://github.com/apache/airavata-portals) monorepo
(Apache Airavata science-gateway portals, SDKs, and tools).

The graph is a machine-readable map of the codebase — files, symbols, and the
relationships between them — produced by statically analyzing the repository. It powers
the Understand Anything dashboard, which lets you explore the project visually instead of
reading source file by file.

## Snapshot

| | |
|---|---|
| Source repo | `apache/airavata-portals` |
| Analyzed commit | `30c816cd6dfedc1907bb809e78a0764721329a27` |
| Analyzed at | 2026-05-29 17:21 UTC |
| Files analyzed | 1521 |
| Graph format version | 1.0.0 |

## Contents

| File | Size | Description |
|------|------|-------------|
| `knowledge-graph.json` | ~3.7 MB | The graph itself: nodes (files, symbols, modules) and the edges (imports, calls, references) connecting them. |
| `fingerprints.json` | ~2.7 MB | Per-file content fingerprints used for incremental re-analysis, so only changed files are re-processed on subsequent runs. |
| `meta.json` | <1 KB | Snapshot metadata: source commit hash, timestamp, file count, and format version (shown in the table above). |
| `.understandignore` | <1 KB | `.gitignore`-style patterns controlling which files are excluded from analysis. |
| `start-understand-dashboard.sh` | — | Launcher for the local dashboard that visualizes the graph. |

## Viewing the graph

The graph is meant to be browsed in the Understand Anything dashboard. With the
Understand Anything plugin installed, point the launcher at a directory that contains an
`.understand-anything/` folder holding these files:

```bash
# 1. Place the graph where the launcher expects it
mkdir -p /path/to/project/.understand-anything
cp knowledge-graph.json fingerprints.json meta.json .understandignore \
   /path/to/project/.understand-anything/

# 2. Start the dashboard (opens a local Vite dev server)
./start-understand-dashboard.sh /path/to/project
```

If you omit the project directory, the script defaults to its own location. It requires
the Understand Anything plugin (it auto-discovers `packages/dashboard` from the plugin
install) and `pnpm`. Watch the output for the tokenized **Dashboard URL** line and open it
in your browser.

## Refreshing the snapshot

This repo is a point-in-time export. To update it, re-run the Understand Anything analysis
against `airavata-portals`, copy the regenerated `.understand-anything/*` files over the
ones here, then commit and push.
