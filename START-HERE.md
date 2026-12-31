# BHARATI prototype source bundle

For the new flat and curved sensor bases, keyed charger and efficiency firmware, start with the [print and validation guide](bench/cad/efficiency-fit/VALIDATION.md).

The current appearance concept uses a narrow, screenless graphite housing on an adjustable charcoal woven strap. A removable sage USB-C charging pack slides along the side rails. Existing CAD and STL files are earlier fit prototypes. The redesign requires a CAD revision and hardware validation. [Redesign render](bench/cad/previews/bharati-graphite-design.png).

Open [Inside the band](index.html#product-story) and scroll to separate the charging pack, housing, cell, controller board, optical sensor, skin-side base and woven loop. Each layer has a caption explaining its role.

Extract the entire folder before opening individual files.

- Open index.html for the dashboard and simulated HbA1c/GMI workflow. No installation is needed.
- Open bench/index.html and select Run local simulator for the telemetry demo.
- Read bench/README.md for ESP32 setup, Bluetooth, and optical experiment instructions.
- Open bench/BharatiBench/BharatiBench.ino in Arduino IDE with the ESP32 board package. Keep the two headers in the same sketch folder. Simulation is enabled by default. The provisional MAX30102 and MPU6050 hardware profile needs the SparkFun MAX3010x Sensor Library and board testing.
- Run python3 bench/evaluate_optical.py estimates.csv references.csv to score prepared-sample trials. The CSV formats are in bench/README.md.
- Import the four STLs in bench/cad/print-files/ into the printer slicer at 100% scale in millimetres. Read PRINT-INSTRUCTIONS.txt first. band-v2.scad is the earlier charging-sleeve fit model. band.scad is the earlier layout and includes the optical bench fixture. export_prints.py requires Python with manifold3d and trimesh.

The bench includes simulated wrist temperature, battery percentage and pressure. See bench/README.md for the TMP117, MAX17048 and optional BMP390 hardware profiles. Board compilation and physical checks are pending. Optical acquisition and calibration depend on the selected instrument.

The dashboard includes a sample ECG trace, a stationary SpO₂ simulation and a skin-conductance example. See [the board design](hardware/rev-a/PCB-DESIGN.md) for electrode placement, procurement and validation.
