local tpsupport = {}

local function Fixup(obj)
  obj.skillpretty = obj.display;
  if obj.ranks == 1 then
    obj.display = "1 Rank in " .. obj.display
  else
    obj.display = string.format("%d Ranks in " .. obj.display, obj.ranks)
  end

  return obj
end


function tpsupport.Acrobatics(n) return Fixup{ display = "Acrobatics", ranks=n, skill="acrobatics" } end
function tpsupport.Acting(n) return Fixup{ display = "Acting", ranks=n, skill="acting" } end
function tpsupport.AdrenalFocus(n) return Fixup{ display = "Adrenal Focus", ranks=n, skill="adrenalfocus" } end
function tpsupport.Ambush(n) return Fixup{ display = "Ambush", ranks=n, skill="ambush" } end
function tpsupport.AnimalHandling(n) return Fixup{ display = "Animal Handling", ranks=n, skill="animalhandling" } end
function tpsupport.Attunement(n) return Fixup{ display = "Attunement", ranks=n, skill="attunement" } end
function tpsupport.BattleExpertise(n) return Fixup{ display = "Battle Expertise", ranks=n, category="battleexpertise" } end
function tpsupport.BlindFighting(n) return Fixup{ display = "Blind Fighting", ranks=n, skill="blindfighting" } end
function tpsupport.BodyDevelopment(n) return Fixup{ display = "Body Development", ranks=n, skill="bodydevelopment" } end
function tpsupport.BodyDiscipline(n) return Fixup{ display = "Body Discipline", ranks=n, category="bodydiscipline" } end
function tpsupport.Climbing(n) return Fixup{ display = "Climbing", ranks=n, skill="climbing" } end
function tpsupport.CombatExpertise(n) return Fixup{ display = "Combat Expertise", ranks=n, category="combatexpertise" } end
function tpsupport.CombatTraining(n) return Fixup{ display = "Combat Training", ranks=n, category="combattraining" } end
function tpsupport.Concealment(n) return Fixup{ display = "Concealment", ranks=n, skill="concealment" } end
function tpsupport.Contortions(n) return Fixup{ display = "Contortions", ranks=n, skill="contortions" } end
function tpsupport.Crafting(n, msg) return Fixup{ display = msg or "Crafting", ranks=n, category="crafting" } end
function tpsupport.CreatureLore(n) return Fixup{ display = "Creature Lore", ranks=n, skill="creaturelore" } end
function tpsupport.CreatureLoreArtificial(n) return Fixup{ display = "Creature Lore: Artificial", ranks=n, skill="creatureloreartificial" } end
function tpsupport.CreatureLoreDemon(n) return Fixup{ display = "Creature Lore: Demon", ranks=n, skill="creatureloredemon" } end
function tpsupport.CreatureLoreDragon(n) return Fixup{ display = "Creature Lore: Dragon", ranks=n, skill="creatureloredragon" } end
function tpsupport.CreatureLoreElemental(n) return Fixup{ display = "Creature Lore: Elemental", ranks=n, skill="creatureloreelemental" } end
function tpsupport.CreatureLoreUndead(n) return Fixup{ display = "Creature Lore: Undead", ranks=n, skill="creatureloreundead" } end
function tpsupport.CreatureLoreFaerie(n) return Fixup{ display = "Creature Lore: Faerie", ranks=n, skill="creaturelorefaerie" } end
function tpsupport.Culinary(n) return Fixup{ display = "Culinary", ranks=n, skill="culinary" } end
function tpsupport.Delving(n) return Fixup{ display = "Delving", ranks=n, category="delving" } end
function tpsupport.DirectedSpells(n) return Fixup{ display = "Directed Spells", ranks=n, skill="directedspells" } end
function tpsupport.Environmental(n) return Fixup{ display = "Environmental", ranks =n, category="environmental" } end
function tpsupport.Fortitude(n) return Fixup{ display = "Fortitude", ranks=n, skill="fortitude" } end
function tpsupport.Gymnastic(n) return Fixup{ display = "Gymnastic", ranks=n, category="gymnastic" } end
function tpsupport.Grace(n) return Fixup{ display = "Grace", ranks=n, skill="grace" } end
function tpsupport.Healing(n) return Fixup{ display = "Healing", ranks=n, skill="healing" } end
function tpsupport.Herbalism(n) return Fixup{ display = "Herbalism", ranks=n, skill="herbalism" } end
function tpsupport.HistoricLore(n) return Fixup{ display = "Historic Lore", ranks=n, skill="historiclore" } end
function tpsupport.Influence(n) return Fixup{ display = "Influence", ranks=n, skill="influence" } end
function tpsupport.InfluenceCharm(n) return Fixup{ display = "Influence: Charm",
	ranks=n, skill="influence", specialisation = "charm" } end
