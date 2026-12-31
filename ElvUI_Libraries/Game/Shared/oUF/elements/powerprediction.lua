--[[
# Element: Power Prediction Bar

Handles the visibility and updating of power cost prediction.

## Widget

PowerPrediction - A `table` containing the sub-widgets.

## Sub-Widgets

mainBar - A `StatusBar` used to represent power cost of spells on top of the Power element.

## Notes

A default texture will be applied if the widget is a StatusBar and doesn't have a texture set.
Only the player's own spells have a known cost on 3.3.5a.
--]]

local _, ns = ...
local oUF = ns.oUF

local format = string.format

local GetSpellInfo = GetSpellInfo
local UnitCastingInfo = UnitCastingInfo
local UnitIsUnit = UnitIsUnit
local UnitPowerMax = UnitPowerMax
local UnitPowerType = UnitPowerType

local function GetSpellPowerCost(name, rank) -- UnitCastingInfo has no spell id, use the name with its rank
	local spell = (rank and rank ~= '') and format('%s(%s)', name, rank) or name
	local _, _, _, cost, _, powerType = GetSpellInfo(spell)

	return cost, powerType
end

local function Update(self, event, unit)
	if(self.unit ~= unit) then return end

	local element = self.PowerPrediction

	--[[ Callback: PowerPrediction:PreUpdate(unit)
	Called before the element has been updated.

	* self - the PowerPrediction element
	* unit - the unit for which the update has been triggered (string)
	--]]
	if(element.PreUpdate) then
		element:PreUpdate(unit)
	end

	local mainCost = 0
	local mainType = UnitPowerType(unit)
	local mainMax = UnitPowerMax(unit)
	local name, rank, _, _, startTime, endTime = UnitCastingInfo(unit)

	if(event == 'UNIT_SPELLCAST_START' and name and startTime ~= endTime) then
		if(UnitIsUnit('player', unit)) then
			local cost, powerType = GetSpellPowerCost(name, rank)
			if(cost and powerType == mainType) then
				mainCost = cost
			end
		end

		element.mainCost = mainCost
	elseif(name) then
		-- if we try to cast a spell while casting another one we need to avoid
		-- resetting the element
		mainCost = element.mainCost or 0
	else
		element.mainCost = mainCost
	end

	if(element.mainBar) then
		element.mainBar:SetMinMaxValues(0, mainMax)
		element.mainBar:SetValue(mainCost)
		element.mainBar:Show()
	end

	--[[ Callback: PowerPrediction:PostUpdate(unit, mainCost)
	Called after the element has been updated.

	* self     - the PowerPrediction element
	* unit     - the unit for which the update has been triggered (string)
	* mainCost - the main power type cost of the cast ability (number)
	--]]
	if(element.PostUpdate) then
		return element:PostUpdate(unit, mainCost)
	end
end

local function Path(self, ...)
	--[[ Override: PowerPrediction.Override(self, event, unit, ...)
	Used to completely override the internal update function.

	* self  - the parent object
	* event - the event triggering the update (string)
	* unit  - the unit accompanying the event (string)
	* ...   - the arguments accompanying the event
	--]]
	return (self.PowerPrediction.Override or Update) (self, ...)
end

local function ForceUpdate(element)
	return Path(element.__owner, 'ForceUpdate', element.__owner.unit)
end

local function Enable(self)
	local element = self.PowerPrediction
	if(element) then
		element.__owner = self
		element.ForceUpdate = ForceUpdate

		self:RegisterEvent('UNIT_SPELLCAST_START', Path)
		self:RegisterEvent('UNIT_SPELLCAST_STOP', Path)
		self:RegisterEvent('UNIT_SPELLCAST_FAILED', Path)
		self:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED', Path)

		self:RegisterEvent('UNIT_DISPLAYPOWER', Path)

		if(element.mainBar) then
			if(element.mainBar:IsObjectType('StatusBar') and not element.mainBar:GetStatusBarTexture()) then
				element.mainBar:SetStatusBarTexture([[Interface\TargetingFrame\UI-StatusBar]])
			end
		end

		return true
	end
end

local function Disable(self)
	local element = self.PowerPrediction
	if(element) then
		if(element.mainBar) then
			element.mainBar:Hide()
		end

		self:UnregisterEvent('UNIT_SPELLCAST_START', Path)
		self:UnregisterEvent('UNIT_SPELLCAST_STOP', Path)
		self:UnregisterEvent('UNIT_SPELLCAST_FAILED', Path)
		self:UnregisterEvent('UNIT_SPELLCAST_SUCCEEDED', Path)

		self:UnregisterEvent('UNIT_DISPLAYPOWER', Path)
	end
end

oUF:AddElement('PowerPrediction', Path, Enable, Disable)
