#!/bin/sh
# pin-srcrev.sh — replace SRCREV = "${AUTOREV}" with the real commit hash of
# the tag matching each recipe's version. Run from the meta-aperta root on a
# machine with network access to the upstreams.
#
#   ./tools/pin-srcrev.sh          # pin to the tag named by the recipe's PV
#   ./tools/pin-srcrev.sh --latest # pin to each repo's newest semver tag
#
# For each recipe it reads the git URL from SRC_URI and the version from the
# filename (name_<version>.bb), finds the tag commit with `git ls-remote`, and
# rewrites the SRCREV line in place. It does not touch recipes already pinned.

set -eu
MODE="${1:-pv}"

for bb in recipes-*/*/*.bb; do
    grep -q 'SRCREV *= *"\${AUTOREV}"' "$bb" || continue
    url=$(sed -n 's/.*\(git[s]*m*:\/\/[^;"]*\).*/\1/p' "$bb" | head -n1)
    [ -n "$url" ] || { echo "SKIP  $bb (no git SRC_URI)"; continue; }
    httpurl=$(printf '%s' "$url" | sed 's#^gitsm://#https://#; s#^git://#https://#')
    ver=$(basename "$bb" .bb | sed 's/^[^_]*_//')

    if [ "$MODE" = "--latest" ]; then
        tag=$(git ls-remote --tags --refs "$httpurl" 2>/dev/null \
              | sed 's#.*/##' | grep -E '^v?[0-9]' | sort -V | tail -n1)
    else
        if git ls-remote --tags "$httpurl" "refs/tags/v${ver}" 2>/dev/null | grep -q .; then
            tag="v${ver}"
        else
            tag="${ver}"
        fi
    fi

    # dereferenced tag commit (^{}) falls back to the tag object
    rev=$(git ls-remote "$httpurl" "refs/tags/${tag}^{}" 2>/dev/null | awk '{print $1}' | head -n1)
    [ -n "$rev" ] || rev=$(git ls-remote "$httpurl" "refs/tags/${tag}" 2>/dev/null | awk '{print $1}' | head -n1)
    [ -n "$rev" ] || { echo "MISS  $bb (tag ${tag} not found at ${httpurl})"; continue; }

    sed -i "s/SRCREV *= *\"\${AUTOREV}\"/SRCREV = \"${rev}\"/" "$bb"
    echo "PIN   $bb -> ${tag} ${rev}"
done

echo "Done. Review 'git diff', then build; a wrong LIC_FILES_CHKSUM will print the correct md5 to paste."
