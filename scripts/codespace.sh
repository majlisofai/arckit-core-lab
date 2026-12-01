#!/usr/bin/env bash
# ArcKit Core Lab Codespace Service Manager
# In Codespaces, services run as processes in the dev container.
# For ArcKit Core, there are no external services - all commands run on host.

set -euo pipefail

ACTION="${1:-help}"
PROFILE="${2:-all}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

case "$ACTION" in
    up)
        echo "=== Starting ArcKit Core Lab Environment (Codespace) ==="
        echo "Profile: $PROFILE"
        echo ""
        echo "ArcKit Core runs on host - no external services to start."
        echo "Python environment: $(python3 --version)"
        echo "Dependencies: $(uv pip list | wc -l) packages"
        echo ""
        echo "Environment ready for labs."
        ;;
    down)
        echo "=== Stopping ArcKit Core Lab Environment ==="
        echo "No services to stop."
        ;;
    clean)
        echo "=== Cleaning ArcKit Core Lab Environment ==="
        rm -rf projects/001-benefits-platform/
        rm -rf research/
        rm -rf docs/
        rm -rf okf-bundle/
        rm -rf overlay-scaffold/
        rm -rf data/
        echo "Clean complete."
        ;;
    status)
        echo "=== ArcKit Core Lab Status ==="
        echo "Python: $(python3 --version)"
        echo "Git: $(git --version)"
        echo "Project artifacts: $(ls -1 projects/ 2>/dev/null | wc -l) projects"
        echo "Data files: $(ls -1 data/ 2>/dev/null | wc -l) files"
        ;;
    logs)
        SERVICE="${2:-}"
        echo "=== Logs for $SERVICE ==="
        echo "No service logs - ArcKit Core runs on host."
        ;;
    restart|stop|start)
        SERVICE="${2:-}"
        echo "=== $ACTION $SERVICE ==="
        echo "No services to manage - ArcKit Core runs on host."
        ;;
    urls)
        echo "=== ArcKit Core Lab URLs ==="
        echo "No network services - all commands run locally"
        echo "Repository: $REPO_ROOT"
        ;;
    *)
        echo "Usage: $0 {up|down|clean|status|logs|restart|stop|start|urls} [profile|service]"
        echo ""
        echo "Commands:"
        echo "  up [profile]      Start environment (profile: all, generator)"
        echo "  down              Stop environment"
        echo "  clean             Remove all generated artifacts"
        echo "  status            Show environment status"
        echo "  logs <service>    Show service logs"
        echo "  restart <service> Restart a service"
        echo "  stop <service>    Stop a service"
        echo "  start <service>   Start a service"
        echo "  urls              Print service endpoints"
        exit 1
        ;;
esac