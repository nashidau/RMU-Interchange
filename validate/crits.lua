--
-- Validation for Criticals
--
local critvalues = {
{ location = "Head", roll = "1", A =1, B =3, C =4, D =6, E =7 },
{ location = "Chest", roll = "2 - 3", A =2, B =4, C =6, D =8, E =10 },
{ location = "Abdomen", roll = "4 - 5", A =3, B =5, C =8, D =10, E =13 },
{ location = "Leg", roll = "6 - 10", A =5, B =8, C =12, D =15, E =19 },
{ location = "Arm", roll = "11 - 15", A =6, B =11, C =16, D =20, E =25 },
{ location = "Head", roll = "16 - 20", A =8, B =14, C =19, D =25, E =30 },
{ location = "Chest", roll = "21 - 25", A =11, B =17, C =23, D =30, E =36 },
{ location = "Abdomen", roll = "26 - 35", A =14, B =22, C =30, D =37, E =45 },
{ location = "Leg", roll = "36 - 45", A =18, B =27, C =36, D =45, E =54 },
{ location = "Arm", roll = "46 - 55", A =22, B =33, C =44, D =55, E =66 },
{ location = "Arm", roll = "56 - 65", A =29, B =42, C =54, D =67, E =80 },
{ location = "Abdomen", roll = "66", A =74, B =105, C =136, D =167, E =197 },
{ location = "Leg", roll = "67 - 75", A =37, B =51, C =66, D =80, E =95 },
{ location = "Chest", roll = "76 - 80", A =44, B =61, C =77, D =93, E =110 },
{ location = "Head", roll = "81 - 85", A =52, B =70, C =88, D =106, E =124 },
{ location = "Arm", roll = "86 - 90", A =67, B =89, C =110, D =132, E =154 },
{ location = "Leg", roll = "91 - 95", A =83, B =108, C =133, D =158, E =183 },
{ location = "Abdomen", roll = "96 - 97", A =99, B =128, C =156, D =184, E =212 },
{ location = "Chest", roll = "98 - 99", A =124, B =157, C =190, D =223, E =256 },
{ location = "Head", roll = "100", A =150, B =188, C =225, D =263, E =300 },--]]
}

--[[
Critical Effects				Guidelines
Effect	Points	Description		Enter Prose in Column N.
Hits	1	+ Hits		Effects listed on final crit table are given in Column O
Bleed	5	Hits/rnd		Effects not listed on final table given in Column P. These should be described in prose
Penalty	2	for every -1		Effects intended to spark prose ideas, but can be edited to better match prose instead using Columns Q - AB
Grapple	3	for every 5%		"Special" effects come in 3 increments, 10 DP, 25 DP, and 50 DP.  They could be any conceivable effect and are described in prose
Fatigue	5	for every -10		Slow Death means a non immediate death or incapacitation
Stun[-25]	5			Death means immediate death
Stun[-50]	15			Nasty Death is immediate death in some gruesome or particularly final fashion
Stun[-75]	25			The points available are maximum points, and need not all be spent in special cirumstances (see Holy and Subdual crits)
Prone	5	knocked down		Note the way penalties are entered (1 for each -1, in 5 increments) different then Fatigue (1 for each -10) and Grapple (1 for each 3)
Stagger/KB	5	Incl stagger		
Breakage	2	Breakage check		
Breakage-25	4	Breakage @ -25		Prone is just knocked down, it should often come with Stagger as well.
Breakage-50	6	Breakage @ -50		Stagger = 1 is just Stagger, Stagger > 1 is Stagger plus 5' of knockback per additional point
Breakage-75	8	Breakage @ -75		
Breakage-100	10	Breakage @ -100		
Special	10	e.g., drop something		
Special 25	25	e.g., additional crit		
Special 50	50			
Slow Death	150	Must spend equal # of pts on effects		
Death	200			
Nasty Death	250			
--]]

if not warning then
  warning = print
end

local critvalidate = {}

