#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Deploying video looper..."

# Install dependencies
apt-get update -qq
apt-get install -y vlc rsync

# Scripts
install -m 755 "$SCRIPT_DIR/video_looper_process.sh" /usr/local/bin/video_looper_process.sh
install -m 755 "$SCRIPT_DIR/usb_unmount.sh"        /usr/local/bin/usb_unmount.sh

# systemd service
install -m 644 "$SCRIPT_DIR/video-looper.service" /etc/systemd/system/video-looper.service
install -m 644 "$SCRIPT_DIR/video-looper-usb@.service" /etc/systemd/system/video-looper-usb@.service
systemctl daemon-reload
systemctl enable video-looper.service
systemctl restart --no-block video-looper.service

# udev rule
install -m 644 "$SCRIPT_DIR/99-usb-mount.rules" /etc/udev/rules.d/99-usb-mount.rules
udevadm control --reload-rules

echo "Done."
