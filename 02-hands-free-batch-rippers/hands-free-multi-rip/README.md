# Hands-Free Multi-Disc Ripper

A fully automated, set-and-forget Bash script designed for continuous optical media archiving. This tool monitors the system's optical drive in an infinite loop, allowing users to process stacks of DVD and Blu-ray discs by simply swapping them in the tray.

## 🚀 Key Features

* **Continuous Ripping Loop:** Continuously waits for media detection, rips the contents, ejects the tray, and starts waiting for the next insertion.
* **Intelligent Media Selection:** Detects standard DVDs and adjusts the copy block size to `2048`, while defaulting to a larger `1M` block size for Blu-rays to maximize read throughput.
* **ddrescue Data Recovery:** Built on the robust `ddrescue` copying engine, applying quick copying followed by a retry scrape on bad blocks for older or damaged discs.
* **SHA256 Integrity Check:** Calculates and prints the SHA256 verification string for each finalized ISO.
* **Automated Mounting:** Creates local directories on your Desktop and mounts successful single-file ISOs loopback for instant verification.
* **Storage Guard:** Verifies Desktop partition storage limits before commencing copies, automatically ejecting the tray and waiting if space is too low.

## 🛑 What it Does NOT Do

* **No File Splitting:** Does *not* split large files (>25GB Blu-rays) into segments. If splitting is required for file system compatibility, look at scripts in the `03-resumable-recovery-rippers` directory.
* **No Remote Notifications:** Does *not* send Slack/Discord webhooks or email alerts.
* **No Master Session CSV Log:** Does *not* maintain a centralized archival database CSV.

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
chmod +x hands_free_multi_disc.sh
```
2. Run the script:
```bash
./hands_free_multi_disc.sh
```
