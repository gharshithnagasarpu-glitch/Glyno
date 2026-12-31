# BHARATI curved slim fit prototype

## Print order

Order one band shell, one band base, one magnetic puck body and one puck lid. Import the STLs at 100% scale in millimetres. The optional thermal-bridge-fit-gauge.stl is an inert fit piece. Print it with the rest if you want to check the guide clearance before machining a bridge. Use this set for an unpowered fit test.

The band body envelope is **50 × 31 × 14.70 mm** excluding strap lugs. At the centre it is **13.80 mm** from the curved wrist surface to the roof. The base rises 0.90 mm at the centre along the strap direction. This is a shallow first-fit contour with a CAD radius of about 348 mm. The spring-bar centreline is 0.50 mm lower to help the 20 mm strap follow the wrist. The strap retains the device and the curved underside is intended to reduce rocking. Trial fit with an unpowered print before committing tooling. The magnetic puck and flush seats carry over.

## Flush charging interface

| Detail | CAD or sample target |
| --- | --- |
| Steel keeper seats in band | Two Ø4.20 × 0.50 mm pockets. Target Ø4.00 × 0.40 mm steel keepers with 0.10 mm total bond-line allowance. The tops must stay at or below the surrounding roof surface. |
| Puck magnets | Target two Ø4.00 × 1.50 mm magnets in Ø4.20 mm inside-access wells. The floor at the magnets is 0.90 mm thick before adhesive. Check secure, captive retention of both magnets and keepers before using the puck. |
| Coil seating | Coil centres carry over from the graphite prototype. The case uses a flat seat and magnetic attraction. Verify repeatable centring, holding force, lateral slip, local heating and charging performance with the actual inserts. |

The wall below each keeper seat is 0.70 mm nominal. Confirm the printed floor is sound after cleanup and measure the depth before bonding inserts. The prior raised-pad puck body uses different magnet and locating geometry. Use the puck body from this bundle with this shell.

## Thermal stack from the PCB to the shell

Z = 0 is the plane through the ends of the wrist-side curve. The proposed hot package is centred at X = −13.5 mm and Y = −5.5 mm. Its top is assumed to be at Z = 5.00 mm. Confirm the component position and installed height before machining the bridge.

| Layer | Size or installed allowance |
| --- | --- |
| Hot component placeholder | 4 × 4 × 1.2 mm. Reserve 7 × 7 mm centred here on the top side of the main PCB for the component and bridge path. |
| Lower electrically insulating, thermally conductive pad | 0.45 mm installed thickness |
| Aluminium bridge with electrically insulating side jacket | 5 × 5 × 7.35 mm metal core at the assumed package height. Maximum jacketed width 5.4 × 5.4 mm. The printed guide opening is 6 mm. |
| Upper electrically insulating, thermally conductive pad | 0.45 mm installed thickness |
| Encapsulated graphite laminate against the inner roof | 11 × 7 × 0.07 mm Panasonic EYG-S091207 sheet with both faces and all edges insulated. Allow at most 12 × 8 × 0.25 mm for the finished laminate and roof bond. |

The nominal bridge height is the measured roof-to-package distance minus the installed thicknesses of both dielectric pads and the bonded laminate. Use the finished enclosure, PCB and materials to determine the real height. Pad compression, case tolerances and load on the package must be checked together. The guide arms locate the insulated bridge laterally. Specify mechanical capture and controlled pad preload before using a metal insert. Use a dielectric jacket on the sides and continuous dielectric pads over both metal faces. The balance of the circuit and cell should clear the bridge zone.

## Closed assembly fit

Dimensions below are CAD allowances. The 14.70 mm body assumes a 0.90 mm assembled receiver with its adhesive and insulation included. If the measured receiver stack needs the original 1.20 mm allowance, restore the 15.00 mm height. The battery clearances are carried over and the 0.30 mm reduction comes from the receiver assembly allowance.

The OpenSCAD `verify` view found no solid overlap between the modeled hardware and band, the base and shell, the band and puck, the puck and lid, or the transmitter coil and puck. Only intended planar contact surfaces appeared in the interference export. The curved seam uses the same CAD surface on both mating parts.

