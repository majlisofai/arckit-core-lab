#!/usr/bin/env bash
# ArcKit Core Lab Services Script
# Provides service URLs and smoke checks for explicit command style.
# For ArcKit Core, there are no network services - all commands run locally.

set -euo pipefail

ACTION="${1:-help}"

case "$ACTION" in
    urls)
        echo "=== ArcKit Core Lab Services ==="
        echo "No network services - all ArcKit commands run on host"
        echo ""
        echo "Local endpoints:"
        echo "  Git repository: $(pwd)"
        echo "  AI Assistant: Your configured platform (Claude Code, Codex CLI, Gemini CLI, etc.)"
        echo "  Data files: ./data/"
        echo "  Project artifacts: ./projects/"
        echo "  Research artifacts: ./research/"
        echo "  Documentation: ./docs/"
        ;;
    smoke)
        echo "Running smoke checks..."
        exec ./smoke-test.sh "$(pwd)"
        ;;
    *)
        echo "Usage: $0 {urls|smoke}"
        echo ""
        echo "Commands:"
        echo "  urls   Print service endpoints (none for ArcKit Core)"
        echo "  smoke  Run smoke checks"
        exit 1
        ;;
esac