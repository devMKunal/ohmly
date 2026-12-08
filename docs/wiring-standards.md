# Wiring rules and the standards behind them

Every electrical rule the game checks, teaches or draws must trace to a
wiring standard. India first (IS 732, *Code of practice for electrical
wiring installations*), then IEC 60364 / BS 7671 where IS 732 is silent.
A rule with no source is not added; it is raised with Dev as a question.

Status: **primary** = read in the standard itself; **secondary** = from
guides or textbooks quoting it; **to verify** = needs the BIS text.

| Rule in the game | Where in code | Source | Status |
|---|---|---|---|
| A single-pole switch must be in the phase (line) conductor; a switch on the neutral leaves the holder live when off. Fails on `switchOnPhase: fail` levels, warns otherwise. | `SwitchOnNeutral`, `ScenarioRunner` | IS 732 (switch control in phase conductor); BS 7671 Reg. 132.14.1 / 643.6 polarity: single-pole devices in the line conductor only | secondary, clause to verify |
| Phase joined straight to neutral trips the MCB; the case fails. | `CircuitSimulator` (`mcbTripped`), `WalkRunner` | IS 732 overcurrent protection; IS/IEC 60898-1 MCBs | secondary |
| On a short the MCB trips at once (instantaneous, magnetic release), every lamp goes dark and the lever drops to OFF; nothing flows until it is reset. The lamp is bypassed, so it does not blow. | `ShortPath`, `MomentTracer`, `McbLever`, `SceneLightPainter` | IS/IEC 60898-1 (instantaneous tripping; trip-free mechanism, handle rests at OFF after a trip); IEC 60364-4-43 cl. 434 (short-circuit protection) | secondary, clauses to verify in the BIS text |
| MCB handle up = ON, down = OFF. | `McbLever` | IEC 60447 actuating principles (upward movement = ON); "I"/"O" marking on IS/IEC 60898-1 devices | secondary, to verify |
| Walk · Test walk: the walker flips the walk's switches in order; each flip of a two-way switch must change the lamp (same rule as the toggle cases), and the walk must reach every case's switch positions. | `WalkRunner`, `LevelChecker` | IS 732 two-way switching, as the toggle row below | to verify |
| Lamp L and N swapped: warning only, never fails. B22 bayonet holders have no polarity. | `LampPolaritySwapped` | BS 7671 Reg. 643.6 (polarity check names Edison screw centre contacts, not bayonet); IS 1258 (bayonet lampholders) | secondary, to verify for IS 732 |
| Two-way (staircase) switching: every flip at either switch must toggle the lamp. | `ToggleCheck` | IS 732 two-way switching; standard staircase circuit in IS / NCERT texts | to verify |
| Wire colours on screen: phase red, neutral black, earth green; unpowered grey. | `WirePaint`, `wireRoles`, design tokens | IS 732 fixed-wiring colours (red/yellow/blue phases, black neutral, green earth). IEC 60445 uses brown/blue/green-yellow; sources disagree on whether IS 732:2019 moved to IEC colours | **to verify** (decide before chapters with earth) |
| A wire is neutral only if it is joined to the supply N through wires; colour follows the conductor's function, not the screw it lands on. | `wireRoles` | IS 732 / IEC 60445: colour identifies the conductor's function | secondary |
| Intermediate (three-place) switching: an intermediate switch between two 2-way switches; every flip at any of the three must toggle the lamp. The corridor walk visits all 8 switch positions. | `FittingKinds.intermediate`, `ToggleCheck`, `WalkRunner`, level `c07_l01` | IS 732 multi-way switching (intermediate switches); IEC 60669-1 (intermediate switch defined); Wireman trade practical D (design doc) | to verify |
| Godown (tunnel) wiring: an SP switch at the door lights bay 1; each 2-way switch at the end of a bay puts out the bay behind and lights the next; walking back reverses it. | Scenarios in level `c08_l01`, `WalkRunner` | Standard godown / tunnel wiring circuit in Wireman and Electrician (DGT) practicals and Indian wiring texts; switches in the phase as the SP-switch row above | secondary, to verify |
| Close-up symbol of the intermediate switch: two straight links, with the crossed pair a flip makes drawn faint. | `FittingSymbolPainter` | IS 2032 / IEC 60617 graphical symbols (switch contacts) | to verify against the symbol sheet |
| Chapter 1 rooms have no switch: the MCB in the DB is the room's control, and a lamp lights only when its loop from DB P through the lamp back to DB N is complete. Home lamps are wired in parallel, each across P and N, so each one is bright; a lamp left off the loop stays dark. | `CircuitSimulator`, levels `c01_l01` to `c01_l08` (cases expect `bright`) | Physics (closed circuit, Ohm's law). Parallel connection of lighting points across the supply: standard domestic practice in Wireman / Electrician (DGT) practicals | n/a (physics); practice secondary |
| A lamp that is off while phase still reaches its holder, in a room with no switch: warns "holder still live, its way back to neutral is open". Warning only, never fails. | `LiveHolderOpenCircuit`, `CircuitSimulator`, `RoomView` | Same hazard the switch-in-phase row guards against (no live holder when the lamp is off): IS 732 switch control in phase; BS 7671 Reg. 643.6. No clause names the open neutral on its own | secondary, to verify |
| Junction box: every screw on a junction (connector in a ceiling or junction box) is one conductor; joints are made only at fitting terminals or in an accessible box, never in the run. | `FittingKinds.junction`, levels `c01_l04` to `c01_l06`, `c01_l08` | IS 732 (joints only in accessible boxes with connectors); BS 7671 Reg. 526.3 (every connection accessible for inspection) | secondary, clauses to verify |
| Close-up symbol of the junction: conductors meeting at a dot. | `FittingSymbolPainter` | IS 2032 / IEC 60617 (junction of conductors) | to verify against the symbol sheet |
| Pass screen circuit diagram symbols: lamp = circle with a cross, one-way switch = open make contact, two-way switch = change-over contact, intermediate = two straight links with the crossed pair faint, joined conductors = a dot; P and N labelled at the supply, phase red solid, neutral black dashed (as on the wall). | `SchematicBuilder`, `CircuitDiagramPainter` | IS 2032 / IEC 60617 graphical symbols (lamp S00965, make contact S00227, change-over contact S00230, junction of conductors S00016) | to verify against the symbol sheet |
| The diagram draws every switch in its rest position (state 0), not where the walk left it. | `SchematicBuilder` | IEC 61082-1 (circuit diagrams show devices in their rest / de-energised position) | secondary, clause to verify |
| Conductors that join meet at a dot; the diagram never draws two conductors crossing (no plain cross, which IEC 60617 reads as not joined). | `SchematicBuilder` (tree layout, test `expectNoCrossings`) | IEC 60617 (S00016 junction; crossing without a dot = no connection); design decision "dot = joined" (Dec 4) | secondary |
| Two equal lamps in series are dim (V² brightness). | `CircuitSimulator` | Physics (Ohm's law), not a wiring code | n/a |
| Lit wires glow and pulse from the phase side: only wires that carry current, split over parallel paths by Kirchhoff's current law; a dead-end wire on a live net does not glow; nothing flows after an MCB trip. | `CurrentFlow`, `WirePaint` | Physics (Kirchhoff / Ohm), not a wiring code | n/a |
| Switch rocker drawn pressed at the top when off (as in the design) and at the bottom when on (common Indian practice: press down for on). | `RockerPainter`, `FlipButtonPainter` | No clause found (IS 3854 / IS 732 not checked for an on-position rule) | **Dev's decision** (5 Dec 2026, "keep it"); no standard found |
| Short path flashes and a spark shows where the short closed. | `ShortFlash` | Physics (an arc where the fault closes), not a wiring code | n/a |

## Adding or changing a rule

1. Find the clause (IS 732 first). Quote it, with edition and clause
   number, in the PR description and in a code comment on the rule.
2. Add a row here with its status. "to verify" rows are fine for a
   draft, but must be primary before the closed test (Mon 11 Jan 2027).
3. If standards disagree or are silent, ask Dev; do not pick silently.
