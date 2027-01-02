local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local min = min
local format = format
local strjoin = strjoin
local GetCritChance = GetCritChance
local GetRangedCritChance = GetRangedCritChance
local GetSpellCritChance = GetSpellCritChance
local GetCombatRating = GetCombatRating
local GetCombatRatingBonus = GetCombatRatingBonus
local CRIT_ABBR = CRIT_ABBR

local MELEE_CRIT_CHANCE = MELEE_CRIT_CHANCE
local CR_CRIT_MELEE_TOOLTIP = CR_CRIT_MELEE_TOOLTIP
local CR_CRIT_MELEE = CR_CRIT_MELEE
local CR_CRIT_RANGED = CR_CRIT_RANGED
local CR_CRIT_SPELL = CR_CRIT_SPELL
local MAX_SPELL_SCHOOLS = MAX_SPELL_SCHOOLS or 7

local displayString, db = ''
local critChance, ratingIndex = 0, CR_CRIT_MELEE

local function OnEnter()
	DT.tooltip:ClearLines()
	DT.tooltip:AddLine(format('%s: %.2f%%', MELEE_CRIT_CHANCE, critChance))
	DT.tooltip:AddLine(' ')
	DT.tooltip:AddLine(format(CR_CRIT_MELEE_TOOLTIP, GetCombatRating(ratingIndex), GetCombatRatingBonus(ratingIndex)))

	DT.tooltip:Show()
end

local function OnEvent(self)
	local critMelee, critRanged = GetCritChance(), GetRangedCritChance()

	local minimum = GetSpellCritChance(2) -- start at holy to skip physical damage
	for i = 3, MAX_SPELL_SCHOOLS do
		minimum = min(minimum, GetSpellCritChance(i))
	end

	if minimum > critRanged and minimum > critMelee then
		ratingIndex, critChance = CR_CRIT_SPELL, minimum
	elseif critRanged > critMelee then
		ratingIndex, critChance = CR_CRIT_RANGED, critRanged
	else
		ratingIndex, critChance = CR_CRIT_MELEE, critMelee
	end

	if db.NoLabel then
		self.text:SetFormattedText(displayString, critChance)
	else
		self.text:SetFormattedText(displayString, db.Label ~= '' and db.Label or CRIT_ABBR..': ', critChance)
	end
end

local function ApplySettings(self, hex)
	if not db then
		db = E.global.datatexts.settings[self.name]
	end

	displayString = strjoin('', db.NoLabel and '' or '%s', hex, '%.'..db.decimalLength..'f%%|r')

	OnEvent(self)
end

DT:RegisterDatatext('Crit', L["Enhancements"], { 'UNIT_STATS', 'UNIT_AURA', 'PLAYER_DAMAGE_DONE_MODS'}, OnEvent, nil, nil, OnEnter, nil, MELEE_CRIT_CHANCE, nil, ApplySettings)
