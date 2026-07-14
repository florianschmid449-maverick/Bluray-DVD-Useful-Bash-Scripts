#!/bin/bash

# =========================================
# Fully Automated DVD/Blu-ray Ripper
# =========================================

DVD_DEVICE="/dev/cdrom"
DESKTOP="$HOME/Desktop"

# Check if DVD/Blu-ray drive exists
if [ ! -b "$DVD_DEVICE" ]; then
    echo "❌ Device $DVD_DEVICE not found."
    exit 1
fi

# Detect disc type
DISC_TYPE=$(blkid "$DVD_DEVICE" 2>/dev/null | grep -o "iso9660")
if [ "$DISC_TYPE" == "iso9660" ]; then
    BS=2048
else
    BS=1M
fi

# Generate default filename based on date/time
DATE_STR=$(date +%Y%m%d_%H%M%S)
BASE_NAME="dvd_rip_$DATE_STR"

# Auto-increment filename if exists
FILENAME="$BASE_NAME.iso"
COUNTER=1
while [ -e "$DESKTOP/$FILENAME" ]; do
    FILENAME="${BASE_NAME}_$COUNTER.iso"
    ((COUNTER++))
done
OUTPUT_FILE="$DESKTOP/$FILENAME"
LOG_FILE="$DESKTOP/${FILENAME}.log"

# Check free space
DISC_SIZE=$(blockdev --getsize64 "$DVD_DEVICE" 2>/dev/null || echo 4700000000)
FREE_SPACE=$(df --output=avail "$DESKTOP" | tail -1)
FREE_SPACE=$((FREE_SPACE * 1024))
if [ "$FREE_SPACE" -lt "$DISC_SIZE" ]; then
    echo "❌ Not enough free space. Required: $((DISC_SIZE/1024/1024)) MB, Available: $((FREE_SPACE/1024/1024)) MB"
    exit 1
fi

# Install ddrescue if needed
if ! command -v ddrescue &>/dev/null; then
    echo "🛠 Installing ddrescue..."
    sudo apt update && sudo apt install -y gddrescue
fi

# Start ripping with automatic retries
echo "⏳ Starting automated ripping..."
sudo ddrescue -b "$BS" -n "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"
sudo ddrescue -b "$BS" -r 3 "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"

# SHA256 checksum verification
echo "🔍 Calculating SHA256 checksum..."
ISO_SUM=$(sha256sum "$OUTPUT_FILE" | awk '{print $1}')
echo "📝 ISO SHA256: $ISO_SUM"

# Automatically mount ISO
MOUNT_DIR="$DESKTOP/${FILENAME%.iso}_mount"
mkdir -p "$MOUNT_DIR"
sudo mount -o loop "$OUTPUT_FILE" "$MOUNT_DIR"
echo "📂 ISO mounted at $MOUNT_DIR"

# Automatically eject disc
sudo eject "$DVD_DEVICE"
echo "📀 DVD/Blu-ray drive ejected"

echo "🎉 Ripping complete! ISO saved at: $OUTPUT_FILE"
echo "📄 Log saved at: $LOG_FILE"
echo "💡 ISO is mounted at $MOUNT_DIR. Unmount with: sudo umount $MOUNT_DIR"

