#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# build-leptos.sh - SACL built on LeptOS itself, with its own compiler
# (leptos-cc, which is TinyCC there): sacl.lapp and the pedals. build.sh is
# for Linux and FreeBSD.
#
# TinyCC does not optimize: these pedals take longer than those that build.sh
# makes for LeptOS (README.md). The sound is the same.
set -e
. tools/sources.sh
# TinyCC does not say these by itself, and <time.h> wants them.
FLAGS="-std=gnu11 -O2 -D_POSIX_TIMERS=200809L -D_POSIX_MONOTONIC_CLOCK=200809L -Iinclude -Isrc"
L=build/leptos-x86_64
mkdir -p $L build/bin

echo "sacl-cell, sacl"
leptos-cc $FLAGS -o build/bin/sacl-cell $CELL -lm
leptos-cc $FLAGS -Iapp -o build/bin/sacl $APP -lmgf -lsound -lgfx -limage -lz -lm
echo "boardrun, fxrun, packpedal"
leptos-cc $FLAGS -o build/bin/boardrun tools/boardrun.c $ENGINE $OUT -lgfx -lz -lm
leptos-cc $FLAGS -o build/bin/fxrun $FXRUN $OUT -lgfx -lm
leptos-cc $FLAGS -o build/bin/packpedal tools/packpedal.c $ENGINE -lz -lm

for P in pedals/*; do
    ID=$(id $P)
    leptos-cc $FLAGS -shared -o $L/$ID.so $P/$ID.c -lm
    build/bin/packpedal $P LICENSE leptos-x86_64=$L/$ID.so
done

set -- bin/sacl=build/bin/sacl bin/sacl-cell=build/bin/sacl-cell share/doc/sacl/LICENSE=LICENSE share/doc/sacl/LICENSE.LGPL=LICENSE.LGPL
for F in boards/*.saclboard; do set -- "$@" share/sacl/$F=$F; done
for F in pedals/*/*.saclpedal; do set -- "$@" share/sacl/pedals/${F##*/}=$F; done
mkpack sacl.lapp app/manifest.json "$@"
