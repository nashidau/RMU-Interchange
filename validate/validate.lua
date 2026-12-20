---
-- Helper library to validate and support proessing of compendium data.
--
local validate = {}
local open = io.open
local json = assert(require[[json]])
local colors = assert(require[[ansicolors]])

-- Get our path
local path = "./"
do
  local info = debug.getinfo(1)
  path = info.source:match("@(.*)validate.lua")
end

function validate.readfile(readpath)
    local file = open(readpath, "rb") -- r read mode and b binary mode
    if not file then return nil end
    local content = file:read "*a" -- *a or *all reads the whole file
    file:close()
    return content
end

validate.exitOnWarning = false;

local warningcount = 0
local function warning(...)
  warningcount = warningcount + 1
  print("", colors("%{red}Warning"), ...)
  if validate.exitOnWarning then
    print(colors("%{red} exitOnWarning is set... exiting"));
    os.exit(1)
  end
  return false
end
validate.warning = warning
validate.printwarnings = function ()
  print(warningcount, "Warnings")
end
validate.getwarningcount = function ()
  return warningcount
end

local function valid(test, ...)
  if not test then
    return warning(...)
  end
  return true
end

local function validnumber(test, ...)
  if not test or type(test) ~= "number" then
    return warning(...)
  end
  return true
end

-- Field can be NULL or number
local function validmaybenumber(test, ...)
  if not test then return true end
  return validnumber(test, ...)
end

validate.valid = valid
validate.validnumber = validnumber


local function getDefault(field, cur, default)
  return cur[field] or default[field]
end


-- Attempts to open and parse a file.
-- If the file ends in .json assume json.
-- If lua or ldata parse as a lua program
function validate.loadfile(readpath)
  assert(readpath)
  if readpath:match".lua$" or readpath:match".ldata$" then
    return dofile(readpath)
  elseif readpath:match".json" then
    local raw = validate.readfile(readpath)
    if not raw then return nil, "Unable to open " .. readpath end
    return json.decode(raw)
  end
  return nil, "Unable to load " .. readpath
end

local attacktables = {
	["Arming Sword"] = true, ["Ball, Cold"] = true, ["Battle Axe"] = true,
	["Beak"] = true, ["Bite"] = true, ["Bola"] = true, ["Broadsword"] = true,
	["Claw"] = true, ["Club"] = true, ["Crossbow"] = true,
	["Crush"] = true, ["Dagger"] = true, ["Falchion"] = true, ["Fighting Stick"] = true,
	["Ball, Fire"] = true, ["Bolt, Fire"] = true, ["Flail"] = true, ["Grapple"] = true,
	["Horn"] = true, ["Bolt, Ice"] = true, ["Ball, Lightning"] = true,
	["Bolt, Lightning"] = true, ["Bow, Long"] = true, ["Mace"] = true, ["Ram"] = true,
	["Rapier"] = true, ["Rock"] = true, ["Scimitar"] = true, ["Shield"] = true,
	["Bolt, Shock"] = true, ["Bow, Short"] = true, ["Sling"] = true, ["Spear"] = true,
	["Stinger"] = true, ["Trample"] = true, ["Unarmed Strike"] = true,
	["Unarmed Sweeps"] = true, ["War Hammer"] = true, ["Bolt, Water"] = true,
	["Whip"] = true,
};

validate._attacks = validate.loadfile(path .. "attacks.json")
for code, attack in pairs(validate._attacks) do
  if not attack.table or not attacktables[attack.table] then
    warning("Invalide attack table", attack.table, code)
  end
  if not attack.size then warning("Missing size", code) end
  if not attack.type then warning("Missing type of attack", code) end
end

local function processdefault(title, file)
  print("## " .. title);
  local data = readjsonfile(file)
  local j = json.decode(data);
  for k, x in pairs(j) do
    if not x.content then
      warning("Missing content", title, file, k)
    end
  end
  return j
end

function validate.trim(s)
   return s:match( "^%s*(.-)%s*$" )
end

function validate.split(inputstr, sep)
  local t = {}

  local start =  1
  local mend = 1
  while mend do
    local mstart = 0
    mstart, mend = string.find(inputstr, sep, start, true)
    if mstart == 1 then
      -- Empty pattern at the front
      start = mend + 1
    elseif mstart then
      local found = inputstr:sub(start, mstart - 1)
      table.insert(t, validate.trim(found))
      start = mend + 1
    else
      -- Didn't match; end of string
      local found = inputstr:sub(start, -1)
      local trimed = validate.trim(found)
      if #trimed > 0 then
	table.insert(t, trimed);
      end
      break
    end
  end
  return t
end

local function validatesplittest()
  local t
  t = validate.split("AxB", 'x')
  assert(t[1] == 'A')
  assert(t[2] == 'B')
  t = validate.split("xxAxxBxx", "xx")
  assert(t[1] == 'A')
  assert(t[2] == 'B')
end


function validate.splitold(inputstr, sep)
  if sep == nil then
    sep = "%s"
  end
  local t = {}
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, validate.trim(str))
  end
  return t
end

function validate.checksize(creature, attack, size, sizen)
  local validsizes = {
    MI = 1, D = 2, T = 3, S = 4, M = 5, B = 6,
    L= 7, H = 8, G = 9, E = 10, I = 11, O = 12, V = 13 }
  if not validsizes[size] then warning("Unknown attack size", size, attack, creature) end
  if sizen and validsizes[size] ~= tonumber(sizen) then
    warning("Size and numeric code don't match", size, validsizes[size], sizen, attack, creature)
  end
end

-- Validate the [] bit of an attack.
--  Can be:
--    [Crit Name]
--    [Poison]
--    [Poison, Muscle]
--    [Poison, Muscle, -23]
--    --    [Poison, Muscle]

--    [Poison, Muscle]
function validate.validateattackspecial(str, name, attack)
  local knowncrits = {
    Cold = true, Impact = true, Electricity = true, Heat = true, Acid = true,
    Slash = true, Krush = true, Grapple = true, Unbalance = true,
    Puncture = true,
    Poison = true } -- Hack; just allow poison through as a critical

  -- Easy; a critical from the table
  if knowncrits[str] then
    return str
  end


  -- Scorpion hackery
  if name == "Scorpion" and str == 'poison -25' then
    str = "Poison,Paralytic,-25"
  end

  -- Poisons
  if str:match("Poi") then
    str = str:gsub("Pois%.", "Poison")
    str = str:gsub("Musc%.", "Muscle")
    str = str:gsub("Conv%.", "Conversion")
    str = str:gsub("Circul%.", "Circulation")
    str = str:gsub("Para%.", "Paralytic")
    str = str:gsub(" ", "")
    if str:match("Poison,Muscle$") then return str end
    if str:match("Poison,Muscle,-%d*") then return str end
    if str:match("Poison,%s*Conversion$") then return str end
    if str:match("Poison,%s*Conversion,-%d*") then return str end
    if str:match("Poison,%s*Nerve$") then return str end
    if str:match("Poison,Nerve,-%d*") then return str end
    if str:match("Poison,Paralytic,-%d*") then return str end
    if str:match("Poison,Circulation$") then return str end


    warning("Unknown Poison", name, attack, '>' .. str .. '<');
    return str
  end

  if str:match("Dis") then
    -- Disease
    str = str:gsub("Dis%.", "Disease")
    str = str:gsub("Boubon%.", "Bubonic")
    str = str:gsub(" ", "")

    if str:match("Disease,Septic") then return str end
    if str:match("Disease,Bubonic") then return str end

    warning("Unknown Diease", name, attack, str);
  end

  warning("Attack Special Unknown", str, name, attack)
  return str
