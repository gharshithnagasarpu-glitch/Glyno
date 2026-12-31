# BHARATI 15 mm band and charging case

## Mechanical order

Print one each of **band-shell.stl**, **band-base.stl**, **charging-case-body.stl**, and **charging-case-lid.stl**. Use millimetres at 100% scale. The band body is 50 × 31 × 15 mm, or 62.4 mm long with the Invella lugs. The charging case is 54.4 × 35.4 × 15.9 mm, including the skirt and lid. Graphite MJF PA12 for the band and sage finish for the charger are appearance options.

All four STL meshes passed closed-mesh and connected-solid checks. The CAD interference check found no solid overlap between the band shell and the hardware envelopes, the seated charging case and band, or the charging case and lid.

This is an unpowered fit set. Use inert dummy components. The charging body nests over the band roof with a 50.8 × 31.8 mm opening, clears the strap lugs, and locates the transmitter 5 mm along the long axis from centre, matching the receiver position. Orient both offsets toward the same end. The symmetric saddle can seat in reverse, so mark the matching ends of the bench mockup and verify alignment before energizing. The lid uses a locating lip for dry fit. The USB-C opening is provisional at 10.4 × 4.6 mm. The 1.2 mm charging deck and 1.2 mm band roof give a nominal 2.4 mm plastic stack between the coils before adhesives and air gap. No batteries are installed in the dock for this first USB-powered design.

Open casing-draft.scad and select the charger view to see the band, charger and transmitter together. The band and charger share the coil centre parameter. This is a mechanical packaging study. The receiver and transmitter are individual coil components. The controller, matching circuit, connector, strain relief, lid retention and final alignment interlock require selection and bench review before powered operation.

## Exact parts to source for fit evaluation

| Part | Exact identifier and footprint | Action |
| --- | --- | --- |
| Band battery | FPbattery / DNK 402020, 3.7 V, 120 mAh, protected with flying leads. Preliminary drawing lists 22 × 20 × 4 mm and a body-length callout of 22 ± 1 mm. | Request one sample with written confirmation of protection, maximum thickness, lead exit, temperature sensing provision and safety test documentation. CAD allows 24 × 20 × 4.4 mm plus the separate wiring and thermal allowances. |
| Receiver coil | TDK WR202020-18M8-G, Ø20 × 0.6 mm, 9.9 µH. | One unit listed by DigiKey India. The shell reserves Ø21.2 × 1.2 mm for the coil and integration. Check the actual lead form and attachment stack. |
| Transmitter coil | Würth 760308101105, Ø20.5 × 2.8 mm maximum, 3.3 µH. | One unit listed by DigiKey India. The dock guides use a Ø21.2 mm opening. The two coils are candidates for a mechanical and electrical bench evaluation. Compatibility depends on the chosen controllers and tuned link. |
| Vapour chamber | Custom 12 × 8 mm maximum outline. Start with a chamber no thicker than 0.4 mm so the full insulated stack can stay within 0.8 mm. | No single-unit stock part with a verified drawing was found for this envelope. Request one engineering sample drawing and quote from Boyd. Ask for the full sealed outline, fill stub, flatness, tolerances and thermal limits. Use an inert 12 × 8 × 0.8 mm dummy for the print fit check. |

The battery, protector, board, thermistor and spreader need an actual assembly drawing and tolerance check. The pack’s built-in short-circuit protection is one layer of protection. The electronics still need their own current limit and hardware cutoff. Evaluate coil coupling, detuning and temperature with the vapour chamber installed. Validate on the bench off-wrist before powered wear.

## Source drawings and ordering

- [DNK 402020 protected battery drawing](https://www.fpbattery.com/wp-content/uploads/2024/05/fpbattery-402020-3.7V-120mAh-Lithium-Polymer-Battery-Specification.pdf)
- [TDK receiver at DigiKey India](https://www.digikey.in/en/products/detail/tdk/WR202020-18M8-G/8019503)
- [Würth transmitter drawing](https://www.we-online.com/components/products/datasheet/760308101105.pdf) and [DigiKey India listing](https://www.digikey.in/en/products/detail/w%C3%BCrth-elektronik/760308101105/5725358)
- [Boyd ultra-thin vapour chamber capability](https://www.boydcorp.com/thermal/two-phase-cooling/vapor-chamber-assemblies/ultra-thin-vapor-chambers.html)
