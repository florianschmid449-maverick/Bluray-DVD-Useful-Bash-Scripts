# NextGen Blu-ray/DVD Ripper Dashboard (v5)

A professional terminal dashboard layout built for batch disc ripping. `nextgen5.sh` leverages `tput` to provide interactive terminal drawing, showing real-time speeds, remaining times, active alerts, and an ongoing session summary directly inside the UI.

## 🚀 Key Features

* **Terminal GUI Interface:** Replaces traditional vertical scrolling with a dynamically updated dashboard console.
* **Session Summary Box:** Displays statistics of the current batch (discs processed, total data written, total runtime, and warning count) updated dynamically in real-time.
* **Scraped Recovery:** Uses `ddrescue` under the hood to ensure bad or difficult sectors are scraped and recovered securely.
* **Automated Drive Mounting & Sizing:** Checks disc size, ensures available space on target path, and manages mount points.
* **Auto-Split Mechanism:** Automatically splits large disc images (above 4GB) into chunks to guarantee file system compatibility.
* **Data Verification:** Computes SHA256 checksums for each segment and writes them directly into the master session log.
* **Archival CSV database:** Automatically updates `disc_rip_master_log.csv` on the desktop on successful completions.

## 🛑 What it Does NOT Do

* **No Remote Notifications:** Does *not* support integrations with Slack/Discord webhooks or SMTP emails (only local desktop `notify-send` is supported).
* **No Resuming of Aborted Sessions:** If a disc is partially ripped and the script stops, it restarts the disc backup from the beginning.
* **No Manual Directory Browsing Mount:** Does *not* mount the finalized ISO files back to the system (saves them to Desktop).

## 🛠 Dependencies

* `gddrescue` (GNU ddrescue)
* `pv` (Pipe Viewer)
* `tput` (Ncurses terminal controller)

Install dependencies on Ubuntu/Debian:
```bash
sudo apt update
sudo apt install gddrescue pv
```

## 📥 Usage

1. Make the script executable:
```bash
chmod +x nextgen5.sh
```
2. Launch the dashboard:
```bash
./nextgen5.sh
```
