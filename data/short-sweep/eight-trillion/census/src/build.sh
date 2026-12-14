#!/bin/bash
set -euo pipefail
mkdir -p build
base=${ROOT:-/opt/homebrew}
for p in group cross first audit; do
 "${CXX:-c++}" -std=c++17 -O3 -mcpu=native -I"$base/include" -L"$base/lib" "src/$p.cpp" -o "build/$p" -lzstd -lz
done
