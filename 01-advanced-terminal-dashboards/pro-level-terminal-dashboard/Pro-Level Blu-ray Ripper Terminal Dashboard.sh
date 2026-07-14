#!/bin/bash

# =========================================
# Pro-Level Blu-ray Ripper Terminal Dashboard
# Fully Resumable + Split + Multi-Part Real-Time Progress
# =========================================

DESKTOP="$HOME/Desktop"
MASTER_LOG="$DESKTOP/disc_rip_master_log.csv"
SESSION_DISCS=0
SESSION_LIST=""
MAX_RETRIES=3
SPLIT_SIZE=$((4*1024*1024*1024))  # 4GB

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

# Dependencies check
for cmd in ddrescue pv tput; do
    command -v $cmd &>/dev/null || { echo "Missing $cmd, please install."; exit 1; }
done

# Initialize CSV
[ ! -f "$MASTER_LOG" ] && echo "timestamp,filename,size_bytes,sha256,num_parts" > "$MASTER_LOG"

detect_drive() {
    DEVICES=($(lsblk -dpno NAME,TYPE | grep "rom$" | awk '{print $1}'))
    [ ${#DEVICES[@]} -gt 0 ] && echo "${DEVICES[0]}" || echo ""
}

notify() { command -v notify-send &>/dev/null && notify-send "Disc Ripper" "$1"; }

trap 'tput cnorm; echo -e "\n🛑 Interrupted. Total discs ripped: $SESSION_DISCS"; notify "Batch complete: $SESSION_DISCS discs"; exit 0' INT

tput civis  # hide cursor

while true; do
    DVD_DEVICE=$(detect_drive)
    [ -z "$DVD_DEVICE" ] && sleep 2 && continue
    blkid "$DVD_DEVICE" &>/dev/null || sleep 2 && continue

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
    [ "$FREE_SPACE" -lt "$DISC_SIZE" ] && { sudo eject "$DVD_DEVICE"; sleep 5; continue; }

    echo -e "${CYAN}📀 Disc detected: $DVD_DEVICE | Ripping $FILENAME${RESET}"

    # Determine if large Blu-ray
    if [ "$DISC_SIZE" -le $((25*1024*1024*1024)) ]; then
        NUM_PARTS=1
        PARTS=("$OUTPUT_FILE")
    else
        NUM_PARTS=$(( (DISC_SIZE + SPLIT_SIZE - 1) / SPLIT_SIZE ))
        PARTS=()
        for i in $(seq 1 $NUM_PARTS); do
            PARTS+=("${OUTPUT_FILE%.iso}_part$i")
        done
    fi

    # Initialize part progress array
    declare -A PROGRESS
    for PART in "${PARTS[@]}"; do PROGRESS[$PART]=0; done

    # Function to update terminal dashboard
    update_dashboard() {
        tput cup 0 0
        echo -e "${CYAN}===== Blu-ray Ripper Dashboard =====${RESET}"
        echo -e "Disc: $FILENAME | Parts: $NUM_PARTS"
        TOTAL_DONE=0
        for PART in "${PARTS[@]}"; do
            SIZE_DONE=$(stat -c%s "$PART" 2>/dev/null || echo 0)
            if [ "$DISC_SIZE" -gt 0 ]; then
                PERC=$(awk "BEGIN{printf \"%.0f\", ($SIZE_DONE/$SPLIT_SIZE)*100}")
                PERC=$(( PERC>100?100:PERC ))
            else
                PERC=0
            fi
            BAR=$(printf "%-${NUM_PARTS}s" "#" | cut -c1-$((PERC/2)))
            printf "%s%30s: [%-50s] %3d%%\n" "$YELLOW" "$(basename $PART)" "$BAR" "$PERC"
            TOTAL_DONE=$((TOTAL_DONE+SIZE_DONE))
        done
        TOTAL_PERC=$((TOTAL_DONE*100/DISC_SIZE))
        echo -e "${GREEN}Total Progress: $TOTAL_PERC%${RESET}\n"
    }

    # Start ripping all parts in sequence
    for PART in "${PARTS[@]}"; do
        RETRY=0
        while [ $RETRY -le $MAX_RETRIES ]; do
            echo -e "${YELLOW}Ripping $PART | Retry: $RETRY${RESET}"
            if [ "$NUM_PARTS" -eq 1 ]; then
                sudo ddrescue -b 2048 -n "$DVD_DEVICE" "$PART" "$LOG_FILE"
                sudo ddrescue -b 2048 -r 3 "$DVD_DEVICE" "$PART" "$LOG_FILE"
            else
                OFFSET=$(( (PART#*_part) - 1 * SPLIT_SIZE ))
                sudo ddrescue -b 1M -r 3 "$DVD_DEVICE" "$PART" "$LOG_FILE"
            fi
            # Update dashboard
            update_dashboard
            # Check if part completed
            if [ -f "$PART" ] && [ $(stat -c%s "$PART") -gt 0 ]; then
                break
            fi
            ((RETRY++))
        done
    done

    # Compute SHA256
    SHA256_SUM=""
    for PART in "${PARTS[@]}"; do
        PART_SHA=$(sha256sum "$PART" | awk '{print $1}')
        SHA256_SUM+="${PART}:$PART_SHA;"
    done

    ((SESSION_DISCS++))
    SESSION_LIST+="$FILENAME ($NUM_PARTS parts)\n"

    echo "$(date +%Y-%m-%d_%H:%M:%S),$FILENAME,$DISC_SIZE,\"$SHA256_SUM\",$NUM_PARTS" >> "$MASTER_LOG"

    sudo eject "$DVD_DEVICE"
    echo -e "${CYAN}📀 Disc ejected. Waiting for next...${RESET}"
    sleep 3
done

