# Glyno enclosure, PCB placement and charging fit

The exterior follows the published showcase proportions at 50 × 25.3 × 12.7 mm. Use the diagram for placement and the GLB for the exploded view. The PCB and electronic components in the model are envelopes for first-pass placement. The board still needs schematic capture, component footprints, detailed routing and fabrication checks.

## Mainboard and optical carrier

- Main board: 20 × 17 × 0.8 mm, four-layer candidate. Board is chamfered at the radio end. The outline coordinates and Z references are in check_stack.py.
- Bottom side: ESP32-C3-MINI-1-N4X with the antenna toward the radio end. Reserve the vendor antenna copper keepout across all layers and keep the shell finish nonconductive there. Measure RF performance with the enclosure assembled and with the charger attached.
- Top side: reserve the 13 × 12 mm region for the Qi receiver, charge and power-path circuitry, regulators, BMI270 and passives. Place the receiver and matching network close to the coil terminals facing the battery bay. Put programming, serial and power-test pads on the board, and use soldered low-profile leads and flex with strain relief. A connector body has no reserved space in this CAD version.
- At the wrist: place the MAX30102 on a separate 7.5 × 6.5 mm optical carrier and route the flex through the reserved side corridor. Provide the optical seal and hold the package within the optical pocket. Use regulated 1.8 V logic power, a separate LED rail, and compatible I²C levels. Treat skin temperature, ECG and EDA as footprint and enclosure follow-ups.
- Routing proposal: top signals and components, continuous ground on layer 2 outside antenna keepout, power and signals on layer 3, radio and short connections on the bottom. Confirm bottom-side assembly and receiver fan-out with the board house before setting the stack-up.

[ESP32-C3-MINI-1 datasheet](https://documentation.espressif.com/esp32-c3-mini-1_datasheet_en.pdf) · [MAX30102 datasheet](https://www.analog.com/media/en/technical-documentation/data-sheets/max30102.pdf)

## Receiver and battery

Evaluate the Würth WE-WPCC 760308101219, Ø15 × 0.6 mm nominal, 11.8 µH. The fit model reserves its maximum diameter and thickness, a separate backing and mount allowance, and a path for its leads. Trim and strain-relieve the leads only after confirming the supplier drawing and termination process. Würth lists the coil with the STWLC38. Carry the receiver output into a single-cell power-path charger such as the BQ25180, subject to circuit review and the chosen battery's charge limits. The transmitter and receiver require tuning and bench validation as a pair.

The mechanically modeled Honcell HCP301520W protected pack is 65 mAh. Its maximum envelope is 22.5 × 15.5 × 3.2 mm before routing its leads. Verify discharge and pulse limits, supply stability during radio bursts, cell expansion and allowable charging temperature with the pack supplier. This packaging choice trades battery capacity for width. Set a runtime target only after measuring the duty cycle.

[Coil drawing](https://www.we-online.com/components/products/datasheet/760308101219.pdf) · [Würth and ST receiver reference](https://www.we-online.com/en/components/icref/stmicroelectronics/STWLC38-STWLC38-in-Rx-and-RTx-Wireless-Power) · [TI power-path charger](https://www.ti.com/product/BQ25180) · [Honcell protected pack](https://www.honcell.com/Public/Uploads/uploadfile/files/20240402/DATASHEETHCP301520W3.7V65mAhPACK2024EDRE02.pdf)

## Slate-blue charging sleeve

The matte slate-blue sleeve uses a shallow crown and skirts that follow the graphite case. Its center is aligned over the modeled receiver 11 mm toward the battery end. The current print checks external profile and slide clearance. Align the splitter view in the preview with the two STL parts at 100% in millimetres.

The sleeve needs a working retention feature, USB-C end insert, transmitter PCB, pack cell and tuned coil. The nominal receiver top is at Z 7.05 mm and the proposed lowest transmitter mounting plane in this sleeve is around Z 13.8 mm. Treat the resulting roughly 6.75 mm coil-plane gap as a design issue. Evaluate a locally thinner lid from the inside, retaining the external shape, and test the stack at the real coil spacing. Use nonconductive material between the coils. Verify charge start, current, misalignment behaviour, heat and termination on the bench.

## What was verified

CAD reported zero enclosure intersection for the modeled rigid components and wire or flex corridors. Rigid parts were checked pairwise. Physical tolerances, fastening, RF, cell performance and wireless charging remain unverified. The charger shape was checked against the enclosure at 103 slide positions. Use the sleeve STL for an unpowered shape and fit print. Gerbers and a powered charger release require the electrical and physical checks above.
