# Ultra Plug-and-Play Multi-Disc Ripper

A fully automated, "set-and-forget" Bash script designed for continuous optical media archiving. This tool emphasizes remote monitoring, automatically notifying you via Email or Webhook when batches are complete, and handles large Blu-ray files by splitting them for file system compatibility.

## 🚀 Key Features

* **Smart Automation:** Automatically detects, mounts, rips, validates, and ejects discs in a loop.
* **Remote Notifications:**
* **Email:** Sends a summary report to your inbox upon batch completion.
* **Webhooks:** Supports JSON payloads (e.g., Slack, Discord) for status updates.


* **Intelligent Handling:**
* **DVDs:** Rips to a single ISO and auto-mounts it for immediate verification.
* **Blu-rays:** Automatically detects discs larger than 25GB, rips them, and uses the `split` command to chunk them into 4GB parts (perfect for FAT32 drives or cloud limits).


* **Data Integrity:** Performs SHA256 checksum validation on all rips and parts.
* **Master Logging:** Maintains a permanent CSV history (`disc_rip_master_log.csv`) of all archived media.
* **Auto-Mount:** Automatically mounts successful single-file ISOs to a folder on the Desktop for immediate inspection.

## 📋 Prerequisites

The script attempts to auto-install `gddrescue` if missing, but for full functionality (especially notifications), ensure you have the following:

```bash
sudo apt update
sudo apt install gddrescue curl mailutils

```

* **gddrescue:** For the core ripping engine.
* **curl:** Required for Webhook notifications.
* **mailutils:** Required for Email notifications (requires a configured MTA like Postfix).

## ⚙️ Configuration

Before running the script, open it in a text editor to configure your notification preferences:

1. **Email:** Set `ENABLE_EMAIL=true` and update `EMAIL_TO`.
2. **Webhooks:** Set `ENABLE_WEBHOOK=true` and update `WEBHOOK_URL`.
Here is the `README.md` for the **Ultra Plug-and-Play Multi-Disc Ripper**, tailored to the specific features found in the script (email/webhooks, auto-splitting, and mounting).

---

# Ultra Plug-and-Play Multi-Disc Ripper

A fully automated, "set-and-forget" Bash script designed for continuous optical media archiving. This tool emphasizes remote monitoring, automatically notifying you via Email or Webhook when batches are complete, and handles large Blu-ray files by splitting them for file system compatibility.

## 🚀 Key Features

* **Smart Automation:** Automatically detects, mounts, rips, validates, and ejects discs in a loop.
* **Remote Notifications:**
* **Email:** Sends a summary report to your inbox upon batch completion.
* **Webhooks:** Supports JSON payloads (e.g., Slack, Discord) for status updates.


* **Intelligent Handling:**
* **DVDs:** Rips to a single ISO and auto-mounts it for immediate verification.
* **Blu-rays:** Automatically detects discs larger than 25GB, rips them, and uses the `split` command to chunk them into 4GB parts (perfect for FAT32 drives or cloud limits).


* **Data Integrity:** Performs SHA256 checksum validation on all rips and parts.
* **Master Logging:** Maintains a permanent CSV history (`disc_rip_master_log.csv`) of all archived media.
* **Auto-Mount:** Automatically mounts successful single-file ISOs to a folder on the Desktop for immediate inspection.

## 📋 Prerequisites

The script attempts to auto-install `gddrescue` if missing, but for full functionality (especially notifications), ensure you have the following:

```bash
sudo apt update
sudo apt install gddrescue curl mailutils

```

* **gddrescue:** For the core ripping engine.
* **curl:** Required for Webhook notifications.
* **mailutils:** Required for Email notifications (requires a configured MTA like Postfix).

## ⚙️ Configuration

Before running the script, open it in a text editor to configure your notification preferences:

1. **Email:** Set `ENABLE_EMAIL=true` and update `EMAIL_TO`.
2. **Webhooks:** Set `ENABLE_WEBHOOK=true` and update `WEBHOOK_URL`.

```bash
# Example Configuration inside the script
ENABLE_EMAIL=true           
EMAIL_TO="your.email@example.com"  

ENABLE_WEBHOOK=false
WEBHOOK_URL="https://discord.com/api/webhooks/..."

```

## 📥 Installation

1. Download the script.
2. Make it executable:

```bash
chmod +x "split-aware ripper.sh"

```

## 🖥️ Usage

1. Run the script in your terminal:
```bash
./"split-aware ripper.sh"

```


2. **Insert a disc.** The script will detect it, rip it, logs the details, and eject it.
3. **Insert the next disc.** The loop continues indefinitely.
4. **To Finish:** Press `Ctrl+C`. The script will trap the exit signal, generate a session report, send your email/webhook notifications, and exit cleanly.

## 📂 Output Structure

All outputs are saved to `$HOME/Desktop`:

* **ISOs:** `disc_rip_YYYYMMDD_...iso`
* **Split Parts:** `disc_rip_YYYYMMDD_..._partaa`, `_partab`, etc. (for large Blu-rays).
* **Logs:** Individual `.log` files for rescue data and a `disc_rip_master_log.csv`.
* **Mount Points:** `_mount` directories are created for single-file ISOs.

## 👤 Author

**Florian Schmid**

## ⚖️ License

**No License**

This project is released with no specific license attached. All rights are reserved by the author unless otherwise noted.

```

## 📥 Installation

1. Download the script.
2. Make it executable:

```bash
chmod +x "split-aware ripper.sh"

```

## 🖥️ Usage

1. Run the script in your terminal:
```bash
./"split-aware ripper.sh"

```


2. **Insert a disc.** The script will detect it, rip it, logs the details, and eject it.
3. **Insert the next disc.** The loop continues indefinitely.
4. **To Finish:** Press `Ctrl+C`. The script will trap the exit signal, generate a session report, send your email/webhook notifications, and exit cleanly.

## 📂 Output Structure

All outputs are saved to `$HOME/Desktop`:

* **ISOs:** `disc_rip_YYYYMMDD_...iso`
* **Split Parts:** `disc_rip_YYYYMMDD_..._partaa`, `_partab`, etc. (for large Blu-rays).
* **Logs:** Individual `.log` files for rescue data and a `disc_rip_master_log.csv`.
* **Mount Points:** `_mount` directories are created for single-file ISOs.

## 👤 Author

**Florian Schmid**

## ⚖️ License

**No License**

This project is released with no specific license attached. All rights are reserved by the author unless otherwise noted.
