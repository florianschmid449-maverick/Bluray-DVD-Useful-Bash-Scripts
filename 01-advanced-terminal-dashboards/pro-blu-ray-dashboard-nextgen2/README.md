# Pro-Level Blu-ray Ripper Terminal Dashboard (v2)

A dashboard interface for automated disc archiving. `nextgen2.sh` represents the second generation of our terminal dashboards, featuring clean visual status grids, real-time speed monitoring, progress metrics, and a master CSV output database.

## 🚀 Key Features

* **Terminal GUI Interface:** Formats progress output into an aligned static terminal layout using `tput`.
* **Real-Time Speed & ETA:** Computes the current copying rate in MB/s and dynamically estimates time remaining.
* **Resilient ddrescue Recovery:** Employs `ddrescue` under the hood to ensure robust copying of damaged or dirty sectors.
* **Auto-Split Capabilities:** Automatically detects large Blu-ray disc sizes and chunks the resulting files into separate 4GB blocks.
* **SHA256 Integrity Verification:** Generates individual SHA256 checksums for each segment written.
* **Master CSV Logging:** Automatically tracks successful rips in `disc_rip_master_log.csv` on the desktop.

## 🛑 What it Does NOT Do

* **No Blinking Alerts:** Unlike `nextgen3` and `nextgen4`, `nextgen2` does not feature blinking text warnings if sector copying rates drop too low.
* **No Summary Legend:** Does *not* print the UI controls guide/metadata legend on the console.
* **No Remote Notifications:** Only supports local `notify-send` desktop warnings, not email or Slack/Discord integration.

## 🛠 Dependencies

* `gddrescue` (GNU ddrescue)
* `pv` (Pipe Viewer)
* `tput` (Ncurses terminal controller)

Install dependencies on Ubuntu/Debian:
```bash
sudo apt update
sudo apt install gddrescue pv
```

## 📥 Usage

1. Make the script executable:
```bash
chmod +x nextgen2.sh
```
2. Run the script:
```bash
./nextgen2.sh
```
