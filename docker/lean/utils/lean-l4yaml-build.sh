#!/bin/sh
# Build L4YAML's yaml-test-suite testers (l4yaml-event, l4yaml-json) from source.
#
# Invoked by yaml-runtimes' build.pl inside the `lean` builder image with:
#   mounts : utils -> /buildutils, sources -> /sources, builddir -> /build
#   env    : HOME, VERSION, SOURCE (the downloaded source tarball), LIBNAME
#
# L4YAML is a formally verified YAML 1.2.2 processor written in Lean 4. Building
# it compiles the verified library and takes several minutes; elan reads
# lean-toolchain and installs the pinned Lean version on demand.
set -eux

# ELAN_HOME/PATH come from the builder image (/opt/elan); the fallback keeps
# the script usable outside it. HOME may not exist under build.pl's --user.
mkdir -p "$HOME"
export ELAN_HOME="${ELAN_HOME:-$HOME/.elan}"
export PATH="$ELAN_HOME/bin:$PATH"

SRC=/tmp/l4yaml
rm -rf "$SRC"
mkdir -p "$SRC"
tar xzf "$SOURCE" -C "$SRC" --strip-components=1

cd "$SRC"
lake build l4yaml-event l4yaml-json

install -d /build/opt/l4yaml/bin
install -m 0755 .lake/build/bin/l4yaml-event /build/opt/l4yaml/bin/l4yaml-event
install -m 0755 .lake/build/bin/l4yaml-json  /build/opt/l4yaml/bin/l4yaml-json
