local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local strjoin = strjoin

local UnitDefense = UnitDefense

local DEFENSE = DEFENSE

local displayString = ''

local function OnEvent(self)
	local baseDefense, armorDefense = UnitDefense('player')
	self.text:SetFormattedText(displayString, DEFENSE, baseDefense + armorDefense)
end

local function ApplySettings(_, hex)
	displayString = strjoin('', '%s: ', hex, '%.f|r')
end

DT:RegisterDatatext('Defense', L["Defense"], { 'UNIT_STATS', 'UNIT_AURA', 'SKILL_LINES_CHANGED' }, OnEvent, nil, nil, nil, nil, DEFENSE, nil, ApplySettings)

