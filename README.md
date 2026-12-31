# Sensus Telemetry

Custom dark-theme telemetry dashboard for **Volvo SPA Sensus** head units (**IHU 3.0 / 3.1 / 3.2**), packaged for **Homebrew (`spappstore`)**.

<p align="center">
  <img src="images/preview.jpg" alt="Sensus Telemetry Dashboard Preview" width="380">
</p>

## Install via Homebrew on Volvo

1. Open **Homebrew** (`SPAppstore`) on your Volvo center display.
2. Go to **Repositories → Add repository**.
3. Enter:
   ```
   shemege/volvo-sensus-dash
   ```
4. Open the **Apps** tab and install **Sensus Telemetry**.
5. On first launch, go to **DIAGNOSTICS**, make sure all doors, windows and roof are closed, and tap **SET AS ALL SHUT** to calibrate your baseline.

## Features

- **TELEMETRY** — Dual circular gauges (Speed & RPM), center Gear/Mode badge, top-view Volvo SUV with 4 tire callouts, vehicle status summary, and `ENGINE` / `FUEL` / `G-FORCE` cards.
- **DIAGNOSTICS** — Live read-only snapshot from Volvo Sensus `QtVictoriaIF.dll` (`QVICIFCarSignal` & `QVICIFLocation`), signal availability table, and one-tap **SET AS ALL SHUT** calibration.
- **TRIP** — Live Distance to Empty, Average Fuel, Instant Fuel, Average Speed, and GPS coordinates/satellites.
- **SETTINGS** — **Demo Mode** toggle (animate all gauges while parked), Full Screen expand button, calibration shortcut, and version/log info.

## Real Car Signals vs Demo Mode

- **Read directly from Sensus (`QtVictoriaIF.dll`, read-only):**
  - Doors, tailgate/boot, windows, sunroof status (`part[0..9]`, calibrated via *Set as all shut*)
  - Tyre warning status (`tyre[0..3]`)
  - Fuel consumption (average & instant), average speed, distance to empty & car units (`unit[0..2]`, `value[0..3]`)
  - Day/night mode and ambient light (`night`, `light`)
  - GPS coordinates & satellite count (`QVICIFLocation`, crash-guarded)
  - System clock (`HH:MM`)
- **Not exposed by `QtVictoriaIF.dll`:**
  - Exact RPM, gear indicator, coolant °C, exact tire pressure in `bar`, fuel tank %, and hardware G-force. In Live mode these display `--`; enable **Demo Mode** in **Settings** to preview the full animated dashboard.

## Logs on the car

```
\HDD3\homebrew\logs\SensusTelemetry\view.log
```

## Build from source

Requires Python 3.9+, `ziglang`, and `pillow` (works on macOS, Linux, and Windows):

```sh
pip3 install ziglang pillow
python3 build.py          # compiles SensusTelemetry.exe and builds build/pkg/
python3 build.py repo     # builds + updates packages/ & spappstore.json + runs check
```

## Disclaimer

This software is unofficial and not affiliated with or endorsed by Volvo Cars. Installing unofficial software on your vehicle's head unit is at your own risk.
