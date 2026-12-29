#!/bin/bash -e

[ "$RK_ROOTFS_IRQBALANCE" ] || exit 0

TARGET_DIR="$1"
[ "$TARGET_DIR" ] || exit 1

OVERLAY_DIR="$(dirname "$(realpath "$0")")"

message "Installing irqbalance to $TARGET_DIR..."
$RK_RSYNC "$OVERLAY_DIR/usr" "$OVERLAY_DIR/etc" "$TARGET_DIR/"

if [ "$RK_BUILDROOT_BASE_CFG" = rk3506_pgs ] && [ -x "$TARGET_DIR/etc/init.d/S33pgs-late" ]; then
	install -D -m 0755 "$OVERLAY_DIR/S13irqbalance" "$TARGET_DIR/usr/libexec/pgs/irqbalance"
	rm -f "$TARGET_DIR/etc/init.d/S13irqbalance"
	exit 0
fi

install_sysv_service "$OVERLAY_DIR/S13irqbalance" 5 4 3 2 K04 0 1 6
install_busybox_service "$OVERLAY_DIR/S13irqbalance"
install_systemd_service "$OVERLAY_DIR/irqbalance.service"
