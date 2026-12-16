#!/bin/bash
set -eu
mkdir -p work
for name in "$@";do
  clang++ -Wall -Wextra -std=c++17 -mcpu=native -O3 -I/opt/homebrew/include "source/$name.cpp" -L/opt/homebrew/lib -lzstd -lz -o "work/$name"
done
