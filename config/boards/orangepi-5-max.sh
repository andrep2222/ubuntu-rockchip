# shellcheck shell=bash

export BOARD_NAME="Orange Pi 5 Max"
export BOARD_MAKER="Xulong"
export BOARD_SOC="Rockchip RK3588"
export BOARD_CPU="ARM Cortex A76 / A55"
export UBOOT_PACKAGE="u-boot-radxa-rk3588"
export UBOOT_RULES_TARGET="orangepi-5-max-rk3588"
export COMPATIBLE_SUITES=("jammy" "noble" "resolute")
export COMPATIBLE_FLAVORS=("server" "desktop")

function config_image_hook__orangepi-5-max() {
    local rootfs="$1"
    local overlay="$2"
    local suite="$3"

    if [ "${suite}" == "jammy" ] || [ "${suite}" == "noble" ] || [ "${suite}" == "resolute" ]; then
        # Kernel modules to blacklist
        echo "blacklist bcmdhd" > "${rootfs}/etc/modprobe.d/bcmdhd.conf"
        echo "blacklist dhd_static_buf" >> "${rootfs}/etc/modprobe.d/bcmdhd.conf"

        # Install panfork
        if [ "${suite}" == "resolute" ]; then
            # The jjriek PPAs publish no resolute builds, so use their noble suite
            local ppa
            for ppa in rockchip rockchip-multimedia panfork-mesa; do
                chroot "${rootfs}" add-apt-repository -y -n "ppa:jjriek/${ppa}"
            done
            sed -i 's/^Suites: resolute$/Suites: noble/' "${rootfs}"/etc/apt/sources.list.d/jjriek-ubuntu-*.sources

            # Panfork mesa from noble needs libllvm14t64, which resolute lacks, and a
            # partial upgrade mixes mesa versions; only take the mali packages
            (
                echo "Package: *"
                echo "Pin: release o=LP-PPA-jjriek-panfork-mesa"
                echo "Pin-Priority: -1"
                echo ""
                echo "Package: mali-g610-firmware libmali-g610-x11"
                echo "Pin: release o=LP-PPA-jjriek-panfork-mesa"
                echo "Pin-Priority: 500"
            ) > "${rootfs}/etc/apt/preferences.d/panfork-mesa-resolute.pref"
        else
            chroot "${rootfs}" add-apt-repository -y ppa:jjriek/panfork-mesa
        fi
        chroot "${rootfs}" apt-get update
        chroot "${rootfs}" apt-get -y install mali-g610-firmware
        chroot "${rootfs}" apt-get -y dist-upgrade

        # Install libmali blobs alongside panfork
        chroot "${rootfs}" apt-get -y install libmali-g610-x11

        # Install the rockchip camera engine
        chroot "${rootfs}" apt-get -y install camera-engine-rkaiq-rk3588

        # Install BCMDHD SDIO WiFi and Bluetooth DKMS
        chroot "${rootfs}" apt-get -y install dkms bcmdhd-sdio-dkms

        # Enable bluetooth
        cp "${overlay}/usr/bin/brcm_patchram_plus" "${rootfs}/usr/bin/brcm_patchram_plus"
        cp "${overlay}/usr/lib/systemd/system/ap6611s-bluetooth.service" "${rootfs}/usr/lib/systemd/system/ap6611s-bluetooth.service"
        chroot "${rootfs}" systemctl enable ap6611s-bluetooth

        # Install wiring orangepi package 
        chroot "${rootfs}" apt-get -y install wiringpi-opi libwiringpi2-opi libwiringpi-opi-dev
        echo "BOARD=orangepi5max" > "${rootfs}/etc/orangepi-release"
    fi

    return 0
}
