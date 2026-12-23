#!/bin/bash
# Exercise the packaged policy on synthetic sysfs and plugin directories only.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"/{dynamix/nchan,dynamix.system.temp/nchan,sys/class/drm,amdgpu}
policy="$tmp/apply"
# Extract only the power policy, never the package install/remove commands.
python3 - "$tmp" <<'PYTEST'
from pathlib import Path
import re, sys
tmp = Path(sys.argv[1])
blocks = re.findall(r'<!\[CDATA\[(.*?)\]\]>', Path('gpustat.plg').read_text(), re.S)
apply, restore = [b for b in blocks if 'state=/run/gpustat' in b]
for name, code in [('apply', apply), ('restore', restore)]:
    code = code.replace('/sys/', str(tmp) + '/sys/').replace('/run/gpustat', str(tmp) + '/state')
    (tmp / name).write_text('plugins="$PWD"\n' + code)
PYTEST
for i in 0 1 2 3 4 5; do
    gpu="$tmp/sys/bus/pci/devices/0000:0$i:00.0"
    mkdir -p "$gpu/power" "$tmp/sys/class/drm/renderD$i"
    ln -s "$gpu" "$tmp/sys/class/drm/renderD$i/device"
    driver=amdgpu
    if [[ $i == 5 ]]; then driver=i915; fi
    mkdir -p "$tmp/$driver"
    ln -s "$tmp/$driver" "$gpu/driver"
    echo 0 >"$gpu/boot_vga"
    echo auto >"$gpu/power/control"
    echo 5000 >"$gpu/power/autosuspend_delay_ms"
done
cd "$tmp"
drm=sys/class/drm
echo 1 >"$drm/renderD0/device/boot_vga"
echo on >"$drm/renderD2/device/power/control"
echo -1 >"$drm/renderD3/device/power/autosuspend_delay_ms"
echo 900 >"$drm/renderD4/device/power/autosuspend_delay_ms"
delays(){ paste -sd, <(cat "$drm"/renderD*/device/power/autosuspend_delay_ms); }
bash "$policy"
[[ $(delays) == 5000,5000,5000,-1,900,5000 ]]
printf 'sensors -A\nsleep(5);\n' > dynamix/nchan/update_1
cp dynamix/nchan/update_1 dynamix.system.temp/nchan/system_temp
bash "$policy"
[[ $(delays) == 5000,2000,5000,-1,900,5000 ]]
sed -i 's/sleep(5)/sleep(4)/' dynamix/nchan/update_1
bash "$policy"
[[ $(delays) == 5000,1600,5000,-1,900,5000 ]]
bash "$tmp/restore"
[[ $(delays) == 5000,5000,5000,-1,900,5000 ]]
bash "$policy"
echo 3000 >"$drm/renderD1/device/power/autosuspend_delay_ms"
bash "$tmp/restore"
[[ $(delays) == 5000,3000,5000,-1,900,5000 ]]
echo 'AMD idle policy passed'
