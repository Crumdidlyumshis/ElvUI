local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")

--Lua functions
--WoW API / Variables

function NP:Update_RaidIcon(frame)
	local db = self.db.units[frame.UnitType].raidTargetIndicator
	local icon = frame.RaidIcon

	icon:SetParent(frame.Health:IsShown() and frame.Health or frame)
	icon:SetDrawLayer("OVERLAY")
	icon:SetAlpha(db.enable and 1 or 0) -- the client shows and hides it
	icon:SetSize(db.size, db.size)

	icon:ClearAllPoints()
	if frame.Health:IsShown() then
		icon:SetPoint(E.InversePoints[db.position], frame, db.position, db.xOffset, db.yOffset)
	else
		local parent = (frame.IconOnlyChanged and frame.IconFrame) or (frame.NameOnlyChanged or self.db.units[frame.UnitType].name.enable) and frame.Name or frame
		icon:SetPoint(E.InversePoints[db.position], parent, db.position, db.xOffset, db.yOffset)
	end
end