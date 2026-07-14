# Pro-Level Blu-ray Ripper Terminal Dashboard

A robust, fully automated Bash script for archiving Blu-rays and DVDs. This tool features a real-time terminal dashboard, automatic file splitting for compatibility, comprehensive logging, and error recovery using `ddrescue`.

## 🚀 Features

* **Real-Time Dashboard:** visualizing progress, current part status, and rip speed using `tput`.
* **Automated Drive Detection:** Automatically detects optical drives (`rom`) and mounts/unmounts as needed.
* **Smart Splitting:** Automatically splits files larger than 4GB (default) into multiple parts, ensuring compatibility with various file systems.
* **Resumable Ripping:** Built on `ddrescue` to handle scratched discs and resume interrupted rips without starting over.
* **Integrity Verification:** Automatically calculates and logs SHA256 checksums for every ripped part.
* **Batch Logging:** Maintains a master CSV log (`disc_rip_master_log.csv`) of all operations on the Desktop.
* **Auto-Eject:** Ejects the disc upon completion to signal readiness for the next batch.

## 📋 Prerequisites

Ensure you have the following dependencies installed on your Linux system (Ubuntu/Debian example):

```bash
sudo apt update
sudo apt install gddrescue pv

```

* **ddrescue**: For robust data recovery and copying.
* **pv**: For monitoring data progress.
* **tput**: (Usually installed by default) For dashboard UI rendering.

## 📥 Installation

1. Download the script or clone the repository.
2. Make the script executable:

```bash
chmod +x "Pro-Level Blu-ray Ripper Terminal Dashboard.sh"

```

## 🖥️ Usage

1. Insert a Blu-ray or DVD into your optical drive.
2. Run the script from your terminal:

```bash
./"Pro-Level Blu-ray Ripper Terminal Dashboard.sh"

```

3. The script will detect the drive, check for available disk space, and begin the ripping process.
4. **To Stop:** Press `Ctrl+C` at any time. The script will safely exit and notify you of the session stats.

## 📂 Output

Files are saved to your `$HOME/Desktop` directory.

* **Naming Convention:** `disc_rip_YYYYMMDD_HHMMSS.iso` (or `_partX` if split).
* **Logs:** A `.log` file is created for `ddrescue` map handling (allows resuming), and a master `.csv` tracks all history.

## 👤 Author

**Florian Schmid**

## ⚖️ License

**No License**

This project is released with no specific license attached. All rights are reserved by the author unless otherwise noted.
