#!/bin/bash
set -eu
mkdir -p work/longer
clang++ -std=c++17 -O3 -mcpu=native -I/opt/homebrew/include source/longer_trial.cpp -L/opt/homebrew/lib -lzstd -lz -o work/longer_trial
clang++ -std=c++17 -O2 -pedantic-errors source/longer_certificate.cpp -o work/longer_certificate
