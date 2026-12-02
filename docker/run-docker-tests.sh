#!/usr/bin/env bash
# Run Docker-based tests for mise-postgres-binary using Docker Buildx Bake
#
# Usage:
#   ./docker/run-docker-tests.sh           # Run all default tests
#   ./docker/run-docker-tests.sh debian    # Run all Debian targets
#   ./docker/run-docker-tests.sh alpine    # Run all Alpine targets
#   ./docker/run-docker-tests.sh arm64     # Run ARM64 tests (requires QEMU or ARM host)
#   ./docker/run-docker-tests.sh ci        # Run minimal CI targets
#
# Export GITHUB_TOKEN to avoid anonymous GitHub API rate limits (optional).

set -euo pipefail

cd "$(dirname "$0")/.."

FILTER="${1:-default}"

echo "=== mise-postgres-binary Docker Tests ==="
echo "Target: $FILTER"
echo ""

resolve_targets() {
    docker buildx bake --print "$1" 2>/dev/null | jq -r '.target | keys[]'
}

build_and_test_group() {
    local group="$1"
    local targets=()
    while IFS= read -r target; do
        targets+=("$target")
    done < <(resolve_targets "$group")

    echo "=== Building: $group ==="
    if ! docker buildx bake "$group"; then
        echo "FAIL: Build failed for $group"
        return 1
    fi

    local failed=0
    for target in "${targets[@]}"; do
        echo "--- Testing: $target ---"
        if docker run --rm -e GITHUB_TOKEN "mise-postgres-${target}"; then
            echo "PASS: $target"
        else
            echo "FAIL: $target"
            failed=1
        fi
    done

    return $failed
}

FAILED=0
build_and_test_group "$FILTER" || FAILED=1

echo ""
if [ "$FAILED" -eq 0 ]; then
    echo "=== All tests passed ==="
    exit 0
else
    echo "=== Some tests failed ==="
    exit 1
fi
