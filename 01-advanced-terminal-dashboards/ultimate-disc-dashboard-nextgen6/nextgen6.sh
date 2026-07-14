#!/bin/bash

###############################################################
#  ULTIMATE BLU-RAY/DVD RIPPING TERMINAL GUI
#  - Real-time progress bars with blinking alerts
#  - Speed, ETA, retries, slow-read detection
#  - Automatic splitting for large disc images
#  - Per-disc summary + batch session summary
#  - SHA256 verification
#  - Auto drive detection + auto-eject
#  - Fully hands-free workflow
###############################################################

DESKTOP="$HOME/Desktop"
MASTER_LOG="$DESKTOP/disc_rip_master_log.csv"

# Configuration
MAX_RETRIES=3
SPLIT_SIZE=$((4*1024*1024*1024))     # 4GB parts
BAR_LENGTH=50                       # Width of progress bars
SPEED_ALERT=1                       # MB/s threshold for slow read
BLINK_ON=1

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
RESET='\033[0m'
BLINK='\033[5m'

###############################################################
# Batch session stats
###############################################################

SESSION_DISCS=0
BATCH_TOTAL_MB=0
BATCH_TOTAL_RETRIES=0
BATCH_TOTAL_ALERTS=0
BATCH_START_TIME=$(date +%s)
BATCH_FILENAMES=()

###############################################################
# Check dependencies
###############################################################
for cmd in ddrescue pv tput sha256sum lsblk blockdev df awk stat notify-send eject; do
    command -v $cmd &>/dev/null || {
        echo "❌ Missing command: $cmd"
        echo "Install it before running this script."
        exit 1
    }
done

###############################################################
# Create master CSV log if missing
###############################################################
if [ ! -f "$MASTER_LOG" ]; then
    echo "timestamp,filename,size_bytes,sha256,num_parts" > "$MASTER_LOG"
fi

###############################################################
# Detect optical drive device
###############################################################
detect_drive() {
    DEV=$(lsblk -dpno NAME,TYPE | grep "rom$" | awk '{print $1}' | head -n 1)
    echo "$DEV"
}

###############################################################
# Batch summary (printed on exit)
###############################################################
print_batch_summary() {
    BATCH_END_TIME=$(date +%s)
    BATCH_DURATION=$((BATCH_END_TIME - BATCH_START_TIME))
    BATCH_MIN=$((BATCH_DURATION / 60))
    BATCH_HR=$((BATCH_DURATION / 3600))

    echo -e "\n${CYAN}========== Batch Session Summary ==========${RESET}"
    echo -e "Discs ripped:       ${GREEN}$SESSION_DISCS${RESET}"
    echo -e "Total size:         ${GREEN}$((BATCH_TOTAL_MB/1024)) GB${RESET}"
    echo -e "Total retries:      ${YELLOW}$BATCH_TOTAL_RETRIES${RESET}"
    echo -e "Total alerts:       ${RED}$BATCH_TOTAL_ALERTS${RESET}"
    echo -e "Total time:         ${CYAN}${BATCH_DURATION}s (${BATCH_MIN} min, ${BATCH_HR} hr)${RESET}"
    echo -e "Files created:"
    for FN in "${BATCH_FILENAMES[@]}"; do
        echo "   - $FN"
    done
    echo ""
    notify-send "Disc Ripper" "Batch complete: $SESSION_DISCS discs finished!"
}

###############################################################
# Trap Ctrl-C to show batch summary
###############################################################
trap 'tput cnorm; print_batch_summary; exit 0' INT
tput civis   # Hide cursor