end

function validate.validatecreature(name, cr)
  -- Older callers passed just the creature; keep that working.
  if cr == nil and type(name) == 'table' then
    name, cr = nil, name
  end
  if not cr.Name then
    warning("Creature has no name", name)
  end
  name = name or cr.Name

  valid(cr.initiative, "Missing initiaive", name)

  if not cr.AT then
    warning("AT missing", name)
  elseif type(cr.AT) == "string" then
    local body,head,arms,legs = cr.AT:match("(%d+),(%d+),(%d+),(%d+)");
    if tonumber(body) == nil or tonumber(body) < 1 or tonumber(body) > 10 then
      warning("AT Body is invalid", body, cr.AT, name)
    end
    if tonumber(head) == nil or tonumber(head) < 1 or tonumber(head) > 10 then
      warning("AT Head is invalid", head, cr.AT, name)
    end
    if tonumber(arms) == nil or tonumber(arms) < 1 or tonumber(arms) > 10 then
      warning("AT Arms is invalid", arms, cr.AT, name)
    end
    if tonumber(legs) == nil or tonumber(legs) < 1 or tonumber(legs) > 10 then
      warning("AT Legs is invalid", legs, cr.AT, name)
    end
  elseif cr.AT < 1 or cr.AT > 10 then
    warning("Invalid AT", cr.AT, name)
  end

  if not cr.DB then
    warning("missing DB", name)
  elseif type(cr.DB) ~= 'number' then
    warning("DB should be a number", type(cr.DB), cr.DB, name)
  elseif cr.DB < -100 or cr.DB > 100 then
    warning("DB seems.. large", cr.DB, name)
  end

  -- moves should all be greater than 0
  if not cr['data-move'] then
    warning("data-move missing", name)
  else
    for _, move in ipairs(cr['data-move']) do
      if not move.pace then warning("Missing pace", name) end
      if not move.bmr then warning("Missing bmr", name) end
      if not move.type then warning("Missing type", name) end
      if move.bmr then
	if type(move.bmr) ~= 'number' then
	  warning("BMR is not a number", type(move.bmr), name)
	elseif move.bmr < 0 then
	  warning("BMR needs to be a positive number", move.bmr, name)
	end
      end
    end
  end

  -- Validate attacks
  if not cr['data-attack'] then
    warning("Creature has no attacks", name);
  else
    for _, attack in ipairs(cr['data-attack']) do
      local ob, size, sizen, code = attack.attack:match(
	  "^(-?%d*)([A-Z][Ii]?)%((%d*)%)([a-z]*)")
      if not ob then
	ob, size, code = attack.attack:match("^(-?%d*)([A-Z][Ii]?)([a-z]*)")
      end
      if not ob then
	warning("Unable to match string to get OB", attack.attack, name)
      else
	local obn = tonumber(ob)
	if not obn then
	  warning("Unable to cover to number", obn, attack.attack, name)
	elseif obn < -15 then
	  warning("OB is too low", obn, attack.attack, name)
	end
      end
      validate.checksize(name, attack.attack, size, sizen)
      if not code then
	warning("Unable to match to get code", attack.attack, name)
      elseif not validate._attacks[code] then
	warning("Don't know about code", code, attack.attack, name)
      end
      for crit in attack.attack:gmatch("%[([^]]*)%]") do
	validate.validateattackspecial(crit, name, attack.attack)
      end
      local mod = attack.attack:match("≫")
    end
  end

  -- crit reduction
  if cr.critreduction then
    -- Should be a number, 0 is okay, 1-5.  Above that is wierd
    if type(cr.critreduction) ~= 'number' then
      warning("Critreduction should be a number", cr.critreduction, name)
    elseif cr.critreduction > 5 or cr.critreduction < 0 then
      warning("Crit reduction should be between 0 and 5 (or so)", cr.critreduction, name);
    end
  end

  if cr.critresist then
    if type(cr.critresist) ~= 'string' then
      warning("Critresist should be a string", cr.critresist, name);
    elseif not cr.critresist:match("^[@#!*]*$") then
      warning("Critresist should only be @#!", cr.critresist, name);
    end
  end

  if cr['data-Spelllists'] then
    for _, list in ipairs(cr['data-Spelllists']) do
      if not list.list then
	warning("No list name for spells", name)
      end
      if not list.ranks then
	warning("No ranks for spells", list.list, name)
      elseif list.ranks == 'Own lvl' then
	-- good
      elseif not tonumber(list.ranks) then
	warning("Could not convert to number", list.ranks, name, cr.Book)
      end
      if not list.scr then
	warning("No SCR for spells", list.list, name)
      end
    end
  end
end

-- Settings that change the standard rules. A culture or profession names its
-- setting with "data-setting". Each setting may raise (or lower) culture skill
-- limits, or add culture skills of its own.
local settings = {
  SMUP = {
    cultureskills = { lores = 16, craftingvocation = 10, bodydevelopment = 3 },
  },
}

-- Returns the setting table for an object, or nil if it uses the standard
-- rules. Warns on an unknown setting.
local function getsetting(obj, name)
  local setting = obj['data-setting']
  if setting == nil then return nil end
  if not settings[setting] then
    warning("Unknown setting (data-setting)", setting, name)
    return nil
  end
  return settings[setting]
end

function validate.validateculture(name, culture)
  local knowncultureskills = { animalhandling = 2, riding = 2, perception = 2, tracking = 2,
	maneuveringinarmor = 2, bodydevelopment = 2, weighttraining = 2, unarmed = 2,
	meleeweapons = 2, rangedweapons = 2, compositionperf = 4, craftingvocation = 8,
	navigation = 2, piloting = 2, survival = 2, acrobatics = 2, jumping = 2, flying = 2,
	attunement = 2,
	regionown = 5, regionneighbour = 4, religionphilosophy = 3, lores = 8,
	herbalism = 2, medicine = 2, poisonmastery = 2, meditation = 2,
	climbing = 2, running = 2, swimming = 2,
	influence = 2, socialawareness = 2, trading = 2, concealment = 2, stalking = 2,
	languages = 20,
      };
  local setting = getsetting(culture, name)
  if setting and setting.cultureskills then
    for skill, limit in pairs(setting.cultureskills) do
      knowncultureskills[skill] = limit
    end
  end
  if type(culture['data-skills']) ~= 'table' then
    warning("Culture missing skills (data-skills)", name)
  else
    for _, skillpair in ipairs(culture['data-skills']) do
      local skill = skillpair.skill
      local ranks = skillpair.ranks
      if not knowncultureskills[skill] then
	warning("Unknown culture skill", skill, name)
      elseif type(ranks) ~= 'number' then
	warning("Culture skill ranks should be a number", skill, ranks, name)
      elseif ranks > knowncultureskills[skill] then
	warning("Too many ranks", ranks, skill, "Limit", knowncultureskills[skill], name)
      end
    end
  end
  if not culture.content then
    warning("Culture does not have content", name)
  end

end

-- Validate a race, following the format in Race.md.
local racefields = { Name = true, content = true, ['data-health'] = true,
  ['data-Talents'] = true, ['Bonus DP'] = true, ['data-rrs'] = true,
  ['data-stats'] = true, ['data-size'] = true }
