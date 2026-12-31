# BHARATI V2 wearable charging concept

The current appearance concept uses a narrow, screenless graphite housing on an adjustable charcoal woven strap. A removable sage USB-C charging pack slides along the side rails. Existing CAD and STL files are earlier fit prototypes. The redesign requires a CAD revision and hardware validation. [Redesign render](previews/bharati-graphite-design.png).

The screenless pod has a target envelope of 46 × 29 × 12 mm, excluding its 2 mm base. A 21 mm fabric strap threads through the end loops. The removable 50 × 35 mm charging sleeve slides along the side rails and seats against an end stop. The pod stays on the wrist while the sleeve is fitted. These sizes require compact electronics and a measured battery stack.

The CAD includes a hollow pod, screw-on base with sensor opening, hollow charging pack, pack cover and display-only strap. The rail geometry, cover retention and manufacturing tolerances require refinement after rendering and a fit print. The charging sleeve currently has no latch. Coil, PCB and cell mounting depend on component dimensions.

Proposed electrical path
USB-C → protected pack charger → protected pack cell → regulated inductive transmitter → receiver in the band → power-path battery charger → protected band cell and system rail.

Aligned coils under the pack floor and pod roof would allow charging to start when a charged pack is fitted. The device must report actual charging status from its charger hardware. The band should continue running from its power-path circuit during attachment and removal. An inductive receiver, matching transmitter, ferrite shielding and temperature sensing need to be selected and tested as a system.

Before on-wrist operation, validate battery protection, foreign-object detection, charge termination, skin-side temperature, coil alignment, sweat ingress and electrical insulation on a bench fixture. Charge current and cell capacities remain unspecified until the power budget and battery ratings are known. Never connect the two cells directly.

The drawings are a mechanical and electrical concept. There is no completed charging circuit, waterproof rating, battery-life measurement or verified electronics fit yet. The earlier Raman experiment remains a removable bench optical head.
