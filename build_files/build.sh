#!/bin/bash

set -ouex pipefail

dnf install -y toolbox
dnf -y copr enable oak443/clash-verge-rev
dnf -y install clash-verge-rev
dnf -y copr remove oak443/clash-verge-rev

sed -i 's/^ID="fedora-remix"/ID="fedora"/' /usr/lib/os-release

cp -avf "/ctx/system_files"/. /

IMAGE_NAME=silverblue /tmp/akmods-rpms/ublue-os/nvidia-install.sh

KERNEL_VERSION="$(rpm -q --queryformat='%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KERNEL_VERSION" --reproducible --add ostree \
    -f "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"

dnf clean all

systemctl enable podman.socket
