# Fancy DVD Ripper

A single-run interactive script optimized for backing up standard DVDs to ISO files. It uses a standard `dd` copy command with a fast `1M` block size, runs storage validation checks prior to copying, automatically increments filenames to avoid data collisions, and provides options to mount and eject.

## 🚀 Key Features

* **Optimized Copying Speed:** Runs `dd` with a fixed block size of `1M`, which is generally faster than 2048-byte block copies on most systems for standard DVD reads.
* **Storage Space Precheck:** Measures the exact size of the DVD in bytes using `blockdev` and compares it against available desktop partition space.
* **Collision Guard:** Checks if a file with the requested name already exists on your Desktop, adding numerical indices (e.g. `_1.iso`, `_2.iso`) to prevent accidental overwrites.
* **Mounting Integration:** Offers to automatically mount the resulting image loopback to a Desktop folder for verification.
* **Eject Option:** Prompts to eject the physical tray on completion.

## 🛑 What it Does NOT Do

* **No DVD/Blu-ray Multi-Calibration:** Unlike `disc-ripper-plus`, this script hardcodes the block size to `1M`. It does not adjust block size dynamically based on the disc format.
* **No Error Sector Recovery:** Uses standard `dd` without any bad sector recovery loop. If a disc contains read-error blocks, the rip will freeze or abort with errors. For scratched discs, use a `ddrescue`-based tool (found in category `02` or `03`).
* **No Continuous Loop Mode:** Does *not* run in a continuous insertion loop.
* **No Remote Notifications:** Does *not* support webhooks or email status reports.
* **No Verification Checksums:** Does *not* generate SHA256 integrity files.

## 🛠 Dependencies

* `dd` (Standard Unix command)
* `blkid`, `blockdev`, `df`, `mount`, `eject` (FileSystem and device tools)

No additional dependencies are typically required on standard Linux distributions.

## 📥 Usage

1. Make the script executable:
```bash
chmod +x dvdripPlus.sh
```
2. Run the script:
```bash
./dvdripPlus.sh
```
3. Enter the output name and answer the prompts in the console.
