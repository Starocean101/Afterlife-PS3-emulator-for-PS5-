#!/usr/bin/env bash
# Builds Afterlife from this repository's patches.
#
#   build/build.sh sources   the port, its parts and Afterlife's changes, in work/
#   build/build.sh tools     the toolkit, the graphics driver, LLVM and FFmpeg (long; they rarely change)
#   build/build.sh pack      those as one file, work/tools.tar.zst, so that the next build can skip them
#   build/build.sh app       Afterlife itself: work/rpcs3-PS5/dist/PPSA99300
#   build/build.sh           everything but pack
#
# The app is for your own console. Its licences do not allow it to be passed on (see README.md).
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work="$here/work"
port="$work/rpcs3-PS5"
port_revision=e98d749
export PS5_MESA_REVISION=75238ae4db3249803df3deeba47340f6de27962e
export JOBS=${JOBS:-$(nproc)}
packed="$work/tools.tar.zst"
say() { echo "==> [afterlife] $*"; }

# What building the app needs of the tools
products=(deps/sdk-rpcs3 deps/ps5-extra-libs deps/llvm-ps5 deps/zlib-ps5 deps/libiconv-ps5 deps/ffmpeg-ps5 deps/config_database.json
    deps/PS5_Vulkan src/rpcs3/rpcs3/ps5/data/file-writer.elf src/rpcs3/rpcs3/ps5/data/ps3-disc-copier.elf src/rpcs3/rpcs3/ps5/data/toast-relay.elf)

fetch_to() { # ADDRESS FILE: a list that must be a zip
    curl --fail --silent --show-error --location --retry 5 --retry-all-errors --max-time 300 -o "$2.part" "$1"
    unzip -tqq "$2.part" > /dev/null || { echo "$1 did not send a zip file" >&2; exit 1; }
    mv "$2.part" "$2"
}

sources() {
    mkdir -p "$work"
    if [[ ! -f $work/.sources ]]; then
        [[ ! -e $port ]] || { echo "$port is there but not complete: move it away first" >&2; exit 1; }
        say "the port, $port_revision"
        git clone -q https://github.com/lavavex/rpcs3-PS5.git "$port"
        git -C "$port" -c advice.detachedHead=false checkout -q "$port_revision"

        if [[ -f $packed ]]; then
            say "RPCS3 (the tools are here already)"
            git -C "$port" submodule update --init src/rpcs3
            git -C "$port/src/rpcs3" -c submodule.3rdparty/llvm/llvm.update=none -c submodule.3rdparty/ffmpeg.update=none \
                submodule update --init --recursive --depth 1 --jobs 8
        else
            say "RPCS3, the toolkit, the graphics driver, LLVM"
            (cd "$port" && tools/fetch-deps.sh)
            git -C "$port/deps/PS5_Mesa" fetch -q https://github.com/mihawk-99/PS5_Mesa.git "$PS5_MESA_REVISION"
            git -C "$port/deps/PS5_PayloadSDK" apply --index "$here/patches/ps5-payload-sdk.patch"
            git -C "$port/deps/PS5_PayloadSDK" -c user.name=afterlife -c user.email=afterlife@localhost commit -q -m "Afterlife's memory changes"
            git -C "$port/deps/PS5_Vulkan" apply --index "$here/patches/ps5-vulkan.patch"
        fi

        say "Afterlife's changes"
        git -C "$port" apply --index "$here/patches/rpcs3-ps5.patch"
        git -C "$port/src/rpcs3" apply --index "$here/patches/rpcs3.patch"
        touch "$work/.sources"
    fi

    local data="$port/src/rpcs3/rpcs3/ps5/data"
    if [[ ! -f $data/redump_discs.zip || ! -f $data/redump_decrypted.zip ]]; then
        say "Redump's lists of PS3 discs (names and fingerprints, no keys)"
        fetch_to https://redump.info/datfile/PS3 "$data/redump_discs.zip"
        fetch_to https://redump.info/decrypted/PS3 "$data/redump_decrypted.zip"
    fi
}

tools() {
    if [[ -f $packed ]]; then
        [[ -f $work/.tools ]] || { say "unpacking the tools"; tar -I zstd -xf "$packed" -C "$port"; touch "$work/.tools"; }
        return
    fi
    cd "$port"
    unset LLVM_CONFIG PS5_CLANG
    tools/install-sdk.sh
    tools/build-driver-chain.sh
    PS5_PAYLOAD_SDK="$port/deps/PS5_Vulkan/.deps/native/ps5-payload-sdk" bash src/rpcs3/rpcs3/ps5/helper/build.sh
    tools/build-llvm.sh
    tools/build-zlib.sh
    tools/build-libiconv.sh
    tools/build-ffmpeg.sh
    [[ -f deps/config_database.json ]] || tools/update-config-database.sh
    touch "$work/.tools"
}

pack() {
    [[ -f $work/.tools && ! -f $packed ]] || return 0
    say "packing the tools"
    tar -I "zstd -T0 -10" -cf "$packed.part" -C "$port" --exclude=deps/PS5_Vulkan/.git --exclude=deps/PS5_Vulkan/.deps/work --exclude=deps/PS5_Vulkan/.deps/ccache "${products[@]}"
    mv "$packed.part" "$packed"
    ls -la "$packed"
}

app() {
    cd "$port"
    export LLVM_CONFIG=/usr/local/bin/llvm-config-ps5 PS5_CLANG=/usr/bin/clang-20
    tools/build-rpcs3.sh
    local out="$port/dist/PPSA99300/eboot.bin"
    deps/PS5_Vulkan/build/host/ps5-native-tool self --inspect --file "$out" | grep -i integrity
    say "done: $out"
}

steps=("$@")
(( ${#steps[@]} )) || steps=(sources tools app)
for step in "${steps[@]}"; do
    case $step in
        sources | tools | pack | app) "$step" ;;
        *) echo "build.sh: what is '$step'?" >&2; exit 2 ;;
    esac
done
