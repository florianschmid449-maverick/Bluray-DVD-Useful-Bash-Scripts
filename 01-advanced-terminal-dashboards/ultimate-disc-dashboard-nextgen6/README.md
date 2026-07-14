# Ultimate Blu-ray/DVD Ripping Terminal GUI (v6)

The most advanced dashboard interface of the nextgen series. `nextgen6.sh` provides a high-visibility terminal GUI showing color-coded progress bars, real-time speeds, remaining times, and warnings for multi-part copies. It features comprehensive session statistics tracking and auto-ejection for high-volume hands-free workflows.

## 🚀 Key Features

* **Advanced Terminal GUI Dashboard:** Leverages `tput` for continuous static drawing of all part files simultaneously.
* **Per-Part Progress Tracking:** Individually displays the filename, progress bar, percentage, speed, and ETA of each split file segment.
* **Blinking Alerts:** Triggers high-visibility blinking red progress bars if a sector copy rate drops below `1 MB/s` or if retry events occur.
* **Smart Splitting:** Automatically splits discs larger than 25GB into `4GB` chunks (`SPLIT_SIZE`) on the Desktop to guarantee FAT32/exFAT compatibility.
* **Integrity Audit:** Performs SHA256 checksums on all completed parts.
* **Archival CSV database:** Automatically updates `disc_rip_master_log.csv` on the desktop with timestamp, size, checksum list, and part counts.
* **Dual Summary Reports:** Outputs a focused "Disc Summary" report upon each completed disc, and prints a comprehensive "Batch Session Summary" detailing total discs, runtime, total data volume, retries, alerts, and output names upon exit (Ctrl+C).

## 🛑 What it Does NOT Do

* **No ddrescue Resilient Scraping:** Although the script checks for `ddrescue` as a prerequisite, it actually uses a standard Unix `dd` utility piped through `pv` (`pv -s ... | dd ...`) to perform the copy. It does *not* utilize `ddrescue`'s bad-sector scraping and multi-pass repair. If a sector error is encountered, the copy fails and the script retries writing the entire part segment from the start (up to 3 times).
* **No Session Resuming:** Does *not* write or read `ddrescue` mapfiles/logfiles. Interrupted files cannot be resumed from the failure offset.
* **No Remote Notifications:** Does *not* support email or webhook alerts (Slack/Discord).
* **No Auto-Mounting:** Does *not* mount the resulting ISOs/parts (saves them to Desktop).

## 🛠 Dependencies

* `dd`, `pv` (Copy engine and pipe viewer)
* `tput` (Ncurses terminal controller)
* `sha256sum`, `lsblk`, `blockdev`, `df`, `eject`, `notify-send`

Install dependencies on Ubuntu/Debian:
```bash
sudo apt update
sudo apt install pv gddrescue
```

## 📥 Usage

1. Make the script executable:
```bash
chmod +x nextgen6.sh
```
2. Run the script:
```bash
./nextgen6.sh
```
3. Insert a disc to start the dashboard loop. Stop with `Ctrl+C` to view the batch stats summary.