local racerrs = { Mentalism = true, Physical = true, Fear = true, Essence = true,
  Channeling = true }
local racestats = { Agility = true, Constitution = true, Empathy = true,
  Intuition = true, Memory = true, Presence = true, Quickness = true,
  Reasoning = true, ['Self Discipline'] = true, Strength = true }
local racesizefields = { Stride = true, ['Height (M)'] = true, ['Height (F)'] = true,
  ['Weight (M)'] = true, ['Weight (F)'] = true, Size = true, Variance = true }
local racesizes = { MI = true, D = true, T = true, S = true, M = true, B = true,
  L = true, H = true, G = true, E = true, I = true, O = true, V = true }

-- Check every key of an object is a known one, and every value a number.
local function validnumberfields(obj, known, what, name)
  for key, value in pairs(obj) do
    if not known[key] then
      warning("Unknown " .. what, key, name)
    elseif type(value) ~= 'number' then
      warning(what .. " should be a number", key, value, name)
    end
  end
end

function validate.validaterace(name, race)
  for field in pairs(race) do
    valid(racefields[field], "Unknown race field", field, name)
  end
  valid(race.Name, "Race missing Name", name)
  valid(race.content, "Race missing content", name)
  validnumber(race['Bonus DP'], "Race needs a numeric Bonus DP", name)

  local health = race['data-health']
  if type(health) ~= 'table' then
    warning("Race missing data-health", name)
  else
    validnumber(health['Base Hits'], "Race needs numeric Base Hits", name)
    local mult = health['Recovery Mult']
    valid(type(mult) == 'string' and mult:match("^%d*%.?%d+x$"),
	"Recovery Mult should be in the form Nx (eg 1x, 0.5x)", mult, name)
    validmaybenumber(health.Endurance, "Endurance should be a number", name)
  end

  if race['data-Talents'] ~= nil then
    if type(race['data-Talents']) ~= 'table' then
      warning("data-Talents should be an array", name)
    else
      for _, talent in ipairs(race['data-Talents']) do
	valid(type(talent.Talent) == 'string', "Race talent needs a Talent name", name)
      end
    end
  end

  if type(race['data-rrs']) ~= 'table' then
    warning("Race missing data-rrs", name)
  else
    validnumberfields(race['data-rrs'], racerrs, "RR", name)
  end

  if type(race['data-stats']) ~= 'table' then
    warning("Race missing data-stats", name)
  else
    validnumberfields(race['data-stats'], racestats, "stat", name)
  end

  local size = race['data-size']
  if size ~= nil then
    if type(size) ~= 'table' then
      warning("data-size should be an object", name)
    else
      for key, value in pairs(size) do
	if not racesizefields[key] then
	  warning("Unknown size field", key, name)
	elseif key == 'Size' then
	  valid(racesizes[value], "Unknown racial size", value, name)
	else
	  validnumber(value, "Size field should be a number", key, value, name)
	end
      end
    end
  end
end

-- These match the Markdown source of a description (before HTML
-- conversion). A spell reference is emphasised with _Name_ or *Name*.
-- S is a spell reference: emphasis marker, captured name, emphasis marker.
local S = "[_%*]([^_%*]+)[_%*]"

local asFormats = {
   "^%s*As " .. S .. ", except",
   "^%s*As " .. S .. ", plus",
   "%s*As " .. S .. ", including the requirement",
   "%s*As " .. S .. ", including increasing",
   "%s*As " .. S .. ", and ",
}

local asMultiFormat = {
   "%s*As " .. S .. " and " .. S,
   "%s*As " .. S .. " or " .. S,
   "%s*As " .. S .. ", " .. S .. ", or " .. S,
   "%s*As " .. S .. ",%s+" .. S .. ",%s+and%s+" .. S .. " simultaneously",
   "%s*As " .. S .. ",%s+and%s+" .. S .. " simultaneously",
   "%s*As " .. S .. ",%s+" .. S .. ",%s+" .. S .. ",%s+and%s+" .. S .. " simultaneously",
   "%s*As " .. S .. ",%s+" .. S .. ",%s+and%s+" .. S .. ", except",
}

local spelltypes = {
    F = true, E = true, U = true, I = true,
    -- Cure mind disease is Um.  Go figure
    Us = true, Um = true,
    Fm = true, Im = true,
    Ed = true, Eb = true,
    varies = true, -- Arcane Temple
}

-- So all should use the short name
local spelldurations = {
  P = true, C = true,
  ["-"] = true,
  ["1 fall"] = true, -- Landing spells
  ["1 missile"] = true, -- Deflections
  ["sleep"] = true,
  ["1 spell"] = true,
  ["1 rnd"] = true,
  ["2 rnds"] = true,
  ["3 rnds"] = true,
  ["4 rnds"] = true,
  ["5 rnds"] = true,
  ["6 rnds"] = true,
  ["10 rnds"] = true,
  ["1 rnd/lvl"] = true,
  ["1 rnd/lvl (C)"] = true,
  ["1 rnd/5 fail"] = true,
  ["1 rnd/10 fail"] = true,
  ["1 min"] = true,
  ["1 min/lvl"] = true,
  ["1 min/lvl (C)"] = true,
  ["1 min/5 fail"] = true,
  ["1 min/10 fail"] = true,
  ["10 min/lvl"] = true,
  ["10 min/lvl (C)"] = true,
  ["1 hr"] = true,
  ["4 hrs"] = true,
  ["8 hrs"] = true,
  ["1 hr/lvl"] = true,
  ["1 hr/5 fail"] = true,
  ["1 hr/10 fail"] = true,
  ["24 hrs"] = true,
  ["1 day"] = true,
  ["1 day/lvl"] = true,
  ["1 day/5 fail"] = true,
  ["1 day/10 fail"] = true,
  ["1 week/lvl"] = true,
  ["1 week/5 fail"] = true,
  ["1 week/10 fail"] = true,
  ["1 month/lvl"] = true,
  ["1 month/5 fail"] = true,
  ["1 month/10 fail"] = true,
  ["1 year"] = true,
  ["1 year/lvl"] = true,
  ["1 year/5 fail"] = true,
  ["1 year/10 fail"] = true,
  varies = true,
}

local spellranges = {
  self = true,
  touch = true,
  varies = true,
  ["2'"] = true,
  ["5'/lvl"] = true,
  ["10'"] = true,
  ["10'/lvl"] = true,
  ["20'"] = true,
  ["20'/lvl"] = true,
  ["40'"] = true,
  ["50'"] = true,
  ["100'"] = true,
  ["100'/lvl"] = true,
  ["200'"] = true,
  ["300'"] = true,
  ["500'"] = true,
  ["500'/lvl"] = true,
  ["1000'"] = true,
  ["1000'/lvl"] = true,
  ["2000'/lvl"] = true,
  ["1 mile"] = true,
  ["1 mi/lvl"] = true,
  ["3 mi"] = true,
  ["5 mi"] = true,
  ["10 mi"] = true,
  ["10 mi/lvl"] = true,
  ["20 mi"] = true,
  ["100 mi/lvl"] = true,
  unlimited = true,
  -- Bolts
  ["<5'>"] = true,
  ["<15'>"] = true,
  ["<25'>"] = true,
  ["<50'>"] = true,
  ["<75'>"] = true,
  ["<125'>"] = true,
  -- Hurling
  ["10'(<60'>)"] = true,
}

