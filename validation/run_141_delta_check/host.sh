#!/bin/bash
# Run 141 on an EC2 build host: v1.1.0 + the delta alone; build; Meta's suite at the defaults and with every switch at 0.
set -u
W=$HOME/work/dd141; P=$W/out; mkdir -p $P; L=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" >> $L; }
note "start"
rm -rf $W/src $W/b; mkdir -p $W/src
git -C $HOME/work/src-B4 archive v1.1.0 | tar -x -C $W/src
cd $W/src && git init -q && git apply --check $W/superdex_evolved.patch && git apply $W/superdex_evolved.patch || { note "FAIL apply"; exit 1; }
note "applied"
cmake -S $W/src -B $W/b -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF -DMOCHI_USE_HDF5=ON \
    -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON -DSUPERDEX_BUILD_ROBOTICS=OFF \
    -DSUPERDEX_BUILD_RECORDER=OFF > $P/configure.log 2>&1 || { note "FAIL configure"; exit 2; }
cmake --build $W/b --parallel $(nproc) > $P/build.log 2>&1 || { note "FAIL build"; grep -m8 -i error $P/build.log >> $L; exit 3; }
note "built"
AS=$W/src/superdex_physics/assets
bash $W/gtest_all.sh $W/b/bin $AS $P/v_defaults.txt
note "defaults done"
bash $W/gtest_all.sh $W/b/bin $AS $P/v_alloff.txt $(cat $W/switches_at_0.txt)
note "alloff done"
note "FINISHED"