###############################################################
# Main ripping loop
###############################################################
while true; do
    DVD_DEVICE=$(detect_drive)
    if [ -z "$DVD_DEVICE" ]; then
        sleep 2
        continue
    fi

    if ! blkid "$DVD_DEVICE" &>/dev/null; then
        sleep 2
        continue
    fi

    ###########################################################
    # Prepare output filename
    ###########################################################
    DATE_STR=$(date +%Y%m%d_%H%M%S)
    BASE_NAME="disc_rip_$DATE_STR"
    FILENAME="$BASE_NAME.iso"
    COUNTER=1

    while [ -e "$DESKTOP/$FILENAME" ]; do
        FILENAME="${BASE_NAME}_$COUNTER.iso"
        ((COUNTER++))
    done

    OUTPUT_FILE="$DESKTOP/$FILENAME"

    DISC_SIZE=$(blockdev --getsize64 "$DVD_DEVICE" 2>/dev/null || echo 4700000000)

    FREE_SPACE=$(df --output=avail "$DESKTOP" | tail -1)
    FREE_SPACE=$((FREE_SPACE * 1024))

    if [ $FREE_SPACE -lt $DISC_SIZE ]; then
        echo -e "${RED}❌ Not enough space. Ejecting disc.${RESET}"
        eject "$DVD_DEVICE"
        sleep 5
        continue
    fi

    echo -e "${CYAN}📀 Disc detected: $DVD_DEVICE -- Ripping $FILENAME${RESET}"

    ###########################################################
    # Determine if we need to split the disc
    ###########################################################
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

    ###########################################################
    # Initialize arrays to track progress
    ###########################################################
    declare -A SPEED ETA RETRY_COUNT ALERT

    for PART in "${PARTS[@]}"; do
        SPEED[$PART]=0
        ETA[$PART]=0
        RETRY_COUNT[$PART]=0
        ALERT[$PART]=0
    done

    START_TIME=$(date +%s)

    ###########################################################
    # Dashboard Function
    ###########################################################
    draw_dashboard() {
        tput cup 0 0

        TOTAL_RETRIES=0
        TOTAL_ALERTS=0

        for PART in "${PARTS[@]}"; do
            TOTAL_RETRIES=$((TOTAL_RETRIES + RETRY_COUNT[$PART]))
            if [ "${SPEED[$PART]}" -lt $SPEED_ALERT ]; then
                ALERT[$PART]=1
            else
                ALERT[$PART]=0
            fi
            TOTAL_ALERTS=$((TOTAL_ALERTS + ALERT[$PART]))
        done

        if [ $TOTAL_ALERTS -gt 0 ]; then
            WARNING="${BLINK}${RED}⚠️ Slow read detected!${RESET}"
        else
            WARNING=""
        fi

        echo -e "${CYAN}============== Ripping Dashboard ==============${RESET}"
        echo -e "File: $FILENAME | Parts: $NUM_PARTS | Retries: $TOTAL_RETRIES | Alerts: $TOTAL_ALERTS $WARNING"

        TOTAL_DONE=0
        TOTAL_SPEED=0

        for PART in "${PARTS[@]}"; do
            DONE=$(stat -c%s "$PART" 2>/dev/null || echo 0)
            TOTAL_DONE=$((TOTAL_DONE + DONE))

            PERC=$(( DONE*100/SPLIT_SIZE ))
            [ $PERC -gt 100 ] && PERC=100

            BAR_FILL=$((PERC * BAR_LENGTH / 100))
            BAR=$(printf "%-${BAR_LENGTH}s" "#" | cut -c1-$BAR_FILL)

            if [ "${RETRY_COUNT[$PART]}" -gt 0 ] || [ "${SPEED[$PART]}" -lt $SPEED_ALERT ]; then
                COLOR=$RED
                [ $BLINK_ON -eq 1 ] && BAR="${BLINK}${BAR}${RESET}${COLOR}"
            else
                COLOR=$GREEN
            fi

            printf "%s%22s: [%-50s] %3d%% | %3d MB/s | ETA: %4ds${RESET}\n" \
                "$COLOR" "$(basename "$PART")" "$BAR" "$PERC" "${SPEED[$PART]}" "${ETA[$PART]}"

            TOTAL_SPEED=$((TOTAL_SPEED + SPEED[$PART]))
        done

        TOTAL_PERC=$((TOTAL_DONE * 100 / DISC_SIZE))
        echo -e "${CYAN}Total Progress: $TOTAL_PERC% | Avg Speed: $((TOTAL_SPEED/NUM_PARTS)) MB/s${RESET}\n"

        BLINK_ON=$((1 - BLINK_ON))
    }

    ###########################################################
    # Ripping loop
    ###########################################################
    for PART in "${PARTS[@]}"; do
        while [ "${RETRY_COUNT[$PART]}" -le $MAX_RETRIES ]; do
            pv -s $SPLIT_SIZE "$DVD_DEVICE" | dd of="$PART" bs=1M conv=fsync 2>/dev/null & PID=$!

            while kill -0 $PID 2>/dev/null; do
                DONE=$(stat -c%s "$PART" 2>/dev/null || echo 0)
                SPEED[$PART]=$((DONE / 1024 / 1024))
                ETA[$PART]=$(( (SPLIT_SIZE - DONE) / (1024*1024*(SPEED[$PART]+1)) ))
                draw_dashboard
                sleep 1
            done

            wait $PID

            if [ -f "$PART" ] && [ "$(stat -c%s "$PART")" -gt 0 ]; then
                break
            else
                RETRY_COUNT[$PART]=$((RETRY_COUNT[$PART] + 1))
            fi
        done
    done

    ###########################################################
    # Per-disc summary
    ###########################################################
    SHA256_SUM=""
    TOTAL_RETRIES_DISC=0
    TOTAL_ALERTS_DISC=0

    for PART in "${PARTS[@]}"; do
        TOTAL_RETRIES_DISC=$((TOTAL_RETRIES_DISC + RETRY_COUNT[$PART]))
        TOTAL_ALERTS_DISC=$((TOTAL_ALERTS_DISC + ALERT[$PART]))

        PART_SHA=$(sha256sum "$PART" | awk '{print $1}')
        SHA256_SUM+="${PART}:$PART_SHA;"
    done

    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    TOTAL_MB=$((DISC_SIZE / 1024 / 1024))

    ((SESSION_DISCS++))
    echo "$(date +%Y-%m-%d_%H:%M:%S),$FILENAME,$DISC_SIZE,\"$SHA256_SUM\",$NUM_PARTS" >> "$MASTER_LOG"

    echo -e "\n${CYAN}============== Disc Summary ==============${RESET}"
    echo "File: $FILENAME"
    echo "Total Size: $TOTAL_MB MB"
    echo "Retries: $TOTAL_RETRIES_DISC"
    if [ $TOTAL_ALERTS_DISC -gt 0 ]; then
        echo -e "${RED}Alerts occurred during ripping!${RESET}"
    else
        echo -e "${GREEN}No alerts.${RESET}"
    fi
    echo "SHA256: $SHA256_SUM"
    echo "Time: ${DURATION}s ($((DURATION/60)) min)"

    ###########################################################
    # Update batch stats
    ###########################################################
    BATCH_TOTAL_MB=$((BATCH_TOTAL_MB + TOTAL_MB))
    BATCH_TOTAL_RETRIES=$((BATCH_TOTAL_RETRIES + TOTAL_RETRIES_DISC))
    BATCH_TOTAL_ALERTS=$((BATCH_TOTAL_ALERTS + TOTAL_ALERTS_DISC))
    BATCH_FILENAMES+=("$FILENAME")

    eject "$DVD_DEVICE"
    echo -e "${CYAN}📀 Disc ejected. Insert next disc...${RESET}"
    sleep 3
done

###############################################################
# If loop ever breaks, print batch summary
###############################################################
print_batch_summary

