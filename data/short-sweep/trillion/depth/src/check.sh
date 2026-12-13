set -eu
export CLANG_MODULE_CACHE_PATH="$PWD/build/modules"
bash src/compile.sh
clang++ -std=c++17 -O3 -mcpu=native -I/opt/homebrew/include src/tests.cpp -L/opt/homebrew/lib -lzstd -lz -o build/tests
build/tests
p=work/test/$(date +%s)
build/depth LLRLR depth/anchors/LLRLR "$p" 100000000
build/depth LLRLR depth/anchors/LLRLR "$p" 1000000000
build/depth LLRLR depth/anchors/LLRLR "$p-ref" 1000000000
cmp "$p-ref.samples" "$p.samples"
cmp "$p-ref.done" "$p.done"
cmp "$p-ref.zstblocks" "$p.zstblocks"
echo 'Resume matches uninterrupted run, all samples and checkpoint identical'
cp "$p.zstblocks" "$p-bad.zstblocks"
echo X >> "$p-bad.zstblocks"
if build/depth LLRLR depth/anchors/LLRLR "$p-bad" 1000000000; then exit 1; fi
echo 'Corrupted checkpoint rejected'
