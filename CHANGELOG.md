# Changelog

## [0.5.1] - 2026-08-11

### Fixed

- Psychic moves showed the raw type id, "PSYCHIC_TYPE", which is long enough to
  push the rest of the line out of shape. PSYCHIC_TYPE is the only type id that
  is not its own display name - Gen 1 disambiguated it because PSYCHIC is also
  a move - so a trailing _TYPE is now stripped, which is a no-op for every
  other type. Widest possible line is now 17 columns against the box's 18.

## [0.5.0] - 2026-08-11

### Added

- START on a TM or HM in the bag describes the move it teaches. Works with the
  vanilla bag and with Modern Bag's TM/HM pocket.
- Modern Bag binds START in that pocket to its own search hub. The input.step
  hook fires a tick behind the state handlers, so that press cannot be
  suppressed before the hub opens; the hub is popped again instead and replaced
  with the description. Net effect: START describes the machine, and Modern
  Bag's TM/HM search is no longer reachable from that button.
- Modern Bag's own move info screen (Y/I) is untouched and still works. It
  shows the same numbers, but renders the effect as a raw constant
  ("BURN SIDE EFFECT1") where this shows prose.

## [0.4.0] - 2026-08-11

### Added

- Works on the Moves Manager mod's MOVES page. In its "known" mode the
  cursor's slot is described; in "pool" mode, where you are choosing a
  replacement, the highlighted candidate is described - which is the move you
  cannot otherwise judge before committing to it.
- Detection is duck-typed on the state's own fields rather than on the mod's
  id, so no dependency is declared and nothing breaks if that mod is absent,
  disabled, or renamed.

## [0.3.2] - 2026-08-11

### Changed

- Colon after the move name page: `THUNDERBOLT:`.

## [0.3.1] - 2026-08-11

### Fixed

- Long effect lines scrolled past unread. The text box soft-wraps on its own,
  but a wrapped continuation line does not wait for a press. Effect text is now
  wrapped here at 18 columns and laid out two lines to a page, so every page
  waits.

## [0.3.0] - 2026-08-11

### Changed

- The move name now gets a page of its own; press A to see the numbers, and
  again for the effect. Previously the name and the two-line stat block shared
  one page, which is three lines - one more than the box shows - so it scrolled
  the third line in instead of waiting.

### Fixed

- Removed the `github` manifest field. It pointed at a repo that does not exist
  yet, which is what the launcher's red "check failed" was reporting. Add it
  back with `modkit set-github` once the repo is up.

## [0.2.0] - 2026-08-11

### Added

- START works on the move-learn screen. The cursor's move is described, and on
  the CANCEL row - one past the last move - it describes the move being
  offered, which is the one you actually need to judge.
- Fixed-damage moves name their real rule instead of the generic line:
  SONICBOOM and DRAGON_RAGE give their flat numbers, SEISMIC_TOSS and
  NIGHT_SHADE the level rule, PSYWAVE its variable one.

### Fixed

- Dropped a STRUGGLE entry that matched no effect id in the engine's table.

## [0.1.0] - 2026-08-10

### Added

- START on the battle move menu describes the highlighted move.
- START on status screen page 2 walks all four moves.
- Descriptions generated from the engine's move records plus a short line per
  effect id.
