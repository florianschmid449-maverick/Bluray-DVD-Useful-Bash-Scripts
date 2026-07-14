# Ultra Hands-Free Multi-Disc Ripper with Master CSV

This enhanced version of the script includes a centralized logging system to keep track of every disc you archive. It is ideal for high-volume digitizing projects where data integrity and record-keeping are priorities.

---

## 📊 Centralized Master Log

The standout feature of this version is the **Master CSV Log** (`disc_rip_master_log.csv`) created on your desktop. This file automatically records the following data for every disc processed:

| Column | Description |
| --- | --- |
| **timestamp** | The date and exact time the rip was completed. |
| **filename** | The name of the resulting ISO or split file prefix. |
| **size_bytes** | Total size of the archive in bytes. |
| **sha256** | The SHA256 hash for integrity verification (standard discs only). |
| **num_parts** | The number of files created (1 for ISOs, >1 for split Blu-rays). |

---

## 🚀 Key Features

* **Unattended Operation:** Once started, the script loops indefinitely, waiting for you to simply swap discs.
* **Media-Specific Optimization:** Automatically detects if a disc is a DVD (ISO9660) or Blu-ray and adjusts the block size () to 2048 or 1M respectively for optimal speed.
* **Advanced Recovery:** Uses `ddrescue` to first copy non-error blocks, then performs up to three retries on damaged sectors.
* **Automatic Splitting:** Detects Blu-rays larger than 25GB and splits them into 4GB segments to ensure compatibility with all file systems.
* **Space Safety:** Queries the target drive to ensure sufficient free space exists before starting a rip; if space is low, it ejects the disc and pauses.
* **Auto-Mounting:** Automatically mounts the completed ISO to a desktop folder and unmounts the previous one to keep your workspace clean.

---

## 🛠 Setup & Usage

1. **Permissions:** Save the script as `ultimate_handsfree_ripper_csv.sh` and make it executable:
```bash
chmod +x ultimate_handsfree_ripper_csv.sh

```


2. **Dependencies:** Ensure you are on a Linux system. The script will handle the installation of `gddrescue` for you if it is missing.
3. **Run:** Execute the script:
```bash
./ultimate_handsfree_ripper_csv.sh

```


4. **Workflow:** Insert a disc. Wait for the notification and auto-ejection. Insert the next disc.

---

## ⚙️ Configuration

You can customize the script by editing these variables at the top of the file:

* `DVD_DEVICE`: Defaults to `/dev/cdrom`.
* `DESKTOP`: Defaults to your user's Desktop.
* `MASTER_LOG`: Defines where the CSV database is saved.
