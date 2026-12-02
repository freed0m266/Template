#!/usr/bin/env bash
#
# Runs the snapshot tests on both canonical simulators at once.
#
# Usage: scripts/snapshots.sh [--record[=MODE]] [FILTER...]
#
#   --record        Re-record every reference the run reaches (MODE "all").
#   --record=MODE   SnapshotTesting's record mode: all, failed, missing or never.
#                   Without it a run records only references missing on disk.
#   FILTER          Run only the test classes or modules whose name contains it,
#                   e.g. "Onboarding" or "IconSnapshots".
#
# A recorded reference fails its test on purpose, so after recording run the
# script again without --record: that run must pass.
#
# The devices and runtime below must match the canonical list in
# TemplateTesting/Tests/AssertSnapshot.swift, which fails on any other simulator.

set -euo pipefail

cd "$(dirname "$0")/.."

# The app's name: the workspace, its scheme, the module folders and the simulators all carry it.
app_name="Template"

runtime_id="com.apple.CoreSimulator.SimRuntime.iOS-27-2"
device_types=(
    "com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro-Max"
    "com.apple.CoreSimulator.SimDeviceType.iPhone-13-mini"
)
# Only simulators of these names are used, and they are created when missing. The app's prefix keeps them apart from
# other projects' simulators of the same type — a run of theirs at the same time would break this one.
device_names=(
    "$app_name iPhone 18 Pro Max"
    "$app_name iPhone 13 mini"
)

usage() {
    sed -n '3,17p' "$0" | sed 's/^# \{0,1\}//'
}

record_mode=""
filters=()
for argument in "$@"; do
    case "$argument" in
        -h|--help)
            usage
            exit 0
            ;;
        --record)
            record_mode="all"
            ;;
        --record=*)
            record_mode="${argument#--record=}"
            ;;
        -*)
            echo "Unknown option: $argument" >&2
            usage >&2
            exit 1
            ;;
        *)
            filters+=("$argument")
            ;;
    esac
done

case "$record_mode" in
    ""|all|failed|missing|never) ;;
    *)
        echo "Unknown record mode: $record_mode (use all, failed, missing or never)" >&2
        exit 1
        ;;
esac

if [[ ! -d "$app_name.xcworkspace" ]]; then
    echo "$app_name.xcworkspace not found – run 'tuist generate' first." >&2
    exit 1
fi

# MARK: - Snapshot test classes

