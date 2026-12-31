# BHARATI Rev A board architecture

The current appearance concept uses a narrow, screenless graphite housing on an adjustable charcoal woven strap. A removable sage USB-C charging pack slides along the side rails. Existing CAD and STL files are earlier fit prototypes. The redesign requires a CAD revision and hardware validation. [Redesign render](../../bench/cad/previews/bharati-graphite-design.png).

Start with a compact custom PCB carrying a radio module and sensor chips. This is a placement and electrical design brief for schematic capture. The mechanical file is an envelope study.

## Size and placement

| Item | First-pass target |
|---|---|
| Rounded screenless enclosure | 50 × 34 × 15 mm, excluding strap and detachable charger |
| Main PCB | 40 × 22 × 0.8 mm, four-layer candidate |
| Battery envelope | 22 × 20 × 4 mm placeholder. Allow protection board, cable exit and manufacturer-specified clearance |
| Inductive receiver envelope | 23 mm diameter × 1 mm placeholder for the coil and backing. Confirm actual thickness, alignment and coupling |
| Strap | Reuse the 21 mm fabric target. Design the end retainers and charging rails after the stack is measured |

The current 46 × 29 mm shell has only about 42 × 25 mm before corner radii and posts. The 50 × 34 mm candidate gives a nominal 46 × 30 mm cavity. Put the ESP32 antenna at one end of the board, with the battery and coil away from its keepout. Place the optical window near the wrist center, the contact-pressure strip beside it, and the wrist-temperature sensor on a thermally isolated island or flex. Place the internal temperature sensor near the charging heat source. Keep the pressure port away from the skin surface and strap. Reuse the same charging concept and resize the sleeve to match the new shell.

## Circuits to capture

| Block | Parts and connections |
|---|---|
| BLE controller | ESP32-C3-MINI-1 module with integrated antenna. Provide 3.3 V, reset and boot access, native USB or service pads, and a current measurement link. Follow the vendor antenna keepout. |
| Motion and pressure | BMI270-class six-axis IMU and optional BMP390 on the 3.3 V I²C bus. Keep an IMU interrupt input available for low-power wake. |
| Optical pulse | MAX30102 on the skin-facing side. Use its specified 1.8 V logic supply and separate LED supply. Resolve I²C level shifting and pull-ups against the bare-chip datasheet before wiring. Add a light barrier around the optical window. |
| Temperature and contact | Two TMP117-class sensors with different address straps. Reserve an ADC input and analog filter for a contact-pressure divider. Treat pressure readings as a fit experiment. |
| Battery and charging | Matched inductive receiver into a single-cell power-path charger, then a 3.3 V regulator sized for radio bursts. Use a protected cell, charger thermistor input, and MAX17048-class gauge. Route the charger status and pack-seat switch to distinct inputs. Keep the pack transmitter and its own battery on a separate board. |
| Button and haptics | Debounced button input for event marking and SOS. Drive the motor with a rated driver. Keep motor supply returns and switching noise away from the optical and analog sections. |
| Future expansion | Reserve service pads for future experiments. ECG and skin conductance are planned separately quoted prototype channels. Onboard GPS and body-composition sensing remain future options. The Raman head remains separate from the wearable PCB. Phone GPS covers routes and the planned SOS location workflow. |

## Before board release

1. Measure the battery, coil, optical window, connector overhang and sleeve. Print an unpowered mockup and check fit, strap routing and sleeve attachment.
2. Build the schematic from vendor reference circuits. Verify each rail, I²C address and GPIO assignment against the exact part variants. Reserve boot pins, USB and required interrupts before assigning any spare pins.
3. Check antenna keepout against the battery, coil, case and wrist. Check cutouts and fasteners against the PCB outline. The current fit study has no production mounting bosses or rail details.
4. Run electrical and PCB design-rule checks. Bring up one board on the bench before ordering a batch. Verify charge protection and firmware behavior before on-wrist charging.

## References

- [ESP32-C3-MINI-1 module datasheet](https://documentation.espressif.com/esp32-c3-mini-1_datasheet_en.html)
- [MAX30102 optical sensor datasheet](https://www.analog.com/media/en/technical-documentation/data-sheets/max30102.pdf)
- [TMP117 digital temperature sensor](https://www.ti.com/product/TMP117)
- [BMP390 pressure sensor](https://www.bosch-sensortec.com/en/products/environmental-sensors/pressure-sensors/bmp390)
- [MAX17048 battery gauge](https://www.analog.com/en/products/max17048.html)

## Optical isolation revision

The Rev A fit study includes a replaceable gasket and shallow locating seat around the pulse window. Verify fit and light leakage using an unpowered fit sample followed by supervised pulse-module checks. Keep the planned contact-pressure signal separate from pulse and glucose estimation. The Raman work uses a separate, enclosed laboratory fixture. See [research plan and release gates](RAMAN-RESEARCH-PLAN.md).

## ECG, oxygen spot checks and skin conductance

| Channel | Board and enclosure requirements | First verification |
|---|---|---|
| Single-lead ECG | Evaluate MAX30001 on SPI with an interrupt, protected electrode inputs, a wrist contact and an opposite-finger touch surface accessible beside the strap. Review bias electrode needs against the vendor reference design. Inhibit acquisition while charging. | Apply a known ECG waveform on a simulator. Test disconnected contacts, polarity, timestamping and recovery. Review electrical safety before on-body evaluation. Save a user-triggered trace with quality state. |
| Stationary SpO₂ | Reuse MAX30102 red and infrared channels, the opaque gasket and motion/contact inputs. Retain raw signals and configuration. | Check dark response, clipping, motion and poor-contact rejection. Compare with a reference across the intended operating range before enabling measured percentages. |
| Skin conductance (EDA) | Evaluate AD5940 on SPI with separate chip select and interrupt. Place two isolated skin contacts clear of optical window and charge rails. Verify excitation limits, isolation, electrode spacing and leakage. | Test known resistances, open and short conditions; check repeatability, then contact and motion effects. Report conductance in µS with quality context. |

The ₹43,500 approved project budget includes the existing optical module. Request itemized ECG and EDA quotes including protection, electrodes, assembly and test before committing the PCB layout. Confirm pin availability, current draw and mechanical fit. Bench-test channels independently, then test interference with both enabled and during BLE traffic and haptic activity. Firmware drivers and physical verification remain pending.

[ECG front end](https://www.analog.com/en/products/max30001.html) · [Skin conductance front end](https://www.analog.com/en/products/ad5940.html) · [Optical sensor](https://www.analog.com/en/products/max30102.html)
