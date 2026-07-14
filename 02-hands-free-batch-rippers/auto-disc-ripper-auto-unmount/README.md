# Auto-Disc Ripper with Auto Unmount

A fully automated, hands-free Bash script for archiving optical media. This tool detects disc insertion, clones the disc using `ddrescue` for maximum data recovery, verifies the copy using SHA256 checksums, auto-mounts the ISO for browsing, auto-unmounts the *previous* mount to keep your workspace clean, and auto-ejects the disc when finished.

## 🚀 Key Features

* **Continuous Automated Loop:** Keeps running and waits for disc insertion. Ejects when done and immediately waits for the next disc.
* **Auto-Mount/Unmount Lifecycle:** Automatically mounts successful ISOs to your Desktop for review. Unmounts and cleans up the previous session's mount point before mounting the new one.
* **Robust Error Recovery:** Utilizes `ddrescue`'s two-pass mechanism (fast copy followed by scraping retry on bad sectors) to read scratched or old discs.
* **SHA256 Verification:** Calculates the SHA256 checksum of the finished ISO to guarantee copy integrity.
* **Space Safety Check:** Verifies available space on target path before starting. If space is insufficient, it ejects the disc and alerts the user.

## 🛑 What it Does NOT Do

* **No File Splitting:** Does *not* split large files (>25GB Blu-rays). If formatting with FAT32 or sending to platforms with file size limits, look at scripts in the `03-resumable-recovery-rippers` directory.
* **No Remote Notifications:** Does *not* support Email or Webhook (Slack/Discord) updates.
* **No Master Logging:** Does *not* record session archives to a centralized master CSV log database.

## 🛠 Dependencies

* `gddrescue` (GNU ddrescue)
* `sha256sum`, `blkid`, `eject` (Standard Linux utilities)

Install dependencies on Ubuntu/Debian:
```bash
sudo apt update
sudo apt install gddrescue
```

## 📥 Usage

1. Make the script executable:
```bash
chmod +x handsfreeautounmount.sh
```
2. Run the script:
```bash
./handsfreeautounmount.sh
```
