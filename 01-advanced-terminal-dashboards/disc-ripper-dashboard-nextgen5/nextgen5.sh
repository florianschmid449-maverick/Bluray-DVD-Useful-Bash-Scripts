#!/bin/bash

# =========================================
# Ultimate Blu-ray Ripper Terminal GUI
# Real-Time Progress + Blinking Alerts + Session Summary
# =========================================

DESKTOP="$HOME/Desktop"
MASTER_LOG="$DESKTOP/disc_rip_master_log.csv"
SESSION_DISCS=0
MAX_RETRIES=3
SPLIT_SIZE=$((4*1024*1024*1024))  # 4GB
BAR_LENGTH=50
SPEED_ALERT=1    # MB/s minimum speed threshold
BLINK_ON=1

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
RESET='\033[0m'
BLINK='\033[5m'

# Dependencies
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

    # Determine parts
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

    # Initialize progress arrays
    declare -A SPEED
    declare -A ETA
    declare -A RETRY_COUNT
    declare -A ALERT
    for PART in "${PARTS[@]}"; do
        SPEED[$PART]=0
        ETA[$PART]=0
        RETRY_COUNT[$PART]=0
        ALERT[$PART]=0
    done

    START_TIME=$(date +%s)

    # Dashboard function
    draw_dashboard() {
        tput cup 0 0
        # Count total retries & alerts
        TOTAL_RETRIES=0
        TOTAL_ALERTS=0
        for PART in "${PARTS[@]}"; do
            TOTAL_RETRIES=$((TOTAL_RETRIES+RETRY_COUNT[$PART]))
            [ ${SPEED[$PART]} -lt $SPEED_ALERT ] && ALERT[$PART]=1 || ALERT[$PART]=0
            TOTAL_ALERTS=$((TOTAL_ALERTS+ALERT[$PART]))
        done

        # Flashing warning if any alerts
        if [ $TOTAL_ALERTS -gt 0 ]; then
            WARNING="${BLINK}${RED}⚠️ Slow read detected!${RESET}"
        else
            WARNING=""
        fi

        # Summary legend
        echo -e "${CYAN}===== Blu-ray Ripper Dashboard =====${RESET}"
        echo -e "Disc: $FILENAME | Parts: $NUM_PARTS | Total Retries: $TOTAL_RETRIES | Alerts: $TOTAL_ALERTS $WARNING"

        # Progress bars
        TOTAL_DONE=0
        TOTAL_SPEED=0
        for PART in "${PARTS[@]}"; do
            SIZE_DONE=$(stat -c%s "$PART" 2>/dev/null || echo 0)
            PERC=$(( SIZE_DONE*100/SPLIT_SIZE ))
            [ $PERC -gt 100 ] && PERC=100
            BAR_FILL=$((PERC*BAR_LENGTH/100))
            BAR=$(printf "%-${BAR_LENGTH}s" "#" | cut -c1-$BAR_FILL)

            if [ "${RETRY_COUNT[$PART]}" -gt 0 ] || [ "${SPEED[$PART]}" -lt $SPEED_ALERT ]; then
                COLOR=$RED
                [ $BLINK_ON -eq 1 ] && BAR="${BLINK}${BAR}${RESET}${COLOR}"
            else
                COLOR=$GREEN
            fi

            SPEED_VAL=${SPEED[$PART]}
            ETA_VAL=${ETA[$PART]}
            printf "%s%25s: [%-50s] %3d%% | %4d MB/s | ETA: %4ds${RESET}\n" "$COLOR" "$(basename $PART)" "$BAR" "$PERC" "$SPEED_VAL" "$ETA_VAL"

            TOTAL_DONE=$((TOTAL_DONE+SIZE_DONE))
            TOTAL_SPEED=$((TOTAL_SPEED+SPEED_VAL))
        done
        TOTAL_PERC=$((TOTAL_DONE*100/DISC_SIZE))
        echo -e "${CYAN}Total Progress: $TOTAL_PERC% | Avg Speed: $((TOTAL_SPEED/NUM_PARTS)) MB/s${RESET}\n"
        BLINK_ON=$((1-BLINK_ON))
    }

    # Start ripping
    for PART in "${PARTS[@]}"; do
        while [ ${RETRY_COUNT[$PART]} -le $MAX_RETRIES ]; do
            pv -s $SPLIT_SIZE "$DVD_DEVICE" | sudo dd of="$PART" bs=1M conv=fsync & PID=$!
            while kill -0 $PID 2>/dev/null; do
                SIZE_DONE=$(stat -c%s "$PART" 2>/dev/null || echo 0)
                SPEED[$PART]=$((SIZE_DONE/1024/1024))
                ETA[$PART]=$(( (SPLIT_SIZE-SIZE_DONE)/(1024*1024*(SPEED[$PART]+1)) ))
                draw_dashboard
                sleep 1
            done
            wait $PID
            [ -f "$PART" ] && [ $(stat -c%s "$PART") -gt 0 ] && break
            RETRY_COUNT[$PART]=$((RETRY_COUNT[$PART]+1))
        done
    done

    # SHA256 for all parts
    SHA256_SUM=""
    for PART in "${PARTS[@]}"; do
        PART_SHA=$(sha256sum "$PART" | awk '{print $1}')
        SHA256_SUM+="${PART}:$PART_SHA;"
    done

    END_TIME=$(date +%s)
    DURATION=$((END_TIME-START_TIME))
    TOTAL_MB=$((DISC_SIZE/1024/1024))

    ((SESSION_DISCS++))
    echo "$(date +%Y-%m-%d_%H:%M:%S),$FILENAME,$DISC_SIZE,\"$SHA256_SUM\",$NUM_PARTS" >> "$MASTER_LOG"

    # Session summary
    echo -e "\n${CYAN}===== Disc Rip Summary =====${RESET}"
    echo -e "File: $FILENAME"
    echo -e "Total Size: $TOTAL_MB MB"
    echo -e "Total Retries: $TOTAL_RETRIES"
    [ $TOTAL_ALERTS -gt 0 ] && echo -e "${RED}Alerts encountered during rip!${RESET}" || echo -e "${GREEN}No alerts.${RESET}"
    echo -e "SHA256 Checksum(s): $SHA256_SUM"
    echo -e "Total Time: ${DURATION}s (${DURATION/60} min)\n"

    sudo eject "$DVD_DEVICE"
    echo -e "${CYAN}📀 Disc ejected. Waiting for next...${RESET}"
    sleep 3
done

