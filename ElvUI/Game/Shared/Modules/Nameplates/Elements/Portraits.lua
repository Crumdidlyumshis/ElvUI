local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")

--Lua functions
local pairs, unpack = pairs, unpack
--WoW API / Variables
local CreateFrame = CreateFrame
local SetPortraitTexture = SetPortraitTexture
local UnitExists = UnitExists
local CLASS_ICON_TCOORDS = CLASS_ICON_TCOORDS

function NP:Update_Portrait(frame)
	local portrait = frame.Portrait
	if not (self.db.units[frame.UnitType].portrait.enable or frame.PortraitChanged) or frame.IconOnlyChanged then
		portrait:Hide()
		return
	end

	-- players show their class, anything else needs a unit
	local unit = frame.unit or frame.testUnit
	local db = self.db.units[frame.UnitType].portrait
	local left, right, top, bottom
	if db.classicon and frame.UnitClass and CLASS_ICON_TCOORDS[frame.UnitClass] then
		left, right, top, bottom = unpack(CLASS_ICON_TCOORDS[frame.UnitClass])
		left, right, top, bottom = left + 0.02, right - 0.02, top + 0.02, bottom - 0.02
		portrait.texture:SetTexture([[Interface\Glues\CharacterCreate\UI-CharacterCreate-Classes]])
	elseif unit and UnitExists(unit) then
		SetPortraitTexture(portrait.texture, unit)
		left, right, top, bottom = 0.15, 0.85, 0.15, 0.85
	else
		portrait:Hide()
		return
	end

	if not db.keepSizeRatio then
		left, right, top, bottom = E:CropRatio(db.width, db.height, nil, left, right, top, bottom, true)
	end

	portrait.texture:SetTexCoord(left, right, top, bottom)

	self:Configure_Portrait(frame)

	portrait:Show()
end

function NP:Update_UnitPortrait(_, unit)
	for frame in pairs(self.VisiblePlates) do
		if frame.unit and frame.unit == unit then
			self:Update_Portrait(frame)
		end
	end
end

function NP:Configure_Portrait(frame)
	local db = self.db.units[frame.UnitType].portrait
	local portrait = frame.Portrait

	portrait:SetSize(db.width, db.keepSizeRatio and db.width or db.height)
	portrait:ClearAllPoints()

	if frame.Health:IsShown() then
		portrait:Point(E.InversePoints[db.position], frame, db.position, db.xOffset, db.yOffset)
	else
		portrait:Point("RIGHT", frame.Name, "LEFT", -6, 0)
	end
end

function NP:Construct_Portrait(parent)
	local frame = CreateFrame("Frame", "$parentPortrait", parent)
	frame.texture = frame:CreateTexture(nil, "BORDER")
	frame.texture:SetAllPoints()
	self:StyleFrame(frame)

	frame:Hide()

	return frame
end