local spellaoes = {
  caster = true,
  varies = true,
  -- weird stuff
  ["1 animal"] = true,
  ["1 animal/lvl"] = true,
  ["3 animals"] = true,
  ["1 attack"] = true,
  ["2 attacks"] = true,
  ["3 attacks"] = true,
  ["5 attacks"] = true,
  ["1 corpse"] = true,
  ["1 creature"] = true,
  ["1 creature/lvl"] = true,
  ["1+ creatures"] = true,
  ["1-2 creatures"] = true,
  ["1-4 creatures"] = true,
  ["1-10 creatures"] = true,
  ["2 creatures"] = true,
  ["3 creatures"] = true,
  ["1 demon"] = true,
  ["1 directed spell"] = true,
  ["1 elemental"] = true,
  ["1 entity"] = true,
  ["1 fire"] = true,
  ["1 gallon/lvl"] = true,
  ["1 item"] = true,
  ["1 ley line"] = true,
  ["1 limb"] = true,
  ["1 missile"] = true,
  ["2 missiles"] = true,
  ["3 missiles"] = true,
  ["1 node"] = true,
  ["2 nodes"] = true,
  ["1 person"] = true,
  ["1 plant"] = true,
  ["1 point"] = true, -- sunfires and friends
  ["1 qt"] = true,
  ["1 qt/lvl"] = true,
  ["1 spell"] = true,
  ["2 spells"] = true,
  ["1 spirit"] = true, -- Half of Arcane
  ["1 object"] = true,
  ["1 weapon"]= true,
  ["spells"] = true, -- Cancel mostly
  -- targets
  ["1 target"] = true,
  ["1 target/lvl"] = true,
  ["1 target/5 lvls"] = true,
  ["1+ targets"] = true,
  ["1-3 targets"] = true,
  ["2 targets"] = true,
  ["3 targets"] = true,
  ["5 targets"] = true,
  ["10 targets"] = true,
  -- Radii
  ["6\"R"] = true,
  ["1'R/lvl"] = true,
  ["2'R/lvl"] = true,
  ["5'R"] = true,
  ["5'R/lvl"] = true,
  ["10'R"] = true,
  ["10'R/lvl"] = true,
  ["15'R/lvl"] = true,
  ["20'R"] = true,
  ["25'R"] = true,
  ["30'R"] = true,
  ["40'R"] = true,
  ["50'R"] = true,
  ["50'R/lvl"] = true,
  ["100'R"] = true,
  ["100'R/lvl"] = true,
  ["150'R"] = true,
  ["200'R"] = true,
  ["250'R"] = true,
  ["500'R"] = true,
  ["1000'R"] = true,
  ["1000'R/lvl"] = true,
  ["1 mile R"] = true,
  ["1 mi/lvl R"] = true,
  -- Weights
  ["1 lb"] = true,
  ["1 lb/lvl"] = true,
  ["5 lbs"] = true,
  ["10 lbs/lvl"] = true,
  ["20 lbs/lvl"] = true,
  ["25 lbs"] = true,
  ["50 lbs"] = true,
  ["50 lbs/lvl"] = true,
  -- Volumes
  ["1 cu'"] = true,
  ["1 cu'/lvl"] = true,
  ["2 cu'/lvl"] = true,
  ["10 cu'"] = true,
  ["100 cu'"] = true,
  ["100 cu'/lvl"] = true,
  ["1000 cu'"] = true,
  ["1000 cu'/lvl"] = true,
  ["10000 cu'"] = true,
  -- Cubes (walls)
  ["10'x10'x1\""] = true,
  ["10'x10'x(1-3)'"] = true,
  ["10'x10'x1'"] = true,
  ["10'x1'x1'/lvl"] = true,
  ["10'x10'x5'"] = true,
  ["10'x10'x10'"] = true,
  ["10'x1/lvl'x(1-3)'"] = true,
  ["20'x10'x1\""] = true,
  ["20'x10'x1'"] = true,
  ["20'x10'x3'"] = true,
  ["20'x10'x6\""] = true,
  ["20'x10'x6'"] = true,
  ["20'x10'x10'"] = true,
  ["20'x10'x(1-3)'"] = true,
  ["20'x20'x10'"] = true,
  ["20'x20'x20'"] = true,
  ["40'x10'x6'"] = true,
  ["50'x10'x1'"] = true,
  ["50'x50'x50'"] = true,
  ["100'x10'x1'"] = true,
  ["100'x10'x1\""] = true,
  ["100'x10'x6'"] = true,
  ["100'x50'x30'"] = true,
}

local spelllistSpellFields = {
  level = "number", name = "string", aoe = "string", range = "string", type = "string",
  duration = "string", description = "string", rrmod = "number", instant = "boolean",
  nopp = "boolean",
  note = "string",  fixme = "string" -- notes are just for me
}

-- True if a Markdown description ends in punctuation. Trailing
-- whitespace, emphasis markers, closing brackets and quotes are skipped
-- so that `_..._.`, `(... .)` and `“....”` all pass.
local function endsinpunctuation(description)
  local tail = description
  local prev
  repeat
    prev = tail
    tail = tail:gsub("%s+$", "")
    tail = tail:gsub("[%)%]\"'*_]$", "")
    tail = tail:gsub("\226\128\157$", "") -- ” (UTF-8)
    tail = tail:gsub("\226\128\153$", "") -- ’ (UTF-8)
  until tail == prev
  return tail:match("[%.!%?:;]$") ~= nil
end

