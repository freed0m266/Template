#!/usr/bin/env bash

# One-shot project bootstrap for the Template repository.
# Renames Template → <ProjectName>, strips the template-only doc sections and the template's own
# maintenance tasks (02 and up), asks for the Apple Developer Team ID (optional), resolves and
# generates the Xcode project via Tuist, then removes the bootstrap artefacts (rename +
# doc-finalize scripts, template git history, this script).
#
# Run exactly ONCE, immediately after cloning the template.

set -euo pipefail

usage() {
	cat <<'EOF'
Usage:
  ./setup.sh <ProjectName>

Description:
  One-shot bootstrap. Run exactly once right after cloning the template:
    1. Renames Template → <ProjectName> across files, directories, and project root
    2. Strips the template-only sections out of the Markdown docs and deletes the
       template's own maintenance tasks (tasks/02 and up; 01-example-task.md stays)
    3. Asks for your Apple Developer Team ID and wires it into code signing (Enter to skip)
    4. Installs Tuist dependencies (`tuist install`) and generates the Xcode project (`tuist generate`)
    5. Removes template git history and bootstrap scripts (rename_project.sh, finalize_docs.sh,
       and this script)

  Arguments:
    <ProjectName>   Must start with a letter; letters and digits only. E.g. "Keymoji".

  After it finishes, initialize fresh source control:
    git init && git add . && git commit -m "🎉 Create a project"
EOF
}