matches_filters() {
    [[ ${#filters[@]} -eq 0 ]] && return 0

    local name
    for name in "$@"; do
        local filter
        for filter in "${filters[@]}"; do
            if [[ "$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')" == *"$(printf '%s' "$filter" | tr '[:upper:]' '[:lower:]')"* ]]; then
                return 0
            fi
        done
    done
    return 1
}

# Test sources live in Features/<Name>/Tests and in the shared modules' own Tests folders (<App>UI/Tests, …). Only the
# folders that exist are searched: a fresh project has no Features folder yet.
search_dirs=()
for dir in Features "$app_name"*/Tests; do
    if [[ -d "$dir" ]]; then
        search_dirs+=("$dir")
    fi
done

# A test file's folder names its target: Features/<Name>/Tests → <Name>_Tests, <App>UI/Tests → <App>UI_Tests.
only_testing=()
if [[ ${#search_dirs[@]} -gt 0 ]]; then
    while IFS= read -r file; do
        module="$(printf '%s' "$file" | sed -E 's#^(Features/)?([^/]+)/Tests/.*#\2#')"
        target="${module}_Tests"

        # A commented-out class does not start its line with `class`, so it is left out.
        while IFS= read -r class; do
            if matches_filters "$class" "$module"; then
                only_testing+=("-only-testing:${target}/${class}")
            fi
        done < <(sed -nE 's/^[[:space:]]*(final[[:space:]]+)?class[[:space:]]+([A-Za-z0-9_]+)[[:space:]]*:[[:space:]]*XCTestCase.*/\2/p' "$file")
    done < <(grep -rlE --include='*.swift' '^[[:space:]]*AssertSnapshot\(' "${search_dirs[@]}" | grep '/Tests/' | sort)
fi

if [[ ${#only_testing[@]} -eq 0 ]]; then
    echo "No snapshot test class matches: ${filters[*]-}" >&2
    exit 1
fi

# MARK: - Simulators

if ! xcrun simctl list runtimes available -j | python3 -c '
import json, sys
sys.exit(0 if any(r["identifier"] == sys.argv[1] for r in json.load(sys.stdin)["runtimes"]) else 1)
' "$runtime_id"; then
    echo "Runtime $runtime_id is not installed – see CLAUDE.md, Tests and snapshots." >&2
    exit 1
fi

# Prints the udid of the available simulator of the given type and name on the canonical runtime;
# prints nothing when there is none.
find_simulator() {
    xcrun simctl list devices available -j | python3 -c '
import json, sys
runtime, device_type, name = sys.argv[1:4]
devices = json.load(sys.stdin)["devices"].get(runtime, [])
matches = [d for d in devices if d.get("deviceTypeIdentifier") == device_type and d["name"] == name]
print(matches[0]["udid"] if matches else "")
' "$runtime_id" "$1" "$2"
}

destinations=()
for index in "${!device_types[@]}"; do
    device_type="${device_types[$index]}"
    device_name="${device_names[$index]}"
    udid="$(find_simulator "$device_type" "$device_name")"

    if [[ -z "$udid" ]]; then
        echo "Creating simulator '$device_name' on $runtime_id"
        udid="$(xcrun simctl create "$device_name" "$device_type" "$runtime_id")"
    fi

    echo "Simulator: $device_name ($udid)"
    destinations+=(-destination "platform=iOS Simulator,id=$udid")
done

# MARK: - Run

output_dir="$(mktemp -d -t "$(printf '%s' "$app_name" | tr '[:upper:]' '[:lower:]')-snapshots")"
log_file="$output_dir/xcodebuild.log"
result_bundle="$output_dir/Snapshots.xcresult"

# xcodebuild hands TEST_RUNNER_-prefixed variables to the test process without the prefix.
export TEST_RUNNER_SNAPSHOT_ARTIFACTS="$output_dir/artifacts"
if [[ -n "$record_mode" ]]; then
    export TEST_RUNNER_SNAPSHOT_TESTING_RECORD="$record_mode"
fi

echo "Snapshot classes: ${#only_testing[@]}, record mode: ${record_mode:-missing (default)}"
echo "Building and testing… full log: $log_file"

set +e
# Without `-collect-test-diagnostics never`, every failing run (a recording run included) waits over ten minutes
# after the last test for `simctl diagnose`. The snapshot diffs are test attachments and stay in the result bundle
# either way.
xcodebuild test \
    -workspace "$app_name.xcworkspace" \
    -scheme "$app_name-Workspace" \
    -resultBundlePath "$result_bundle" \
    -collect-test-diagnostics never \
    "${destinations[@]}" \
    "${only_testing[@]}" \
    2>&1 \
    | tee "$log_file" \
    | grep --line-buffered -E "^Test case '.*' failed|\.swift:[0-9]+:[0-9]+: error:|^\*\* (BUILD|TEST) " \
    | sed -E "s/^Test case '([^']*)' failed on '([^']*) - [^']*'.*/✗ \1 – \2/"
status=${PIPESTATUS[0]}
set -e

passed="$(grep -cE "^Test case '.*' passed" "$log_file" || true)"
failed="$(grep -cE "^Test case '.*' failed" "$log_file" || true)"
echo
echo "Passed: $passed, failed: $failed"

if [[ $status -ne 0 && $passed -eq 0 && $failed -eq 0 ]]; then
    if grep -qE "\.swift:[0-9]+:[0-9]+: error:" "$log_file"; then
        echo "Nothing ran – the build failed. After switching branches or adding files, run 'tuist generate' first."
    else
        echo "Nothing ran – xcodebuild stopped with exit code $status before any test; see the log."
    fi
elif [[ $failed -gt 0 ]]; then
    if [[ -n "$record_mode" && "$record_mode" != "never" ]]; then
        echo "Recorded references fail their test on purpose – run again without --record to verify them."
    fi
    echo "Reference, new image and difference of every failure: open \"$result_bundle\""
fi

exit "$status"
