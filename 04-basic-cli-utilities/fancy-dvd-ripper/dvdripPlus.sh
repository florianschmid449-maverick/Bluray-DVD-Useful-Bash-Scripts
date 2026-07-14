#!/bin/bash

# ==============================
# Fancy DVD Ripper Script
# ==============================

DVD_DEVICE="/dev/cdrom"
DESKTOP="$HOME/Desktop"

# Check if DVD drive exists
if [ ! -b "$DVD_DEVICE" ]; then
    echo "❌ DVD device $DVD_DEVICE not found."
    exit 1
fi

# Ask user for base filename
read -p "Enter the base ISO filename (will be saved on Desktop): " BASE_NAME

# Automatically increment filename if it exists
FILENAME="$BASE_NAME.iso"
COUNTER=1
while [ -e "$DESKTOP/$FILENAME" ]; do
    FILENAME="${BASE_NAME}_$COUNTER.iso"
    ((COUNTER++))
done
OUTPUT_FILE="$DESKTOP/$FILENAME"

# Estimate DVD size and check free space
DVD_SIZE=$(blockdev --getsize64 "$DVD_DEVICE")
FREE_SPACE=$(df --output=avail "$DESKTOP" | tail -1)
# Convert FREE_SPACE to bytes
FREE_SPACE=$((FREE_SPACE * 1024))

if [ "$FREE_SPACE" -lt "$DVD_SIZE" ]; then
    echo "❌ Not enough free space on Desktop to store ISO."
    echo "Required: $((DVD_SIZE / 1024 / 1024)) MB"
    echo "Available: $((FREE_SPACE / 1024 / 1024)) MB"
    exit 1
fi

# Confirm
echo "📀 Ripping DVD from $DVD_DEVICE to $OUTPUT_FILE"
read -p "Proceed? (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Aborted."
    exit 0
fi

# Start ripping
echo "⏳ Ripping in progress..."
sudo dd if="$DVD_DEVICE" of="$OUTPUT_FILE" bs=1M status=progress conv=sync

echo "✅ DVD rip completed!"

# Ask if user wants to eject the drive
read -p "Do you want to eject the DVD drive? (y/n): " EJECT
if [[ "$EJECT" == "y" || "$EJECT" == "Y" ]]; then
    sudo eject "$DVD_DEVICE"
    echo "📀 DVD drive ejected."
else
    echo "💡 You can eject later using: sudo eject $DVD_DEVICE"
fi

# Ask if user wants to mount the ISO
read -p "Do you want to mount the ISO now for browsing? (y/n): " MOUNT
if [[ "$MOUNT" == "y" || "$MOUNT" == "Y" ]]; then
    MOUNT_DIR="$DESKTOP/${FILENAME%.iso}_mount"
    mkdir -p "$MOUNT_DIR"
    sudo mount -o loop "$OUTPUT_FILE" "$MOUNT_DIR"
    echo "📂 ISO mounted at: $MOUNT_DIR"
    echo "💡 You can unmount it later using: sudo umount $MOUNT_DIR"
fi

echo "🎉 Done! ISO saved at: $OUTPUT_FILE"

