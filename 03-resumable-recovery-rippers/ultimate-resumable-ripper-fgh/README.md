# Ultimate Resumable Disc Ripper 📀

A robust, automated Bash script designed to archive optical media (CD, DVD, Blu-ray) with enterprise-grade reliability. It features sector-level recovery, automated integrity checks, file splitting for large media, and multi-channel notifications.

## 🚀 Key Features

* **Automated Workflow:** Detects, mounts, rips, validates, and ejects discs automatically. Just feed the drive.
* **Resumable Ripping:** Built on `ddrescue` to handle scratched or damaged discs. It creates a map file allowing you to stop and resume rips without losing progress.
* **Smart Blu-ray Handling:** Automatically detects large media. If a disc is larger than 25GB, it splits the ISO into 4GB chunks for compatibility with older filesystems (FAT32).
* **Integrity Verification:** Generates SHA256 checksums for every rip to ensure data fidelity.
* **Master Logging:** Maintains a CSV database (`disc_rip_master_log.csv`) of all archived media on your Desktop.
* **Notifications:** Supports Desktop notifications (`notify-send`), Email, and Webhooks (Slack/Discord) to alert you when a batch is done.
* **Safety Checks:** Verifies available disk space before starting to prevent partial rips.

## 📋 Prerequisites

This script is designed for Debian/Ubuntu-based Linux distributions (including Ubuntu MATE, Linux Mint, etc.).

### Dependencies

The script attempts to auto-install missing dependencies, but you can install them manually to ensure a smooth start:

```bash
sudo apt update
sudo apt install gddrescue pv curl mailutils

```

* `gddrescue`: The core ripping engine.
* `pv`: Used for monitoring data progress.
* `curl`: Required for Webhook notifications.
* `mailutils`: Required for Email notifications.

## ⚙️ Configuration

Open the script in your text editor to customize the settings at the top of the file:

```bash
# Paths
DESKTOP="$HOME/Desktop"          # Output directory

# Notification Settings
ENABLE_EMAIL=true                # Set to false to disable
EMAIL_TO="you@example.com"       # Your email address
ENABLE_WEBHOOK=false             # Set to true to enable webhooks
WEBHOOK_URL="https://hooks..."   # Your Discord/Slack webhook URL

# Ripping Settings
MAX_RETRIES=3                    # Number of retries for damaged sectors
SPLIT_SIZE=$((4*1024*1024*1024)) # Split size (default 4GB)

```

## 🖥️ Usage

1. **Make the script executable:**
```bash
chmod +x disc_ripper.sh

```


2. **Run the script:**
```bash
./disc_ripper.sh

```


*Note: The script uses `sudo` commands for hardware access (`blkid`, `eject`, `mount`). You may be prompted for your password.*
3. **The Workflow:**
* The script waits for a disc.
* Insert a disc; ripping begins automatically.
* A progress bar shows the status.
* Upon completion, the disc is verified and ejected.
* Insert the next disc to continue.


4. **Stopping the Script:**
Press `Ctrl+C`. The script will trap the exit signal, send a summary notification/email of the session, and exit cleanly.

## 📂 Output Structure

Files are saved to your Desktop (or configured path):

* **ISO File:** `disc_rip_YYYYMMDD_HHMMSS.iso`
* **Map File:** `disc_rip_YYYYMMDD_HHMMSS.iso.log` (Keep this if you need to resume a failed rip later).
* **Master Log:** `disc_rip_master_log.csv` containing:
* Timestamp
* Filename
* Size
* SHA256 Hash
* Part count



## ⚠️ Disclaimer

This script is intended for **personal archiving and backup purposes only** of media you legally own. Please check your local laws regarding format shifting and copyright circumvention before using this software.

---

**Author:** Florian Schmid
**Version:** 1.0.0
