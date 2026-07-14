# Ultimate Resumable Disc Ripper with Progress Bar

This advanced version of the script is designed for users who need high-visibility, professional-grade archival. It builds upon the resumable core by adding real-time visual feedback and expanded tool integration.

---

## 📊 Enhanced Visual Feedback

Unlike previous versions that operate silently in the background, this script prioritizes user awareness:

* **Progress Monitoring:** Integrates `pv` (Pipe Viewer) and specialized `ddrescue` flags to provide real-time updates during the ripping and verification phases.
* **Clean UI:** Uses a `rip_with_progress` function that clears the terminal and provides a focused view of the current operation.
* **Detailed Verification:** Shows a progress bar while calculating SHA256 checksums for large files, so you know the script is active during long verification periods.

---

## 🛠 Advanced Features

* **Resumable Workflow:** Automatically detects existing log files to resume interrupted rips without starting over.
* **Sector-Level Precision:** Employs `ddrescue` with `--no-split` and `--brief` flags to handle discs with physical degradation effectively.
* **Intelligent Blu-ray Handling:** * Automatically splits Blu-rays larger than 25GB into 4GB parts.
* Features a specific recovery loop for split parts, targeting failed sectors based on their exact position on the disc.


* **Automated Batch Reporting:** * **Email:** Sends a summary of all discs processed in a batch to a configured address.
* **Webhook:** Can push session data to external services like Slack or Discord.


* **Desktop Integration:** Sends system notifications via `notify-send` and automatically mounts successful non-split ISOs for immediate review.

---

## 📂 Master CSV Log Specification

The script maintains a `disc_rip_master_log.csv` on your desktop with the following structure:

| Column | Description |
| --- | --- |
| **timestamp** | Date and time the rip was finalized. |
| **filename** | The primary name of the archived image. |
| **size_bytes** | Total size of the source disc in bytes. |
| **sha256** | The final verification hash(es). |
| **num_parts** | Count of files produced (indicates if the disc was split). |

---

## 🚀 Installation & Setup

1. **Dependencies:** Ensure `gddrescue`, `pv`, and `mailutils` (if using email) are installed. The script will attempt to auto-install `gddrescue` and `pv` if they are missing.
2. **Configuration:** Edit the variables at the top of the script to set your `EMAIL_TO` address or `WEBHOOK_URL`.
3. **Run:** ```bash
chmod +x "Ultimate Resumable Disc Ripperg.sh"
./"Ultimate Resumable Disc Ripperg.sh"
```

```


4. **Shutdown:** Use **Ctrl+C** at any time. The `trap` function ensures your final report is sent and the session is logged before the script exits.
