#!/bin/bash
DEVICE="/dev/$1"
MOUNT_POINT="/mnt/usb"

if mountpoint -q "$MOUNT_POINT"; then
    if sudo umount "$MOUNT_POINT"; then
        echo "Successfully unmounted $DEVICE from $MOUNT_POINT"
        # Optional: remove mount point if empty
        # rmdir "$MOUNT_POINT"
    else
        echo "Failed to unmount $DEVICE from $MOUNT_POINT" >&2
    fi
fi
