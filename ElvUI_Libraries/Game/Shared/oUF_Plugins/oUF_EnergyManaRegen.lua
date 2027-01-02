local _, ns = ...
local oUF = oUF or ns.oUF
assert(oUF, 'oUF_EnergyManaRegen was unable to locate oUF install')

local GetSpellInfo = GetSpellInfo
local GetTime = GetTime
local UnitPowerType = UnitPowerType

-- 3.3.5a: energy and mana refill smoothly, so there are no ticks to show. Only the five second rule is left.
local MANA = 0
local Mp5Delay = 5

local function onUpdate(element, elapsed)
	element.timeLeft = element.timeLeft - elapsed

	if element.timeLeft <= 0 or UnitPowerType('player') ~= MANA then
		element:Hide()
	else
		element:SetValue(element.timeLeft)
	end
end

local function OnUnitSpellcastSucceeded(self, _, unit, spell, rank)
	if unit ~= 'player' or not spell then return end

	local _, _, _, cost, _, powerType = GetSpellInfo(spell, rank)
	if not cost or cost <= 0 or powerType ~= MANA or UnitPowerType('player') ~= MANA then return end

	-- Spending mana starts the five second rule
	local element = self.EnergyManaRegen
	element.timeLeft = Mp5Delay
	element:SetMinMaxValues(0, Mp5Delay)
	element:SetValue(Mp5Delay)
	element:Show()
end

local function Update(self)
	local element = self.EnergyManaRegen
	if element and not element.timeLeft then
		element:Hide()
	end
end

local function Enable(self, unit)
	local element = self.EnergyManaRegen
	if element and unit == 'player' then
		element.__owner = self
		element.timeLeft = nil
		element:SetScript('OnUpdate', onUpdate)
		element:Hide()

		self:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED', OnUnitSpellcastSucceeded)

		return true
	end
end

local function Disable(self)
	local element = self.EnergyManaRegen
	if element then
		self:UnregisterEvent('UNIT_SPELLCAST_SUCCEEDED', OnUnitSpellcastSucceeded)

		element:Hide()
	end
end

oUF:AddElement('EnergyManaRegen', Update, Enable, Disable)
