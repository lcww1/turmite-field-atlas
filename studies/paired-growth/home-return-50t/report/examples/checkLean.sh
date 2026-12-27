set -eu
export LEAN_NUM_THREADS=2 LEAN_PATH="$PWD/build"
mkdir -p build
lean --version
for f in Survival Forward Detour50 West Flow Paint Excursion Natural50;do
 lean -DwarningAsError=true -o "build/$f.olean" "$f.lean"
done
leanchecker Detour50
leanchecker Natural50