function tpsupport.InfluenceDuping(n) return Fixup{ display = "Influence: Duping",
	ranks=n, skill="influence", specialisation = "duping" } end
function tpsupport.InfluenceIntimidation(n) return Fixup{ display = "Influence: Duping",
	ranks=n, skill="influence", specialisation = "intimidation" } end
function tpsupport.Jumping(n) return Fixup{ display = "Jumping", ranks=n, skill="jumping" } end
function tpsupport.Leadership(n) return Fixup{ display = "Leadership", ranks=n, skill="leadership" } end
function tpsupport.Lore(n) return Fixup{ display = "Lore", ranks=n, category="lore" } end
function tpsupport.MagicalRitual(n) return Fixup{ display = "Magical Ritual", ranks=n, skill="magicalritual" } end
function tpsupport.MagicalRitualAlteration(n) return Fixup{ display = "Magical Ritual: Alteration", ranks=n, skill="magicalritualalteration" } end
function tpsupport.MagicalRitualCreation(n) return Fixup{ display = "Magical Ritual: Creation", ranks=n, skill="magicalritualcreation" } end
function tpsupport.MagicalRitualDefensive(n) return Fixup{ display = "Magical Ritual: Defensive", ranks=n, skill="magicalritualdefensive" } end
function tpsupport.MagicalRitualDestruction(n) return Fixup{ display = "Magical Ritual: Destruction", ranks=n, skill="magicalritualdestruction" } end
function tpsupport.MagicalRitualElemental(n) return Fixup{ display = "Magical Ritual: Elemental", ranks=n, skill="magicalritualelemental" } end
function tpsupport.MagicalRitualHealing(n) return Fixup{ display = "Magical Ritual: Healing", ranks=n, skill="magicalritualhealing" } end
function tpsupport.MagicalRitualInformational(n) return Fixup{ display = "Magical Ritual: Informational", ranks=n, skill="magicalritualinformational" } end
function tpsupport.MagicalRitualSummoning(n) return Fixup{ display = "Magical Ritual: Summoning", ranks=n, skill="magicalritualsummoing" } end
function tpsupport.MaterialsLore(n) return Fixup{ display = "Materials Lore", ranks=n, skill="materialslore" } end
function tpsupport.MaterialsLoreStone(n) return Fixup{ display = "Materials Lore", ranks=n, skill="materialslore", specialisation= "Stone"  } end
function tpsupport.ManeuveringInArmor(n) return Fixup{ display = "ManeuveringInArmour", ranks=n, skill="maneuveringinarmor" } end
function tpsupport.Medicine(n) return Fixup{ display = "Medicine", ranks=n, skill="medicine" } end
function tpsupport.Medical(n) return Fixup{ display = "Medical", ranks=n, category="medical" } end
function tpsupport.MeleeWeapons(n) return Fixup{ display = "Melee Weapons", ranks=n, skill="meleeweapons" } end
function tpsupport.MentalDiscipline(n) return Fixup{ display = "Mental Discipline", ranks=n, category="mentaldiscipline" } end
function tpsupport.MentalFocus(n) return Fixup{ display = "Mental Focus", ranks=n, skill="mentalfocus" } end
function tpsupport.Movement(n) return Fixup{ display = "Movement", ranks=n, category="movement" } end
function tpsupport.MountedCombat(n) return Fixup{ display = "Mounted Combat", ranks=n, skill="mountedcombat" } end
function tpsupport.Music(n) return Fixup{ display = "Music", ranks=n, skill="music" } end
function tpsupport.MusicalComposition(n) return Fixup{ display = "Musical Composition", ranks=n, skill="musicalcomposition" } end

function tpsupport.Navigation(n) return Fixup{ display = "Navigation", ranks=n, skill="navigation" } end
function tpsupport.Perception(n) return Fixup{ display = "Perception", ranks=n, skill="perception" } end
function tpsupport.PerformanceArt(n) return Fixup{ display = "Performance Art", ranks=n, category="performanceart" } end
function tpsupport.Piloting(n) return Fixup{ display = "Piloting", ranks=n, skill="piloting" } end
function tpsupport.PoisonMastery(n) return Fixup{ display = "Poison Mastery", ranks=n, skill="poisonmastery" } end
function tpsupport.PowerDevelopment(n) return Fixup{ display = "Power Development", ranks=n, skill="powerdevelopment" } end
function tpsupport.PowerManipulation(n) return Fixup{ display = "Power Manipulation", ranks=n, category="powermanipulation" } end
function tpsupport.PowerManipulationNotPowerDevelopment(n)
    local o = PowerManipulation(n)
    o.display = o.display .. " (Not Power Development)"
    o.notskill = "powerdevelopment"
    return o
