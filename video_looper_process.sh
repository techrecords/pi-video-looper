#!/bin/bash

DEVICE="/dev/$1"
MOUNT_POINT="/mnt/usb"
TTY=/dev/tty1
CONF_FILE="${MOUNT_POINT}/vl.conf"
HOME_DIR="/home/pi"
ARCHIVE_DIR="/home/pi/archive"
SYMLINK="${HOME_DIR}/d4d0989b-a5d3-448b-ab3e-0831046d5573.mp4"

fail() {
    echo "$1" >&2
    printf '\033[2J\033[H' > "$TTY"
    echo "$1" > "$TTY"
    sleep 3
    systemctl start video-looper.service
    /usr/local/bin/usb_unmount.sh "$DEVICE"
    exit 1
}

# Create mount point if it doesn't exist
if [ ! -d "$MOUNT_POINT" ]; then
    mkdir -p "$MOUNT_POINT"
fi

# Mount the device
if ! mountpoint -q "$MOUNT_POINT"; then
    if ! mount -o rw "$DEVICE" "$MOUNT_POINT"; then
        echo "Failed to mount $DEVICE to $MOUNT_POINT" >&2
        echo "ERROR: Failed to mount USB drive." > "$TTY"
        sleep 3
        exit 1
    fi
fi

# Stop video-looper so tty1 is visible for status/errors
systemctl stop video-looper.service
printf '\033[2J\033[H' > "$TTY"

if [ ! -f "$CONF_FILE" ]; then
    fail "ERROR: No vl.conf found on USB drive."
fi

mkdir -p "$ARCHIVE_DIR"

# Parse and execute commands from vl.conf (top to bottom)
while IFS= read -r line; do
    # Skip section headers and empty lines
    [[ "$line" =~ ^\[.*\]$ ]] && continue
    [[ -z "$line" ]] && continue

    KEY="${line%%=*}"
    VALUE="${line#*=}"

    case "$KEY" in

        show-files)
            echo "Files in archive:" > "$TTY"
            ls "$ARCHIVE_DIR" > "$TTY" 2>&1
            sleep 10
            ;;

        remove-file)
            TARGET="${ARCHIVE_DIR}/${VALUE}"
            if [ -f "$TARGET" ]; then
                rm "$TARGET"
                echo "Removed: $VALUE" > "$TTY"
            else
                echo "WARNING: $VALUE not found in archive." > "$TTY"
                sleep 2
            fi
            ;;

        remove-all)
            # Remove currently played file symlink if it exists
            if [ -L "$SYMLINK" ]; then
                rm -f "$SYMLINK"
            fi
            rm -f "${ARCHIVE_DIR}"/*.mp4
            echo "Archive cleared." > "$TTY"
            ;;

        play)
            TARGET="${ARCHIVE_DIR}/${VALUE}"
            if [ ! -f "$TARGET" ]; then
                echo "WARNING: $VALUE not found in archive, skipping." > "$TTY"
                sleep 2
                continue
            fi
            # Remove currently played file symlink if it exists
            if [ -L "$SYMLINK" ]; then
                rm -f "$SYMLINK"
            fi
            # symlink new video as d4d0989b-a5d3-448b-ab3e-0831046d5573.mp4
            ln -s "${TARGET}" "$SYMLINK"
            echo "Now playing: $VALUE" > "$TTY"
            ;;

        copy-from-usb)
            USB_FILE="${MOUNT_POINT}/${VALUE}"
            if [ ! -f "$USB_FILE" ]; then
                echo "WARNING: $VALUE not found on USB, skipping." > "$TTY"
                sleep 2
                continue
            fi
            # Check if there is enough free space in the archive before copying
            SOURCE_KB=$(du -k "$USB_FILE" | cut -f1)
            FREE_KB=$(df -k "$ARCHIVE_DIR" | awk 'NR==2{print $4}')
            if [ "$SOURCE_KB" -ge "$FREE_KB" ]; then
                echo "ERROR: Not enough space to copy $VALUE (need ${SOURCE_KB} KB, only ${FREE_KB} KB free)." > "$TTY"
                sleep 3
                continue
            fi
            echo "Copying $VALUE to archive, please wait..." > "$TTY"
            echo "" > "$TTY"
            if ! rsync --progress "$USB_FILE" "${ARCHIVE_DIR}/${VALUE}" > "$TTY" 2>&1; then
                echo "ERROR: Failed to copy $VALUE from USB." > "$TTY"
                sleep 3
            else
                echo "Copied $VALUE to archive." > "$TTY"
            fi
            ;;

        *)
            echo "WARNING: Unknown command: $line" > "$TTY"
            sleep 2
            ;;

    esac
done < "$CONF_FILE"

echo "" > "$TTY"
echo "Done. Starting playback..." > "$TTY"

/usr/local/bin/usb_unmount.sh "$DEVICE"

systemctl start video-looper.service

exit 0
