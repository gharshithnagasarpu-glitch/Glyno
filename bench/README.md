# BHARATI pre-hardware bench kit

The current appearance concept uses a narrow, screenless graphite housing on an adjustable charcoal woven strap. A removable sage USB-C charging pack slides along the side rails. Existing CAD and STL files are earlier fit prototypes. The redesign requires a CAD revision and hardware validation. [Redesign render](cad/previews/bharati-graphite-design.png).

## Try the software now

Open `index.html` in this folder and select **Run local simulator**. It uses the same 20-byte format as the firmware and switches between stillness and movement every ten seconds. The bench page runs separately from the published proposal demo.

For Bluetooth, open the page in a browser with Web Bluetooth support and serve it over HTTPS or a browser-trusted localhost origin. Use the simulator on unsupported browsers. See [browser support and secure context requirements](https://developer.mozilla.org/en-US/docs/Web/API/Web_Bluetooth_API).

## First power-up

1. Use a BLE-capable ESP32 board with the Arduino ESP32 core. The board and modules are provisional until the delivered parts are identified. Select the exact board and port in Arduino IDE, open `BharatiBench/BharatiBench.ino`, compile and upload over USB. See the [ESP32 BLE documentation](https://docs.espressif.com/projects/arduino-esp32/en/latest/api/ble.html).
2. Open the serial monitor at 115200 baud. Check that the log updates once a second and marks every packet simulated.
3. Select **Connect Bluetooth band** on the bench page and choose **BHARATI Bench**. Compare pulse, steps and acceleration against the serial monitor. Turn off the board and verify that values clear, then restart and reconnect.
4. Record the exact pulse and motion modules, pin labels, voltages, interface and I²C addresses. Check the board and module datasheets before wiring. Bring up one sensor at a time on USB and capture raw readings. If the delivered modules are MAX30102 and MPU6050, install the SparkFun MAX3010x Sensor Library and set `BHARATI_REAL_SENSORS` to `1` in the sketch. The driver uses the selected board’s default SDA/SCL pins and MPU6050 address 0x68 by default. Verify those settings before powering up. Tune the provisional pulse contact and step thresholds against bench observations. Missing or stale readings are displayed as dashes. See the [MAX3010x driver](https://github.com/sparkfun/SparkFun_MAX3010x_Sensor_Library) and [MPU6050 register map](https://invensense.tdk.com/wp-content/uploads/2015/02/MPU-6000-Register-Map.pdf).
5. Test the optical head separately with prepared samples and a skin-mimicking layer. Keep the raw optical signal, reference concentration, motion state and trial ID together. The current Bluetooth frame carries fitness data only. Lab HbA1c entries and demo GMI remain in the existing dashboard.

### USB raw optical capture

In real sensor mode, temporarily set `BHARATI_LOG_RAW_IR` to `1` in the sketch and capture serial output at 115200 baud. Save the original log, then extract lines beginning with `RAW_IR,` into a separate CSV with the columns `record_type,uptime_ms,ir_counts`. Timestamps are approximate FIFO sample times since boot. The red channel is disabled in this pulse profile. Turn tracing off for normal operation and timing or power comparisons. Keep `BHARATI_SENSOR_BLE` at `0` for USB-only real readings.

### Packet v3

The firmware and bench page share service UUID `915a0040-7af7-43a5-a619-c85ba9b15d00` and notify characteristic `915a0041-7af7-43a5-a619-c85ba9b15d00`. The 20-byte payload uses little-endian integers. The bench accepts v1 and v2 packets, and the simulator uses v3.

| Offset | Field |
| --- | --- |
| 0 | Protocol version, 3 |
| 1 | Flags. Bit 0 simulated, bit 1 moving, bit 2 buffered history, bit 3 charger status available, bit 4 charging, bit 5 charge completion confirmed, bit 6 charging paused. Interpret bits 4–6 only when bit 3 is set. |
| 2–5 | Board uptime in milliseconds |
| 6–9 | Steps since boot. 0xffffffff means unavailable |
| 10–11 | Acceleration magnitude in milli-g. 0xffff means unavailable |
| 12 | Pulse in bpm. Zero means unavailable |
| 13 | Pulse status: 0 unknown, 1 idle, 2 workout, 3 off wrist, 4 weak or unavailable |
| 14–15 | Signed wrist-surface temperature in hundredths of a degree Celsius. −32768 means unavailable |
| 16–17 | Estimated band battery in tenths of a percent. 65535 means unavailable |
| 18–19 | Air pressure in tenths of a hectopascal. 65535 means unavailable |

With real sensor mode enabled, the sketch checks TMP117 at I²C address 0x48 and reads a MAX17048 gauge at 0x36. Check breakout addresses, logic voltage and cell compatibility before wiring. Set `BHARATI_BAROMETER` to `1` and install the Adafruit BMP3XX library with its dependencies to try BMP390 at 0x77 or 0x76. Reboot after attaching modules. The serial log uses the same unavailable values as the packet. Verify temperature on a reference surface away from charging heat, compare battery estimates against controlled charge/discharge tests, and compare pressure against a reference before deriving altitude.

The prototype service advertises openly. Use simulated mode for demonstrations. Use USB serial for real sensor checks until pairing and access controls are in place. Set `BHARATI_SENSOR_BLE` to `1` only for an authorized controlled bench test.

## Efficiency build and testing

- The pulse sensor probes for contact about every four seconds off wrist. While worn it uses lower IR drive at rest and higher drive when activity is detected. Thresholds are starting points and must be tuned against actual readings.
- The v3 dashboard subscribes and writes a sync request. The band sends a snapshot every 30 seconds at rest, sends readings once per second during detected movement, and buffers up to 120 disconnected snapshots in RAM. Replay appears in the CSV without replacing live readings. Replay uses best-effort BLE notifications. Power loss clears the buffer.
- A compatible active-low charger output can be wired to an explicitly configured `BHARATI_CHARGE_STATUS_PIN`. Charging suppresses wrist-temperature reports. The one-pin bench firmware only reports charging activity. Confirmed full and paused flags require the Raytac firmware to read charger status.
- See [print and validation steps](cad/efficiency-fit/VALIDATION.md).

## Print an earlier fit mockup

Open `cad/band.scad` in OpenSCAD. The default layout shows a 58 × 38 × 16 mm tray, separate lid, replaceable blank for the sensor opening, and holder for a sealed optical bench sample. These are placeholder dimensions in millimetres.

- Measure the PCB with connectors, sensor window and cable position, battery with protection board and cable exit, USB plug body, strap and fasteners. Sketch their arrangement and check the four corner bosses against that layout. Size the interior for the entire stack plus clearance.
- Set `part` to `tray`, `lid`, `blank` or `fixture`. Render each with F6 and export it as STL. For the command line, run `openscad -D 'part="tray"' -o tray.stl cad/band.scad` and repeat with the other part names. See the [OpenSCAD export instructions](https://files.openscad.org/documentation/manual/Using_OpenSCAD_in_a_command_line_environment.html).
- Print a draft in PLA with the flat faces on the bed. Check the screw pilot, strap slots, cable fit and insert seat before printing a revised enclosure. Use the blank insert for fit checks and design the sensor carrier once the module is measured. The optical holder is a cradle for a sealed sample container.
- Check clearance to screw tips and wires before fitting a battery. Keep the ESP32 antenna area clear according to the board documentation. Final mounting, charging, strain relief and skin contact depend on the selected parts.

## Score the optical experiment

Save the estimates before opening the reference file. Use a unique trial ID for each estimate, including repeats and instrument comparisons. Use the same IDs in both files.

- `estimates.csv` columns: `trial_id,instrument,motion,estimate_mg_dl`. Motion is `still` or `moving`. Optional columns: `quality,rejection_reason`. A rejected trial requires a reason and a blank estimate. Retain its trial ID in both files. An omitted quality value is accepted for compatibility with earlier CSVs.
- `references.csv` columns: `trial_id,reference_mg_dl`.

Run `python3 evaluate_optical.py estimates.csv references.csv > scores.csv` to get attempt counts, scan coverage, mean absolute error, root mean square error and signed bias for each instrument and motion condition. Error fields are blank when all scans in a group were rejected. The script scores already-produced concentration estimates. Optical acquisition and calibration depend on the instrument and reference samples.

## Connection and logging

Quick Pair is an in-page dialog. Try demo starts simulated telemetry, and Find Bluetooth band opens the browser's device picker on supported browsers. Start recording captures subsequent samples in this tab. Stop recording pauses capture. Download CSV saves the collected readings with UTC timestamps, source and simulation markers. Capture stops after 3,600 samples. Download before closing or refreshing the tab.

## Health channel bring-up

Use the [board verification plan](../hardware/rev-a/PCB-DESIGN.md) for MAX30001 ECG, stationary MAX30102 SpO₂ and AD5940 skin conductance. The website examples use synthetic data. The bench firmware does not acquire ECG or EDA or output validated SpO₂.
