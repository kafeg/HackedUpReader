#!/bin/sh
set -eu

source=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
out="$source/build-pw2"
image=hackedupreader-pw2-build
mkdir -p "$out"

docker build --platform linux/arm/v5 -t "$image" "$source/tools/pw2"
docker run --rm --platform linux/arm/v5 --network none \
    --user "$(id -u):$(id -g)" \
    -v "$source:/src:ro" -v "$out:/out" "$image" sh -eu -c '
        mkdir -p /out/compile /out/package
        cd /out/compile
        cmake -DGUI=CRGUI_XCB -DPW2_CONTAINER_BUILD=ON -DCMAKE_BUILD_TYPE=Release \
            -DCR3_PNG=ON -DCR3_JPEG=ON -DCR3_FREETYPE=ON \
            -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc" /src
        make -j "${1}" cr3
        strip --strip-unneeded cr3gui/cr3
        readelf -h -l -d -V cr3gui/cr3 > /out/cr3-abi.txt
        grep -q "Requesting program interpreter: /lib/ld-linux.so.3" /out/cr3-abi.txt
        cd /out/package
        rm -rf hackedupreader
        tar -xzf /src/packages/kindle_touch/install/hackedupreader-0.4.1.tar.gz
        install -m 755 /out/compile/cr3gui/cr3 hackedupreader/bin/cr3
        tar -czf /out/hackedupreader-pw2.tar.gz hackedupreader
    ' sh "${BUILD_JOBS:-4}"

printf '%s\n' "$out/hackedupreader-pw2.tar.gz"