| Item | Nominal fit and what to measure |
| --- | --- |
| Main PCB | 40 × 22 × 0.8 mm on four supports. Top-side components have a 2.60 mm installed height allowance. The proposed ESP32-C3-MINI-1 can reach 2.55 mm before assembly, leaving 0.05 mm for solder standoff and tolerance within that allowance. Confirm with the PCB assembler and check the antenna keepout against the cell, graphite and keepers. |
| Optical sensor | Bare MAX30102 package fits below the main PCB at the window. The bare sensor face is 0.55 mm above the outside surface at the centre. Fit the window, light barrier and seal within the available stack and verify after soldering. This opening needs an optical insert before a powered wearable build. |
| Protected battery | The 24 × 20 × 4.4 mm allowance fits between Z = 7.2 and 11.6 mm. It leaves 0.80 mm above the PCB component envelope and 1.00 mm below the receiver envelope. The DNK drawing already uses the full 20 mm reserved width. Confirm the finished protected pack, its leads and strain relief, thermistor, retention and the supplier’s required cell clearance. |
| Protection hardware | The reserved 10 × 8 × 2.5 mm bay is next to the cell. The cutoff circuit, its connections and routing still need the final PCB layout. |
| Receiver coil | The Ø21.2 × 0.90 mm receiver envelope includes the TDK coil body (Ø20.5 × 0.63 mm maximum). Up to 0.27 mm remains for added materials. Check that total and route its two leads in the available space. |
| Graphite and bridge | Use the stack dimensions above. The 6 mm guide gives the 5.4 mm jacket 0.30 mm nominal clearance per side across the opening. Confirm contact at both pads with the case fully seated and verify that the board or package does not flex. |
| Charging puck | The case seats on the band, the lid seats on the puck, and the Ø20.5 × 2.8 mm transmitter envelope clears the print solids. The dimensions of the actual USB-C connector, controller PCB, coil leads and captive magnets and keepers still need checking. |

## Complete hardware inventory and release status

| Item | Placement status |
| --- | --- |
| Main PCB, BLE module, IMU, charge/power circuits, regulator, fuel gauge and protection | Board outline, height limit and separate protection envelope are checked. Component placement, antenna clearance, board retention and electrical design still need the actual assembly model. |
| MAX30102, optical window, light barrier and seal | Sensor and opening modeled. Window thickness, gasket and mounting still need actual parts. |
| Battery, PCM, thermistor and harness | Protected battery envelope checked. Exact pack, thermistor, harness route, fixation and cell supplier clearance still pending. |
| Graphite, jacketed bridge and insulating pads | Envelopes checked. Bridge length, padding force and insulation to be measured on the assembly. |
| Wrist temperature, contact-pressure sensor, button and haptics | Requirements tracked from the proposed board. Exact parts and mechanical placement are still required. |
| ECG and EDA | Experimental channels that require separately placed electrodes and skin-facing features if included. |
| Detachable charger | Puck solids and transmitter envelope checked. Connector, controller board, captive magnet retention and wiring still need assembly verification. |

The revision is ready for an unpowered fit sample. Full component fit remains open until exact PCB and component models are available.

For the first print, close the band around an inert PCB and cell mockup and check that the seam seats without force. Dry-fit the actual strap and spring bars, optical stack, protected pack and coil leads before machining the bridge to the measured gap. Verify that both leads and the cell stay free of pressure with the lid closed.

Use the graphite as a heat spreader for the outward-facing shell. Bench-test temperatures at the hot component, cell, outer shell and wrist-contact surface with the assembled puck in place. Check electrical insulation, pad contact, retention, and wireless coupling with the graphite and bridge installed before powered wear.

[Panasonic EYG-S091207 specifications](https://industrial.panasonic.com/ww/products/pt/pgs/models/EYGS091207)  
[ARCTIC TP-3 dielectric pad specifications](https://www.arctic.de/media/3c/92/75/1664269110/Spec_Sheet_TP-3_EN.pdf)  
[ESP32-C3-MINI-1 mechanical drawing](https://documentation.espressif.com/esp32-c3-mini-1_datasheet_en.pdf)  
[MAX30102 package drawing](https://www.analog.com/media/en/technical-documentation/data-sheets/max30102.pdf)  
[DNK 402020 battery drawing](https://www.fpbattery.com/wp-content/uploads/2024/05/fpbattery-402020-3.7V-120mAh-Lithium-Polymer-Battery-Specification.pdf)  
[TDK receiver drawing](https://www.y-ic.kr/datasheet/86/WR202020-18M8-G.pdf)  
[Würth transmitter drawing](https://www.we-online.com/components/products/datasheet/760308101105.pdf)  
[Henkel electrically insulating thermal pad example](https://next.henkel-adhesives.com/in/en/products/thermal-management-materials/central-pdp.html/bergquist-gap-pad-tgp-1500/112217IB.html)  
[IEC wrist-contact temperature measurement method](https://webstore.iec.ch/en/publication/62634)
