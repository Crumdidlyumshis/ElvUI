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
	if not self.db.units.TARGET.comboPoints.enable then return end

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

function NP:Configure_CPoints(frame)
	if frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "FRIENDLY_NPC" then return end
	local db = self.db.units.TARGET.comboPoints
	if not db.enable then return end

	local comboBar = frame.CPoints
	local healthShown = self:IsHealthShown(frame)

	comboBar:ClearAllPoints()
	if healthShown then
		comboBar:Point("CENTER", frame.Health, "BOTTOM", db.xOffset, db.yOffset)
	else
		comboBar:Point("CENTER", frame, "TOP", db.xOffset, db.yOffset)
	end

	for i = 1, MAX_COMBO_POINTS do
		local comboPoint = comboBar[i]
		comboPoint.backdrop:SetTexture(LSM:Fetch("statusbar", self.db.statusbar))
		local color = self.db.colors.comboPoints[i]
		comboPoint.backdrop:SetVertexColor(color.r, color.g, color.b)

		comboPoint:Width(db.width)

		comboPoint:ClearAllPoints()
		if i == 1 then
			comboPoint:SetPoint("TOPLEFT")
			comboPoint:SetPoint("BOTTOMLEFT")
		else
			comboPoint:SetPoint("TOPLEFT", comboBar[i - 1], "TOPRIGHT", db.spacing, 0)
			comboPoint:SetPoint("BOTTOMLEFT", comboBar[i - 1], "BOTTOMRIGHT")
		end
	end

	comboBar:Size((db.width * MAX_COMBO_POINTS) + (db.spacing * (MAX_COMBO_POINTS - 1)), db.height)
end

function NP:Construct_CPoints(parent)
	local comboBar = CreateFrame("Frame", "$parentComboPoints", parent)
	comboBar:Hide()

	for i = 1, MAX_COMBO_POINTS do
		comboBar[i] = CreateFrame("Frame", "$parentComboPoint"..i, comboBar)
		self:StyleFrame(comboBar[i])
	end

	return comboBar
end

local function Rune_OnUpdate(self)
	self:SetValue(GetTime() - self.start)
end

function NP:Update_Rune(frame, runeID)
	local rune = frame.Runes[runeMap[runeID]]
	if not rune then return end

	local color = self.db.colors.runes[GetRuneType(runeID) or 1]
	rune:SetStatusBarColor(color.r, color.g, color.b)

	local start, duration, runeReady = GetRuneCooldown(runeID)
	if runeReady or not start then
		rune:SetScript("OnUpdate", nil)
		rune:SetMinMaxValues(0, 1)
		rune:SetValue(1)
	else
		rune.start = start
		rune:SetMinMaxValues(0, duration)
		rune:SetValue(GetTime() - start)
		rune:SetScript("OnUpdate", Rune_OnUpdate)
	end
end

function NP:Update_Runes(frame)
	if not frame.Runes then return end

	local isEnemy = frame.UnitType == "ENEMY_PLAYER" or frame.UnitType == "ENEMY_NPC"
	if self.db.units.TARGET.runes.enable and isEnemy and not self.db.units[frame.UnitType].nameOnly and frame.isTarget and not UnitHasVehicleUI("player") then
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

	local db = self.db.units.TARGET.runes
	frame.Runes:ClearAllPoints()
	if self:IsHealthShown(frame) then
		frame.Runes:Point("CENTER", frame.Health, "BOTTOM", db.xOffset, db.yOffset)
	else
		frame.Runes:Point("CENTER", frame, "TOP", db.xOffset, db.yOffset)
	end

	for i = 1, MAX_RUNES do
		local rune = frame.Runes[i]
		rune:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))
		rune:Size(db.width, db.height)
		rune:ClearAllPoints()
		rune:Point("LEFT", frame.Runes, "LEFT", (i - 1) * (db.width + db.spacing), 0)
	end

	frame.Runes:Size((db.width * MAX_RUNES) + (db.spacing * (MAX_RUNES - 1)), db.height)
end

function NP:Construct_Runes(parent)
	if E.myclass ~= "DEATHKNIGHT" then return end

	local runes = CreateFrame("Frame", "$parentRunes", parent)
	runes:Hide()

	for i = 1, MAX_RUNES do
		runes[i] = CreateFrame("StatusBar", "$parentRune"..i, runes)
		runes[i]:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))
		self:StyleFrame(runes[i])
	end

	return runes
end
