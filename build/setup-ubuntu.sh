#!/usr/bin/env bash
# The compilers and tools Afterlife is built with, on Ubuntu 24.04. Needs root (GitHub's machines: sudo).
#
# Two compilers: the toolkit, the graphics driver and LLVM are built with Ubuntu's clang 18, Afterlife itself with clang 20
# and the linker of LLVM 22. That is the mix the console builds are made with.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

. /etc/os-release
[[ $VERSION_ID == 24.04 ]] || echo "Only tried on Ubuntu 24.04; this is $PRETTY_NAME" >&2

apt-get update -q
apt-get install -y -q --no-install-recommends ca-certificates curl gnupg
install -d /etc/apt/keyrings
curl -fsSL --retry 3 https://apt.llvm.org/llvm-snapshot.gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/llvm.gpg
echo "deb [signed-by=/etc/apt/keyrings/llvm.gpg] https://apt.llvm.org/noble/ llvm-toolchain-noble-22 main" > /etc/apt/sources.list.d/llvm-22.list
apt-get update -q
apt-get install -y -q --no-install-recommends \
    build-essential git python3 python3-pip python3-mako python3-ply python3-yaml python3-packaging unzip zip zstd xz-utils tar pkgconf flex bison \
    cmake ninja-build nasm make ccache patch file \
    clang-18 clang-tools-18 lld-18 llvm-18 llvm-18-dev libclang-18-dev libclang-cpp18-dev \
    libclc-18 libclc-18-dev llvm-spirv-18 libllvmspirvlib-18-dev \
    clang-20 clang-tools-20 lld-20 llvm-20 llvm-20-dev lld-22 \
    glslang-tools spirv-tools spirv-headers libzstd-dev zlib1g-dev libelf-dev libexpat1-dev

# (Ubuntu's own meson is too old for this Mesa)
python3 -m pip install --quiet --break-system-packages meson==1.13.0

for tool in clang clang++ llvm-ar llvm-nm llvm-ranlib llvm-strip llvm-objcopy llvm-readelf llvm-config ld.lld lld llvm-spirv; do
    ln -sfn "$(command -v "$tool-18")" "/usr/local/bin/$tool"
done

# The toolkit's wrappers ask llvm-config where the compiler is: LLVM 20's programs, with LLVM 22's linker
mkdir -p /opt/ps5llvm/bin
for tool in /usr/lib/llvm-20/bin/*; do ln -sfn "$tool" "/opt/ps5llvm/bin/$(basename "$tool")"; done
ln -sfn /usr/lib/llvm-22/bin/ld.lld /opt/ps5llvm/bin/ld.lld
cat > /usr/local/bin/llvm-config-ps5 <<'S'
#!/bin/sh
[ "$1" = --bindir ] && { echo /opt/ps5llvm/bin; exit; }
exec /usr/bin/llvm-config-20 "$@"
S
chmod +x /usr/local/bin/llvm-config-ps5
