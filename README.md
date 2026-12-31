# HW Monitor Glass (KDE Plasma 6)

A sleek, universal **KDE Plasma 6** glassmorphism hardware & sensor desktop widget built with pure QML and `ksystemstats` (`org.kde.ksysguard.sensors`). Works on AMD, NVIDIA, and Intel systems across any Plasma 6 distribution.

<p align="center">
  <img src="assets/preview.png" alt="HW Monitor Glass – Overview" width="350" valign="top" />
  &nbsp;
  <img src="assets/preview-details.png" alt="HW Monitor Glass – Details" width="350" valign="top" />
</p>
<p align="center">
  <img src="assets/preview-collapsed.png" alt="HW Monitor Glass – Collapsed Floating Pill" width="350" />
</p>

## Features

- **Custom Glassmorphism Card** — removes the default Breeze frame (`NoBackground`) in favor of a frosted dark card with adjustable opacity (`0%` fully transparent HUD to `95%`), subtle monochrome vector hardware icons, and 4 built-in color themes (*Aurora*, *Cyber*, *Smaragd*, *Ice*).
- **Collapsible Floating Pill** — click the header (`SYSTEM ▴`) to smoothly collapse the panel into a compact floating telemetry bar (`CPU% · °C | GPU% · °C | RAM`), and click again to expand.
- **Two Views (`Overview` & `Details`):**
  - **Overview:** Dual 270° CPU/GPU ring gauges, live per-thread CPU equalizer, rolling CPU/GPU sparkline chart, RAM / VRAM / Storage bars, thermal & fan tiles (with session peak badges), plus network & disk I/O footers.
  - **Details:** Session peak values with one-click reset, GPU clock/VRAM clock/voltage/power/fan telemetry, individual fan & pump speeds, RAM temps, and auto-detected OS/kernel/uptime footer.
- **Automatic English & German UI:** Automatically follows your system locale (`de_*` → German, all other locales → English), with a manual language override in widget settings.
- **Universal & Configurable Sensors (No Code Edits Needed):**
  - Works out of the box with generic defaults (`cpu/all/*`, `gpu/gpu0/*`, `memory/physical/*`, `disk/all/*`, `network/all/*`) and gracefully hides unconfigured/unavailable optional sensors (like AIO pumps or DDR5 RAM temps).
  - Full **Sensors** tab inside **Right-click → Configure HW Monitor Glass…** to customize every sensor ID directly in the Plasma UI.
  - Includes `detect-sensors.sh` to automatically detect GPU, root partition, NVMe temp, DDR5 RAM temps, and active motherboard fans on any PC.

## Requirements

- KDE Plasma 6.0+ (Wayland or X11)
- `ksystemstats` & `libksysguard` (included in standard Plasma 6 installations)
- `lm_sensors` (run `sudo sensors-detect` once if motherboard fans/temps are missing)

## Installation

```bash
git clone https://github.com/basti-tech/simple-plasma6-hw-monitor.git
cd simple-plasma6-hw-monitor

# Standard install + auto-detect your machine's NVMe, GPU, RAM & fan sensors:
./install.sh --auto-detect
```

Then right-click your desktop → **Add Widgets…** → search for **HW Monitor Glass**.

### Other Options

```bash
./install.sh --auto-detect --reload   # Upgrade, auto-detect sensors & reload plasmashell
./detect-sensors.sh                   # Print detected sensor IDs without modifying anything
./install.sh --uninstall              # Remove the plasmoid
```

## Customizing Sensors via UI

1. Right-click the widget → **Configure HW Monitor Glass…** → **Sensors**.
2. Leave any field empty to use the auto-detected / generic default, or paste any sensor ID from:
   ```bash
   kstatsviewer --list
   ```
3. Changes apply immediately without restarting Plasma.

## License

MIT
