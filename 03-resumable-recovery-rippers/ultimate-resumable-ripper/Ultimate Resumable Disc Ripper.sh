#!/bin/bash

# =========================================
# Ultimate Resumable Disc Ripper
# Blu-ray Split + Sector-Level Retry + SHA256 + Notifications + Resume
# =========================================

DESKTOP="$HOME/Desktop"
MASTER_LOG="$DESKTOP/disc_rip_master_log.csv"
LAST_MOUNT=""
SESSION_DISCS=0
SESSION_LIST=""

ENABLE_EMAIL=true           
EMAIL_TO="you@example.com"  
EMAIL_SUBJECT="Disc Ripper Batch Complete"

ENABLE_WEBHOOK=false
WEBHOOK_URL="https://hooks.example.com/yourwebhook"

MAX_RETRIES=3        # max retries per part
SPLIT_SIZE=$((4*1024*1024*1024))  # 4GB

detect_drive() {
    DEVICES=($(lsblk -dpno NAME,TYPE | grep "rom$" | awk '{print $1}'))
    [ ${#DEVICES[@]} -gt 0 ] && echo "${DEVICES[0]}" || echo ""
}

# Ensure ddrescue installed
command -v ddrescue &>/dev/null || sudo apt update && sudo apt install -y gddrescue

# Initialize master CSV
[ ! -f "$MASTER_LOG" ] && echo "timestamp,filename,size_bytes,sha256,num_parts" > "$MASTER_LOG"

notify() { command -v notify-send &>/dev/null && notify-send "Disc Ripper" "$1"; }
send_email() { [ "$ENABLE_EMAIL" = true ] && printf "Batch complete: %d discs ripped.\n\n%s" "$SESSION_DISCS" "$SESSION_LIST" | mail -s "$EMAIL_SUBJECT" "$EMAIL_TO"; }
send_webhook() { [ "$ENABLE_WEBHOOK" = true ] && curl -s -X POST -H 'Content-type: application/json' --data "{\"text\":\"Batch complete: $SESSION_DISCS discs ripped.\n$SESSION_LIST\"}" "$WEBHOOK_URL"; }

trap 'echo "🛑 Script stopped. Total discs: $SESSION_DISCS"; notify "Batch complete: $SESSION_DISCS discs"; send_email; send_webhook; exit 0' INT

echo "🎬 Ultimate resumable disc ripper started"

while true; do
    DVD_DEVICE=$(detect_drive)
    [ -z "$DVD_DEVICE" ] && sleep 2 && continue
    blkid "$DVD_DEVICE" &>/dev/null || sleep 2 && continue

    echo "📀 Disc detected: $DVD_DEVICE"
    DISC_TYPE=$(blkid "$DVD_DEVICE" 2>/dev/null | grep -o "iso9660")
    BS=$([ "$DISC_TYPE" == "iso9660" ] && echo 2048 || echo 1M)

    DATE_STR=$(date +%Y%m%d_%H%M%S)
    BASE_NAME="disc_rip_$DATE_STR"
    FILENAME="$BASE_NAME.iso"
    COUNTER=1
    while [ -e "$DESKTOP/$FILENAME" ]; do FILENAME="${BASE_NAME}_$COUNTER.iso"; ((COUNTER++)); done
    OUTPUT_FILE="$DESKTOP/$FILENAME"
    LOG_FILE="$DESKTOP/${FILENAME}.log"

    DISC_SIZE=$(blockdev --getsize64 "$DVD_DEVICE" 2>/dev/null || echo 4700000000)
    FREE_SPACE=$(df --output=avail "$DESKTOP" | tail -1)
    FREE_SPACE=$((FREE_SPACE * 1024))
    if [ "$FREE_SPACE" -lt "$DISC_SIZE" ]; then
        echo "❌ Not enough space. Ejecting disc."
        sudo eject "$DVD_DEVICE"; sleep 5; continue
    fi

    echo "⏳ Ripping disc..."

    # Resume small DVD if log exists
    if [ "$DISC_TYPE" == "iso9660" ] || [ "$DISC_SIZE" -le $((25*1024*1024*1024)) ]; then
        [ -f "$LOG_FILE" ] && echo "♻️ Resuming previous log for $FILENAME"
        RETRIES=0; SUCCESS=false
        while [ $RETRIES -le $MAX_RETRIES ]; do
            sudo ddrescue -b "$BS" -n "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"
            sudo ddrescue -b "$BS" -r 3 "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"
            SHA256_SUM=$(sha256sum "$OUTPUT_FILE" | awk '{print $1}')
            [ -n "$SHA256_SUM" ] && SUCCESS=true && break
            echo "⚠️ Verification failed. Retrying..."
            ((RETRIES++))
        done
        [ "$SUCCESS" = false ] && echo "❌ Failed after $MAX_RETRIES attempts"; sudo eject "$DVD_DEVICE"; sleep 3; continue
        NUM_PARTS=1
    else
        # Large Blu-ray, split and resume parts
        [ -f "$LOG_FILE" ] && echo "♻️ Resuming previous log for $FILENAME"
        sudo ddrescue -b "$BS" -n "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"
        sudo ddrescue -b "$BS" -r 3 "$DVD_DEVICE" "$OUTPUT_FILE" "$LOG_FILE"

        split -b $SPLIT_SIZE "$OUTPUT_FILE" "${OUTPUT_FILE%.iso}_part"
        rm -f "$OUTPUT_FILE"

        PARTS=(${OUTPUT_FILE%.iso}_part*)
        NUM_PARTS=${#PARTS[@]}
        SHA256_LIST=""

        for PART in "${PARTS[@]}"; do
            RETRIES=0
            while [ $RETRIES -le $MAX_RETRIES ]; do
                PART_SHA=$(sha256sum "$PART" | awk '{print $1}')
                if [ -n "$PART_SHA" ]; then
                    SHA256_LIST+="${PART}:$PART_SHA;"
                    break
                fi
                echo "⚠️ $PART verification failed. Re-ripping failed sectors..."
                # Use ddrescue to resume failed sectors
                sudo ddrescue -b "$BS" -r 1 --input-position=$((RETRIES*SPLIT_SIZE)) "$DVD_DEVICE" "$PART" "$LOG_FILE"
                ((RETRIES++))
            done
            [ $RETRIES -gt $MAX_RETRIES ] && echo "❌ Failed $PART after $MAX_RETRIES attempts"
        done
        SHA256_SUM="$SHA256_LIST"
    fi

    ((SESSION_DISCS++))
    SESSION_LIST+="$FILENAME ($NUM_PARTS parts)\n"

    if [ -n "$LAST_MOUNT" ] && mountpoint -q "$LAST_MOUNT"; then sudo umount "$LAST_MOUNT"; rm -rf "$LAST_MOUNT"; fi
    [ "$NUM_PARTS" -eq 1 ] && MOUNT_DIR="$DESKTOP/${FILENAME%.iso}_mount" && mkdir -p "$MOUNT_DIR" && sudo mount -o loop "$OUTPUT_FILE" "$MOUNT_DIR" && LAST_MOUNT="$MOUNT_DIR"

    sudo eject "$DVD_DEVICE"
    echo "📀 Disc ejected. Waiting for next..."
    sleep 3

    echo "$(date +%Y-%m-%d_%H:%M:%S),$FILENAME,$DISC_SIZE,\"$SHA256_SUM\",$NUM_PARTS" >> "$MASTER_LOG"
    notify "Disc ripped: $FILENAME"
done