-- Validate a spell list. Call this before descriptions are converted
-- from Markdown to HTML: the description checks expect Markdown.
function validate.validatespelllist(name, list, options)
  local foundlevels = {}
  local spellnames = {}
  options = options or {}

  if not list.ListType then warning("List missing ListType", name) end
  if not list.Realm then warning("List missing Realm", name) end
  if not list.Name then warning("List missing Name", name) end
  if not list.Subtype then warning("List missing Subtype", name) end
  -- If it's Arcane and NOT base it should have aspects
  if list.Realm == 'Arcane' and not list.ListType:find("Base") then
    valid(list['data-aspects'], "Arcane, non-base need aspects", name)
  end
  if not list['data-spell'] then
    warning("Missing actual spells on the spelllist", name)
  else
    for _, spell in ipairs(list['data-spell']) do
      for field, value in pairs(spell) do
	if not spelllistSpellFields[field] then
	  warning("Unknown spell list spell field", field, value, spell.name, name)
	elseif type(value) ~= spelllistSpellFields[field] then
	  warning("Spell list field has wrong type", field, type(value), value,
		spelllistSpellFields[field], spell.name, name)
	end
      end

      if not spell.name then
	warning("Spell list has spell with no name", name)
      elseif spellnames[spell.name] then
	warning("Duplicate spell name", spell.name, spell.level, name)
      else
	if spell.name:match("%*") then
	  warning("Spell has a * in it", spell.name, name)
	end
	spellnames[spell.name] = true
      end

      if not spell.level then
	warning("Spell missing level", spell.name, name)
      elseif type(spell.level) ~= "number" then
	warning("Spell level not number", type(spell), spell.name, name)
      elseif foundlevels[spell.level] then
	warning("Duplicate spell level", spell.level, name)
      else
	foundlevels[spell.level] = true
      end

      if not spell.aoe then
	warning("Spell missing aoe", spell.name, name)
      else
	local otheraoes = options.specialaoes or {}
	if not spellaoes[spell.aoe] and not otheraoes[spell.aoe] then
	  warning("Unknown AoE", spell.aoe, spell.name, name)
	end

      end
      if not spell.duration then
	warning("Spell missing duration", spell.name, name)
      else
	local otherd = options.specialdurations or {}
	if not spelldurations[spell.duration] and not otherd[spell.duration] then
	  warning("Unknown duration", spell.duration, spell.name, name)
	end
      end
      if not spell.range then
	warning("Spell missing range", spell.name, name)
      else
	local otherrange = options.specialranges or {}
	if not spellranges[spell.range] and not otherrange[spell.range] then
	  warning("Unknown range", spell.range, spell.name, name)
	end
      end
      if not spell.type then
	warning("Spell missing type", spell.name, name)
      else
	-- We allow "varies" for some Arcane list
	if not spelltypes[spell.type] and spell.type ~= "varies" then
	  warning("Invalid spell type", spell.type, spell.name)
	end
      end
      if not spell.description  then warning("Spell missing description", spell.name, name) end

      if spell.description then
	if spell.description:match("^%s*As") then
	  if spell.description:match("As any") then
	    -- do nothing
	  else
	    local otherspell = nil
	    for _, fmt in ipairs(asFormats) do
	      local m = spell.description:match(fmt)
	      if m then
		otherspell = m
	      end
	    end
	    if not otherspell then
	      for _, fmt in ipairs(asMultiFormat) do
		local m,n,o,p = spell.description:match(fmt)
		if m then
		  otherspell = { m, n, o, p };
		end
	      end
	    end

	    if not otherspell then
	      print(spell.description)
	      warning("Spell description 'as' not following format", spell.name, list.name or name)
	    elseif type(otherspell) == 'table' then
	      for _, sn in ipairs(otherspell) do
		if not spellnames[sn] then
		  warning("Could not find referenced spell", sn, spell.name, name)
		end
	      end
	    elseif not spellnames[otherspell] then
	      warning("Could not find referenced spell", otherspell, spell.name, name)
	    elseif otherspell == spell.name then
	      warning("Self referential spell", otherspell, spell.name, name)
	    end
	  end
	end
	if spell.description:match("RR Mod:") then
	  warning("Spell inline RR mod", spell.name, list.name or name)
	end
	if not endsinpunctuation(spell.description) then
	  warning("Spell description does not end in punctuation", spell.name, list.name or name)
	end
      end
    end
  end

  if not options.allowmissing then
    for i = 1,20 do
      if not foundlevels[i] then warning("Spell missing at level", i, name) end
    end
    if not foundlevels[25] then warning("Spell missing at level", 25, name) end
    if not foundlevels[30] then warning("Spell missing at level", 30, name) end
    if not foundlevels[35] then warning("Spell missing at level", 35, name) end
    if not foundlevels[40] then warning("Spell missing at level", 40, name) end
    if not foundlevels[50] then warning("Spell missing at level", 50, name) end
  end
end

local costs = {
  ["1/2"] = 12, ["1/3"] = 11, ["2/3"] = 10, ["2/4"] = 9,
  ["3/4"] = 8, ["3/5"] = 7, ["4/6"] = 6, ["5/7"] = 5,
  ["6/8"] = 4, ["7/10"] = 3, ["9/12"] = 2, ["12/15"] = 1,
  ["15/20"] = 0,
}

local maxcost = {
	Animal = "4/6", Awareness = "4/6", ["Battle Expertise"] = "7/10",
	["Body Discipline"] = "6/8", Brawn = "6/8", ["Combat Expertise"] = "7/10",
	Composition = "3/4", Crafting = "3/4", Delving = "7/10",
	Environmental = "4/6", Gymnastic = "4/6", Lore = "2/4",
	["Magical Expertise"] = "7/10", Medical = "4/6", ["Mental Discipline"] = "5/7",
	Movement = "4/6", ["Performance Art"] = "3/4", ["Power Manipulation"] = "9/12",
	Science = "5/7", Social = "3/4", Subterfuge = "6/8",
	Technical = "5/7", Vocation = "3/4",
	Spellcasting = "7/10", ["Combat Training"] = "7/10",
};
--[[
"Combat Training" = "1      6/8",
"Combat Training" = "2   7/10",
"Combat Training" = "3   12/15",
"Combat Training" = "4   15/20",
"Spellcasting - Base/Open" = "7/10",
"Spellcasting - Ritual Magic" = "9/12",
"Spellcasting - Closed" = "15/20",
"Spellcasting - Arcane" = "15/20",
"Spellcasting - Restricted" = "15/20",
--]]
local function getAptitudeCost(cost)
  if not costs[cost] then
    error("Unknown development cost: " .. tostring(cost), 2)
  end
  return costs[cost]
end
local function getMaxAptitudeCost(category)
  if not maxcost[category] then
    error("Unknown skill category: " .. tostring(category), 2)
  end
  return getAptitudeCost(maxcost[category])
end

