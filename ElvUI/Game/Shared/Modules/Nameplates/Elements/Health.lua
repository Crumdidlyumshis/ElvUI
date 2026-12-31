local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM

--Lua functions
local ipairs, tonumber = ipairs, tonumber
local sub = string.sub
local tinsert = table.insert
--WoW API / Variables
local CreateFrame = CreateFrame
local UnitExists = UnitExists
local UnitGUID = UnitGUID
local UnitIsUnit = UnitIsUnit

function NP:Update_HealthOnValueChanged()
	local frame = self:GetParent().UnitFrame
	if not frame.UnitType then return end -- Bugs

	NP:Update_Health(frame)
	NP:Update_HealthColor(frame)
	NP:Update_Glow(frame)
	NP:Update_Tags(frame, "UNIT_HEALTH")
	NP:StyleFilterUpdate(frame, "UNIT_HEALTH")
end

local ThreatPets = { [15352] = true } -- Greater Earth Elemental

-- the target of a nameplate is only known when it has a unit
function NP:ThreatRoles(frame)
	local db = NP.db.threat
	local isTank = E.myrole == "TANK"
	local useSolo = not E.IsInGroup and db.useSoloColor

	local unit = isTank and db.beingTankedByTank and NP:StyleFilterUnit(frame)
	if not unit then return isTank, false, useSolo end

	local targetUnit = unit.."target"
	local guid = UnitExists(targetUnit) and not UnitIsUnit(targetUnit, "player") and UnitGUID(targetUnit)
	local offTank = guid and (E.GroupRoles[guid] == "TANK" or (db.beingTankedByPet and ThreatPets[tonumber(sub(guid, 9, 12), 16)])) or E:UnitTankedByGroup(unit)

	return isTank, offTank and true or false, useSolo
end

-- rares and casters are only known when a nameplate had a unit once
function NP:GetClassificationType(frame, db)
	if not db.useClassificationColor or (db.useClassificationColorInInstance and not NP.InInstance) then return end
	if frame.UnitType ~= "ENEMY_NPC" and frame.UnitType ~= "FRIENDLY_NPC" then return end

	local classification = NP.ClassificationByName[frame.UnitName]
	if classification then
		return classification
	elseif frame.BossIcon:IsShown() then
		return "worldboss"
	end
end

function NP:Update_HealthColor(frame)
	if not frame.Health:IsShown() then return end

	local r, g, b
	local scale = 1

	local class = frame.UnitClass
	local classColor = CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[class] or RAID_CLASS_COLORS[class]
	local useClassColor = NP.db.units[frame.UnitType].health.useClassColor
	local useClassification = NP:GetClassificationType(frame, NP.db.units[frame.UnitType].health)
	if frame.UnitReaction == 1 then -- someone else tagged it
		local color = self.db.colors.tapped
		r, g, b = color.r, color.g, color.b
	elseif classColor and ((frame.UnitType == "FRIENDLY_PLAYER" and useClassColor) or (frame.UnitType == "ENEMY_PLAYER" and useClassColor)) then
		r, g, b = classColor.r, classColor.g, classColor.b
	else
		local db = self.db.colors
		local threat = NP.db.threat
		local status = threat.enable and frame.ThreatStatus
		if status then
			local isTank, offTank, useSolo = NP:ThreatRoles(frame)
			local color

			if status == 3 then -- securely tanking
				color = (useSolo and db.threat.soloColor) or (isTank and db.threat.goodColor) or db.threat.badColor
				scale = (useSolo or isTank) and threat.goodScale or threat.badScale
			elseif status == 2 then -- insecurely tanking
				color = (offTank and db.threat.offTankColorBadTransition) or (isTank and db.threat.badTransition) or db.threat.goodTransition
			elseif status == 1 then -- not tanking but threat higher than tank
				color = (offTank and db.threat.offTankColorGoodTransition) or (isTank and db.threat.goodTransition) or db.threat.badTransition
			else -- not tanking at all
				color = (offTank and db.threat.offTankColor) or (isTank and db.threat.badColor) or db.threat.goodColor
				scale = (isTank and not offTank) and threat.badScale or threat.goodScale
			end

			local goodColor = color == db.threat.goodColor or color == db.threat.soloColor
			if goodColor and useClassification and threat.useThreatClassification then
				color = db.classification[useClassification] or color
			end

			r, g, b = color.r, color.g, color.b
		end

		if (not status) or (status and not NP.db.threat.useThreatColor) then
			local reactionType = frame.UnitReaction
			if useClassification then
				local color = db.classification[useClassification]
				r, g, b = color.r, color.g, color.b
			elseif reactionType == 4 then
				r, g, b = db.reactions.neutral.r, db.reactions.neutral.g, db.reactions.neutral.b
			elseif reactionType and reactionType > 4 then
				if frame.UnitType == "FRIENDLY_PLAYER" then
					r, g, b = db.reactions.friendlyPlayer.r, db.reactions.friendlyPlayer.g, db.reactions.friendlyPlayer.b
				else
					r, g, b = db.reactions.good.r, db.reactions.good.g, db.reactions.good.b
				end
			else
				r, g, b = db.reactions.bad.r, db.reactions.bad.g, db.reactions.bad.b
			end
		end
	end

	if r ~= frame.Health.r or g ~= frame.Health.g or b ~= frame.Health.b then
		if not frame.HealthColorChanged then
			frame.Health:SetStatusBarColor(r, g, b)

			if frame.HealthColorChangeCallbacks then
				for _, cb in ipairs(frame.HealthColorChangeCallbacks) do
					cb(self, frame, r, g, b)
				end
			end
		end
		frame.Health.r, frame.Health.g, frame.Health.b = r, g, b
	end

	if frame.ThreatScale ~= scale then
		frame.ThreatScale = scale
		if frame.isTarget and self.db.useTargetScale then
			scale = scale * self.db.targetScale
		end
		self:ScalePlate(frame, scale * (frame.ActionScale or 1))
	end
