local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")

--Lua functions
--WoW API / Variables
local CreateFrame = CreateFrame

function UF.HealthClipFrame_HealComm(frame)
	local pred = frame.HealCommBar
	if pred then
		UF:SetAlpha_HealComm(pred, true)
		UF:SetVisibility_HealComm(pred)
	end
end

function UF:SetAlpha_HealComm(obj, show)
	obj.myBar:SetAlpha(show and 1 or 0)
	obj.otherBar:SetAlpha(show and 1 or 0)
end

function UF:SetVisibility_HealComm(obj)
	-- the first update is from `HealthClipFrame_HealComm`
	-- we set this variable to allow `Configure_HealComm` to
	-- update the elements overflow lock later on by option
	if not obj.allowClippingUpdate then
		obj.allowClippingUpdate = true
	end

	if obj.maxOverflow > 1 then
		obj.myBar:SetParent(obj.health)
		obj.otherBar:SetParent(obj.health)
	else
		obj.myBar:SetParent(obj.parent)
		obj.otherBar:SetParent(obj.parent)
	end
end

function UF:Construct_HealComm(frame)
	local health = frame.Health
	local parent = health.ClipFrame

	local myBar = CreateFrame("StatusBar", nil, parent)
	local otherBar = CreateFrame("StatusBar", nil, parent)

	myBar:SetFrameLevel(11)
	otherBar:SetFrameLevel(11)

	UF.statusbars[myBar] = true
	UF.statusbars[otherBar] = true

	local texture = (not health.isTransparent and health:GetStatusBarTexture()) or E.media.blankTex
	UF:Update_StatusBar(myBar, texture)
	UF:Update_StatusBar(otherBar, texture)

	local healPrediction = {
		myBar = myBar,
		otherBar = otherBar,
		PostUpdate = UF.UpdateHealComm,
		maxOverflow = 1,
		health = health,
		parent = parent,
		frame = frame
	}

	UF:SetAlpha_HealComm(healPrediction)

	return healPrediction
end

local healPoints = { -- previous texture, reversed uses the opposite side
	HORIZONTAL = {
		TOP = {"TOPLEFT", "TOPRIGHT"},
		BOTTOM = {"BOTTOMLEFT", "BOTTOMRIGHT"},
		CENTER = {"LEFT", "RIGHT"}
	},
	VERTICAL = { -- height is really the width here
		TOP = {"BOTTOMLEFT", "TOPLEFT"},
		BOTTOM = {"BOTTOMRIGHT", "TOPRIGHT"},
		CENTER = {"BOTTOM", "TOP"}
	}
}

function UF:SetSize_HealComm(frame, db)
	local health = frame.Health
	local pred = frame.HealCommBar
	local width, height = health:GetSize()

	-- fallback just incase, can happen on profile switching
	if not width or width <= 0 then width = health.WIDTH end
	if not height or height <= 0 then height = health.HEIGHT end

	local barSize = db.height or -1
	if health:GetOrientation() == "HORIZONTAL" then
		if barSize == -1 or barSize > height then barSize = height end

		pred.myBar:SetSize(width, barSize)
		pred.otherBar:SetSize(width, barSize)
	else
		if barSize == -1 or barSize > width then barSize = width end

		pred.myBar:SetSize(barSize, height)
		pred.otherBar:SetSize(barSize, height)
	end
end

function UF:Configure_HealComm(frame, db) -- db is only used by the party pets
	if not db then db = frame.db.healPrediction end

	if db and db.enable then
		local healPrediction = frame.HealCommBar
		local myBar = healPrediction.myBar
		local otherBar = healPrediction.otherBar
		local c = self.db.colors.healPrediction
		healPrediction.maxOverflow = 1 + (c.maxOverflow or 0)

		if healPrediction.allowClippingUpdate then
			UF:SetVisibility_HealComm(healPrediction)
		end

		if not frame:IsElementEnabled("HealComm4") then
			frame:EnableElement("HealComm4")
		end

		local health = frame.Health
		local orientation = health:GetOrientation()

		myBar:SetOrientation(orientation)
		otherBar:SetOrientation(orientation)

		UF:SetReverseFill(myBar, health.reverseFill)
		UF:SetReverseFill(otherBar, health.reverseFill)

		local points = healPoints[orientation][db.anchorPoint] or healPoints[orientation].BOTTOM
		healPrediction.point1 = health.reverseFill and points[2] or points[1]
		healPrediction.point2 = health.reverseFill and points[1] or points[2]

		UF:SetSize_HealComm(frame, db)
		UF.UpdateHealComm(healPrediction, nil, myBar:GetValue(), otherBar:GetValue())

		myBar:SetStatusBarColor(c.personal.r, c.personal.g, c.personal.b, c.personal.a)
		otherBar:SetStatusBarColor(c.others.r, c.others.g, c.others.b, c.others.a)
	elseif frame:IsElementEnabled("HealComm4") then
		frame:DisableElement("HealComm4")
	end
end

local function UpdateFillBar(pred, previousTexture, bar, amount)
	if amount == 0 then
		bar:Hide()
		return previousTexture
	end

	bar:ClearAllPoints()
	bar:SetPoint(pred.point1, previousTexture, pred.point2)

	return UF:GetFillTexture(bar)
end

function UF:UpdateHealComm(_, myIncomingHeal, allIncomingHeal)
	if not self.point1 then return end

	local previousTexture = UpdateFillBar(self, UF:GetFillTexture(self.health), self.myBar, myIncomingHeal)
	UpdateFillBar(self, previousTexture, self.otherBar, allIncomingHeal)
end
