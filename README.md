# Move Descriptions

Press START while choosing a move in battle, while learning a new one, or on
page 2 of a Pokemon's status screen, and a box describes the move.

Gen 1 shipped no move descriptions at all - that arrived in Gen 2. This adds
them without touching anything else.

## What you see

```
THUNDERBOLT:
> ELECTRIC  PWR 95
  ACC 100  PP 15
> May paralyze the target.
```

The name first, then the numbers, then the effect - one press each. Every page
is two lines, which is what the box shows without scrolling.

Two-turn moves say so - "Charges one turn, strikes the next" for SOLARBEAM,
RAZOR WIND, SKY ATTACK and SKULL BASH, and "Vanishes one turn, strikes the
next" for FLY and DIG - so the power figure is not mistaken for damage you
get this turn.

On the status screen START walks all four moves in turn. On the move-learn
screen it describes whichever move the cursor is on, and on the CANCEL row it
describes the move being offered - the one you actually need to judge before
giving something up for it.

In the bag, START on a TM or HM describes the move it teaches.

If **Modern Bag** is installed, START in the TM/HM pocket normally opens its
search hub. That hub is replaced by the description, so the TM/HM search is no
longer reachable from START - Modern Bag's own move info button (Y/I) still
works and is unaffected. Disable this mod to get the search back.

If the **Moves Manager** mod is installed, START works on its MOVES page too:
the cursor's slot while browsing, and the highlighted candidate while choosing
a replacement. That is detected from the screen's own fields rather than from
the mod's id, so no dependency is declared and nothing changes when it is not
there.

## Generated, not transcribed

The text is built at runtime from the engine's own move records - `type`,
`power`, `accuracy`, `pp` and `effect`. There is no table of 165 hand-written
blurbs.

That matters for three reasons:

- The numbers can never drift from what the move actually does in this
  engine, because they *are* what the move does.
- Moves added or rebalanced by other mods get correct descriptions for free,
  with no update here.
- Nothing is copied from a wiki or from a later generation's wording, so the
  descriptions describe Gen 1 behaviour rather than the modern version of a
  move.

The one hand-written part is a short line per effect id - 68 of them, covering
everything in the engine's effect table - plus five fixed-damage moves the
engine keys by move id rather than by effect, so SONICBOOM says it deals 20
and SEISMIC_TOSS says it deals the user's level. An unrecognised effect simply shows
the stat block with no effect line, so an unknown effect degrades to less
information rather than to a wrong description.

## Install

Drop the `move_descriptions` folder in your `mods/` directory and restart.

## Notes

- Hooks `input.step` and reads the top state by duck typing rather than by
  matching engine classes, so it keeps working if either screen is
  reimplemented, and does nothing at all on screens it does not recognise.
- No ROM-derived content. Lua and text only.
