local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local strjoin = strjoin

local GetCombatRatingBonus = GetCombatRatingBonus
local CR_HIT_SPELL = CR_HIT_SPELL

local displayString, db = ''

local function OnEvent(self)
	local spellHit = GetCombatRatingBonus(CR_HIT_SPELL) or 0

	if db.NoLabel then
		self.text:SetFormattedText(displayString, spellHit)
	else
		self.text:SetFormattedText(displayString, db.Label ~= '' and db.Label or L["Spell Hit"]..': ', spellHit)
	end
end

local function ApplySettings(self, hex)
	if not db then
		db = E.global.datatexts.settings[self.name]
	end

	displayString = strjoin('', db.NoLabel and '' or '%s', hex, '%.'..db.decimalLength..'f%%|r')
end

DT:RegisterDatatext('Spell Hit', L["Enhancements"], { 'UNIT_STATS', 'UNIT_AURA' }, OnEvent, nil, nil, nil, nil, L["Spell Hit"], nil, ApplySettings)
