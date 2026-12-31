# BHARATI 15 mm magnetic charging prototype

For a mechanical order, print one each of band-shell.stl, band-base.stl, puck-body.stl and puck-lid.stl. Use millimetres and 100% scale. The optional vapour-chamber-fit-gauge.stl is a 12 × 8 × 0.8 mm inert gauge for the entire thermal stack. It can also be checked with a flat plastic shim cut to size. See PRINT-NOTES.md for dimensions and fit steps.

The two magnetic locating pads project 1.6 mm above the 15 mm central band body. The magnet-assisted puck lifts straight off. It is USB powered and has two locating recesses, an internal transmitter coil seat and a separate lid. Select charger in the OpenSCAD view setting to see it seated on the band with the lid raised.

| Part | Exact candidate and fit | Ordering status |
| --- | --- | --- |
| Band battery | FPbattery / DNK 402020, 3.7 V, 120 mAh with PCM and flying leads. Drawing sized 22 × 20 × 4 mm nominal. CAD reserves 24 × 20 × 4.4 mm. | Request one sample. Confirm the maximum protected pack dimensions, wire exit, charge and discharge ratings, and safety documentation for that exact sample. |
| Band receiver | TDK WR202020-18M8-G, Ø20 × 0.6 mm body. CAD reserves Ø21.2 × 1.2 mm for the coil assembly. | DigiKey India lists single-unit orders. Confirm tail routing and the finished adhesive and insulation stack. |
| Puck transmitter | Würth Elektronik 760308101105, Ø20.5 × 2.8 mm maximum per vendor drawing. Puck guides have a nominal Ø21.2 mm opening. | DigiKey India lists single-unit orders. The coils are dimensional candidates. Controller selection, tuning, heating and foreign-object detection still require bench work. |
| Vapour chamber | 12 × 8 × 0.8 mm maximum for the assembled thermal stack. Request a sealed chamber up to 0.4 mm thick, including its seam and fill stub, with space left for insulation and adhesive. | No verified stock part or one-unit availability at this size. Ask Boyd to confirm manufacturability and quote one engineering sample with a drawing and flatness tolerances. |

Robu lists a WLY402020 in India. Its public listing does not give enough information to verify it as a substitute for the protected DNK assembly. Obtain the exact PCM and maximum finished dimensions before using any substitute.

The physical prototype needs dry fit, mechanical retention, electrical protection and thermal validation. Use inert parts for the print order and keep first powered tests off the wrist. The puck’s magnets and keepers must be captive. Evaluate their effect on coupling and metal heating with the thermal stack installed.

## Source drawings and suppliers

- [FPbattery DNK 402020 protected battery](https://www.fpbattery.com/product/3-7v-120mah-402020-lipo-battery/) and [battery drawing](https://www.fpbattery.com/wp-content/uploads/2024/05/fpbattery-402020-3.7V-120mAh-Lithium-Polymer-Battery-Specification.pdf)
- [TDK receiver, DigiKey India](https://www.digikey.in/en/products/detail/tdk/WR202020-18M8-G/8019503)
- [Würth transmitter drawing](https://www.we-online.com/components/products/datasheet/760308101105.pdf) and [DigiKey India listing](https://www.digikey.in/en/products/detail/w%C3%BCrth-elektronik/760308101105/5725358)
- [Boyd ultra-thin vapour chambers](https://www.boydcorp.com/thermal/two-phase-cooling/vapor-chamber-assemblies/ultra-thin-vapor-chambers.html) and [quote request](https://www.boydcorp.com/contact-us.html)
- [Robu WLY402020 listing](https://robu.in/product/wly402020-120mah-3-7v-single-cell-rechargeable-lipo-battery/)
