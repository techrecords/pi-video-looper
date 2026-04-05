# PI Video Looper

A lightweight video looper for headless Raspberry Pi. Controls video playback by inserting a USB stick (FAT/VFAT/exFAT/NTFS/ext4) with configuration file `vl.conf`.

## How It Works

All videos are stored in an on-device archive at `/home/pi/archive/` (user `pi` is required). The looper always plays from this archive — **no USB stick needs to be permanently connected**. The USB drive is only needed when you want to copy new videos or change what is playing. Previously played videos remain in the archive and can be switched back to at any time using the `play=` command without re-copying from USB.

## Package Dependencies

- `vlc` — video playback
- `rsync` — copying files from USB

## Tested Environments

| Hardware | OS |
|---|---|
| Raspberry Pi Zero W | Raspberry Pi OS Lite (64-bit), Trixie (2025-12-04) |
| Raspberry Pi 4 B Rev 1.2 | Raspberry Pi OS Lite (64-bit), Trixie (2025-12-04) |

## How to Deploy

1. Clone or copy this repository to your local machine.

2. Edit the `RPI` variable in `Makefile` (default: `pi@raspberrypi.local`) or export it as an environment variable:

   ```bash
   export RPI=pi@192.168.1.42
   ```

3. Run the deploy target from your local machine:

   ```bash
   make deploy
   ```

   or:

   ```bash
   make deploy RPI=pi@192.168.1.42
   ```

   This will:
   - Copy all project files
   - Install `vlc` and `rsync` on the Pi if not already present
   - Install and start scripts, systemd services, and the udev rule

4. If no video is set up yet, the display will show:
   ```
   Waiting for the config... Insert a USB drive with vl.conf to set up playback.
   ```

## vl.conf Config File

To control the looper, place a file named `vl.conf` in the root of a USB drive and insert it into the Pi. The file is processed top to bottom. Commands are in `key=value` format under a `[looper]` section header. Example:

```ini
[looper]
copy-from-usb=myvideo.mp4
play=myvideo.mp4
```

### Supported Commands in vl.conf

| Command | Description |
|---|---|
| `show-files=1` | Stops the looper, displays all files in the archive on screen for 10 seconds, then resumes playback. |
| `remove-file=<name>` | Removes the named file from the archive (e.g. `remove-file=video.mp4`). |
| `remove-all=1` | Deletes all `.mp4` files from the archive. |
| `play=<name>` | Switches playback to a video already in the archive. Moves the currently playing file back to the archive and symlinks the new file as the active video. |
| `copy-from-usb=<name>` | Copies the named file from the USB drive to the archive, checking for sufficient free space first. |

### File Locations

| Path | Purpose |
|---|---|
| `/home/pi/d4d0989b-a5d3-448b-ab3e-0831046d5573.mp4` | Symlink to the currently playing video |
| `/home/pi/archive/` | Archive of all stored videos |

## Example Configs

- [copy-and-play-test.mp4.conf](config-examples/copy-and-play-test.mp4.conf) — copy a video from USB and start playing it
- [play-video2.mp4.conf](config-examples/play-video2.mp4.conf) — switch playback to a video already in the archive
- [remove-all-files.conf](config-examples/remove-all-files.conf) — wipe the entire archive
- [remove-video.mp4.conf](config-examples/remove-video.mp4.conf) — remove a specific file from the archive
- [show-all-files.conf](config-examples/show-all-files.conf) — display archive contents on screen