end

function NP:Update_Health(frame)
	if not frame.Health:IsShown() then return end

	local health = frame.oldHealthBar:GetValue()
	local _, maxHealth = frame.oldHealthBar:GetMinMaxValues()
	frame.Health:SetMinMaxValues(0, maxHealth)

	if frame.HealthValueChangeCallbacks then
		for _, cb in ipairs(frame.HealthValueChangeCallbacks) do
			cb(self, frame, health, maxHealth)
		end
	end

	frame.Health:SetValue(health)
	self:Update_HealthPrediction(frame)
	frame.FlashTexture:Point("TOPRIGHT", frame.Health:GetStatusBarTexture(), "TOPRIGHT") --idk why this fixes this

	if self.db.units[frame.UnitType].health.text.enable then
		self:Update_TagText(frame, frame.Health.Text, self.db.units[frame.UnitType].health.text.format)
	end
end

function NP:RegisterHealthBarCallbacks(frame, valueChangeCB, colorChangeCB)
	if valueChangeCB then
		frame.HealthValueChangeCallbacks = frame.HealthValueChangeCallbacks or {}
		tinsert(frame.HealthValueChangeCallbacks, valueChangeCB)
	end

	if colorChangeCB then
		frame.HealthColorChangeCallbacks = frame.HealthColorChangeCallbacks or {}
		tinsert(frame.HealthColorChangeCallbacks, colorChangeCB)
	end
end

function NP:Update_HealthBar(frame)
	if self:IsHealthShown(frame) then
		frame.Health:Show()
	else
		frame.Health:Hide()
	end
end

function NP:GetTextAnchor(frame, parent)
	return parent == "Nameplate" and frame or frame[parent]
end

function NP:Configure_HealthBar(frame, configuring)
	local db = self.db.units[frame.UnitType].health
	local healthBar = frame.Health

	healthBar:ClearAllPoints()
	healthBar:SetPoint("CENTER")
	healthBar:Size(db.width, db.height)

	if configuring then
		healthBar:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar), "BORDER")

		E:SetSmoothing(healthBar, db.smoothbars)

		if db.text.enable then
			healthBar.Text:ClearAllPoints()
			healthBar.Text:Point(E.InversePoints[db.text.position], self:GetTextAnchor(frame, db.text.parent), db.text.position, db.text.xOffset, db.text.yOffset)
			healthBar.Text:FontTemplate(LSM:Fetch("font", db.text.font), db.text.fontSize, db.text.fontOutline)
			healthBar.Text:Show()
		else
			self:Update_TagText(frame, healthBar.Text)
			healthBar.Text:Hide()
		end
	end
end

local function HealthBar_OnSizeChanged(self, width)
	local health = self:GetValue()
	local _, maxHealth = self:GetMinMaxValues()
	self:GetStatusBarTexture():SetPoint("TOPRIGHT", -(width * ((maxHealth - health) / maxHealth)), 0)
end

function NP:Construct_HealthBar(parent)
	local frame = CreateFrame("StatusBar", "$parentHealthBar", parent)
	frame:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar), "BORDER")
	self:StyleFrame(frame)

	frame:SetScript("OnSizeChanged", HealthBar_OnSizeChanged)

	parent.FlashTexture = frame:CreateTexture(nil, "OVERLAY")
	parent.FlashTexture:SetTexture(LSM:Fetch("background", "ElvUI Blank"))
	parent.FlashTexture:Point("BOTTOMLEFT", frame:GetStatusBarTexture(), "BOTTOMLEFT")
	parent.FlashTexture:Point("TOPRIGHT", frame:GetStatusBarTexture(), "TOPRIGHT")
	parent.FlashTexture:Hide()

	frame.Text = frame:CreateFontString(nil, "OVERLAY")
	frame.Text:SetAllPoints(frame)
	frame.Text:SetWordWrap(false)

	frame:Hide()

	return frame
end