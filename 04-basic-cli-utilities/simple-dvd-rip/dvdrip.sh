#!/bin/bash

# ==============================
# DVD Ripper Script for HP PLDS
# ==============================

# Default DVD device
DVD_DEVICE="/dev/cdrom"

# Check if DVD drive exists
if [ ! -b "$DVD_DEVICE" ]; then
    echo "❌ DVD device $DVD_DEVICE not found."
    exit 1
fi

# Ask user for output filename
read -p "Enter the output ISO filename (without path, will be saved on Desktop): " FILENAME
OUTPUT_FILE="$HOME/Desktop/${FILENAME}.iso"

# Confirm with user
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
    echo "💡 Remember: You can eject later using: sudo eject $DVD_DEVICE"
fi

echo "🎉 Done! ISO saved at: $OUTPUT_FILE"

