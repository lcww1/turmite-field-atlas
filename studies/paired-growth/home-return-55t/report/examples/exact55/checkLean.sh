set -eu
export LEAN_NUM_THREADS=2 LEAN_PATH="$PWD/build"
mkdir -p build
lean --version
for f in West Flow Paint Excursion Survival Forward Natural50 Survival55;do
 lean -DwarningAsError=true -o "build/$f.olean" "$f.lean"
done
leanchecker Survival55
