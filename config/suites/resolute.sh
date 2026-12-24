# shellcheck shell=bash

export RELASE_NAME="Ubuntu 26.04 LTS (Resolute Raccoon)"
export RELASE_VERSION="26.04"

# No resolute branch exists upstream; reuse the vendor 6.1 noble kernel
export KERNEL_REPO="https://github.com/Joshua-Riek/linux-rockchip.git"
export KERNEL_BRANCH="noble"
export KERNEL_FLAVOR="rockchip"

export EXTRA_PPAS="jjriek/rockchip"
# The jjriek PPAs publish no resolute builds; take packages from noble
export EXTRA_PPAS_SUITE="noble"
