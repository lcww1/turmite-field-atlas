set -eu
export CLANG_MODULE_CACHE_PATH="$PWD/build/modules"
clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -I/opt/homebrew/include src/depth.cpp -L/opt/homebrew/lib -lzstd -lz -o build/depth