end

function tpsupport.PowerProjection(n) return Fixup{ display = "Power Projection", ranks=n, skill="powerprojection" } end
function tpsupport.Protect(n) return Fixup{ display = "Protect", ranks=n, skill="protect" } end
function tpsupport.RacialLore(n) return Fixup{ display = "Racial Lore", ranks=n, skill="raciallore" } end
function tpsupport.RangedWeapon(n) return Fixup{ display = "Ranged Weapon", ranks=n, skill="rangedweapons" } end
function tpsupport.Religion(n) return Fixup{ display = "Religion/Philosphy", ranks=n, skill="religionphilosophy" } end
function tpsupport.RegionLore(n) return Fixup{ display = "Region Lore", ranks=n, skill="regionlore" } end
function tpsupport.RestrictedQuarters(n) return Fixup{ display = "Restricted Quarters", ranks=n, skill="restrictedquarters" } end
function tpsupport.ReverseStrike(n) return Fixup{ display = "Reverse Strike", ranks=n, skill="reversestrike" } end
function tpsupport.Riding(n) return Fixup{ display = "Riding", ranks=n, skill="riding" } end
function tpsupport.Runes(n) return Fixup{ display = "Runes", ranks=n, skill="runes" } end
function tpsupport.Running(n) return Fixup{ display = "Running", ranks=n, skill="running" } end
function tpsupport.Science(n) return Fixup{ display = "Science", ranks=n, category="science" } end
function tpsupport.Social(n) return Fixup{ display = "Social", ranks=n, category="social" } end
function tpsupport.SocialAwareness(n) return Fixup{ display = "Social Awareness", ranks=n, skill="socialawareness" } end
function tpsupport.SpellLore(n) return Fixup{ display = "Spell Lore", ranks=n, skill="spelllore" } end
function tpsupport.Stalking(n) return Fixup{ display = "Stalking", ranks=n, skill="stalking" } end
function tpsupport.Subduing(n) return Fixup{ display = "Subduing", ranks=n, skill="subduing" } end
function tpsupport.Subterfuge(n) return Fixup{ display = "Subterfuge", ranks=n, category="subterfuge" } end
function tpsupport.Survival(n) return Fixup{ display = "Survival", ranks=n, skill="survival" } end
function tpsupport.SurvivalUrban(n) return Fixup{ display = "Survival: Urban (C)", skill = "survival", specialisation= "Urban (C)", ranks = n } end
function tpsupport.SurvivalUnderground(n) return Fixup{ display = "Survival: Underground (U)", skill = "survival", specialisation= "Underground (U)", ranks = n } end
function tpsupport.Swimming(n) return Fixup{ display = "Swimming", ranks=n, skill="swimming" } end
--local function tpsupport.StoryTelling(n) return Fixup{ display = "Story Telling", ranks=n, skill="storytelling" } end
function tpsupport.Technical(n) return Fixup{ display = "Technical", ranks=n, category="technical" } end
function tpsupport.Trading(n) return Fixup{ display = "Trading", ranks=n, skill="trading" } end
function tpsupport.Tracking(n) return Fixup{ display = "Tracking", ranks=n, skill="tracking" } end
function tpsupport.Trickery(n) return Fixup{ display = "Trickery", ranks=n, skill="trickery" } end
function tpsupport.Transcendence(n) return Fixup{ display = "Transcendence", ranks=n, skill="transcendence" } end
function tpsupport.Unarmed(n) return Fixup{ display = "Unarmed", ranks=n, skill="unarmed" } end
function tpsupport.WeightTraining(n) return Fixup{ display = "Weight Training", ranks=n, skill="weighttraining" } end
function tpsupport.Writing(n) return Fixup{ display = "Writing", ranks=n, skill="writing" } end

-- FIXME: Technically I could squash the ranks in the alts
function tpsupport.Alternatives(ranks, alts)
  local obj = { ranks = ranks, alternatives = alts }
  if alts == 2 then
    obj.display = string.format("%d Ranks in %s or %s", ranks, alts[1].skillpretty, alts[2].skillpretty)
  else
    local strs = {}
    for i = 1, #alts - 1 do
      table.insert(strs, string.format("%s, ", alts[i].skillpretty))
    end
    table.insert(strs, string.format("or %s", alts[#alts].skillpretty));
    obj.display = string.format("%d Ranks in " .. table.concat(strs,""), ranks)
  end
  for _, alt in ipairs(alts) do
    alt.skillpretty = nil
  end

  return obj
end


function tpsupport.Trade(what) return "Trade:" .. what end
function tpsupport.Service(what) return "Service:" .. what end
function tpsupport.Administration(what) return "Administration:" .. what end

return tpsupport
