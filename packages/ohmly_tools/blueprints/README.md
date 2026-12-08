# Chapter blueprints

A blueprint is the generator's input for one chapter: the scenes it uses
(where the DB, the ceiling run, the switch height and the free spots for
lamps, junction boxes and switches are, in metres) and one recipe per level
(title, brief, fittings with their names and allowed spots, what each lamp
does: follow a switch, stay on, stay off, and which wires are given).

```
cd packages/ohmly_tools
dart run ohmly_tools generate blueprints/c02.json ../../app/assets/levels
dart run ohmly_tools generate blueprints/c02.json /tmp/drafts --only c02_l05 --candidates 5 --seed 3
```

For each recipe the generator picks spots (seeded, so the same seed always
gives the same drafts), writes the Walk · Test cases, solves par, loops the
solution along the run (loop-in), sets the given wires (`none`, `neutral`
or `fault`), tries lane layouts until the solution lays with no crossing,
and runs the same checks as `validate`. The best passing draft is written
as `<id>.json`; the others are listed.

What a person still does, every level: write the story (title, brief,
plain names) in the recipe, look at the room (previews), check it teaches
the chapter and follows `docs/wiring-standards.md`, then add it to
`app/assets/levels/index.json`.

A test checks that each chapter 2 level file is exactly the generator's
best draft, so change those levels here and regenerate, not by hand.

Only SP switches can be generated so far; two-way, intermediate, fan and
socket rooms need toggles, walks and more fitting kinds in `CaseBuilder`.
