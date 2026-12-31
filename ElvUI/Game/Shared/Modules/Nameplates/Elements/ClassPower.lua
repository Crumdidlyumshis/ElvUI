local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM

--Lua functions
local pairs = pairs
--WoW API / Variables
local CreateFrame = CreateFrame
local GetComboPoints = GetComboPoints
local GetRuneCooldown = GetRuneCooldown
local GetRuneType = GetRuneType
local GetTime = GetTime
local UnitHasVehicleUI = UnitHasVehicleUI
local MAX_COMBO_POINTS = MAX_COMBO_POINTS

local MAX_RUNES = 6
local runeMap = {1, 2, 5, 6, 3, 4} -- unholy is shown last, like on the unit frames

function NP:Update_CPoints(frame)
	if frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "FRIENDLY_NPC" then return end
	if not self.db.units.TARGET.classpower.enable then return end

	local numPoints
	if frame.isTarget and not self.db.units[frame.UnitType].nameOnly then
		numPoints = GetComboPoints("player", "target")
	end

	if numPoints and numPoints > 0 then
		frame.CPoints:Show()

		for i = 1, MAX_COMBO_POINTS do
			if i <= numPoints then
				frame.CPoints[i]:Show()
			else
				frame.CPoints[i]:Hide()
			end
		end
	else
		frame.CPoints:Hide()
	end
end

local function SetBarColor(bar, r, g, b)
	bar:SetStatusBarColor(r, g, b)
	bar.bg:SetVertexColor(r * 0.35, g * 0.35, b * 0.35)
end

function NP:Configure_ClassBar(frame, element, maxButtons)
	local db = self.db.units.TARGET.classpower
	local texture = LSM:Fetch("statusbar", self.db.statusbar)

	element:ClearAllPoints()
	element:Point("CENTER", frame, "CENTER", db.xOffset, db.yOffset)
	element:Size(db.width, db.height)

	local width = db.width / maxButtons
	for i = 1, maxButtons do
		local button = element[i]
		button:SetStatusBarTexture(texture)
		button.bg:SetTexture(texture)
		button:ClearAllPoints()

		if i == 1 then
			button:Point("LEFT", element, "LEFT", 0, 0)
			button:Size(width, db.height)
		else
			button:Point("LEFT", element[i - 1], "RIGHT", 1, 0)
			button:Size(width - 1, db.height)

			if i == maxButtons then
				button:Point("RIGHT", element)
			end
		end
	end
end

function NP:Construct_ClassBar(parent, name, maxButtons)
	local element = CreateFrame("Frame", "$parent"..name, parent)
	self:StyleFrame(element)
	element:Hide()

	for i = 1, maxButtons do
		local button = CreateFrame("StatusBar", "$parentButton"..i, element)
		button:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))
		button.bg = element:CreateTexture(nil, "BORDER")
		button.bg:SetAllPoints(button)

		element[i] = button
	end

	return element
end

function NP:Configure_CPoints(frame)
	if frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "FRIENDLY_NPC" then return end

	local db = self.db.units.TARGET.classpower
	if not db.enable then return end

	self:Configure_ClassBar(frame, frame.CPoints, MAX_COMBO_POINTS)

	for i = 1, MAX_COMBO_POINTS do
		local color = db.classColor and E.myClassColor or self.db.colors.classResources.comboPoints[i]
		SetBarColor(frame.CPoints[i], color.r, color.g, color.b)
	end
end

function NP:Construct_CPoints(parent)
	return self:Construct_ClassBar(parent, "ComboPoints", MAX_COMBO_POINTS)
end

local function Rune_UpdateColor(rune, value, duration)
	local color = NP.db.colors.classResources.DEATHKNIGHT[rune.runeType or 1]
	local mult = value and NP.db.colors.chargingRunes and ((value * duration) / 255) + .35 or 1

	SetBarColor(rune, color.r * mult, color.g * mult, color.b * mult)
end

local function Rune_OnUpdate(self)
	local value = GetTime() - self.start
	self:SetValue(value)

	if NP.db.colors.chargingRunes then
		Rune_UpdateColor(self, value, self.duration)
	end
end

function NP:Update_Rune(frame, runeID)
	local rune = frame.Runes[runeMap[runeID]]
	if not rune then return end

	rune.runeType = GetRuneType(runeID) or 1

	local start, duration, runeReady = GetRuneCooldown(runeID)
	if runeReady or not start then
		rune:SetScript("OnUpdate", nil)
		rune:SetMinMaxValues(0, 1)
		rune:SetValue(1)
		Rune_UpdateColor(rune)
	else
		rune.start, rune.duration = start, duration
		rune:SetMinMaxValues(0, duration)
		rune:SetValue(GetTime() - start)
		Rune_UpdateColor(rune, GetTime() - start, duration)
		rune:SetScript("OnUpdate", Rune_OnUpdate)
	end
end

function NP:Update_Runes(frame)
	if not frame.Runes then return end

	local isEnemy = frame.UnitType == "ENEMY_PLAYER" or frame.UnitType == "ENEMY_NPC"
	if self.db.units.TARGET.classpower.enable and isEnemy and not self.db.units[frame.UnitType].nameOnly and frame.isTarget and not UnitHasVehicleUI("player") then
		for runeID = 1, MAX_RUNES do
			self:Update_Rune(frame, runeID)
		end

		frame.Runes:Show()
	else
		frame.Runes:Hide()
	end
end

function NP:RUNE_POWER_UPDATE(_, runeID)
	for frame in pairs(NP.VisiblePlates) do
		if frame.Runes:IsShown() then
			NP:Update_Rune(frame, runeID)
		end
	end
end

function NP:UpdateRuneVisibility(_, unit)
	if unit == "player" then
		NP:ForEachVisiblePlate("Update_Runes")
	end
end

function NP:Configure_Runes(frame)
	if not frame.Runes then return end

	self:Configure_ClassBar(frame, frame.Runes, MAX_RUNES)
end

function NP:Construct_Runes(parent)
	if E.myclass ~= "DEATHKNIGHT" then return end

	return self:Construct_ClassBar(parent, "Runes", MAX_RUNES)
end