local points = {
  H = 1, -- hits
  B = 5, -- bleed-
  P = 2, -- penalty
  G = 3, -- grapple per 5 (handled specially)0
  F = 0.5, -- Fatigue (increments of 10 basically)
  Q = 5, -- Stun 25
  W = 15, -- Stun 50
  E = 25, -- stun 75
  Prone = 5,
  Stag = 5, -- 1 stagger is
  K = 5, -- each addidition 5 is +1
  Brk = 2, -- Breakges
  Brk25 = 4,
  Brk50 = 6,
  Brk75 = 8,
  Brk100 = 10,
  Special10 = 10, -- drop something
  Special25 = 25, -- additional crit, item discharges
  Special50 = 50, -- item gone, 
  D = 100, -- Slow death
  DD = 200, -- Death
  DDD = 250, -- Nasty/Spectacular death
  -- Every PP gained is 0.5 points back
  PP=-0.5,
};
local function validatecritpoints(target, crit, table, range, type)
  if not crit then
    print("Failed to find crit")
    return false
  end
  local total = 0
  for k,_ in pairs(crit) do
    if k == 'K disabled' then
      total = total + crit.K * 5 + 5
    elseif k == 'G' then
      local increments = crit.G / 5
      total = total + increments * 3
    elseif k == 'D' then
      if points[k] < 95 then warning("Death too easy", target, range, type) end

    elseif k == 'DD' then
      if points[k] < 195 then warning("Death too easy", target, range, type) end
    elseif k == 'DDD' then
      if points[k] < 245 then warning("Death too easy", target, range, type) end
    elseif k ~= 'description' then
      if points[k] then
	total = total + crit[k] * points[k]
      else
	warning("Unknown code", k, table, range, type)
      end
    end
  end
  if total == 0 then
    warning("No points", target, total, table, range, type)
    return false
  elseif total ~= target then
    warning("Wrong points (want, got)", target, total, table, range, type)
    return false
  end
  return true
end

-- Assumes the table is in order.
critvalidate.validate = function(tablename, crittable)
  -- Loop over our table, then compare
  for i,ref in ipairs(critvalues) do
    local crit = crittable[i]
    if not crit then
      warning("Missing rows in crit table", tablename, ref.roll, ref.location)
      return
    end
    if crit.location ~= ref.location then
      warning("Location invalid", tablename, crit.location, ref.location, ref.roll)
    end
    if crit.roll ~= ref.roll then
      warning("Crit Roll not the same", crit.roll, ref.roll, tablename, crit.location, ref.location)
    end
    for _, code in ipairs{"A","B","C","D","E"} do
      local subcrit = crit[code]
      if not subcrit.description then
	warning("Description missing", tablename, code, crit.location, ref.location, ref.roll)
      end
      if #subcrit.description < 1 then
	warning("Description empty", tablename, code, crit.location, ref.location, ref.roll)
      elseif not subcrit.description:match("[!.?]$") then
	warning("Description should end with .", tablename, code, crit.location,
	    ref.location, ref.roll, subcrit.description)
      end
      validatecritpoints(ref[code], subcrit, tablename, ref.location, code)
      if subcrit.D and subcrit.DD or subcrit.D and subcrit.DDD or subcrit.DD and subcrit.DDD then
	warning("Only one death please", tablename, code, crit.location, ref.location, ref.roll)
      end
    end
  end
end

-- Flatterns it to my old stupid crit format.
critvalidate.flatten = function(tablename, letter, crittable, sysname, book)
  local out = {}
  out.Critical = tablename
  out.lettercode = letter
  out.book = book
  out.sysname = sysname

  local critdata = {}
  out['data-critical'] = critdata

  for _, row in ipairs(crittable) do
    local outrow = {}
    outrow.row = row.roll
    outrow.location = row.location
    table.insert(critdata, outrow)
    for _, sev in ipairs{"A", "B", "C", "D", "E"} do
      local effects = {}
      for k,v in pairs(row[sev]) do
	outrow[sev .. "-" .. k] = v
	if k == "D" then table.insert(effects, string.format("Death"))
	elseif k == "H" then table.insert(effects, string.format("+%d Hits", v))
	elseif k == "B" then table.insert(effects, string.format("%d Bleed", v))
	elseif k == "P" then table.insert(effects, string.format("-%d", v))
	elseif k == "G" then table.insert(effects, string.format("Grap %d%%", v))
	elseif k == "F" then table.insert(effects, string.format("Ftg %d", v))
	elseif k == "Q" then table.insert(effects, string.format("Stun25 %d", v))
	elseif k == "W" then table.insert(effects, string.format("Stun50 %d", v))
	elseif k == "E" then table.insert(effects, string.format("Stun75 %d", v))
	elseif k == "Prone" then table.insert(effects, string.format("Prone"))
	elseif k == "Stag" then table.insert(effects, string.format("Staggered"))
	elseif k == "K" then table.insert(effects, string.format("Knockback %d'", v))
	elseif k == "Brk" then table.insert(effects, string.format("Brk"))
	elseif k == "Brk25" then table.insert(effects, string.format("Brk(-25)"))
	elseif k == "Brk50" then table.insert(effects, string.format("Brk(-50)"))
	elseif k == "Brk75" then table.insert(effects, string.format("Brk(-75)"))
	elseif k == "Brk100" then table.insert(effects, string.format("Brk(-100)"))
	elseif k == "PP" then table.insert(effects, string.format("%d PP", v))
	end
      end
      outrow[sev .. "-effect"] = table.concat(effects, ", ");
    end
  end
  return out;
end

return critvalidate;
-- vim: set sw=2 sts=2 :
