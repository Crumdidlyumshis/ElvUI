local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')

local UnitExists = UnitExists
local UnitFactionGroup = UnitFactionGroup
local UnitIsPVP = UnitIsPVP
local UnitIsPVPFreeForAll = UnitIsPVPFreeForAll

local FFA_ICON = [[Interface\TargetingFrame\UI-PVP-FFA]]
local FACTION_ICON = [[Interface\TargetingFrame\UI-PVP-]]

function NP:Update_PvPIndicator(frame)
	local db, indicator = NP.db.units[frame.UnitType].pvpindicator, frame.PvPIndicator
	local unit = frame.unit or frame.testUnit -- only known when the nameplate has a unit

	local status
	if db.enable and unit and UnitExists(unit) then
		local factionGroup = UnitFactionGroup(unit)
		if UnitIsPVPFreeForAll(unit) then
			status = FFA_ICON
		elseif factionGroup and factionGroup ~= 'Neutral' and UnitIsPVP(unit) then
			status = FACTION_ICON..factionGroup
		end
	end

	if status then
		indicator:SetTexture(status)
		indicator:SetTexCoord(0, 0.65625, 0, 0.65625)
		indicator:Size(db.size)
		indicator:ClearAllPoints()
		indicator:Point(E.InversePoints[db.position], frame, db.position, db.xOffset, db.yOffset)
		indicator:Show()
	else
		indicator:Hide()
	end
end

function NP:Construct_PvPIndicator(frame)
	local texture = frame:CreateTexture(nil, 'OVERLAY')
	texture:Hide()

	return texture
end
