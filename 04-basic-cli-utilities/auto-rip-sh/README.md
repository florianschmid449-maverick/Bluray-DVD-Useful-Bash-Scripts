# Auto Rip (Single-Run Utility)

A robust, single-run Bash script for creating an ISO image from a DVD or Blu-ray. It uses `ddrescue` for recovery on bad/damaged sectors, checks available storage before copying, generates SHA256 checksums, and mounts the final ISO to the Desktop.

## 🚀 Key Features

* **Single-Run Execution:** Perfect for ripping a single disc and exiting immediately.
* **Error-Resilient Copying:** Employs `ddrescue` to safely copy sectors, prioritizing good data and retrying scratched sections.
* **Data Integrity:** Calculates and prints the SHA256 hash of the final ISO.
* **Auto-Mount:** Creates a mount folder on the Desktop and mounts the image loopback for immediate browsing.
* **Storage Guard:** Checks available space on target path before commencing execution.

## 🛑 What it Does NOT Do

* **No Continuous Loop:** Does *not* loop to wait for another disc insertion (run once and done).
* **No File Splitting:** Does *not* split large files (>25GB Blu-rays).
* **No Remote Notifications:** Does *not* support Email or Webhook updates.
* **No Master Logging:** Does *not* save details to a master archive CSV database.

## 🛠 Dependencies

* `gddrescue` (GNU ddrescue)
* `sha256sum`, `blkid` (Standard Linux utilities)

Install dependencies on Ubuntu/Debian:
```bash
sudo apt update
sudo apt install gddrescue
```

## 📥 Usage

1. Make the script executable:
```bash
chmod +x autorip.sh
```
2. Run the script:
```bash
./autorip.sh
```
