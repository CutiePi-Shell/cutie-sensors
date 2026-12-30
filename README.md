# Cutie Sensors

Frontend visualizer for device sensors powered by **libcutiesensors** (`import Cutie.Sensors`).

## Pages

- **Accelerometer** — 3D perspective tilted tray with a shaded rolling ball that bounces off the walls and lights up the corners on impact.
- **Gyroscope** — 3D shaded cube that counter-rotates against device angular velocity so it stays visually stationary in 3D space (with Re-center).
- **Magnetometer** — Smoothly animated compass rose with heading degrees, cardinal direction, and `X/Y/Z/|B|` (µT) readings.
- **Light & Proximity** — Ambient light (lux + category + glowing indicator) and near/far proximity indicator.

## Build

Install `libcutiesensors` (`qml6-module-cutiesensors`) first, then:

```bash
cmake -B build
cmake --build build
```
