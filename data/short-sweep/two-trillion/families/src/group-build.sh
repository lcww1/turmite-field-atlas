set -eu
CXX=${CXX:-c++}
ROOT=${ROOT:-/opt/homebrew}
mkdir -p build
"$CXX" -O3 -mcpu=native -std=c++17 -I"$ROOT/include" -L"$ROOT/lib" src/group.cpp -lzstd -lz -o build/group
