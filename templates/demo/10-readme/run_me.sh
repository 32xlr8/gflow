#!/bin/bash

# Add gflow to the environment
export PATH="${PATH}:$(readlink -m ../../../bin/)"

# Help and info
gflow -help
../07-flow/flow.gf -info STA

# Popular section in README
./popular.gf

# Dependencies section in README
./dependencies.gf
