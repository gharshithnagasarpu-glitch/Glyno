# BHARATI electronics and curved enclosure fit draft

The curved band envelope is **50 × 31 × 14.70 mm**, with **13.80 mm** at the centre. The new shell adds a side-button opening and motor shelf. The base adds a wrist-temperature recess and a force-transfer opening. The 20 mm strap and flush magnetic puck body and lid carry over.

`placement.kicad_pcb` is an editable four-layer board placement drawing. It contains the 40 × 22 × 0.8 mm outline and package reservations from `placement.csv`, drawn on user layers. `board-placement.svg` shows both sides as viewed through the board from the top. Component outlines include fitting allowances. The files omit production land patterns, copper routing and the released schematic. Use the enclosure STLs for a dry fit.

## Selected sensing and controls

| Job | Exact part | Integration |
| --- | --- | --- |
| Optical pulse and red/IR | Analog Devices **MAX30102EFD+T** | Bare chip mounted on the bottom of the main PCB. Fit the optical window and light barrier in the existing opening. [DigiKey India](https://www.digikey.in/en/products/detail/analog-devices-inc-maxim-integrated/MAX30102EFD-T/6188734) |
| Motion | Bosch **BMI270** | Main PCB near centre, with axes recorded in software. [DigiKey India](https://www.digikey.in/en/products/detail/bosch-sensortec/BMI270/9974486) |
| Temperature | TI **TMP117MAIDRVR**, two | One on an insulated thin flex island at the wrist recess, one internal on the main board. The first measures the sensor temperature, which needs calibration against skin contact. [DigiKey India](https://www.digikey.in/en/products/detail/texas-instruments/TMP117MAIDRVR/9685285) |
| Contact force | Interlink **34-00004** with solder tabs | Short-tail FSR on the inside of the base. Fit a captive load-transfer puck and sealed compliant membrane. Use for relative contact force and calibrate in the enclosure. Check one-piece stock before ordering. [DigiKey India](https://www.digikey.in/en/products/detail/interlink-electronics/34-00004/2798665) · [Drawing](https://media.digikey.com/pdf/Data%20Sheets/Interlink%20Electronics.PDF/FSR400ForceSensingRes.pdf#page=4) · [India supplier enquiry](https://www.ibselectronics.in/products/interlink-electronics) |
| Button | Panasonic **EVQ-PUL02K** | Right-angle switch on the negative-Y board edge. Match plunger length, stop and membrane to actual actuator travel. [DigiKey India](https://www.digikey.in/en/products/detail/panasonic-electronic-components/EVQ-PUL02K/286340) |
| Haptics | Vybronics **VC0625B001L**, driven by TI **DRV2605LDGSR** | Ø6 × 2.5 mm wired ERM coin motor on the shell shelf. Mount the PCB driver separately. Use the rated motor voltage and verify transients with the selected cell. [DigiKey India motor](https://www.digikey.in/en/products/detail/vybronics-inc/VC0625B001L/12323586) · [TI driver](https://www.ti.com/product/DRV2605L) |

The build covers optical pulse/red–IR, motion, wrist and internal temperature, contact force, button and haptics. ECG, EDA, and an optional ambient barometer remain outside this board revision. They require separate electrode or port provisions if brought into the build. The pressure feature here is contact force at the wrist.

## Wiring draft

See `wiring.csv` for the net and harness handoff.

| Connection | Signals and routing |
| --- | --- |
| Wireless receiver and charging | TDK WR202020-18M8-G leads to J2, then BQ51003 receiver with its tuning and protection parts. Its regulated output feeds BQ25180 IN. Route the AC loop locally near U8. Validate coil pairing, tuning and fault detection with the actual transmitter, magnets and graphite. [TI reference](https://www.ti.com/tool/PMP11311) |
| Battery and cutoff | Protected DNK 402020 pack leads to J1 and BQ25180 BAT. Reserve a Murata NCU15XH103F60RC on a thin insulated flex at the pouch per its assembly rules. Confirm the NTC curve and TS/MR thresholds. Connect the thermistor to the charger’s TS/MR input, independent of the I²C temperature monitors. Select charge settings from the exact pack specification. Prototype with a current-limited bench supply first. Confirm the pack PCM and final circuit's fault response before powered wear. [TI charger](https://www.ti.com/product/BQ25180) |
| Logic supply | BQ25180 SYS to TPS63031 buck-boost for 3.3 V. Include manufacturer-required inductance, decoupling and return layout. Gate haptic commands during optical reads and verify current at minimum battery voltage, including radio and LED bursts. [TI regulator](https://www.ti.com/product/TPS63031) |
| I²C | ESP32 GPIO4 SDA and GPIO5 SCL on the 3.3 V bus. BMI270, both TMP117 sensors, haptic driver, charger, and fuel gauge connect here. Set the wrist TMP117 ADD0 to GND (0x48) and internal TMP117 ADD0 to V+ (0x49). Confirm pull-ups, bus capacitance and optional interrupts against the released schematic. [TMP117 datasheet](https://www.ti.com/lit/ds/symlink/tmp117.pdf) |
| Optical interface | TPS7A20 1.8 V for MAX30102 logic and TCA9406 for the bidirectional I²C branch. Use a dedicated GPIO for the LED load-switch enable (GPIO3 candidate). Route the sensor's open-drain interrupt through its own verified 1.8 V to 3.3 V interface to GPIO6, or leave GPIO6 unconnected for polling during bring-up. [Analog Devices datasheet](https://www.analog.com/media/en/technical-documentation/data-sheets/max30102.pdf) |
| Button and contact force | Switch shorts GPIO10 to ground with pull-up and debounce. J5 takes the FSR to a ratiometric divider/input filter and GPIO0 ADC1. Establish thresholds and filter values with the strap fitted. |
| Motor | DRV2605L OUT+ and OUT− to J3 as a close pair, separated from the optical and ADC routes. Keep motor current returns away from the sensor analog/optical area. Set ERM mode and verify output voltage for the 2.5 V rated motor. |
| Radio and service | ESP32-C3-MINI-1U-N4X module with Molex 206994-0100 flex antenna fitted inside the short end. Reserve a coax channel along the positive-Y side and validate installed RF performance and the suitability of the antenna. Service pads expose USB on GPIO18/19, UART on GPIO20/21, EN, boot, 3.3 V, and ground. Review strap pins and reset defaults in the schematic. [Espressif drawing](https://documentation.espressif.com/esp32-c3-mini-1_datasheet_en.pdf) · [Molex drawing](https://www.molex.com/content/dam/molex/molex-dot-com/products/automated/en-us/salesdrawingpdf/206/206994/2069940100_sd.pdf) |

The candidate DNK 402020 is rated at 1C continuous discharge, nominally 120 mA for 120 mAh. The motor alone can draw up to 100 mA at its rated conditions. Do not assume the pack can run simultaneous haptics, radio and optical peaks. Characterize motor startup and radio/LED transients separately and together using an instrumented supply. A different pack or different motor can change the enclosure fit. [Battery specifications](https://www.fpbattery.com/product/3-7v-120mah-402020-lipo-battery/) · [Vybronics motor specifications](https://www.vybronics.com/wp-content/uploads/datasheet-files/Vybronics-VC0625B001L-datasheet.pdf)

Use a continuous reference plane on L2 and keep receiver, converter and motor loops compact. Route force and optical signals away from switched nodes. Connector/strain relief, passive component placement, flex conductors, battery leads, and the laid-in coax require a completed assembly model before board release.

## Thickness and first fit

OpenSCAD found no solid intersection among the modeled component and enclosure interfaces after the force strip was moved clear of the base lip and PCB support. Pairwise package envelopes have no positive overlap. Both updated print meshes are watertight. These checks use the stated CAD envelopes.

The battery stays in its 24 × 20 × 4.4 mm allowance with 0.80 mm from the tallest PCB envelope and 1.00 mm below the receiver. The receiver assembly must measure at most 0.90 mm including adhesive and insulation. If it needs the original 1.20 mm, return the body envelope to 15.00 mm. The nominal insulated aluminium bridge is 7.35 mm high at the reserved contact plane; machine only after measuring the fitted thermal interface. Keep the graphite and bridge electrically insulated and maintain dedicated strain relief.

First fit with inert parts. Confirm light isolation, button travel, FSR membrane clearances, motor mounting and the ability to close without loading the cell. The button, optical and force openings need validated sealing details. Do RF, charging, cutoff, current and temperature checks on the bench before powered wear.
