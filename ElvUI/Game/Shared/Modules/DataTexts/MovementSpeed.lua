local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local strjoin = strjoin

local GetUnitSpeed = GetUnitSpeed

local BASE_MOVEMENT_SPEED = 7

local displayString, db = ''

local function OnEvent(self)
	local speed = GetUnitSpeed('player')
	if speed == self.movementSpeed then return end
	self.movementSpeed = speed

	local percent = speed / BASE_MOVEMENT_SPEED * 100
	if db.NoLabel then
		self.text:SetFormattedText(displayString, percent)
	else
		self.text:SetFormattedText(displayString, db.Label ~= '' and db.Label or L["Mov. Speed"], percent)
	end
end

-- WotLK has no event for movement, so check the speed on a timer
local function OnUpdate(self, elapsed)
	self.timeSinceLastUpdate = (self.timeSinceLastUpdate or 0) + elapsed

	if self.timeSinceLastUpdate >= 0.2 then
		self.timeSinceLastUpdate = 0

		OnEvent(self)
	end
end

local function ApplySettings(self, hex)
	if not db then
		db = E.global.datatexts.settings[self.name]
	end

	self.movementSpeed = nil -- redraw with the new settings
	displayString = strjoin('', db.NoLabel and '' or '%s: ', hex, '%.'..db.decimalLength..'f%%|r')
end

DT:RegisterDatatext('MovementSpeed', L["Enhancements"], nil, OnEvent, OnUpdate, nil, nil, nil, L["Movement Speed"], nil, ApplySettings)