if [[ $# -ne 1 ]]; then
	usage
	exit 1
fi

NEW_NAME="$1"
if [[ ! "$NEW_NAME" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
	echo "Error: ProjectName must start with a letter and contain only letters and digits." >&2
	exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
NEW_PROJECT_DIR="$PARENT_DIR/$NEW_NAME"

cd "$SCRIPT_DIR"

if [[ -e "$NEW_PROJECT_DIR" && "$NEW_PROJECT_DIR" != "$SCRIPT_DIR" ]]; then
	echo "Error: target directory already exists: $NEW_PROJECT_DIR" >&2
	exit 1
fi

if ! command -v tuist >/dev/null 2>&1; then
	echo "Error: tuist is not installed. Install via: curl -Ls https://install.tuist.io | bash" >&2
	exit 1
fi

for script in rename_project.sh finalize_docs.sh; do
	if [[ ! -f "scripts/$script" ]]; then
		echo "Error: scripts/$script not found — has setup already run?" >&2
		exit 1
	fi
done

# Both scripts derive the project root from their own location, so we move them from
# scripts/ to the project root for their passes. (Leaving them in scripts/ would only
# process files inside that subdirectory.)
mv scripts/rename_project.sh ./rename_project.sh
mv scripts/finalize_docs.sh ./finalize_docs.sh

echo "==> Renaming Template -> $NEW_NAME..."
./rename_project.sh "$NEW_NAME"

# rename_project.sh renames the project root only when its name contains `Template`. A clone
# into any other directory (`git clone … template` gives a lowercase one) keeps its name, so
# move it to <ProjectName> here — every later step and the printed next steps expect that path.
if [[ ! -d "$NEW_PROJECT_DIR" ]]; then
	mv "$SCRIPT_DIR" "$NEW_PROJECT_DIR"
	echo "moved root: $SCRIPT_DIR -> $NEW_PROJECT_DIR"
fi

# Our cwd path string is now stale — the file descriptor still resolves, but explicit `cd` to
# the new path keeps relative commands sane for the rest of the script.
cd "$NEW_PROJECT_DIR"

# The rename deliberately leaves the English word "template" alone, so the docs still carry
# the sections that only made sense before this script ran. Strip them now that the names
# are final. The template's own maintenance tasks go in the same pass.
echo
echo "==> Finalizing documentation..."
./finalize_docs.sh "$NEW_NAME"

# Optionally replace the empty `TeamID.placeholder` with a real, named Apple Developer team so
# the generated project has DEVELOPMENT_TEAM set from day one. Skippable — the template builds
# fine unsigned (see TeamID.swift).
echo
echo "==> Configuring code signing..."
TEAM_ID=""
if [[ -t 0 ]]; then
	while true; do
		read -r -p "Apple Developer Team ID (Enter to skip): " TEAM_ID
		if [[ -z "$TEAM_ID" || "$TEAM_ID" =~ ^[A-Z0-9]{10}$ ]]; then
			break
		fi
		echo "Invalid Team ID: expected 10 uppercase letters/digits, e.g. DSKL7YS6PW." >&2
	done
else
	echo "Non-interactive shell — skipping Team ID setup."
fi

if [[ -z "$TEAM_ID" ]]; then
	echo "Signing left unconfigured (TeamID.placeholder); set it later in Tuist/ProjectDescriptionHelpers/TeamID.swift."
else
	while true; do
		read -r -p "Swift constant name for the team (e.g. freedomMartin): " TEAM_CONSTANT
		if [[ "$TEAM_CONSTANT" =~ ^[a-z][A-Za-z0-9]*$ ]]; then
			break
		fi
		echo "Invalid name: must be a lowerCamelCase Swift identifier (letters/digits, lowercase first)." >&2
	done

	cat > Tuist/ProjectDescriptionHelpers/TeamID.swift <<EOF
import Foundation

/// The Apple Developer team identifier, wrapped in a value type so signing settings read as
/// \`.$TEAM_CONSTANT\` rather than a bare string. \`ExpressibleByStringInterpolation\` lets the raw ID
/// be interpolated straight into a \`SettingsDictionary\` value.
public struct TeamID: ExpressibleByStringInterpolation, CustomStringConvertible, Sendable {
	public static let $TEAM_CONSTANT: Self = "$TEAM_ID"

	public let description: String

	public init(stringLiteral value: String) {
		description = value
	}
}
EOF

	TEAM_CONSTANT="$TEAM_CONSTANT" perl -i -pe 's/\{ \.placeholder \}/{ .$ENV{TEAM_CONSTANT} }/' \
		Tuist/ProjectDescriptionHelpers/Environment/AppSetup.swift
	echo "Set DEVELOPMENT_TEAM to $TEAM_ID (TeamID.$TEAM_CONSTANT)."
fi

echo
echo "==> Installing Tuist dependencies..."
tuist install

echo
echo "==> Generating Xcode project..."
tuist generate

echo
echo "==> Cleaning up bootstrap files..."
rm -f ./rename_project.sh ./finalize_docs.sh
rm -rf .git

echo "==> Removing setup.sh itself..."
rm -- "$NEW_PROJECT_DIR/setup.sh"

# The rename never rewrites the English word "template", and the doc markers only cover what
# was known to be bootstrap-only. Anything left is either a genuine reference (the feature
# template under scripts/templates/) or prose that nobody marked — surface it once, here,
# while there is still a human watching.
echo
echo "==> Remaining mentions of \"template\"..."
# Same ignored directories as the rename and finalize passes: `tuist install` has just filled
# Tuist/.build with package checkouts whose own docs mention "template".
LEFTOVERS="$(grep -rnE '(^|[^A-Za-z0-9_-])[Tt]emplate([^A-Za-z0-9_-]|$)' \
	--include='*.md' --include='*.swift' \
	--exclude-dir=.git --exclude-dir=.build --exclude-dir=.swiftpm --exclude-dir=.tuist \
	--exclude-dir=Derived --exclude-dir=Products --exclude-dir=Frameworks \
	. 2>/dev/null || true)"
if [[ -z "$LEFTOVERS" ]]; then
	echo "    none."
else
	printf '%s\n' "$LEFTOVERS" | sed 's/^/    /'
	echo
	echo "    Check each one still reads correctly for $NEW_NAME."
fi

cat <<EOF

✅ Done. Project bootstrapped at:
   $NEW_PROJECT_DIR

Next steps:
   cd "$NEW_PROJECT_DIR"
   git init && git add . && git commit -m "🎉 Create a project"
   open $NEW_NAME.xcworkspace
EOF
