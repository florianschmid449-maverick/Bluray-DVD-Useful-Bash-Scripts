# NextGen Blu-ray/DVD Ripper Dashboard (v3 & v4)

A set of professional terminal dashboards for automated, high-visibility Blu-ray and DVD archiving. This folder contains two variations of the next-generation ripping interface: `nextgen3.sh` and `nextgen4.sh`. Both feature a beautiful real-time progress layout built using `tput` for terminal rendering.

## 🚀 Key Features

* **Terminal GUI UI (via `tput`):** Replaces basic CLI scroll logs with an organized dashboard layout.
* **Real-Time Progress & Speeds:** Monitors and displays current copy percentage, actual rip speed (MB/s), and Estimated Time of Arrival (ETA).
* **Blinking Alerts:** Triggers blinking warning displays if ripping speed falls below a preconfigured threshold (default 1 MB/s), signaling potential hardware slowdowns or highly damaged sectors.
* **Summary Legend (v4 exclusive):** Includes an on-screen metadata helper displaying active shortcuts, status icons, and formatting details.
* **Auto-Splitting:** Automatically splits disc archives larger than 4GB into separate parts for file system compatibility.
* **Integrity Auditing:** Generates SHA256 hashes for each split segment.
* **Session Logging:** Saves all success records (timestamp, filename, size, checksums, part counts) to a master CSV ledger (`disc_rip_master_log.csv`) on the Desktop.

## 🛑 What it Does NOT Do

* **No Remote Messaging:** Does *not* support Email notification pipelines or Webhook callbacks.
* **No Session Resuming:** Does *not* retain session mapfiles to resume aborted copies (it restarts the current disc if interrupted).
* **No Auto-Mounting:** Unlike other scripts, these dashboards do not automatically mount the newly created ISOs to your Desktop (focus is kept strictly on dashboard logging).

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

1. Make scripts executable:
```bash
chmod +x nextgen3.sh nextgen4.sh
```
2. Launch one of the dashboards:
```bash
./nextgen3.sh
# OR
./nextgen4.sh
```
