# shellcheck shell=bash

export RELASE_NAME="Ubuntu 25.04 (Plucky Puffin)"
export RELASE_VERSION="25.04"

export KERNEL_REPO="https://github.com/Joshua-Riek/linux-rockchip.git"
# No plucky branch exists upstream; reuse the vendor 6.1 noble kernel
export KERNEL_BRANCH="noble"
export KERNEL_FLAVOR="rockchip"

export EXTRA_PPAS="jjriek/rockchip"