function validate.validateprofession(name, prof)
  if not prof then warning("Need to pass profession object") end
  getsetting(prof, name)
  if not prof.content then warning("Profession missing content", name) end
  if not prof['data-skillCost'] then warning("Profession missing skill costs (skillCost)", name) end
  if not prof['data-knacks'] then warning("Profession missing knacks", name) end
  if not prof['data-CombatTraining'] then warning("Profession missing Combat Training costs", name) end
  if not prof['data-Spellcasting'] then warning("Profession missing spell costs (Spellcasting)", name) end
  if prof.BaseLists ~= nil and type(prof.BaseLists) ~= "string" then
    warning("Profession BaseLists should be the name of the base lists", name, prof.BaseLists)
  end
  if prof.BaseListCount ~= nil and type(prof.BaseListCount) ~= "number" then
    warning("Profession BaseListCount should be a number", name, prof.BaseListCount)
  end
  if not (prof['data-skillCost'] and prof['data-CombatTraining'] and prof['data-Spellcasting']) then
    -- Can't check costs without all the cost tables.
    return
  end
  do
    local spent = 0;
    local aptitudespent = 0
    local catsseen = {}
    local catcount = 0;
    local cnames = {}
    for n in pairs(prof['data-skillCost']) do table.insert(cnames, n) end
    table.sort(cnames)
    local aptitudes = {}
    for _, cat in pairs(cnames) do
      local cost = prof['data-skillCost'][cat]
      if catsseen[cat] then
	warning("Duplicate cost")
      end
      catsseen[cat] = true
      catcount = catcount + 1
      local aptitudecost = getAptitudeCost(cost);
      local maxaptitude = getMaxAptitudeCost(cat)
      table.insert(aptitudes, string.format("%3d %s %s  (%d Apt/%d Max %s)",
	    aptitudecost - maxaptitude, cost, cat, aptitudecost, maxaptitude, maxcost[cat]))
      aptitudespent = aptitudespent + (aptitudecost - maxaptitude)
      if aptitudecost < maxaptitude then
        warning("Development cost of skill is too high", name, aptitudecost, cat, maxaptitude,
	    maxcost[cat])
      end
      spent = spent + aptitudecost
    end
    valid(catcount == 23, "Profession should have 23 skill categories; got", catcount, name)

    do
      local apcost = getAptitudeCost(prof["data-Spellcasting"].Open);
      local maxapcost = getMaxAptitudeCost("Spellcasting")
      if apcost < maxapcost then
        warning("Development cost of skill is too high", "Spellcasting", apcost, maxapcost)
      end
      table.insert(aptitudes, string.format("%3d %s %s  (%d Apt/%d Max %s)",
	    apcost - maxapcost, prof['data-Spellcasting'].Open, "Spellcasting", apcost, maxapcost,
	    maxcost['Spellcasting']))
      aptitudespent  = aptitudespent + (apcost - maxapcost) * 3;
      spent = spent + apcost * 3;
    end

    -- We allow professions (semis) to spend a single aptitude to buy down
    --  Base.  So if Base is cheaper then open, get that aptitude count
    do
      local basecost = getAptitudeCost(prof["data-Spellcasting"].Base);
      local opencost = getAptitudeCost(prof["data-Spellcasting"].Open);
      if basecost > opencost then
	table.insert(aptitudes, string.format("Cheaper base/open: %d/%d %s vs %s",
	    basecost, opencost, prof["data-Spellcasting"].Base,
	    prof["data-Spellcasting"].Open));
	aptitudespent = aptitudespent + (basecost - opencost)
	spent = spent + (basecost - opencost)
      elseif opencost < basecost then
	warning("Open should be more than base")
      end
    end

    -- Use 2 to capture the Fighters over purchase
    do
      local apcost = getAptitudeCost(prof["data-CombatTraining"]["Combat Training 2"])
      local maxapcost = getMaxAptitudeCost("Combat Training")
      if apcost < maxapcost then
        warning("Development cost of skill is too high", "Combat Training", apcost, maxapcost)
      end
      table.insert(aptitudes, string.format("%3d %s %s  (%d Apt/%d Max %s)",
	    apcost - maxapcost, prof['data-CombatTraining']['Combat Training 2'], "Combat Training",
	    apcost, maxapcost, maxcost['Combat Training']))
      aptitudespent  = aptitudespent + (apcost - maxapcost) * 3;
      spent = spent + apcost * 3;
    end
    if prof.Name == "Archmage" then
      -- SuperHybrid
      spent = spent + 10
      aptitudespent = aptitudespent + 10
      table.insert(aptitudes, string.format("%3d Hybrid Triple Realm Penalty", 10))
    elseif prof.Realm:find('/')  then
      -- Hybrid
      spent = spent + 5
      aptitudespent = aptitudespent + 5
      table.insert(aptitudes, string.format("%3d Hybrid Realm Penalty", 5))
    end
    if prof.BaseListCount then
      local count = math.ceil(prof.BaseListCount / 3)
      -- Two aptitude is 3 lists
      spent = spent + count * 2;
      aptitudespent = aptitudespent + count * 2
      table.insert(aptitudes, string.format("%3d Base Lists cost", count * 2))
    elseif prof.Realm ~= "None" then
      -- Caster in general (6 base lists)
      spent = spent + 4
      aptitudespent = aptitudespent + 4
      table.insert(aptitudes, string.format("%3d Base Lists cost", 4))
    end

    if aptitudespent ~= 75 or spent ~= 219 then
      warning("Profession costs should be 219 total or 75 Apt", spent, aptitudespent, name)
      print(table.concat(aptitudes, "\n"));
      print(string.format("%d/75 aptitudes", aptitudespent))
    end
  end
  -- Check each Combat Training and Spellcasting cost is a known cost, and
  -- no cheaper than the minimum allowed for it.
  local function checkcost(group, field, minimum)
    local cost = prof[group][field]
    if not costs[cost] then
      return warning("Unknown or missing cost", group, field, cost, name)
    end
    return valid(costs[cost] >= costs[minimum], "Cost is cheaper than the minimum",
	group, field, cost, "minimum", minimum, name)
  end
  checkcost("data-CombatTraining", "Combat Training 1", "6/8")
  checkcost("data-CombatTraining", "Combat Training 2", "7/10")
  checkcost("data-CombatTraining", "Combat Training 3", "12/15")
  checkcost("data-CombatTraining", "Combat Training 4", "15/20")

  local spells = prof["data-Spellcasting"]
  checkcost("data-Spellcasting", "Base", "7/10")
  checkcost("data-Spellcasting", "Open", "9/12")
  checkcost("data-Spellcasting", "Closed", "15/20")
  checkcost("data-Spellcasting", "Arcane", "15/20")
  checkcost("data-Spellcasting", "Restricted", "15/20")
  checkcost("data-Spellcasting", "Magical Ritual", "9/12")
  -- So Limited is 1 higher, unless Closed is already 15/20
  if checkcost("data-Spellcasting", "Limited", "15/20") and costs[spells.Closed] then
    valid(costs[spells.Limited] == costs[spells.Closed] - 1 or spells.Limited == "15/20",
	"Limited should be one step cheaper than Closed (or 15/20)",
	spells.Limited, spells.Closed, name)
  end

  local knacks = #prof['data-knacks'];
  if knacks ~= 15 then
    warning("Profession needs 15 knacks; got", knacks, name)
  end


end


