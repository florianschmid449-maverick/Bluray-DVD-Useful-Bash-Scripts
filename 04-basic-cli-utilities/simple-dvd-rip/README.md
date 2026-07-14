# Simple DVD Rip

A minimalist, single-run Bash script designed specifically to rip standard DVDs on systems with internal/external optical drives (optimized for HP PLDS and similar readers). It prompts for user input, uses standard `dd` to copy the disc, and handles ejection.

## 🚀 Key Features

* **Ultra-Lightweight CLI:** Zero external script dependencies; uses standard system utilities.
* **Direct dd Copying:** Runs `dd` with a fixed block size of `1M` and `conv=sync` to align blocks on reading.
* **Interactive Filename Prompt:** Prompts the user to specify a target ISO filename before commencing the copy.
* **Prompted Eject:** Asks the user if they wish to eject the optical drive tray upon successful backup completion.

## 🛑 What it Does NOT Do

* **No Auto-Naming or Anti-Collision:** Does *not* automatically name files or check for name collisions. If the requested name already exists on your Desktop, it will overwrite it.
* **No Storage Check:** Does *not* check if you have enough disk space before starting (will fail mid-copy if the partition fills up).
* **No Error Scraping:** Uses standard `dd`. Scratched sectors may cause the copy to lock up or produce a broken ISO. For damaged discs, use a `ddrescue`-based tool (found in category `02` or `03`).
* **No Auto-Mounting:** Does *not* mount the resulting ISO.
* **No Verification:** Does *not* calculate SHA256 checksums.
* **No Remote Notifications:** Does *not* support webhooks or email notifications.

## 🛠 Dependencies

* `dd` (Standard Unix command)
* `eject` (Standard Linux tray utility)

No additional dependencies are typically required on standard Linux distributions.

## 📥 Usage

1. Make the script executable:
```bash
chmod +x dvdrip.sh
```
2. Run the script:
```bash
./dvdrip.sh
```
3. Enter the output name and proceed with the confirmation prompt.
