# BHARATI hardware fit study

The coordinated hardware model uses a **50 × 31 × 15 mm body** and the 20 mm Invella lugs. It brings the optical, charging and thermal envelopes into one model. Open hardware-envelope.scad in OpenSCAD. Use the exploded view to inspect the stack and the closed view to inspect the installed positions. Dimensions below are in millimetres and Z starts at the outer wrist face.

| Assembly | XY envelope | Installed Z | Evidence |
| --- | --- | --- | --- |
| Optical sensor below the PCB | 5.6 × 3.3 | 1.45–3.00 | MAX30102 nominal package. Verify placement, solder standoff, window, baffle and gasket together. |
| Main board | 40 × 22 | 3.00–3.80 | Custom PCB outline and 0.8 mm thickness target. |
| Board component allowance | 40 × 22 | 3.80–6.20 | Common 2.4 mm keepout. Part heights, solder and connector tolerance require final layout. |
| Cell | 24 × 20 | 7.20–11.60 | Provisional pouch-body envelope. Confirm the exact protected pack, maximum thickness and cell clearance with the supplier. |
| Protection and power hardware bay | 10 × 8 | 6.70–9.20 | Provisional volume beside the pouch. Keep cell-side protection close to the terminals and measure the harness bend radius. |
| Inductive receiver stack | 23 diameter | 12.60–13.80 | Provisional allowance for coil, ferrite backing, adhesive and insulation. |
| Vapour chamber assembly | 12 × 8 | 13.00–13.80 | Provisional maximum envelope for the chamber, dielectric interface and attachment beneath the outward-facing roof. Obtain the supplier drawing for the complete assembly. |

The reserved stack requires **14.8 mm** before rounding to 15 mm. It leaves 1.0 mm nominal PCB-to-cell clearance and 1.0 mm between the cell and receiver. These spaces must be checked against cell expansion, insulation, thermistor installation, lead routing and actual manufacturing tolerances. They do not establish a permissible production gap.

The CAD interference check found no solid overlap between the enclosure and the nominal hardware envelopes. The board contacts the support pads at Z = 3.0 mm as intended.

## First board sequence

1. Build a power and optical bench assembly with the exact protected cell, charger, hardware fault cutoff, thermistor, LED rail and optical sensor. A BQ25180-class charger is a schematic candidate. Select current and thermal settings from the cell data and the safety review.
2. Reserve RF space before arranging the rest of the board. The earlier ESP32-C3-MINI-1 module is 13.2 × 16.6 × 2.4 mm nominal. Check the vendor antenna keepout against the metal chamber, receiver, battery and lugs. If it conflicts, select the radio and antenna architecture before routing. The fit study models a generic electronics envelope and cannot establish RF clearance.
3. Place the motion sensor on the main PCB and keep the skin-temperature sensor thermally isolated from the charger. Keep the optical module centred on the wrist-side window with a light barrier. Reserve test pads for power, programming and fault signals.
4. Bench-test the hardware cutoff, cell and wrist-surface temperatures, and charging efficiency. Confirm that the vapour chamber is electrically insulated and moves heat toward the outer shell. Its reserved footprint and thickness are design targets. Confirm its achievable footprint, mounting tolerances and dissipation with a supplier. Keep it clear of the coil and confirm actual coupling and temperatures with the chamber installed.

## Detachable charging pack

Treat the existing outer charging case as the appearance and mechanical reference. The files available here describe a sleeve developed for the older V2 housing, and the 20 mm strap casing does not yet have matching charging rails in CAD. To confirm packaging and alignment, measure the current pack cavity and mounting stops or use its latest CAD. Fit the exact transmitter coil and ferrite, protected pack cell, USB-C connector, controller and thermistor in that cavity. Align the transmitter centre to the receiver centre in the band and verify face gap, insertion clearance, foreign-object detection and temperature with the pack seated. Keep the first powered charge tests off-wrist.

## Supplier references

- [Analog Devices MAX30102 package](https://www.analog.com/en/products/max30102.html)
- [Espressif ESP32-C3-MINI-1 dimensions and layout](https://documentation.espressif.com/esp32-c3-mini-1_datasheet_en.pdf)
- [Texas Instruments BQ25180 charger](https://www.ti.com/product/BQ25180)
- [Boyd ultra-thin vapour chamber capabilities](https://www.boydcorp.com/thermal/two-phase-cooling/vapor-chamber-assemblies/ultra-thin-vapor-chambers.html)
- [IEC wrist contact-temperature measurement method](https://webstore.iec.ch/en/publication/62634)
