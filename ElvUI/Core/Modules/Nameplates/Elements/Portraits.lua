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
	local coords = frame.UnitClass and CLASS_ICON_TCOORDS[frame.UnitClass]
	if coords then
		local left, right, top, bottom = unpack(coords)
		portrait.texture:SetTexture([[Interface\Glues\CharacterCreate\UI-CharacterCreate-Classes]])
		portrait.texture:SetTexCoord(left + 0.02, right - 0.02, top + 0.02, bottom - 0.02)
	elseif unit and UnitExists(unit) then
		SetPortraitTexture(portrait.texture, unit)
		portrait.texture:SetTexCoord(0.18, 0.82, 0.18, 0.82)
	else
		portrait:Hide()
		return
	end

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

	portrait:SetSize(db.width, db.height)
	portrait:ClearAllPoints()

	if frame.Health:IsShown() then
		portrait:Point(E.InversePoints[db.position], frame.PlateAnchor, db.position, db.xOffset, db.yOffset)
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
