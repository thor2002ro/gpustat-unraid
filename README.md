# gpustat-unraid
An UnRAID plugin for displaying GPU status
![Screenshot](src/gpustat/usr/local/emhttp/plugins/gpustat/sample/Screenshot.png?raw=true)


## Prerequisites:
#### NVIDIA:
- UnRAID:
  * with nvidia drivers

#### INTEL:
- UnRAID (All Versions)
  * Intel GPU TOP

#### AMD:
- UnRAID (6.9+)
  * RadeonTop
  * NVTop

Note: From an UnRAID console if `nvidia-smi` (NVIDIA), `intel_gpu_top` (Intel), `radeontop` (AMD), or `nvtop` (Any) cannot be found or run for any reason,
the plugin will fail for that vendor. If none of these commands exists, the plugin install will fail.

## Manual Installation
    - download https://raw.githubusercontent.com/thor2002ro/gpustat-unraid/main/gpustat.plg and install

## Current Support

#### NVIDIA:
    - GPU/Memory Utilization
    - GPU/Memory Clocks
    - Encoder/Decoder Utilization
    - PCI Bus Utilization
    - Temperature
    - Fan Utilization
    - Power Draw
    - Power State
    - Throttled (Y/N) and Reason for Throttle
    - Active Process Count

#### INTEL:
    - 3D Render Engine Utilization
    - Blitter Engine Utilization
    - Video Engine Utilization
    - VideoEnhance Engine Utilization
    - IMC Bandwidth Throughput
    - Power Draw and Power Demand (rc6 slider)
    - GPU Clock
    - Interrupts per Second

#### AMD:
    APU/GPU
    - GPU/Memory Utilization
    - Event Engine Utilization
    - Vertex Grouper and Tesselator Utilization
    - Texture Addresser Utilization
    - Shader Export/Interpolator Utilization
    - Sequencer Instruction Cache Utilization
    - Scan Converter Utilization
    - Primitive Assembly Utilization
    - Depth/Color Block Utilization
    - Graphics Translation Table Utilization
    - Memory/Shader Clocks
    - Temperature

    GPU Only
    - Power Draw
    - Fan Current/Max RPM

## AMD runtime power management

nvtop supports multiple GPU vendors. GPU Statistics uses it for the AMD
collector. Intel and NVIDIA keep their own collectors. Only a snapshot
launched by AMD.php runs in a private mount namespace. Standalone nvtop
and other callers retain their normal device visibility.
The snapshot sees only the requested GPU's DRM nodes. A suspended GPU reports
its model, sleep state and VRAM from sysfs. This requires mount namespace
support and the Unraid WebUI's usual privileges. If isolation fails, GPU
Statistics skips the snapshot instead of opening every GPU.

For a sleeping card, the widget reads PCIe speed and width from the root
port when it can identify the slot link. Reading the card directly can
wake its upstream bridges.

The Dashboard polls only while visible. One response supplies the header,
bars and app list. When a GPU wakes or suspends, its metric rows are rebuilt.

On installation, including Unraid startup, the plugin checks the sensor
intervals in Dynamix and System Temp. It may shorten the autosuspend delay
for non-boot AMD GPUs already using automatic runtime power management.
The target is 80% of the shortest interval divided by the number of detected
pollers. Two five-second pollers yield a two-second delay. Disabled and
shorter delays are preserved. Removal restores delays recorded during this
boot if they still match the value applied by the plugin.

## Building and checking

Run `./mkpkg --plugin-only` to rebuild the plugin and its checksum while
retaining the utility versions in `gpustat.plg`. Use `./mkpkg` for a full
build including the utilities. For a second build on the same day, use
`PLUGIN_REVISION=1 ./mkpkg --plugin-only` and increment the revision for
subsequent builds. Keep the referenced archives available
alongside the manifest when publishing.

Run `bash tests/amd-idle.sh` for the simulated power policy test. For a live
check, open the Dashboard, exercise one GPU and verify the other GPU's
`power/runtime_suspended_time` keeps increasing while its tile shows Sleeping.
