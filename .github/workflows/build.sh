#!/bin/bash

set -euxo pipefail

cd "$(dirname $0)/../.."

if [[ $PLATFORM == Linux* ]]; then
	$CC --version
	$CXX --version

	# tools/generate_headers.py is ran by ambuild and we want git to not fail due to user-perms (because docker)
	git config --global --add safe.directory $PWD

	# `python` is Python 2 in the build container
	PYTHON=python3
else
	PYTHON=python
	$PYTHON -m pip install --upgrade pip setuptools wheel
fi

$PYTHON -m pip install $CACHE_PATH/ambuild

mkdir build
cd build
$PYTHON ../configure.py --enable-auto-versioning --enable-optimize --sdk="${SDKS// /,}" --mms-path="$CACHE_PATH/metamod-source" --sdk-root="$CACHE_PATH" --sm-path="$CACHE_PATH/sourcemod"
ambuild
