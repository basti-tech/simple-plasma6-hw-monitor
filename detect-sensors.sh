#!/usr/bin/env bash
set -euo pipefail

APPLY=false
TARGET_FILE="${HOME}/.local/share/plasma/plasmoids/com.basti.hwmonitor/contents/ui/LocalDefaults.js"

for arg in "$@"; do
  case "$arg" in
    --apply|-a) APPLY=true ;;
    --help|-h)
      echo "Usage: $0 [--apply]"
      echo "  Detects hardware sensor IDs via kstatsviewer."
      echo "  --apply   Write detected defaults to the installed plasmoid ($TARGET_FILE)"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if ! command -v kstatsviewer >/dev/null 2>&1; then
  echo "Error: kstatsviewer not found (install ksystemstats / plasma-systemmonitor)." >&2
  exit 1
fi

python3 - "$APPLY" "$TARGET_FILE" <<'PY'
import json
import os
import re
import subprocess
import sys

apply_mode = sys.argv[1].lower() == "true"
target_file = sys.argv[2]

def run(cmd, timeout=4):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return p.stdout
    except subprocess.TimeoutExpired as e:
        return (e.stdout or b"").decode("utf-8", errors="ignore") if isinstance(e.stdout, bytes) else (e.stdout or "")

listing = run(["kstatsviewer", "--list"], timeout=5)
if not listing.strip() or "No sensors available" in listing:
    print("Error: Could not read sensors from ksystemstats. Run this inside a KDE Plasma session.", file=sys.stderr)
    sys.exit(1)

sensors = {}
for line in listing.splitlines():
    parts = line.strip().split(None, 1)
    if parts:
        sensors[parts[0]] = parts[1] if len(parts) > 1 else ""

def read_values(ids):
    if not ids:
        return {}
    out = run(["kstatsviewer", "--remain", *ids], timeout=2.2)
    vals = {}
    for line in out.splitlines():
        parts = line.strip().split(None, 1)
        if len(parts) == 2 and parts[0] in ids:
            try:
                vals[parts[0]] = float(parts[1])
            except ValueError:
                pass
    return vals

# 1. CPU temperature
cpu_temp = "cpu/all/maximumTemperature"
if cpu_temp not in sensors:
    cpu_temp = "cpu/all/averageTemperature" if "cpu/all/averageTemperature" in sensors else ""

# 2. Best GPU (prefer discrete GPU with largest VRAM)
gpu_prefixes = sorted({re.match(r"^(gpu/gpu\d+)/usage$", k).group(1) for k in sensors if re.match(r"^gpu/gpu\d+/usage$", k)})
gpu_prefix = "gpu/gpu0"
if len(gpu_prefixes) == 1:
    gpu_prefix = gpu_prefixes[0]
elif len(gpu_prefixes) > 1:
    vram_ids = [f"{g}/totalVram" for g in gpu_prefixes if f"{g}/totalVram" in sensors]
    vram_vals = read_values(vram_ids)
    gpu_prefix = max(gpu_prefixes, key=lambda g: vram_vals.get(f"{g}/totalVram", 0.0))

gpu_hotspot = f"{gpu_prefix}/temp2" if f"{gpu_prefix}/temp2" in sensors else ""
gpu_mem_temp = f"{gpu_prefix}/temp3" if f"{gpu_prefix}/temp3" in sensors else ""

# 3. Root disk prefix (prefer partition labeled 'root', else disk/all)
disk_prefix = "disk/all"
for sid, desc in sensors.items():
    m = re.match(r"^(disk/[^/]+)/used$", sid)
    if m and m.group(1) != "disk/all" and desc.lower().startswith("root "):
        disk_prefix = m.group(1)
        break

# 4. NVMe Composite temp
nvme_candidates = sorted(k for k in sensors if re.match(r"^lmsensors/nvme-[^/]+/temp1$", k))
nvme_temp = nvme_candidates[0] if nvme_candidates else ""

# 5. DDR5 / SPD5118 RAM temp sensors
ram_candidates = sorted(k for k in sensors if re.match(r"^lmsensors/(spd5118|jc42)-[^/]+/temp1$", k))
ram_temp1 = ram_candidates[0] if len(ram_candidates) >= 1 else ""
ram_temp2 = ram_candidates[1] if len(ram_candidates) >= 2 else ""

# 6. Active motherboard fans (RPM > 0)
fan_candidates = sorted(k for k in sensors if re.match(r"^lmsensors/[^/]+/fan\d+$", k) and not k.startswith("lmsensors/amdgpu"))
fan_vals = read_values(fan_candidates)
active_fans = sorted([(k, v) for k, v in fan_vals.items() if v > 100], key=lambda item: item[0])

fan_pump = ""
case_fans = []
# Heuristic: highest RPM fan >= 1800 RPM is typically an AIO pump
high_rpm = [f for f in active_fans if f[1] >= 1800]
if high_rpm:
    pump_item = max(high_rpm, key=lambda x: x[1])
    fan_pump = pump_item[0]
    case_fans = [k for k, _ in active_fans if k != fan_pump]
else:
    case_fans = [k for k, _ in active_fans]

detected = {
    "cpuTempSensor": cpu_temp,
    "gpuPrefix": gpu_prefix,
    "gpuHotspotSensor": gpu_hotspot,
    "gpuMemTempSensor": gpu_mem_temp,
    "diskPrefix": disk_prefix,
    "nvmeTempSensor": nvme_temp,
    "ramTemp1Sensor": ram_temp1,
    "ramTemp2Sensor": ram_temp2,
    "fanPumpSensor": fan_pump,
    "fan1Sensor": case_fans[0] if len(case_fans) >= 1 else "",
    "fan2Sensor": case_fans[1] if len(case_fans) >= 2 else "",
    "fan3Sensor": case_fans[2] if len(case_fans) >= 3 else "",
}

print("Detected sensors for HW Monitor Glass:")
for k, v in detected.items():
    print(f"  {k:<18} = {v or '(none)'}")

if apply_mode:
    parent = os.path.dirname(target_file)
    if not os.path.isdir(parent):
        print(f"\nError: Installed plasmoid directory not found: {parent}", file=sys.stderr)
        print("Run ./install.sh first, then re-run ./detect-sensors.sh --apply.", file=sys.stderr)
        sys.exit(1)

    lines = [
        ".pragma library",
        "",
        "// Auto-generated by detect-sensors.sh for this machine.",
        "// You can still override any sensor in Widget Settings -> Sensoren.",
        "",
    ]
    for k, v in detected.items():
        lines.append(f"var {k} = {json.dumps(v)};")
    lines.append("")

    with open(target_file, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"\nWrote local defaults to: {target_file}")
PY
