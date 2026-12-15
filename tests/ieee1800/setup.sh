#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
#
# setup.sh [DEST] - fetch and build the ieee1800 suite's tests and runner.
#
# Clones IEEE1800-2023-tests at the commit pinned in UPSTREAM (next to this
# script) and builds its runner, test1800 (cargo build --release; needs a
# Rust toolchain).
#
# DEST: the argument; else $IEEE1800_TESTS_DIR; else
# <src root>/IEEE1800-2023-tests when <src root> ($SV2GHDL_SRC_ROOT, default
# /usr/local/src) is writable; else $HOME/IEEE1800-2023-tests. regress's
# Ieee1800 adapter (Regress::Tools::ieee1800_dir) looks in the same places,
# and runs this script when none of them holds a built checkout.
#
# The clone is made in DEST.tmp.<pid> and renamed to DEST only when complete,
# so an interrupted or concurrent setup never leaves a half-made DEST.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
. "$here/UPSTREAM"

dest=${1:-${IEEE1800_TESTS_DIR:-}}
if [ -z "$dest" ]; then
    root=${SV2GHDL_SRC_ROOT:-/usr/local/src}
    if [ -d "$root" ] && [ -w "$root" ]; then
        dest=$root/$UPSTREAM_DIRNAME
    else
        dest=$HOME/$UPSTREAM_DIRNAME
    fi
fi

check_pin() {
    head=$(git -C "$1" rev-parse HEAD)
    if [ "$head" != "$UPSTREAM_COMMIT" ]; then
        echo "setup.sh: $1 is at $head, not the pinned $UPSTREAM_COMMIT" >&2
        return 1
    fi
}

build() {
    (cd "$1" && cargo build --release --quiet)
    [ -x "$1/target/release/test1800" ] || { echo "setup.sh: no test1800 after the build in $1" >&2; return 1; }
}

if [ -e "$dest" ]; then
    if [ -d "$dest/tests" ] && check_pin "$dest"; then
        [ -x "$dest/target/release/test1800" ] || build "$dest"
        echo "setup.sh: $dest is ready (upstream $UPSTREAM_COMMIT)"
        exit 0
    fi
    echo "setup.sh: $dest exists but is not the pinned checkout; move it away or pass another DEST" >&2
    exit 1
fi

mkdir -p "$(dirname "$dest")"
tmp=$dest.tmp.$$
trap 'rm -rf "$tmp"' EXIT INT TERM

git clone --depth 1 "$UPSTREAM_URL" "$tmp"
if [ "$(git -C "$tmp" rev-parse HEAD)" != "$UPSTREAM_COMMIT" ]; then
    # upstream has moved on: fetch the pinned commit itself
    git -C "$tmp" fetch --depth 1 origin "$UPSTREAM_COMMIT"
    git -C "$tmp" checkout -q --detach "$UPSTREAM_COMMIT"
fi
check_pin "$tmp"
build "$tmp"

if ! mv -T "$tmp" "$dest" 2>/dev/null; then
    # another setup finished first
    if [ -d "$dest/tests" ] && check_pin "$dest" && [ -x "$dest/target/release/test1800" ]; then
        echo "setup.sh: $dest was set up concurrently; using it"
        exit 0
    fi
    echo "setup.sh: could not move $tmp to $dest" >&2
    exit 1
fi
trap - EXIT INT TERM
echo "setup.sh: $dest is ready (upstream $UPSTREAM_COMMIT)"
