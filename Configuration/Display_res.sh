#!/usr/bin/env bash

set -euo pipefail

# Arch Linux Virtio GPU resolution setup
# Target: GNOME Boxes / QEMU
# Resolution: 1920x1080 @ 60Hz

GRUB_FILE="/etc/default/grub"
GRUB_CFG="/boot/grub/grub.cfg"
PARAM="video=Virtual-1:1920x1080@60"

echo "=== Arch Virtio Resolution Setup ==="

# Check root privileges
if [[ $EUID -ne 0 ]]; then
    echo "Please run this script with sudo."
    exit 1
fi

# Check Arch Linux
if [[ ! -f /etc/arch-release ]]; then
    echo "This script is intended for Arch Linux."
    exit 1
fi

# Check GRUB configuration
if [[ ! -f "$GRUB_FILE" ]]; then
    echo "GRUB configuration not found: $GRUB_FILE"
    exit 1
fi

# Check GRUB generator
if ! command -v grub-mkconfig >/dev/null 2>&1; then
    echo "grub-mkconfig is not installed."
    exit 1
fi

# Check whether parameter already exists
if grep -qF "$PARAM" "$GRUB_FILE"; then
    echo "Resolution parameter already configured."
else
    # Backup original configuration
    cp -a "$GRUB_FILE" "$GRUB_FILE.bak"

    # Append parameter to GRUB_CMDLINE_LINUX_DEFAULT
    sed -i "/^GRUB_CMDLINE_LINUX_DEFAULT=/ s/\"$/ $PARAM\"/" "$GRUB_FILE"

    echo "Added resolution parameter."
    echo "Backup: $GRUB_FILE.bak"
fi

# Regenerate GRUB configuration
grub-mkconfig -o "$GRUB_CFG"

echo
echo "=== Setup complete ==="
echo "Target resolution: 1920x1080 @ 60Hz"
echo "Reboot your system to apply changes:"
echo "    reboot"
