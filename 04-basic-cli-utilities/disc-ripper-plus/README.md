# Disc Ripper Plus

An interactive CLI script that performs a direct bit-by-bit copy of a DVD or Blu-ray disc using the standard Unix `dd` utility. It features storage size estimation, automated block-size optimization, and loopback ISO mounting.

## 🚀 Key Features

* **Standard Copying Engine:** Uses the built-in Unix `dd` command with a progress status bar.
* **Auto Block-Size Calibration:** Sets block size to 2048 bytes for DVDs (optimized for ISO9660) and 1 MB for Blu-rays and other media.
* **Storage Space Precheck:** Estimates disc size using `blockdev` and checks available space on the target path to prevent buffer overflows or run failures.
* **Interactive Prompts:** Confirms write paths, asks whether to eject the physical media on finish, and offers to mount the final ISO loops for file browsing.
* **File Collision Avoidance:** Checks for existing files on the Desktop and appends numbers (`_1.iso`, `_2.iso`) to prevent overwriting.

## 🛑 What it Does NOT Do

* **No Error Scraping/Recovery:** Uses standard `dd` without bad-sector retries. If the disc is scratched or has read errors, the script might fail or produce a corrupt ISO. For damaged discs, use a `ddrescue`-based script (in categories `02` or `03`).
* **No Batch Processing:** Runs only once per invocation; it does not loop waiting for more discs.
* **No Splitting:** Does *not* split large files (>25GB Blu-rays).
* **No Verification:** Does *not* calculate SHA256 checksums.

## 🛠 Dependencies

* `dd` (Standard Unix command)
* `blkid`, `blockdev`, `df` (Standard filesystem utilities)

No additional dependencies are typically required on standard Linux distributions.

## 📥 Usage

1. Make the script executable:
```bash
chmod +x blurip.sh
```
2. Run the script:
```bash
./blurip.sh
```
3. Enter the output name and answer the interactive setup prompts.
