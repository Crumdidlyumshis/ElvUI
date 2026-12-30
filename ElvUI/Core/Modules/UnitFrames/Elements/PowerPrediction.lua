local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM

local min = min

local CreateFrame = CreateFrame
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local hooksecurefunc = hooksecurefunc

-- StatusBar:SetReverseFill and clipping do not exist on 3.3.5a, size a full bar to the cost instead
function UF:SetSize_PowerPrediction(frame, unit, cost)
	local pred = frame and frame.PowerPrediction
	if not pred then return end

	local mainBar = pred.mainBar
	local maxPower = UnitPowerMax(unit)
	local shown = min(cost or 0, UnitPower(unit))
	local width = (maxPower > 0 and shown > 0) and frame.Power:GetWidth() * (shown / maxPower) or 0

	if width > 0 then
		mainBar:SetMinMaxValues(0, 1)
		mainBar:SetValue(1)
		mainBar:SetWidth(width)
		mainBar:Show()
	else
		mainBar:Hide()
	end
end

function UF:PostUpdate_PowerPrediction(unit, mainCost)
	UF:SetSize_PowerPrediction(self.parent, unit, mainCost)
end

function UF:Construct_PowerPrediction(frame)
	local mainBar = CreateFrame('StatusBar', nil, frame.Power.ClipFrame)
	mainBar:SetStatusBarTexture(E.media.blankTex)
	mainBar:Hide()

	hooksecurefunc(frame.Power, 'SetStatusBarColor', UF.PowerBar_SetStatusBarColor)

	return {
		parent = frame,
		mainBar = mainBar,
		PostUpdate = UF.PostUpdate_PowerPrediction
	}
end

function UF:Configure_PowerPrediction(frame)
	if frame.USE_POWERBAR and frame.db.power.powerPrediction then
		if not frame:IsElementEnabled('PowerPrediction') then
			frame:EnableElement('PowerPrediction')
		end

		local mainBar = frame.PowerPrediction.mainBar
		local power = frame.Power

		mainBar:ClearAllPoints()
		mainBar:OffsetFrameLevel(1, power)
		mainBar:SetStatusBarTexture(UF.db.colors.transparentPower and E.media.blankTex or LSM:Fetch('statusbar', UF.db.statusbar))
		local powerTexture = UF:GetFillTexture(power)
		mainBar:Point(power.reverseFill and 'TOPLEFT' or 'TOPRIGHT', powerTexture)
		mainBar:Point(power.reverseFill and 'BOTTOMLEFT' or 'BOTTOMRIGHT', powerTexture)
	elseif frame:IsElementEnabled('PowerPrediction') then
		frame:DisableElement('PowerPrediction')
	end
end
