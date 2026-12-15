#!/bin/bash
set -eu
mkdir -p build
export CLANG_MODULE_CACHE_PATH="$PWD/build/modules"
clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -Iruns/src -I/opt/homebrew/include analysis/src/trace.cpp -L/opt/homebrew/lib -lzstd -lz -o build/trace
clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -I/opt/homebrew/include analysis/src/audit.cpp -L/opt/homebrew/lib -lzstd -lz -o build/audit
clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -Iruns/src -I/opt/homebrew/include analysis/src/frontier64.cpp -L/opt/homebrew/lib -lzstd -lz -o build/frontier64
