#!/bin/bash
set -eu
mkdir -p build
export CLANG_MODULE_CACHE_PATH="$PWD/build/modules"
for name in "$@";do
  clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -I/opt/homebrew/include "depth/src/$name.cpp" -L/opt/homebrew/lib -lzstd -lz -o "build/$name"
done
