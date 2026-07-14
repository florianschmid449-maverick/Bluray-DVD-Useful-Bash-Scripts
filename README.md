# 📀 Bluray-DVD-Useful-Bash-Scripts: The Ultimate Suite of Automated Disc Ripping & Archiving Tools for Linux

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash Shell](https://img.shields.io/badge/Shell-Bash-4EAA25.svg)](https://www.gnu.org/software/bash/)
[![Engine: ddrescue](https://img.shields.io/badge/Engine-ddrescue-orange.svg)](https://www.gnu.org/software/ddrescue/)

Welcome to **Bluray-DVD-Useful-Bash-Scripts**, the most comprehensive collection of automation scripts for backing up, archiving, and recovering optical media (DVDs and Blu-rays) on Linux systems. 

Whether you need a **hands-free batch ripper** to digitize a stack of hundreds of discs, a **real-time terminal dashboard** to track progress, speed, and hardware bottlenecks, a **resumable recovery tool** for scratched and degraded media, or a **lightweight command-line copy utility**, this repository provides a dedicated, production-ready solution.

---

## 🗂 Repository Structure & Categories

The repository is organized into four specialized categories to help you select the exact tool for your hardware setup, media condition, and archiving requirements:

1. **[01-advanced-terminal-dashboards](./01-advanced-terminal-dashboards)**  
   *Interactive dashboards using `tput` console rendering.* These scripts provide real-time speeds (MB/s), Estimated Time of Arrival (ETA) timers, sector-level retries, blinking warning alerts for hardware throttling, split tracking, and session summary statistics.
2. **[02-hands-free-batch-rippers](./02-hands-free-batch-rippers)**  
   *Set-and-forget automation loops for high-volume archiving.* Scripts in this folder run in continuous loops, waiting for disc insertion, executing optimized read block sizes based on auto-detected media types (DVD/Blu-ray), verifying checksum integrity, mounting ISOs for instant browsing, auto-ejecting, and writing logs to a master CSV database.
3. **[03-resumable-recovery-rippers](./03-resumable-recovery-rippers)**  
   *Fail-safe tools for damaged media and remote monitoring.* These scripts use `ddrescue` mapfiles/logfiles to resume interrupted rips from the exact sector offset. They feature advanced configuration settings for email notifications and Webhook integrations (Slack/Discord) for remote job updates.
4. **[04-basic-cli-utilities](./04-basic-cli-utilities)**  
   *Simple, lightweight, single-run utilities.* Standard scripts that use Unix `dd` or direct CLI commands for quick, single-disc backups with minimal dependencies.

---

## 📊 Script Selection Matrix

Use the matrix below to compare key features and locate the script that fits your specific needs:

| Category | Folder Path | Primary Script | Copy Engine | Split Support (>25GB) | GUI Dashboard | Notification System | Resumable? | Central CSV Log? |
|---|---|---|---|---|---|---|---|---|
| **01-Dashboards** | `[next-gen-v1-ripper](./01-advanced-terminal-dashboards/next-gen-v1-ripper)` | `nextgen.sh` | `ddrescue` | Yes (4GB chunks) | Yes (`tput` GUI) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[pro-level-terminal-dashboard](./01-advanced-terminal-dashboards/pro-level-terminal-dashboard)` | `Pro-Level...sh` | `ddrescue` | Yes (4GB chunks) | Yes (`tput` GUI) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[ultimate-blu-ray-dashboard](./01-advanced-terminal-dashboards/ultimate-blu-ray-dashboard)` | `Ultimate...sh` | `ddrescue` | Yes (4GB chunks) | Yes (Color GUI) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[blu-ray-dashboard-nextgen3-4](./01-advanced-terminal-dashboards/blu-ray-dashboard-nextgen3-4)` | `nextgen3/4.sh` | `ddrescue` | Yes (4GB chunks) | Yes (`tput` GUI) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[disc-ripper-dashboard-nextgen5](./01-advanced-terminal-dashboards/disc-ripper-dashboard-nextgen5)` | `nextgen5.sh` | `ddrescue` | Yes (4GB chunks) | Yes (Session Box) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[pro-blu-ray-dashboard-nextgen2](./01-advanced-terminal-dashboards/pro-blu-ray-dashboard-nextgen2)` | `nextgen2.sh` | `ddrescue` | Yes (4GB chunks) | Yes (`tput` GUI) | Local Desktop | Yes (via map) | Yes |
| **01-Dashboards** | `[ultimate-disc-dashboard-nextgen6](./01-advanced-terminal-dashboards/ultimate-disc-dashboard-nextgen6)` | `nextgen6.sh` | `dd` + `pv` | Yes (4GB chunks) | Yes (Color/Blink) | Local Desktop | No | Yes |
| **02-Batch** | `[ultimate-hands-free-multi-disc-ripper-v1](./02-hands-free-batch-rippers/ultimate-hands-free-multi-disc-ripper-v1)` | `ultimate...ripper.sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Local Desktop | Yes (via map) | No |
| **02-Batch** | `[ultimate-hands-free-multi-disc-ripper-v2](./02-hands-free-batch-rippers/ultimate-hands-free-multi-disc-ripper-v2)` | `Ultimate...sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Local Desktop | Yes (via map) | Yes |
| **02-Batch** | `[ultra-hands-free-master-csv](./02-hands-free-batch-rippers/ultra-hands-free-master-csv)` | `ultimate..._csv.sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Local Desktop | Yes (via map) | Yes |
| **02-Batch** | `[auto-disc-rip](./02-hands-free-batch-rippers/auto-disc-rip)` | `multidiskripper.sh` | `ddrescue` | No | No (Console) | No | Yes (via map) | No |
| **02-Batch** | `[auto-disc-ripper-auto-unmount](./02-hands-free-batch-rippers/auto-disc-ripper-auto-unmount)` | `handsfree...mount.sh` | `ddrescue` | No | No (Console) | No | Yes (via map) | No |
| **02-Batch** | `[hands-free-multi-rip](./02-hands-free-batch-rippers/hands-free-multi-rip)` | `hands_free...sh` | `ddrescue` | No | No (Console) | No | Yes (via map) | No |
| **03-Recovery** | `[split-aware-ripper](./03-resumable-recovery-rippers/split-aware-ripper)` | `split-aware...sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Email & Webhook | Yes (via map) | Yes |
| **03-Recovery** | `[ultimate-resumable-ripper](./03-resumable-recovery-rippers/ultimate-resumable-ripper)` | `Ultimate...sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Email & Webhook | Yes (via map) | Yes |
| **03-Recovery** | `[ultimate-resumable-ripper-with-progress](./03-resumable-recovery-rippers/ultimate-resumable-ripper-with-progress)` | `Ultimate...g.sh` | `ddrescue` | Yes (4GB chunks) | Yes (`pv` Progress) | Email & Webhook | Yes (via map) | Yes |
| **03-Recovery** | `[ultimate-resumable-ripper-fgh](./03-resumable-recovery-rippers/ultimate-resumable-ripper-fgh)` | `fgh.sh` | `ddrescue` | Yes (4GB chunks) | Yes (`pv` Progress) | Email & Webhook | Yes (via map) | Yes |
| **03-Recovery** | `[ultra-resilient-disc-ripper](./03-resumable-recovery-rippers/ultra-resilient-disc-ripper)` | `1.sh` | `ddrescue` | Yes (4GB chunks) | No (Console) | Email & Webhook | Yes (via map) | Yes |
| **04-Utilities** | `[auto-rip-sh](./04-basic-cli-utilities/auto-rip-sh)` | `autorip.sh` | `ddrescue` | No | No (Console) | No | Yes (via map) | No |
| **04-Utilities** | `[disc-ripper-plus](./04-basic-cli-utilities/disc-ripper-plus)` | `blurip.sh` | `dd` | No | No (Console) | No | No | No |
| **04-Utilities** | `[fancy-dvd-ripper](./04-basic-cli-utilities/fancy-dvd-ripper)` | `dvdripPlus.sh` | `dd` | No | No (Console) | No | No | No |
| **04-Utilities** | `[simple-dvd-rip](./04-basic-cli-utilities/simple-dvd-rip)` | `dvdrip.sh` | `dd` | No | No (Console) | No | No | No |

---

## 📂 Detailed Directory Overviews

### 01. Advanced Terminal Dashboards
Designed for users who want to monitor their hardware drives actively in the terminal, looking for read speed issues or errors on-screen.
* **`next-gen-v1-ripper/`** & **`pro-level-terminal-dashboard/`** & **`ultimate-blu-ray-dashboard/`**: Complete `ddrescue`-based terminal dashboard dashboards. Highly resilient. Automatically split Blu-ray images and log all data.
* **`blu-ray-dashboard-nextgen3-4/`**: Includes `nextgen3.sh` and `nextgen4.sh`. Features dynamic blinking color warnings when device speeds drop below `1 MB/s`. Version 4 includes an on-screen summary legend mapping status codes and operations.
* **`disc-ripper-dashboard-nextgen5/`**: Includes a dedicated session tracking box inside the terminal GUI showing total session runtimes, error counts, and data volumes written.
* **`pro-blu-ray-dashboard-nextgen2/`**: Classic terminal dashboard representation without blinking colors or control legends. Great for minimal resource overhead.
* **`ultimate-disc-dashboard-nextgen6/`**: The only nextgen script that uses standard `dd` piped through `pv` instead of `ddrescue`. It provides beautiful multi-part color dashboards but has no bad-sector scraping capabilities.

### 02. Hands-Free Batch Rippers
Perfect for high-volume digitization projects. Just load a stack of discs next to your PC and swap them whenever the drive ejects.
* **`ultimate-hands-free-multi-disc-ripper-v1/`** & **`ultimate-hands-free-multi-disc-ripper-v2/`**: Run loop scripts with space safety limits, auto-naming to avoid collisions, auto-mounting, and `ddrescue` retry loops. Version 2 logs session results to CSV.
* **`ultra-hands-free-master-csv/`**: Robust batch loop script focused on record keeping. If available space on target path is lower than disc capacity, the script ejects and sleeps to allow clean-up.
* **`auto-disc-rip/`**: Minimal batch loop script. Does not support split parts.
* **`auto-disc-ripper-auto-unmount/`**: Advanced auto-mounting loop. Automatically unmounts and deletes the *previous* session's mount folder before mounting the new one, keeping the Desktop clean.
* **`hands-free-multi-rip/`**: Classic loop backup script with DVD/Blu-ray block size calibration and SHA256 integrity verification.

### 03. Resumable Recovery Rippers
Designed for archiving scratched, physically degraded optical media, or for running long background jobs that send remote updates.
* **`split-aware-ripper/`**: Advanced webhook and email enabled script. Auto-detects single-part DVDs and multi-part Blu-rays, retry-scrapes sectors, and sends webhook payloads (JSON formatting) to your communication servers.
* **`ultimate-resumable-ripper/`** & **`ultra-resilient-disc-ripper/`**: Resumable operations that scan for existing `.map` / `.log` files on the Desktop, allowing jobs to pick up exactly where they stopped. Support notifications.
* **`ultimate-resumable-ripper-with-progress/`** & **`ultimate-resumable-ripper-fgh/`**: Integrate pipe viewer `pv` progress bars inside the terminal while maintaining full `ddrescue` mapfile resumes and Slack/Discord webhook hooks.

### 04. Basic CLI Utilities
Perfect for direct, simple copies with no extra package configurations.
* **`auto-rip-sh/`**: Single-run script utilizing `ddrescue` with automated verification and loopback mounting. 
* **`disc-ripper-plus/`**: Interactive `dd` copy script that prompts the user for name input and auto-calibrates block size (2048 for DVD, 1M for Blu-ray). Offers optional loop mounting.
* **`fancy-dvd-ripper/`**: Interactive standard `dd` copying script optimized for speed on standard DVDs by locking the block size to `1M`.
* **`simple-dvd-rip/`**: Cleanest, dependency-free script. Prompts for filename, runs `dd bs=1M status=progress`, and prompts to eject. Optimized for HP PLDS internal drives.

---

## 🛠 Prerequisites & Dependencies

To use all features (progress bars, terminal dashboards, webhooks, and recovery engines), install the required tools on your Linux system:

### 1. Core Archiving Engine
These scripts rely on **GNU ddrescue** for low-level recovery and **pv (Pipe Viewer)** for progress tracking.
```bash
# Ubuntu / Debian / Linux Mint
sudo apt update
sudo apt install gddrescue pv

# Fedora / Red Hat / CentOS
sudo dnf install ddrescue pv

# Arch Linux
sudo pacman -S ddrescue pv
```

### 2. Desktop Notifications & Mail (Optional)
Required for scripts using notify-send popup cards or email reports.
```bash
# Install notify-send and mail utilities (Ubuntu/Debian)
sudo apt install libnotify-bin mailutils curl
```
*Note: Sending outgoing emails via `mailutils` requires a configured mail agent (MTA) like Postfix or Sendmail on your machine.*

---

## ⚙️ Configuration & Customization

Most scripts contain configuration variables at the top of the file. You can open any script in a text editor to configure them:

* **`DVD_DEVICE="/dev/cdrom"`**: Path to your optical drive. Adjust if using an external drive (e.g. `/dev/sr0`).
* **`DESKTOP="$HOME/Desktop"`**: The destination directory where `.iso` files, split parts, maps, and log files will be saved.
* **`MAX_RETRIES=3`**: The maximum number of sector scraping passes `ddrescue` will attempt on bad blocks.
* **`SPLIT_SIZE=$((4*1024*1024*1024))`**: The file split chunk size (default 4GB, optimized for FAT32 filesystems).
* **`ENABLE_EMAIL=true` / `EMAIL_TO="user@domain.com"`**: Enable email delivery reports.
* **`ENABLE_WEBHOOK=true` / `WEBHOOK_URL="..."`**: Enable POST notifications. Works with Discord and Slack.

### Discord/Slack Webhook Configuration Example
Update the `WEBHOOK_URL` with your integration endpoint. The script sends payload blocks like:
```json
{
  "text": "📀 Disc Archiving Complete: disc_rip_20260714_021500.iso - 1 Part - SHA256 Verified"
}
```

---

## 💡 Best Practices for Optical Media Archiving

1. **Keep Your Hardware Cool:** Reading dual-layer Blu-rays or scratched DVDs at maximum speeds for hours can heat up drives. Scripts like `nextgen6.sh` feature blinking warnings if drive speeds drop. If alerts trigger consistently, pause your stack to let the optical laser cool down.
2. **Handling Scratched Media:** Always choose a `ddrescue` script (Categories 1, 2, or 3) for damaged discs. If a rip gets interrupted, use a script with **resumable tracking** (Category 3). By saving the `.map` file in the same directory, the engine will skip previously copied blocks and focus only on repairing error-prone sectors.
3. **Storage Considerations:** Ensure your destination folder has sufficient storage space. Blu-rays can take up to 50GB, and dual-layer DVDs can take up to 8.5GB. The storage precheck feature on advanced scripts will prevent write failures.
4. **FAT32 / Cloud Chunking:** Many external backup drives use FAT32, which has a strict **4GB file size limit**. If you are backing up 25GB+ Blu-rays, use a script with **auto-splitting** enabled. This preserves data integrity by generating multiple smaller parts along with a combined SHA256 checksum grid.

---

## 📜 License

This repository is licensed under the [MIT License](./LICENSE) - see the file for details.
