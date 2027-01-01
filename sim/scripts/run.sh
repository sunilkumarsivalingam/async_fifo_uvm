#!/usr/bin/env bash

set -euo pipefail

xrun -64bit -sv -uvm -compile \
    -f ../../filelist/rtl.f \
    -f ../../filelist/tb.f