-- Returns cost, maxtiers, pertier (if not equal to cost)
-- Formats:  "X"  "X + X / Tier",  "X / Y" (two tiers of those costs"
function validate.parseTalentCost(cost)
  local base, tiercost, second;
  if type(cost) == 'number' then return cost, 1, nil end
  base = cost:match("^(-?%d+)$")
  if base then
    return tonumber(base), 1, nil
  end
  base = cost:match("^(-?%d+)%s*/%s*Tier$")
  if base then
    return tonumber(base), 10, nil
  end
  base, tiercost = cost:match("^(-?%d+)%s*%+%s*(-?%d*)%s*/%s*Tier")
  if base then
    return tonumber(base), 10, tonumber(tiercost)
  end
  -- "A / B / C / ..." : one entry per tier, with the same step between each
  local values = {}
  for part in (cost .. "/"):gmatch("([^/]*)/") do
    local n = tonumber(validate.trim(part))
    if not n then return nil, nil, nil end
    table.insert(values, n)
  end
  if #values >= 2 then
    local step = values[2] - values[1]
    for i = 3, #values do
      if values[i] - values[i - 1] ~= step then
        warning("Talent cost tiers do not have an even step", cost)
        return nil, nil, nil
      end
    end
    return values[1], #values, step
  end
  return nil, nil, nil
end

function validate.validatetalent(name, talent)
  valid(talent.group, "Talent needs group", name)
  valid(talent.content, "Talent needs content", name)
  if valid(talent.Cost or talent.cost, "Talent needs numeric cost", name) then
    local c, mt, tc = validate.parseTalentCost(talent.Cost or talent.cost)
    if c == nil then
      warning("Talent cost unable to match ", name, talent.Cost)
    end
    talent.Cost = c -- kill the old one
    talent.cost = nil
    if not talent.Tiers then
      talent.Tiers = mt
    end
    talent['Cost per Tier'] = tc
  end
  -- Flaws don't have categories
  valid(talent.Cost < 0 or talent.talentcategory, "Talent needs talentcategory", name)
  validnumber(talent.Tiers, "Talent needs tiers", name)
  validmaybenumber(talent["Cost per Tier"], "Talent needs tiers", name)
end


local tpreqfields = { alternatives = true, skill = true,  notskill = true, category = true, specialisation = true, display = true, ranks = true }
local tpfields = { name = true, content = true, requires = true, grants = true,
      talentprereq = true, bonus = true }

function validate.validatetp(name, tp)
  for field, _ in pairs(tp) do
    valid(tpfields[field], "Invalid field in TP", field, name)
  end
  valid(tp.name, "TP needs name", name)
  valid(tp.content, "TP needs content", name)
  valid(tp.requires, "TP needs requires", name)
  valid(tp.grants, "TP needs grants", name)
  valid(tp.talentprereq, "TP needs prerequisites", name)
  valid(tp.bonus, "TP needs bonus", name)

  if tp.requires then
    local ranks = 0
    for _, req in ipairs(tp.requires) do
      -- Check all fields are valid
      for field, _ in pairs(req) do
	valid(tpreqfields[field], "Invalid field in TP requires", field, name)
      end

      valid(req.ranks, "Missing ranks", name)
      if req.ranks then
	ranks = ranks + req.ranks
      end
      if req.alternatives then
	for _, alt in ipairs(req.alternatives) do
	  for field, _ in pairs(alt) do
	    valid(tpreqfields[field], "Invalid field in TP requires altenrative", field, name)
	  end
	  valid(alt.skill or alt.category, "Skill not set in alternative", name)
	end
      else -- no alts
	valid(req.display, "display not set", name)
	valid(req.skill or req.category, "Skill not set", name)
      end
    end
    valid(ranks == 8, "Required Ranks should be 8", ranks, name)
  end
end


local shieldTypeShort = { N = "Normal", W = "Wall", F = "Full", T = "Target", none = "None" };

-- Returns an three arguments:
--  AT
--  DB
--  Defenses
-- Defenses is an array of possible defense types
--  [ { name : "Name of Defense", dbmod : N, action: [auto, free, concentration, full] }, ... ]
-- The DB mod should be added to the base DB.
-- Assuming input format:     "AT/DB": "7/31 [21/100]  (none)",
-- The field may have \nñ or ñ in the middle - this gives DB for different movement
-- modes.
-- Shield should be "none", "Target", "Normal", "Wall" "Full"
function validate.parseATDB(str, creature, movelist, skillslist)
  -- Get at, base db and shield.  Running Ranks is verification only
  local at, db, rranks, rbonus, shield = str:match("(-?%d*)/(-?%d*)%s*%[(-?%d*)/(-?%d*)%].*%((.*)%)")
  at = tonumber(at);
  db = tonumber(db)
  rranks = tonumber(rranks)
  rbonus = tonumber(rbonus)

  -- Loop through the skills and build an index
  local skills = {}
  for _, skill in ipairs(skillslist) do
    skills[skill.skill] = skill
  end

  if skills.Running and not skills.Flying and not skills.Swimming and not skills.Climbing then
    if skills.Running.ranks ~= rranks then
      warning("Running ranks doesn't match defense", skills.Running.ranks, rranks, str,
	  creature)
    end

    if skills.Running.bonus ~= rbonus then
      warning("Running bonus doesn't match defense", skills.Running.bonus, rbonus, creature)
    end
  end

  -- Used as bool and value, if non-zero has a shield
  local shieldbonus = 0
  local shieldranks = 0
  local shieldfull = 0
  local shieldtype = 'none'
  if not shield or shield == 'none' then
    shieldbonus = 0
  else
    local stype, sbonus, sranks, sfull = shield:match("([NWFT])(%d*)(+%d*)/(+%d*)")
    shieldbonus = tonumber(sbonus) or 0
    shieldranks = tonumber(sranks) or 0
    shieldfull = tonumber(sfull) or 0
    shieldtype = shieldTypeShort[stype]
  end

  local defenses = {}

  -- Loop through the movements and generate defenses for each
  for _, move in ipairs(movelist) do
    -- Remove anything after the comma
    local type = move.type:gsub(",.*", "")

    if type == "Walking" or type == "Walk" or type == "Shade Speed" then
      local ranks = skills.Running.ranks;
      local bonus = skills.Running.bonus;
      table.insert(defenses, {name="Passive Dodge", dbmod = ranks, action="auto"} )
      table.insert(defenses, {name="Partial Dodge", dbmod = math.floor(bonus/2), action="concentration"} )
      table.insert(defenses, {name="Full Dodge", dbmod = bonus, action="full"} )
      if shieldbonus > 0 then
	-- Shield gives us passive block, partial block, fullblock
	table.insert(defenses, {name=string.format("Passive Block (%s)", shieldtype),
				dbmod = shieldbonus, action = "auto"});
	table.insert(defenses, {name=string.format("Partial Block (%s)", shieldtype),
				dbmod = shieldbonus + shieldranks, action = "concentration"});
	table.insert(defenses, {name=string.format("Full Block (%s)", shieldtype),
				dbmod = shieldbonus + shieldfull, action = "full"});
      end
    elseif type == "Wings" then
      if not skills.Flying then
	warning("Flys, but no skill", creature, move.type)
      else
	local ranks = skills.Flying.ranks;
	local bonus = skills.Flying.bonus;
	table.insert(defenses, {name="Passive Dodge (Flying)", dbmod = ranks, action="auto"} )
	table.insert(defenses, {name="Partial Dodge (Flying)", dbmod = math.floor(bonus/2), action="concentration"} )
	table.insert(defenses, {name="Full Dodge (Flying)", dbmod = bonus, action="full"} )
      end
    elseif type == "Burrowing" then
      -- Cover; but no defenses - should all have another move
    elseif type == "Climbing" then
      if not skills.Climbing then
	warning("Climbs, but no skill", creature, move.type)
      else
	local ranks = skills.Climbing.ranks;
	local bonus = skills.Climbing.bonus;
	table.insert(defenses, {name="Passive Dodge (Climb)", dbmod = ranks, action="auto"} )
	table.insert(defenses, {name="Partial Dodge (Climb)", dbmod = math.floor(bonus/2), action="concentration"} )
	table.insert(defenses, {name="Full Dodge (Climb)", dbmod = bonus, action="full"} )
      end
    elseif type == "Leaping" then
      -- No special defenses
    elseif type == "Swimming" then
      if not skills.Swimming then
	warning("Swims, but no skill", creature, move.type)
      else
	local ranks = skills.Swimming.ranks;
	local bonus = skills.Swimming.bonus;
	table.insert(defenses, {name="Passive Dodge (Swim)", dbmod = ranks, action="auto"} )
	table.insert(defenses, {name="Partial Dodge (Swim)", dbmod = math.floor(bonus/2), action="concentration"} )
	table.insert(defenses, {name="Full Dodge (Swim)", dbmod = bonus, action="full"} )
      end
    elseif type == "Rooted" then
      -- No defenses.
      if shieldbonus > 0 then warning("Shield Rooted"); end
    else
      warning("Unknown Move", type, move.type, creature)
    end
  end

  return at, db, defenses;
end

-- Returns true is the second is higher than the first
local function higherdmg(first, second)
  local fdmg, fcrit = first:match("(%d+)([A-Z][A-Z])")
  if not fdmg then
    fdmg = first:match("(%d+)")
  end

  local sdmg, scrit = second:match("(%d+)([A-Z][A-Z])")
  if not sdmg then
    sdmg = second:match("(%d+)")
  end
  fdmg = tonumber(fdmg)
  sdmg = tonumber(sdmg)
  if sdmg > fdmg then
    return true
  end

  -- We are done
  if not scrit and not fcrit then
    return false
  end

  -- Second had a crit, but not the first
  if scrit and not fcrit then
    return true
  end

  -- FIXME Comapre crits

  return false
end

function validate.attacktable(table, name)
  valid(table.sysname, "Attack table needs a sysname", name)
  valid(table.weapon, "Attack table needs a Weapon", name)
  valid(table.max, "Attack table needs a max", name)
  valid(table.min, "Attack table needs a min", name)
  if not table['data-attack'] then
    warning("Attack table needs data-attack period", name)
    return
  end

  if not table.max or not table.min then
    warning("Unable to validate attack table", name)
    return
  end

  local max = table.max
  local lastdmg = {
    AT1 = "999EK", AT2 = "999EK", AT3 = "999EK", AT4 = "999EK", AT5 = "999EK",
    AT6 = "999EK", AT7 = "999EK", AT8 = "999EK", AT9 = "999EK", AT10 = "999EK",
  }

  -- rows should be in the range of highest to lowest from max to min. 
  -- Each should be 3 rows
  for _, row in ipairs(table['data-attack']) do
    local range = string.format("%d-%d", max - 2, max)
    max = max - 3
    if not row.range then
      warning("Attaack table row range mising for", range, name)
    elseif row.range ~= range then
      warning("Attaack table row range unexpected for", row.range, range, name)
    end

    -- Check all 10 ATs
    for i = 1, 10 do
      local at = string.format("AT%d", i)
      if not row[at] then
	warning("Row missing AT", row.range, at, name)
      elseif higherdmg(lastdmg[at], row[at]) then
	warning("Higher damage for at", at, range, row[at], lastdmg[at])
      end
      lastdmg[at] = row[at]
    end
  end

end

local itemfields = {
  magicitemtype = true, Type = true, Subtype = true, content = true,
  Cost = true, level = true, Time = true,
  ['Attacks Blocked'] = true, ['DB Bonus'] = true,
  ['data-effects'] = true,
  Strength = true, Weight = true,
  AT = true, ["Enc%"] = true, ["Maneuver Penalty"] = true, ["Perception Penalty"] = true, ["Ranged Penalty"] = true,
  -- Weapons
  ["Attack Table"] = true, Length = true, OB = true, RI = true,
  Size = true, material = true, Fumble = true,
  Difficulty = true,
};

local shieldsubtypes = {
  Wall = { ['Attacks Blocked'] = 4, ['DB Bonus'] = 30 },
  Full =  { ['Attacks Blocked'] = 3, ['DB Bonus'] = 25 },
  Normal = { ['Attacks Blocked'] = 2, ['DB Bonus'] = 20 },
  Target = { ['Attacks Blocked'] = 1, ['DB Bonus'] = 15 },
};
local helmetinfo = {
  {  x = "y", },
  { ["Enc%"] = 1, Strength = 30, ["Maneuver Penalty"] =   0, ["Perception Penalty"] =  -3, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 1, Strength = 30, ["Maneuver Penalty"] =   0, ["Perception Penalty"] =  -5, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 2, Strength = 35, ["Maneuver Penalty"] =  -3, ["Perception Penalty"] =  -7, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 2, Strength = 40, ["Maneuver Penalty"] =  -5, ["Perception Penalty"] =  -9, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 2, Strength = 45, ["Maneuver Penalty"] =  -6, ["Perception Penalty"] = -10, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 3, Strength = 50, ["Maneuver Penalty"] =  -7, ["Perception Penalty"] = -12, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 3, Strength = 55, ["Maneuver Penalty"] =  -8, ["Perception Penalty"] = -12, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 3, Strength = 70, ["Maneuver Penalty"] =  -9, ["Perception Penalty"] = -15, ["Ranged Penalty"] = 0 },
  { ["Enc%"] = 3, Strength = 75, ["Maneuver Penalty"] = -10, ["Perception Penalty"] = -15, ["Ranged Penalty"] = 0 },
}

local armorsubtypes = { Full = 1, Torso = 1, Helmet = 1, Greaves = 1, Vambraces = 1 };
local armormaterials = { cloth = true, leather = true, metal = true, bone = true };
function validate.validatearmor(name, data)
  if not data.Type then
    warning("Armor has no type", name, "data/armor.json");
  elseif data.Type ~= 'Armor' and data.Type ~= 'Shield' then
    warning("Armor must be a Armor of shield", name, data.Type);
    return
  end
  if not data.Subtype then
    warning("Armor has no Subtype", name)
    return
  end
  if data.Type == 'Shield' then
    if not shieldsubtypes[data.Subtype] then
      warning("Unknown shuield Subtype", data.Subtype, name)
      return
    end
    local sinfo = shieldsubtypes[data.Subtype]
    data['Attacks Blocked'] = data['Attacks Blocked'] or sinfo['Attacks Blocked'];
    data['DB Bonus'] = data['DB Bonus'] or sinfo['DB Bonus'];
  elseif data.Type == 'Armor' then
    if not armorsubtypes[data.Subtype] then warning("Unknown armor subtype", data.Subtype, name) end
    if not data.AT then
      warning("Armor missing AT", name)
      return
    end
    local defaults = nil
    if data.Subtype == 'Helmet' then
      defaults = helmetinfo[data.AT]
    end
    if defaults then
      data["Enc%"] = getDefault("Enc%", data, defaults)
      data["Maneuver Penalty"] = getDefault("Maneuver Penalty", data, defaults)
      data["Ranged Penalty"] = getDefault("Ranged Penalty", data, defaults)
      data["Perception Penalty"] = getDefault("Perception Penalty", data, defaults)
    end
    if not data.material then
      warning("material missing on", name)
    elseif not armormaterials[data.material] then
      warning("Unknown material", data.material, name)
    end
    if not data["Enc%"] then warning("Enc% missing on", name) end
    if not data["Maneuver Penalty"] then warning("Maneuver Penalty missing on", name) end
    if not data["Ranged Penalty"] then warning("Ranged Penalty missing on", name) end
    if not data["Perception Penalty"] then warning("Perception Penalty missing on", name) end
  end
end



--- Check no unknown fields (likely typos)
local function validatefields(name, data, fielddb)
  for k, _ in pairs(data) do
    if not fielddb[k] then
      warning("Unknown field", k, "in", name)
    end
  end
end

-- FIXME: Need to validate item.Type
-- Weapon, Armor, Clothes
function validate.magicitem(name, item)
  validatefields(name, item, itemfields)
  if not item.Type then
    warning("Missing item Type", name)
    return
  end
  if item.Type == 'Weapon' then
    validate.validateweapon(name, item)
  elseif item.Type == 'Armor' then
    validate.validatearmor(name, item)
  end

end

local weaponrequiredfields = {
  Cost = true, Weight = true, Strength = true, Fumble = true, Subtype = true,
  ["Attack Table"] = true, material = true,
}
function validate.validateweapon(item, data)
  if data.Subtype and data.Subtype == 'Ammunition' then
    return;
  end
  -- Check the required fields
  for key in pairs(weaponrequiredfields) do
    if not data[key] then
      warning("Missing required field", item, key)
    end
  end
end



function validate.sanitisename(name)
  -- Remove '/'
  name = name:gsub("/", "")

  -- Remove any type field
  name = name:gsub("%(.*%)", "")

  -- Make all lower
  name = name:lower();

  -- by by spaces
  name = name:gsub(" ", "")

  -- comma
  name = name:gsub(",", "")

  return name
end

validatesplittest()


return validate

-- vim: set sw=2 sts=2 : --
