#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 NAME" >&2
    exit 1
fi

raw_name="$1"
if [[ ! "$raw_name" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
    echo "NAME must match ^[A-Za-z][A-Za-z0-9]*$" >&2
    exit 1
fi

first_char_upper="$(printf '%s' "${raw_name:0:1}" | tr '[:lower:]' '[:upper:]')"
name_pascal="${first_char_upper}${raw_name:1}"
first_char_lower="$(printf '%s' "${name_pascal:0:1}" | tr '[:upper:]' '[:lower:]')"
name_camel="${first_char_lower}${name_pascal:1}"
created_date="$(date '+%d.%m.%Y')"

feature_template_dir="scripts/templates/Feature"
feature_destination_dir="Features/${name_pascal}"
tuist_feature_file="Tuist/ProjectDescriptionHelpers/Targets/Features/${name_pascal}.swift"
project_manifest="Project.swift"
app_manifest="Tuist/ProjectDescriptionHelpers/Targets/App.swift"

for required_path in "$feature_template_dir" "$project_manifest" "$app_manifest"; do
    if [[ ! -e "$required_path" ]]; then
        echo "Required path not found: $required_path" >&2
        exit 1
    fi
done

if [[ -e "$feature_destination_dir" ]]; then
    echo "Feature already exists: $feature_destination_dir" >&2
    exit 1
fi

if [[ -e "$tuist_feature_file" ]]; then
    echo "Tuist feature already exists: $tuist_feature_file" >&2
    exit 1
fi

# A fresh project has neither folder until its first feature.
mkdir -p "$(dirname "$feature_destination_dir")" "$(dirname "$tuist_feature_file")"
cp -R "$feature_template_dir" "$feature_destination_dir"

# Rename files/directories containing the feature placeholder.
while IFS= read -r -d '' path; do
    dir_name="$(dirname "$path")"
    base_name="$(basename "$path")"
    new_base_name="${base_name//__FEATURE__/$name_pascal}"

    if [[ "$new_base_name" != "$base_name" ]]; then
        mv "$path" "$dir_name/$new_base_name"
    fi
done < <(find "$feature_destination_dir" -depth -name '*__FEATURE__*' -print0)

# Fill placeholders without keeping a live template target in the app graph.
while IFS= read -r -d '' file; do
    perl -pi -e "s/__FEATURE__/${name_pascal}/g; s/__feature__/${name_camel}/g; s/__CREATED_DATE__/${created_date}/g" "$file"
done < <(find "$feature_destination_dir" -type f ! -name '.DS_Store' -print0)

cat > "$tuist_feature_file" <<TUIST
import Foundation

public let ${name_camel} = Feature(
	name: "${name_pascal}",
	dependencies: [
		.target(name: core.name),
		.target(name: design.name),
		.target(name: resources.name)
	],
	hasTests: true,
	hasTesting: true
)
TUIST

insert_feature_in_project_manifest() {
    local entry="$1"
    local file="$2"
    local tmp

    if grep -Eq "^[[:space:]]*${entry},?[[:space:]]*$" "$file"; then
        return
    fi

    tmp="$(mktemp)"

    awk -v entry="$entry" '
        BEGIN {
            inFeatures = 0
            inserted = 0
            held = ""
        }

        /^let features: \[Feature\] = \[[[:space:]]*\][[:space:]]*$/ {
            sub(/\[[[:space:]]*\][[:space:]]*$/, "[")
            print
            print "\t" entry
            print "]"
            inserted = 1
            next
        }

        /^let features: \[Feature\] = \[/ {
            inFeatures = 1
            print
            next
        }

        inFeatures {
            # The list uses no-trailing-comma style, so appending at the end
            # must add a comma to the previous last entry. Hold each line back
            # one step so it can still be amended when the bracket shows up.
            if ($0 ~ /^\]/) {
                if (!inserted) {
                    if (held != "") {
                        sub(/[[:space:]]*$/, "", held)
                        if (held !~ /,$/) {
                            held = held ","
                        }
                        print held
                        held = ""
                    }
                    print "\t" entry
                    inserted = 1
                }
                if (held != "") {
                    print held
                    held = ""
                }
                inFeatures = 0
                print
                next
            }

            if (held != "") {
                print held
                held = ""
            }

            if (!inserted && $0 ~ /^[[:space:]]*[A-Za-z0-9_]+,?[[:space:]]*$/) {
                current = $0
                gsub(/^[[:space:]]+/, "", current)
                sub(/,?[[:space:]]*$/, "", current)
                if (entry < current) {
                    print "\t" entry ","
                    inserted = 1
                    print
                    next
                }
            }

            held = $0
            next
        }

        {
            print
        }

        END {
            if (!inserted) {
                exit 2
            }
        }
    ' "$file" > "$tmp" || {
        rm -f "$tmp"
        echo "Failed to insert ${entry} into $file" >&2
        exit 1
    }

    mv "$tmp" "$file"
}

insert_dependency_in_app_manifest() {
    local entry="$1"
    local file="$2"
    local tmp

    if grep -Eq "^[[:space:]]*\.target\(${entry}\),?[[:space:]]*$" "$file"; then
        return
    fi

    tmp="$(mktemp)"

    awk -v entry="$entry" '
        BEGIN {
            inDeps = 0
            inserted = 0
            held = ""
        }

        /dependencies:[[:space:]]*\[/ {
            inDeps = 1
            print
            next
        }

        inDeps {
            # Features belong with internal target dependencies, before externals.
            if (!inserted && $0 ~ /^[[:space:]]*\.external\(/) {
                if (held != "") {
                    print held
                    held = ""
                }
                print "\t\t.target(" entry "),"
                inserted = 1
                print
                next
            }

            # Same no-trailing-comma handling as the features list: hold each
            # line back one step so the last entry can gain a comma when the
            # new dependency lands at the end.
            if ($0 ~ /^[[:space:]]*\],?[[:space:]]*$/) {
                if (!inserted) {
                    if (held != "") {
                        sub(/[[:space:]]*$/, "", held)
                        if (held !~ /,$/) {
                            held = held ","
                        }
                        print held
                        held = ""
                    }
                    print "\t\t.target(" entry ")"
                    inserted = 1
                }
                if (held != "") {
                    print held
                    held = ""
                }
                inDeps = 0
                print
                next
            }

            if (held != "") {
                print held
                held = ""
            }

            if (!inserted && $0 ~ /^[[:space:]]*\.target\([A-Za-z0-9_]+\),?[[:space:]]*$/) {
                current = $0
                gsub(/^[[:space:]]*\.target\(/, "", current)
                sub(/\),?[[:space:]]*$/, "", current)
                if (entry < current) {
                    print "\t\t.target(" entry "),"
                    inserted = 1
                    print
                    next
                }
            }

            held = $0
            next
        }

        {
            print
        }

        END {
            if (!inserted) {
                exit 2
            }
        }
    ' "$file" > "$tmp" || {
        rm -f "$tmp"
        echo "Failed to insert .target(${entry}) into $file" >&2
        exit 1
    }

    mv "$tmp" "$file"
}

insert_feature_in_project_manifest "$name_camel" "$project_manifest"
insert_dependency_in_app_manifest "$name_camel" "$app_manifest"

echo "🎉 Created feature ${name_pascal}."
echo "- ${feature_destination_dir}"
echo "- ${tuist_feature_file}"
echo "- Updated ${project_manifest}"
echo "- Updated ${app_manifest}"
