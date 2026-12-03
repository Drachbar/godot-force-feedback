#!/usr/bin/env bash
# Build a minimal SDL3 (joystick + haptic only) from a pinned release tag and
# install it into a prefix. Used by CI; also handy locally:
#   scripts/build-sdl3-linux.sh 3.4.22 "$PWD/thirdparty/sdl3-linux"
#   PKG_CONFIG_PATH="$PWD/thirdparty/sdl3-linux/lib/pkgconfig" scons ...
set -euo pipefail

version="${1:?usage: $0 <sdl-version> <install-prefix>}"
prefix="${2:?usage: $0 <sdl-version> <install-prefix>}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

git clone --depth 1 --branch "release-${version}" \
	https://github.com/libsdl-org/SDL.git "$work/src"

cmake -S "$work/src" -B "$work/build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_UNIX_CONSOLE_BUILD=ON \
	-DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF \
	-DSDL_VIDEO=OFF -DSDL_RENDER=OFF -DSDL_GPU=OFF \
	-DSDL_AUDIO=OFF -DSDL_CAMERA=OFF -DSDL_DIALOG=OFF

cmake --build "$work/build"
cmake --install "$work/build" --strip
