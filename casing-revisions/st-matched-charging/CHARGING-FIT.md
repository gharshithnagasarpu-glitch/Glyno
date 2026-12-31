# BHARATI matched charging prototype

## Selected parts

| Location | Exact candidate | Source |
| --- | --- | --- |
| Main board radio | Raytac MDBT50Q-U1MV2 | [TME India](https://www.tme.com/in/en/details/mdbt50q-u1mv2/iot-wifi-bluetooth-modules/raytac/) |
| Band receiver coil | Würth 760308101219, 11.8 µH nominal | [DigiKey India](https://www.digikey.in/en/products/detail/wurth-electronics-inc/760308101219/732-9675-ND/5870482) |
| Band receiver IC | ST STWLC38JRM, WLCSP40 | [element14 India](https://in.element14.com/stmicroelectronics/stwlc38jrm/wireless-power-receiver-15w-wlcsp/dp/4872490) |
| Puck transmitter coil | Würth 760308101104, 6.8 µH nominal | [Mouser India](https://www.mouser.in/en/ProductDetail/Wurth-Elektronik/760308101104) |
| Puck transmitter IC | ST STWBC86JR, WLCSP72 | [element14 India](https://in.element14.com/stmicroelectronics/stwbc86jr/wireless-power-transmitter-5w/dp/4872489) |
| Puck power connector | GCT USB4500-03-0-A, 0.80 mm PCB mid-mount | [Manufacturer drawing](https://www.avelmak.sk/media/dsc_items/91549/usb4500.pdf) |

ST tested the paired **STDES-WBC86WTX / STDES-WLC38WA** reference designs with these coils. Use TN1442 for the TX schematic and TN1440 **Rev 2** for the RX schematic and parts. The tested pair was set up for 5 V input and 5 V output. ST tested startup at a 3 mm centred coil gap and documented performance at wider gaps. That evidence applies to ST's assembly. The flush keepers, graphite, ferrite orientation, housings, and compact PCB layout change the test article in BHARATI. The complete ST wearable transmitter board is a reference design, and ST says it is not sold as an assembled kit. [ST transmitter report](https://device.report/m/4f6283364ec61f935e283a860711dd8defbf2eff2d481db58eaf25dcdd306154) · [ST receiver report](https://device.report/m/a64d963aa265ba3a8de491ea1136e39fdbd0e9128caad186a391b1bc63b082e2)

## Fit dimensions

- Band **50 × 31 × 14.85 mm** overall and **13.95 mm** at the centre, with the 20 mm strap and flush keepers. The receiver allowance is Ø15.90 × 1.05 mm, including up to 0.20 mm for additional materials around the coil's 0.85 mm maximum thickness. This is a 0.15 mm increase over the former band fit. Battery-to-board and battery-to-receiver allowances carry over at 0.80 mm and 1.00 mm. The bridge now has a 7.50 mm nominal gauge length. Measure the real hot-package-to-graphite stack before machining. [Würth receiver drawing](https://www.we-online.com/components/products/datasheet/760308101219.pdf)
- Puck **54.4 × 35.4 × 10.5 mm**. The nominal TX coil body is Ø20.5 × 2.8 mm. The puck locates the coil above a 0.60 mm nonconductive stand. The two case skins plus this stand establish a 3.00 mm nominal housing separation between coil mounting faces. Measure the actual winding-to-winding gap once the coils, insulation, and ferrite are installed.
- The puck has a **19.6 × 16.6 × 0.80 mm** controller-board envelope with a rotated **11 × 16 mm** active component area and a side notch for the USB-C receptacle. The stepped internal relief clears the connector at the outer edges of the magnet pedestals. The printed shelf and connector notch are intended for an unpowered fit check.
- The band PCB still measures **40 × 22 × 0.80 mm**. U8 reserves the ST receiver plus its local passives. Coil solder pads moved beside U8 to keep the AC loop short. Complete the actual passive placement and verify the WLCSP escape against the assembler's stackup before treating the reserved area as confirmed.

## Electrical integration and release state

`charging-interfaces.csv` records reviewed power, programming and coil connections for schematic capture. The transmitter keeps the TN1442 bootstrap, resonant and ASK-demodulation networks, including separately routed power, analog, and digital returns at the reference join. The receiver keeps the TN1440 Rev 2 resonant, clamp, modulation and bootstrap networks. Keep the receiver temperature input separate from the battery thermistor. Configure RX output for 5 V and check its startup and power limit into the BQ25180 with the selected cell and actual band load.

The USB-C input is 5 V only, with separate CC1 and CC2 sink resistors and no higher-voltage PD request. Confirm source-current advertisement and input protection before enabling the transmitter at the reference power test point. Keep separate TX and RX service connections for ST's tool. Obtain and verify the intended wearable configuration and patch IDs, and verify current limiting, temperature behavior, shutdown and foreign-object response in the assembled puck. Do first powered charging tests off the wrist. [ST programming guide](https://community.st.com/ysqtg83639/attachments/ysqtg83639/power-management-forum/11998/1/UM3164%20STSW-WPSTUDIO%20user%20guide.pdf)

The KiCad files are placement drawings. ST's reference schematic sheets are linked above, and the custom pin/net assignments are provided as design inputs. The fully connected BHARATI schematics, routed copper, ERC/DRC, schematic-to-layout parity, and Gerber/drill exports have not been completed. The original ST Gerber archives could not be retrieved from the public download endpoints, and original evaluation-board Gerbers would require dimension and configuration checks before use in this puck. Use the supplied STLs for mechanical fit only.
