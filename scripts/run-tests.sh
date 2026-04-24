#!/usr/bin/env bash
# run-tests.sh – Execute test suites for both applications and aggregate results.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

JAVA_APP_DIR="${PROJECT_ROOT}/java-app"
ANGULAR_APP_DIR="${PROJECT_ROOT}/angular-app"

JAVA_FAILED=0
ANGULAR_FAILED=0

# ──────────────────────────────────────────────
# Helper
# ──────────────────────────────────────────────
print_header() {
    echo ""
    echo "════════════════════════════════════════════"
    echo "  $1"
    echo "════════════════════════════════════════════"
}

print_result() {
    local app="$1"
    local status="$2"
    if [ "$status" -eq 0 ]; then
        echo "  ✅ $app tests PASSED"
    else
        echo "  ❌ $app tests FAILED"
    fi
}

# ──────────────────────────────────────────────
# Java (Gradle)
# ──────────────────────────────────────────────
print_header "Java – Workshop Organizer"

if [ ! -d "$JAVA_APP_DIR" ]; then
    echo "  ⚠️  Java app directory not found: $JAVA_APP_DIR"
    JAVA_FAILED=1
else
    cd "$JAVA_APP_DIR"

    if [ ! -f "gradlew" ]; then
        echo "  ⚠️  gradlew not found – skipping Java tests"
        JAVA_FAILED=1
    else
        chmod +x gradlew
        if ./gradlew clean test --no-daemon; then
            JAVA_FAILED=0
            echo "  📄 JUnit reports: $JAVA_APP_DIR/build/test-results/test/"
        else
            JAVA_FAILED=1
        fi
    fi
fi

print_result "Java" "$JAVA_FAILED"

# ──────────────────────────────────────────────
# Angular (Karma / Jasmine)
# ──────────────────────────────────────────────
print_header "Angular – Olympic Games Tracker"

if [ ! -d "$ANGULAR_APP_DIR" ]; then
    echo "  ⚠️  Angular app directory not found: $ANGULAR_APP_DIR"
    ANGULAR_FAILED=1
else
    cd "$ANGULAR_APP_DIR"

    if [ ! -f "package.json" ]; then
        echo "  ⚠️  package.json not found – skipping Angular tests"
        ANGULAR_FAILED=1
    else
        npm ci --cache .npm --prefer-offline
        if npm test; then
            ANGULAR_FAILED=0
        else
            ANGULAR_FAILED=1
        fi
    fi
fi

print_result "Angular" "$ANGULAR_FAILED"

# ──────────────────────────────────────────────
# Summary
# ──────────────────────────────────────────────
print_header "Summary"
print_result "Java" "$JAVA_FAILED"
print_result "Angular" "$ANGULAR_FAILED"
echo ""

TOTAL_FAILED=$(( JAVA_FAILED + ANGULAR_FAILED ))
if [ "$TOTAL_FAILED" -eq 0 ]; then
    echo "  ✅ All tests passed!"
    exit 0
else
    echo "  ❌ $TOTAL_FAILED suite(s) failed."
    exit 1
fi
