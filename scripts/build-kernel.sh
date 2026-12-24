#!/bin/bash

set -eE 
trap 'echo Error: in $0 on line $LINENO' ERR

if [ "$(id -u)" -ne 0 ]; then 
    echo "Please run as root"
    exit 1
fi

cd "$(dirname -- "$(readlink -f -- "$0")")" && cd ..
mkdir -p build && cd build

if [[ -z ${SUITE} ]]; then
    echo "Error: SUITE is not set"
    exit 1
fi

# shellcheck source=/dev/null
source "../config/suites/${SUITE}.sh"

# Local patches for this kernel branch, applied on top of the upstream tree
patch_dir="$(readlink -f "../patches/linux-rockchip/${KERNEL_BRANCH}")"
patches=()
if [ -d "${patch_dir}" ]; then
    mapfile -t patches < <(find "${patch_dir}" -maxdepth 1 -name '*.patch' | sort)
fi

# Take back patches applied by an earlier build, so the pull below starts clean
if [ -d linux-rockchip ]; then
    for ((i=${#patches[@]}-1; i>=0; i--)); do
        if git -C linux-rockchip apply --reverse --check "${patches[i]}" 2>/dev/null; then
            git -C linux-rockchip apply --reverse "${patches[i]}"
        fi
    done
fi

# Clone the kernel repo
if ! git -C linux-rockchip pull; then
    git clone --progress -b "${KERNEL_BRANCH}" "${KERNEL_REPO}" linux-rockchip --depth=2
fi

cd linux-rockchip
git checkout "${KERNEL_BRANCH}"

for patch in "${patches[@]}"; do
    echo "Applying ${patch##*/}"
    git apply "${patch}"
done

# shellcheck disable=SC2046
export $(dpkg-architecture -aarm64)
export CROSS_COMPILE=aarch64-linux-gnu-
export CC=aarch64-linux-gnu-gcc
export LANG=C

# Compile the kernel into a deb package
fakeroot debian/rules clean binary-headers binary-rockchip do_mainline_build=true
