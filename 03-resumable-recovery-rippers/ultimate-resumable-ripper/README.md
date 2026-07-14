# Ultimate Resumable Disc Ripper

The **Ultimate Resumable Disc Ripper** is a professional-grade Bash script designed for high-reliability, long-term disc archival. It extends the capabilities of previous versions by adding **session tracking**, **automated reporting**, and **interrupted-session recovery**.

---

## 🛠 Advanced Technical Capabilities

This version introduces sophisticated features for users managing large batches of media:

* **Resumable Operations:** Uses `ddrescue` log files to identify and resume from where a rip left off, preventing data loss during power outages or accidental cable disconnections.
* **Automated Batch Reporting:**
* **Email Notifications:** Automatically sends a summary of the entire session (disc count and filenames) to a specified email address upon completion.
* **Webhooks:** Integrates with services like Slack or Discord via POST requests to notify you of batch status remotely.


* **Dynamic Drive Detection:** No longer hard-coded to `/dev/cdrom`; it automatically scans the system to find the first available optical ROM device.
* **Multi-Pass Verification:** Implements a retry logic (up to 3 attempts) for SHA256 verification of both full ISOs and individual split parts.
* **Split-Part Recovery:** For large Blu-rays, the script can specifically target and re-rip failed sectors within a specific part based on input position.

---

## 📊 Summary of Master CSV Columns

The `disc_rip_master_log.csv` acts as your permanent archival database:

| Column | Description |
| --- | --- |
| **timestamp** | ISO 8601 formatted date and time of completion. |
| **filename** | Name of the archived file. |
| **size_bytes** | Total size of the disc as detected by the system. |
| **sha256** | Checksum string (contains a semicolon-separated list for split parts). |
| **num_parts** | The total number of file segments created for that disc. |

---

## 🚀 Setup & Customization

1. **Configure Notifications:** Open the script and update the following variables at the top:
* `ENABLE_EMAIL`: Set to `true` and update `EMAIL_TO` with your address.
* `ENABLE_WEBHOOK`: Set to `true` and provide your `WEBHOOK_URL`.


2. **Make Executable:**
```bash
chmod +x "Ultimate Resumable Disc Ripper.sh"

```


3. **Run with Resume Support:** If a rip is interrupted, simply run the script again. It will detect the existing `.log` file on your desktop and pick up exactly where it stopped.
4. **Graceful Shutdown:** Press **Ctrl+C** to stop the script. It will automatically trigger the `trap` function to send your final batch report before exiting.

---
