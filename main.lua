-- Move Descriptions
--
-- START on the battle move menu, or on page 2 of a Pokemon's status
-- screen, describes the move.
--
-- Descriptions are generated from the engine's own move records -- type,
-- power, accuracy, PP and effect id -- rather than shipped as a table of
-- prose. That way the text can never drift from what the move actually
-- does in this engine, every move is covered including anything a mod
-- adds, and nothing is transcribed from another source.

local EFFECTS = {
  NO_ADDITIONAL_EFFECT = nil,

  -- side effects
  BURN_SIDE_EFFECT1 = "May burn the target.",
  BURN_SIDE_EFFECT2 = "Often burns the target.",
  FREEZE_SIDE_EFFECT1 = "May freeze the target.",
  PARALYZE_SIDE_EFFECT1 = "May paralyze the target.",
  PARALYZE_SIDE_EFFECT2 = "Often paralyzes the target.",
  POISON_SIDE_EFFECT1 = "May poison the target.",
  POISON_SIDE_EFFECT2 = "Often poisons the target.",
  CONFUSION_SIDE_EFFECT = "May confuse the target.",
  FLINCH_SIDE_EFFECT1 = "May make the target flinch.",
  FLINCH_SIDE_EFFECT2 = "Often makes the target flinch.",
  ATTACK_DOWN_SIDE_EFFECT = "May cut the target's ATTACK.",
  DEFENSE_DOWN_SIDE_EFFECT = "May cut the target's DEFENSE.",
  SPEED_DOWN_SIDE_EFFECT = "May cut the target's SPEED.",
  SPECIAL_DOWN_SIDE_EFFECT = "May cut the target's SPECIAL.",
  TWINEEDLE_EFFECT = "Strikes twice. May poison.",

  -- status moves
  SLEEP_EFFECT = "Puts the target to sleep.",
  POISON_EFFECT = "Poisons the target.",
  PARALYZE_EFFECT = "Paralyzes the target.",
  CONFUSION_EFFECT = "Confuses the target.",
  LEECH_SEED_EFFECT = "Drains HP from the target each turn.",
  DISABLE_EFFECT = "Blocks one of the target's moves.",

  -- stat changes
  ATTACK_UP1_EFFECT = "Raises ATTACK.",
  ATTACK_UP2_EFFECT = "Sharply raises ATTACK.",
  DEFENSE_UP1_EFFECT = "Raises DEFENSE.",
  DEFENSE_UP2_EFFECT = "Sharply raises DEFENSE.",
  SPEED_UP2_EFFECT = "Sharply raises SPEED.",
  SPECIAL_UP1_EFFECT = "Raises SPECIAL.",
  SPECIAL_UP2_EFFECT = "Sharply raises SPECIAL.",
  EVASION_UP1_EFFECT = "Raises EVASION.",
  ATTACK_DOWN1_EFFECT = "Cuts the target's ATTACK.",
  DEFENSE_DOWN1_EFFECT = "Cuts the target's DEFENSE.",
  DEFENSE_DOWN2_EFFECT = "Sharply cuts the target's DEFENSE.",
  SPEED_DOWN1_EFFECT = "Cuts the target's SPEED.",
  ACCURACY_DOWN1_EFFECT = "Cuts the target's ACCURACY.",
  FOCUS_ENERGY_EFFECT = "Raises the chance of a critical hit.",
  HAZE_EFFECT = "Clears all stat changes.",
  MIST_EFFECT = "Blocks stat-lowering moves.",
  LIGHT_SCREEN_EFFECT = "Halves SPECIAL damage taken.",
  REFLECT_EFFECT = "Halves physical damage taken.",

  -- damage shapes
  ATTACK_TWICE_EFFECT = "Strikes twice in one turn.",
  TWO_TO_FIVE_ATTACKS_EFFECT = "Strikes 2 to 5 times.",
  TRAPPING_EFFECT = "Traps the target for 2 to 5 turns.",
  DRAIN_HP_EFFECT = "Restores half the damage dealt.",
  DREAM_EATER_EFFECT = "Only hits a sleeping target. Drains HP.",
  RECOIL_EFFECT = "The user takes recoil damage.",
  JUMP_KICK_EFFECT = "The user is hurt if it misses.",
  EXPLODE_EFFECT = "The user faints.",
  HYPER_BEAM_EFFECT = "The user must recharge next turn.",
  CHARGE_EFFECT = "Charges one turn, strikes the next.",
  FLY_EFFECT = "Vanishes one turn, strikes the next.",
  THRASH_PETAL_DANCE_EFFECT = "Attacks 2 to 3 turns, then confuses the user.",
  RAGE_EFFECT = "Power grows each time the user is hit.",
  BIDE_EFFECT = "Waits, then returns double the damage taken.",
  SPECIAL_DAMAGE_EFFECT = "Deals a fixed amount of damage.",
  SUPER_FANG_EFFECT = "Halves the target's current HP.",
  OHKO_EFFECT = "Faints the target in one hit. Unreliable.",
  SWIFT_EFFECT = "Never misses.",
  PAY_DAY_EFFECT = "Scatters coins to collect after the battle.",

  -- the odd ones
  HEAL_EFFECT = "Restores half the user's max HP.",
  SUBSTITUTE_EFFECT = "Spends HP to make a decoy.",
  TRANSFORM_EFFECT = "Copies the target entirely.",
  CONVERSION_EFFECT = "Takes on the target's type.",
  MIMIC_EFFECT = "Copies one of the target's moves.",
  METRONOME_EFFECT = "Uses a random move.",
  MIRROR_MOVE_EFFECT = "Reuses the target's last move.",
  SPLASH_EFFECT = "Does nothing at all.",
  SWITCH_AND_TELEPORT_EFFECT = "Ends a wild battle. Flees.",
}

