RPI ?= pi@raspberrypi.local
REMOTE_DIR := /tmp/rpi-looper

.PHONY: deploy sync status logs

deploy:
	rsync -av --delete ./ $(RPI):$(REMOTE_DIR)/
	ssh $(RPI) "sudo bash $(REMOTE_DIR)/deploy.sh"

sync:
	rsync -av --delete ./ $(RPI):$(REMOTE_DIR)/

status:
	ssh $(RPI) "systemctl status video-looper.service"

logs:
	ssh $(RPI) "journalctl -u video-looper.service -f"
