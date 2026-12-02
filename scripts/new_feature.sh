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
strings_file="TemplateResources/Resources/en.lproj/Localizable.strings"

for required_path in "$feature_template_dir" "$project_manifest" "$app_manifest" "$strings_file"; do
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

# Inserts `prefix name suffix` into the list that opens on the first line matching `start_regex`, keeping the
# list sorted and every separator valid. The new entry may land first, in the middle or last, and the list may
# end with or without a trailing comma. An empty list written on one line (`= []`) is opened up around the entry.
# Lines that are not plain entries (comments, blank lines) are kept as they are and never compared.
insert_sorted_entry() {
    local file="$1"
    local start_regex="$2"
    local indent="$3"
    local prefix="$4"
    local suffix="$5"
    local name="$6"
    local tmp

    tmp="$(mktemp)"

    # The regex goes through the environment: `-v` would strip the backslashes that escape its brackets. The C
    # locale makes the comparison byte by byte, the same on every machine.
    START_REGEX="$start_regex" LC_ALL=C awk -v indent="$indent" -v prefix="$prefix" -v suffix="$suffix" -v name="$name" '
        # The entry name on `line`, or "" when the line is not a plain `prefix NAME suffix` entry.
        function entry_name(line,    s, middle) {
            s = line
            sub(/^[[:space:]]+/, "", s)
            sub(/[[:space:]]+$/, "", s)
            sub(/,$/, "", s)
            if (length(s) <= length(prefix) + length(suffix)) return ""
            if (substr(s, 1, length(prefix)) != prefix) return ""
            if (substr(s, length(s) - length(suffix) + 1) != suffix) return ""
            middle = substr(s, length(prefix) + 1, length(s) - length(prefix) - length(suffix))
            return middle ~ /^[A-Za-z0-9_]+$/ ? middle : ""
        }

        { lines[NR] = $0 }

        END {
            start = ENVIRON["START_REGEX"]
            for (i = 1; i <= NR && !list_open; i++) if (lines[i] ~ start) list_open = i
            if (!list_open) exit 2

            entry = indent prefix name suffix

            # `= []`: no closing line to look for. The bracket pair splits around the entry, and the closing one
            # takes the indentation of the opening line and whatever followed it (a comma).
            if (match(lines[list_open], /\[[[:space:]]*\][[:space:]]*,?[[:space:]]*$/)) {
                head = substr(lines[list_open], 1, RSTART)
                tail = substr(lines[list_open], RSTART + 1)
                gsub(/[[:space:]]+/, "", tail)
                match(lines[list_open], /^[[:space:]]*/)
                close_indent = substr(lines[list_open], 1, RLENGTH)
                for (i = 1; i <= NR; i++) {
                    if (i == list_open) {
                        print head
                        print entry
                        print close_indent tail
                    } else {
                        print lines[i]
                    }
                }
                exit 0
            }

            for (i = list_open + 1; i <= NR && !list_close; i++) if (lines[i] ~ /^[[:space:]]*\],?[[:space:]]*$/) list_close = i
            if (!list_close) exit 2

            last = 0
            insert_at = 0
            for (i = list_open + 1; i < list_close; i++) {
                current = entry_name(lines[i])
                if (current == "") continue
                last = i
                if (!insert_at && name < current) insert_at = i
            }

            for (i = 1; i <= NR; i++) {
                if (i == insert_at) {
                    # Another entry follows, so this one always takes a comma.
                    print entry ","
                } else if (!insert_at && !last && i == list_close) {
                    print entry
                }

                if (!insert_at && i == last) {
                    if (lines[i] ~ /,[[:space:]]*$/) {
                        print lines[i]
                        print entry ","
                    } else {
                        # The old last entry gains the comma the list was missing; the new last one keeps the style.
                        line = lines[i]
                        sub(/[[:space:]]+$/, "", line)
                        print line ","
                        print entry
                    }
                } else {
                    print lines[i]
                }
            }
        }
    ' "$file" > "$tmp" || {
        rm -f "$tmp"
        echo "Failed to insert ${prefix}${name}${suffix} into $file" >&2
        exit 1
    }

    mv "$tmp" "$file"
}

insert_feature_in_project_manifest() {
    local entry="$1"
    local file="$2"

    if grep -Eq "^[[:space:]]*${entry},?[[:space:]]*$" "$file"; then
        return
    fi

    insert_sorted_entry "$file" '^let features: \[Feature\] = \[' $'\t' "" "" "$entry"
}

insert_dependency_in_app_manifest() {
    local entry="$1"
    local file="$2"

    if grep -Eq "^[[:space:]]*\.target\(${entry}\),?[[:space:]]*$" "$file"; then
        return
    fi

    insert_sorted_entry "$file" 'dependencies:[[:space:]]*\[' $'\t\t' ".target(" ")" "$entry"
}

# Adds `"key" = "value";` to a `.strings` file in key order. The view's `typealias Texts = L10n.<Feature>` needs at
# least one `<feature>.…` key: the strings file is what the `L10n.<Feature>` namespace is generated from.
insert_localization_key() {
    local key="$1"
    local value="$2"
    local file="$3"
    local tmp

    if grep -Fq "\"${key}\" =" "$file"; then
        return
    fi

    tmp="$(mktemp)"

    LC_ALL=C awk -v key="$key" -v value="$value" '
        { lines[NR] = $0 }

        END {
            entry = "\"" key "\" = \"" value "\";"
            last = 0
            insert_at = 0
            for (i = 1; i <= NR; i++) {
                if (match(lines[i], /^"[^"]+"/)) {
                    current = substr(lines[i], 2, RLENGTH - 2)
                    last = i
                    if (!insert_at && key < current) insert_at = i
                }
            }

            for (i = 1; i <= NR; i++) {
                if (i == insert_at) print entry
                print lines[i]
                if (!insert_at && i == last) print entry
            }
            if (!insert_at && !last) print entry
        }
    ' "$file" > "$tmp" || {
        rm -f "$tmp"
        echo "Failed to insert ${key} into $file" >&2
        exit 1
    }

    mv "$tmp" "$file"
}

insert_feature_in_project_manifest "$name_camel" "$project_manifest"
insert_dependency_in_app_manifest "$name_camel" "$app_manifest"
insert_localization_key "${name_camel}.title" "$name_pascal" "$strings_file"

echo "🎉 Created feature ${name_pascal}."
echo "- ${feature_destination_dir}"
echo "- ${tuist_feature_file}"
echo "- Updated ${project_manifest}"
echo "- Updated ${app_manifest}"
echo "- Added \"${name_camel}.title\" to ${strings_file}"