-- SPECIAL_DAMAGE_EFFECT covers several very different moves, so the
-- generic line is replaced with the actual rule where the engine keys it
-- by move id (engine/battle/core.asm SpecialDamage).
local FIXED = {
  SONICBOOM = "Always deals 20 damage.",
  DRAGON_RAGE = "Always deals 40 damage.",
  SEISMIC_TOSS = "Deals damage equal to the user's level.",
  NIGHT_SHADE = "Deals damage equal to the user's level.",
  PSYWAVE = "Damage varies with the user's level.",
}

-- The text box soft-wraps by itself, but a wrapped continuation line does
-- not wait for a press -- it scrolls past. So anything long is wrapped here
-- and laid out two lines to a page, which is what the box shows at rest.
local COLS = 18

local function pageify(text)
  local words, lines, line = {}, {}, ""
  for word in text:gmatch("%S+") do words[#words + 1] = word end
  for _, word in ipairs(words) do
    local candidate = (line == "") and word or (line .. " " .. word)
    if #candidate > COLS and line ~= "" then
      lines[#lines + 1] = line
      line = word
    else
      line = candidate
    end
  end
  if line ~= "" then lines[#lines + 1] = line end

  local pages = {}
  for i = 1, #lines, 2 do
    pages[#pages + 1] = table.concat({ lines[i], lines[i + 1] }, "\n")
  end
  return pages
end

-- PSYCHIC_TYPE is the one type id that is not its own display name: Gen 1
-- needed it disambiguated because PSYCHIC is also a move. Stripping a
-- trailing _TYPE handles it, and is a no-op for every other type.
local function typeName(id)
  if not id then return "?" end
  return (tostring(id):gsub("_TYPE$", ""))
end

local function describe(mdef)
  if not mdef then return nil end

  local lines = {}
  local head = typeName(mdef.type)
  if mdef.power and mdef.power > 0 then
    head = head .. "  PWR " .. mdef.power
  else
    head = head .. "  STATUS"
  end
  lines[#lines + 1] = head

  local second = "ACC " .. tostring(mdef.accuracy or "--")
    .. "  PP " .. tostring(mdef.pp or "--")
  lines[#lines + 1] = second

  -- Returned as pages, not one blob. The name gets a page of its own so the
  -- player confirms what they are reading before the numbers arrive, and it
  -- keeps every page to the two lines the text box shows without scrolling.
  local pages = { table.concat(lines, "\n") }
  local effect = FIXED[mdef.id or ""] or EFFECTS[mdef.effect or ""]
  if effect then
    for _, page in ipairs(pageify(effect)) do pages[#pages + 1] = page end
  end
  return pages
end

-- Duck-typed rather than matched against engine classes, so this keeps
-- working if either screen is reimplemented or replaced by another mod.
local function battleMove(state)
  if state.phase ~= "moveSelect" then return nil end
  local moves = state.player and state.player.curMoves
  if not moves then return nil end
  local slot = moves[state.moveIndex or 1]
  return slot and slot.id or nil
end

-- The learn screen's cursor runs 1..#moves over the existing moves, then
-- one past the end for CANCEL. On CANCEL the interesting move is the one
-- being offered, which is the whole point of looking.
local function learnMove(state)
  if not state.newMoveId then return nil end
  local moves = state.mon and state.mon.moves
  if not moves then return nil end
  local i = state.index or 1
  if i > #moves then return state.newMoveId end
  local slot = moves[i]
  return slot and slot.id or nil
end

-- Moves Manager (id: moves_manager) adds its own MOVES page. Its state
-- carries mode "known" (cursor on one of the four slots, self.slot) or
-- "pool" (cursor on a replacement candidate, self.poolIndex). Duck-typed
-- like the rest, so this costs nothing when that mod is absent and needs
-- no dependency declared.
local function managerMove(state)
  if not state.pool or not state.slot then return nil end
  if state.mode == "pool" then
    local row = state.pool[state.poolIndex or 1]
    return row and row.id or nil
  end
  local moves = state.mon and state.mon.moves
  local slot = moves and moves[state.slot]
  return slot and slot.id or nil
end

local function summaryMoves(state)
  if state.page ~= 2 then return nil end
  local mon = state.mon
  if not mon or not mon.moves then return nil end
  local ids = {}
  for _, mv in ipairs(mon.moves) do
    local id = (type(mv) == "table") and mv.id or mv
    if id then ids[#ids + 1] = id end
  end
  return (#ids > 0) and ids or nil
end

-- The bag's TM/HM pocket. A machine item carries def.machine.move, so the
-- selected row resolves to a move without knowing anything about which bag
-- implementation is on screen -- vanilla or Modern Bag's pocket list.
local function bagMachineMove(game, state)
  if not state then return nil end
  local items = state.items
  if not items then return nil end
  local row = items[state.index or 1]
  local id = row and row.value
  if not id then return nil end
  local def = game.data and game.data.items and game.data.items[id]
  local machine = def and def.machine
  return machine and machine.move or nil
end

-- Modern Bag binds START in the TM/HM pocket to its own search hub, and the
-- input.step hook fires a tick behind the state handlers, so the press
-- cannot be suppressed before that hub opens. It is opened and then closed
-- again here instead: by the time this sees START the hub is already on
-- top, so popping it and describing the highlighted machine turns the press
-- into a description without racing anyone for the button.
local HUB_TITLE = "TM HM SEARCH"

return function(mod)

  mod.hooks:wrap("input.step", function(next, game, dt)
    next(game, dt)

    if not (game.input and game.input:wasPressed("start")) then return end

    local state = game.stack and game.stack:top()
    if not state then return end

    if state.title == HUB_TITLE then
      game.stack:pop()
      state = game.stack:top()
      if not state then return end
    end

    local moves = game.data and game.data.moves
    if not moves then return end

    local pages = {}

    local function add(mid)
      local mdef = moves[mid]
      local body = describe(mdef)
      if not body then return end
      pages[#pages + 1] = (mdef.name or mid) .. ":"
      for _, page in ipairs(body) do pages[#pages + 1] = page end
    end

    local id = battleMove(state) or learnMove(state) or managerMove(state)
      or bagMachineMove(game, state)
    if id then
      add(id)
    else
      local ids = summaryMoves(state)
      if not ids then return end
      for _, mid in ipairs(ids) do add(mid) end
    end

    if #pages == 0 then return end
    game.stack:push(mod.ui.TextBox.new(game, table.concat(pages, "\f")))
  end)
end
