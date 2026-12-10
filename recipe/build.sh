#!/bin/bash
set -ex
# GCC 15 defaults to C23; VMD's bundled rnaview plugin uses pre-C23
# empty prototypes. Remove once upstream vmd-python fixes rna_header.h.
# Linux only: the plugin Makefiles also pass CFLAGS to C++ compiles, which
# g++ only warns about but clang rejects. macOS clang still defaults to gnu17.
if [[ "${target_platform}" == linux-* ]]; then
  export CFLAGS="${CFLAGS} -std=gnu17"
fi
# VMD's clustalw, rnaview and stamp plugins link executables with
# ${CC} ${CCFLAGS} and never see LDFLAGS, so they lack header padding and
# conda-build's install_name_tool -add_rpath can fail on osx-64 (seen with
# clang 22). CCFLAGS includes CFLAGS. Remove once fixed upstream in vmd-python.
if [[ "${target_platform}" == osx-* ]]; then
  export CFLAGS="${CFLAGS} -Wl,-headerpad_max_install_names"
fi
${PYTHON} -m pip install . --no-deps -vv
