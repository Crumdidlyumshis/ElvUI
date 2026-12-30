local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM

--Lua functions
local pairs = pairs
--WoW API / Variables
local CreateFrame = CreateFrame
local UnitExists = UnitExists
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitPowerType = UnitPowerType
local CUSTOM_CLASS_COLORS = CUSTOM_CLASS_COLORS
local RAID_CLASS_COLORS = RAID_CLASS_COLORS

function NP:Update_PowerColor(frame, unit)
	local db = self.db.units[frame.UnitType].power
	local class = db.useClassColor and frame.UnitClass
	local color = frame.PowerColorChanged or (class and (CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[class] or RAID_CLASS_COLORS[class])) -- the first is set by Style Filters

	if not color then
		local powerType, powerToken = UnitPowerType(unit)
		color = frame.colors.power[powerToken] or frame.colors.power[powerType] or frame.colors.power.MANA
	end

	frame.Power:SetStatusBarColor(color.r or color[1], color.g or color[2], color.b or color[3], color.a or 1)
end

function NP:Update_Power(frame)
	local db = self.db.units[frame.UnitType].power
	local power = frame.Power

	-- the power is only known when the nameplate has a unit
	local unit = frame.unit or frame.testUnit
	if not db.enable or not frame.Health:IsShown() or not unit or not UnitExists(unit) then
		power:Hide()
		return
	end

	local cur, max = UnitPower(unit), UnitPowerMax(unit)
	if max == 0 or (db.hideWhenEmpty and cur == 0) then
		power:Hide()
		return
	end

	power:SetMinMaxValues(0, max)
	power:SetValue(cur)

	self:Update_PowerColor(frame, unit)

	power:Show()
end

function NP:Update_UnitPower(_, unit)
	for frame in pairs(self.VisiblePlates) do
		if frame.unit and frame.unit == unit then
			self:Update_Power(frame)
		end
	end
end

function NP:Configure_PowerScale(frame, scale)
	local db = self.db.units[frame.UnitType].power
	frame.Power:SetSize(db.width * scale, db.height * scale)
end

function NP:Configure_Power(frame)
	local db = self.db.units[frame.UnitType].power
	local power = frame.Power

	power:ClearAllPoints()
	power:Point(E.InversePoints[db.anchorPoint], frame.Health, db.anchorPoint, db.xOffset, db.yOffset)
	power:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))
	self:Configure_PowerScale(frame, frame.currentScale or 1)

	E:SetSmoothing(power, db.smoothbars)

	if db.text.enable then
		power.Text:ClearAllPoints()
		power.Text:Point(E.InversePoints[db.text.position], db.text.parent == "Nameplate" and frame or frame[db.text.parent], db.text.position, db.text.xOffset, db.text.yOffset)
		power.Text:FontTemplate(LSM:Fetch("font", db.text.font), db.text.fontSize, db.text.fontOutline)
		self:Update_TagText(frame, power.Text, db.text.format)
		power.Text:Show()
	else
		self:Update_TagText(frame, power.Text)
		power.Text:Hide()
	end
end

function NP:Construct_Power(parent)
	local frame = CreateFrame("StatusBar", "$parentPowerBar", parent)
	frame:OffsetFrameLevel(-1, parent.Health)
	frame:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))
	self:StyleFrame(frame)

	frame.Text = frame:CreateFontString(nil, "OVERLAY")
	frame.Text:SetWordWrap(false)

	frame:Hide()

	return frame
end
