#!/usr/bin/env lua
--
-- Validate a single RMU interchange file.
--
-- Usage: rmu-validate.lua <type> <file>
--        rmu-validate.lua --help
--
-- Prints any warnings, and exits 0 if the file is clean, 1 otherwise.
--

-- Find our own directory so the validate module and its data load from
-- here, wherever we are run from.
local dir = (arg and arg[0] or ""):match("^(.*[/\\])") or "./"
package.path = dir .. "?.lua;" .. package.path

-- Loading the module self-checks its own data (attacks.json) and may print
-- warnings about it; those aren't about the file being checked, so hide them.
local validate
do
  local realprint = print
  print = function() end
  validate = require("validate")
  print = realprint
end

-- Each type: its validator, and a description for the help.
local types = {
  creature = { check = validate.validatecreature, doc = "Creature.md",
    desc = "A creature or NPC" },
  culture = { check = validate.validateculture, doc = "Culture.md",
    desc = "A culture: name, description and skill ranks" },
  profession = { check = validate.validateprofession, doc = "Profession.md",
    desc = "A profession: skill, combat and spell costs, and knacks" },
  race = { check = validate.validaterace, doc = "Race.md",
    desc = "A race: stats, RRs, health and size" },
  spelllist = { check = validate.validatespelllist, doc = "SpellList.md",
    desc = "A spell list and its spells" },
}

local function help(out)
  local names = {}
  for t in pairs(types) do table.insert(names, t) end
  table.sort(names)
  out:write([[
Usage: rmu-validate.lua <type> <file>
       rmu-validate.lua --help

Validate a single RMU interchange file. The file is JSON, or a Lua file
that returns a table. Any problems are printed as warnings.

Exits 0 if the file is clean, and 1 if there are warnings or errors.

Types:
]])
  for _, t in ipairs(names) do
    out:write(string.format("  %-12s %s (see %s)\n", t, types[t].desc, types[t].doc))
  end
end

if arg[1] == "--help" or arg[1] == "-h" then
  help(io.stdout)
  os.exit(0)
end

local kind, file = arg[1], arg[2]
if not kind or not file or arg[3] then
  help(io.stderr)
  os.exit(1)
end
kind = kind:lower()
if not types[kind] then
  io.stderr:write("Unknown type '", kind, "'\n\n")
  help(io.stderr)
  os.exit(1)
end

local ok, data, err = pcall(validate.loadfile, file)
if not ok or type(data) ~= "table" then
  io.stderr:write("Unable to read ", file, ": ", tostring(ok and err or data), "\n")
  os.exit(1)
end

local name = data.Name or file
-- Only count warnings from this file, not any raised loading the module.
local before = validate.getwarningcount()
local ran, failure = pcall(types[kind].check, name, data)
local warnings = validate.getwarningcount() - before

if not ran then
  print("", "Error", "Validation stopped:", failure)
  warnings = warnings + 1
end

if warnings == 0 then
  print(string.format("%s: %s '%s' is clean", file, kind, name))
  os.exit(0)
end
print(string.format("%s: %s '%s' has %d warning%s", file, kind, name, warnings,
    warnings == 1 and "" or "s"))
os.exit(1)
