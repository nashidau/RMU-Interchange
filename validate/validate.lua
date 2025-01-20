---
-- Helper library to validate and support proessing of compendium data.
--
local validate = {}
local open = io.open
local json = assert(require[[json]])

local function readjsonfile(path)
    local file = open(path, "rb") -- r read mode and b binary mode
    if not file then return nil end
    local content = file:read "*a" -- *a or *all reads the whole file
    file:close()
    return content
end

local warningcount = 0
local function warning(...)
  warningcount = warningcount + 1
  print(...)
end
validate.warning = warning
validate.printwarnings = function ()
  print(warningcount, "Warnings")
end

-- Attempts to open and parse a file.
-- If the file ends in .json assume json.
-- If lua or ldata parse as a lua program
function validate.loadfile(path)
  if path:match".lua$" or path:match".ldata$" then
    return dofile(path)
  elseif path:match".json" then
    local raw = readjsonfile(path)
    return json.decode(raw)
  end
  return nil, "Unable to load " .. path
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
  if sep == nil then
    sep = "%s"
  end
  local t = {}
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, validate.trim(str))
  end
  return t
end


function validate.validatecreature(cr)
  local name = cr.Name;
  if not name then
    warning("Creature has no name")
  end

  if not cr.AT or cr.AT < 1 or cr.AT > 10 then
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
    elseif not cr.critresist:match("^[@#!]*$") then
      warning("Critresist should only be @#!", cr.critresist, name);
    end
  end
end

function validateculture(name, culture)
  local knowncultureskills = { animalhandling = 2, riding = 2, perception = 2, tracking = 2,
	maneuveringinarmor = 2, bodydevelopment = 2, weighttraining = 2, unarmed = 2,
	meleeweapons = 2, rangedweapons = 2, compositionperf = 4, craftingvocation = 8,
	navigation = 2, piloting = 2, survival = 2, acrobatics = 2, jumping = 2, flying = 2,
	attunement = 2,
	regionown = 5, regionneighbour = 2, religionphilosophy = 2, lores = 8,
	herbalism = 2, medicine = 2, poisonmastery = 2, climbing = 2, running = 2, swimming = 2,
	influence = 2, socialawareness = 2, trading = 2, concealment = 2, stalking = 2,
	languages = 20,
      };
  for skill, ranks in pairs(culture) do
    if not knowncultureskills[skill] then
      warning("Unknown culture skill", skill, name)
    elseif ranks > knowncultureskills[skill] then
      warning("Too many ranks", ranks, skill, "Limit", knowncultureskills[skill])
    end
  end

end

return validate

-- vim: set sw=2 sts=2 : --
