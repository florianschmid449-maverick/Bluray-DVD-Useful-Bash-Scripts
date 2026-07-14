#!/bin/bash

# ==============================
# Advanced DVD/Blu-ray Ripper Script
# ==============================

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
    echo "📀 Detected DVD/ISO9660 disc"
    BS=2048   # 2 KB block size for DVD
else
    echo "📀 Detected Blu-ray or unknown disc type"
    BS=1M     # Use 1 MB block size for large discs
fi

# Ask user for base filename
read -p "Enter the base ISO filename (will be saved on Desktop): " BASE_NAME

# Handle filename collisions
FILENAME="$BASE_NAME.iso"
COUNTER=1
while [ -e "$DESKTOP/$FILENAME" ]; do
    FILENAME="${BASE_NAME}_$COUNTER.iso"
    ((COUNTER++))
done
OUTPUT_FILE="$DESKTOP/$FILENAME"

# Estimate disc size and check free space
DISC_SIZE=$(blockdev --getsize64 "$DVD_DEVICE" 2>/dev/null || echo 4700000000)
FREE_SPACE=$(df --output=avail "$DESKTOP" | tail -1)
FREE_SPACE=$((FREE_SPACE * 1024))
if [ "$FREE_SPACE" -lt "$DISC_SIZE" ]; then
    echo "❌ Not enough free space. Required: $((DISC_SIZE/1024/1024)) MB, Available: $((FREE_SPACE/1024/1024)) MB"
    exit 1
fi

# Confirm
echo "📀 Ripping $DVD_DEVICE to $OUTPUT_FILE with block size $BS bytes"
read -p "Proceed? (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Aborted."
    exit 0
fi

# Start ripping
echo "⏳ Ripping in progress..."
sudo dd if="$DVD_DEVICE" of="$OUTPUT_FILE" bs="$BS" status=progress conv=sync

echo "✅ Ripping completed!"

# Ask if user wants to eject
read -p "Do you want to eject the drive? (y/n): " EJECT
if [[ "$EJECT" == "y" || "$EJECT" == "Y" ]]; then
    sudo eject "$DVD_DEVICE"
    echo "📀 Drive ejected."
fi

# Ask if user wants to mount ISO
read -p "Do you want to mount the ISO for browsing? (y/n): " MOUNT
if [[ "$MOUNT" == "y" || "$MOUNT" == "Y" ]]; then
    MOUNT_DIR="$DESKTOP/${FILENAME%.iso}_mount"
    mkdir -p "$MOUNT_DIR"
    sudo mount -o loop "$OUTPUT_FILE" "$MOUNT_DIR"
    echo "📂 ISO mounted at $MOUNT_DIR"
    echo "💡 Unmount with: sudo umount $MOUNT_DIR"
fi

echo "🎉 Done! ISO saved at: $OUTPUT_FILE"

