#!/usr/bin/env bash
#
# Auto Updates Status for MainWP
# Copyright (c) 2026 ProAdmin <https://proadmin.com>
# Licensed under the GPL-2.0-or-later.
#
# Builds dist/auto-updates-status-for-mainwp-<version>.zip from the committed
# files (version read from the plugin header),
# including the user guide, installation guide and licence. The plugin folder
# inside the zip stays unversioned so WordPress treats it as the same plugin.

set -euo pipefail

cd "$(dirname "$0")/.."

SLUG="auto-updates-status-for-mainwp"
VERSION="$(git show HEAD:"${SLUG}.php" | sed -n 's/^[[:space:]]*\*[[:space:]]*Version:[[:space:]]*\([^[:space:]]*\).*/\1/p' | head -n 1)"
if [ -z "$VERSION" ]; then
	echo "Could not read the version from ${SLUG}.php" >&2
	exit 1
fi
OUT="dist/${SLUG}-${VERSION}.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p dist "$TMP/$SLUG"

# Plugin code, licence and guides; repository-only files stay out.
git archive HEAD \
	auto-updates-status-for-mainwp.php uninstall.php index.php readme.txt LICENSE.txt \
	includes assets languages \
	docs/user-guide.pdf docs/installation-guide.pdf \
	| tar -x -C "$TMP/$SLUG"

rm -f "$OUT"
( cd "$TMP" && zip -qrX "$OLDPWD/$OUT" "$SLUG" )

echo "Built $OUT"
unzip -l "$OUT" | tail -n 1
