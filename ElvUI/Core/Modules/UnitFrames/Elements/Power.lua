local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local ElvUF = E.oUF
local LC = E.Libs.Compat

local min, random = min, random

local CreateFrame = CreateFrame
local UnitPowerType = UnitPowerType
local UnitAffectingCombat = UnitAffectingCombat
local UnitGroupRolesAssigned = LC.UnitGroupRolesAssigned

function UF:PowerBar_PostVisibility(power, frame)
	local wasShown = frame.POWERBAR_SHOWN
	frame.POWERBAR_SHOWN = power:IsShown() and true or false

	if frame.POWERBAR_SHOWN ~= wasShown then
		UF:Configure_Power(frame, true)
		UF:Configure_InfoPanel(frame, true)

		if frame.Portrait then
			UF:Configure_Portrait(frame, true)
		end

		if frame.HappinessIndicator then
			UF:Configure_Happiness(frame)
		end

		if frame.HealCommBar then
			UF:Configure_HealComm(frame)
		end
	end
end

function UF:PowerBar_SetStatusBarColor(r, g, b)
	local frame = self.origParent or self:GetParent()
	if frame and frame.PowerPrediction and frame.PowerPrediction.mainBar then
		if UF and UF.db and UF.db.colors and UF.db.colors.powerPrediction and UF.db.colors.powerPrediction.enable then
			local color = UF.db.colors.powerPrediction.color
			frame.PowerPrediction.mainBar:SetStatusBarColor(color.r, color.g, color.b, color.a)
		else
			frame.PowerPrediction.mainBar:SetStatusBarColor(min(r * 1.25, 1), min(g * 1.25, 1), min(b * 1.25, 1))
		end
	end
end

function UF:PowerBar_CombatUpdate() -- mana doesnt change when the combat starts or ends
	if self.unit then
		self.Power:ForceUpdate()
	end
end

function UF:Construct_PowerBar(frame, bg, text, textPos)
	local power = CreateFrame("StatusBar", nil, frame)
	frame.POWERBAR_SHOWN = true -- we need this for autoHide
	UF.statusbars[power] = true

	power.RaisedElementParent = CreateFrame("Frame", nil, power)
	power.RaisedElementParent:OffsetFrameLevel(100, power)
	power.RaisedElementParent:SetAllPoints()

	power.PostUpdate = self.PostUpdatePower
	power.PostUpdateColor = self.PostUpdatePowerColor

	if bg then
		power.BG = power:CreateTexture(nil, "BORDER")
		power.BG:SetAllPoints()
		power.BG:SetTexture(E.media.blankTex)
	end

	if text then
		power.value = frame.RaisedElementParent:CreateFontString(nil, "OVERLAY")
		UF:Configure_FontString(power.value)

		local x = -2
		if textPos == "LEFT" then
			x = 2
		end

		power.value:Point(textPos, frame.Health, textPos, x, 0)

		power.value.frequentUpdates = true
	end

	power.colorDisconnected = false
	power.colorTapping = false
	power:CreateBackdrop("Default", nil, nil, self.thinBorders, true)

	local clipFrame = CreateFrame('Frame', nil, power)
	clipFrame:SetAllPoints()
	clipFrame:EnableMouse(false)
	clipFrame.__frame = frame
	power.ClipFrame = clipFrame

	return power
end

function UF:Configure_Power(frame, healthUpdate)
	if not frame.VARIABLES_SET then return end
	local db = frame.db
	local power = frame.Power
	power.origParent = frame

	if frame.USE_POWERBAR then
		if not frame:IsElementEnabled("Power") then
			frame:EnableElement("Power")
			power:Show()

			if not frame.POWERBAR_SHOWN then
				frame.POWERBAR_SHOWN = true
				healthUpdate = true
			end
		end

		if db.power.notInCombat then
			E:RegisterEventForObject("PLAYER_REGEN_ENABLED", frame, UF.PowerBar_CombatUpdate)
			E:RegisterEventForObject("PLAYER_REGEN_DISABLED", frame, UF.PowerBar_CombatUpdate)
		else
			E:UnregisterEventForObject("PLAYER_REGEN_ENABLED", frame, UF.PowerBar_CombatUpdate)
			E:UnregisterEventForObject("PLAYER_REGEN_DISABLED", frame, UF.PowerBar_CombatUpdate)
		end

		E:SetSmoothing(power, db.power.smoothbars)
		UF:SetReverseFill(power, db.power.reverseFill)

		--Text
		local attachPoint = self:GetObjectAnchorPoint(frame, db.power.attachTextTo)
		power.value:ClearAllPoints()
		power.value:Point(db.power.position, attachPoint, db.power.position, db.power.xOffset, db.power.yOffset)
		frame:Tag(power.value, db.power.text_format)

		if db.power.attachTextTo == "Power" then
			power.value:SetParent(power.RaisedElementParent)
		else
			power.value:SetParent(frame.RaisedElementParent)
		end

		--Colors
		power.colorClass = nil
		power.colorReaction = nil
		power.colorPower = nil

		if self.db.colors.powerclass then
			power.colorClass = true
			power.colorReaction = true
		else
			power.colorPower = true
		end

		--Fix height in case it is lower than the theme allows
		local heightChanged = false
		if (not self.thinBorders and not E.PixelMode) and frame.POWERBAR_HEIGHT < 7 then --A height of 7 means 6px for borders and just 1px for the actual power statusbar
			frame.POWERBAR_HEIGHT = 7
			if db.power then db.power.height = 7 end
			heightChanged = true
		elseif (self.thinBorders or E.PixelMode) and frame.POWERBAR_HEIGHT < 3 then --A height of 3 means 2px for borders and just 1px for the actual power statusbar
			frame.POWERBAR_HEIGHT = 3
			if db.power then db.power.height = 3 end
			heightChanged = true
		end
		if heightChanged or healthUpdate then
			--Update health size
			frame.BOTTOM_OFFSET = UF:GetHealthBottomOffset(frame)
			UF:Configure_HealthBar(frame)
		end

		--Position
		power:ClearAllPoints()
		if frame.POWERBAR_DETACHED then
			power:Width(frame.POWERBAR_WIDTH - ((frame.BORDER + frame.SPACING)*2))
			power:Height(frame.POWERBAR_HEIGHT - ((frame.BORDER + frame.SPACING)*2))
			if not power.Holder or (power.Holder and not power.Holder.mover) then
				power.Holder = CreateFrame("Frame", nil, power)
				power.Holder:Size(frame.POWERBAR_WIDTH, frame.POWERBAR_HEIGHT)
				power.Holder:Point("BOTTOM", frame, "BOTTOM", 0, -20)
				power:ClearAllPoints()
				power:Point("BOTTOMLEFT", power.Holder, "BOTTOMLEFT", frame.BORDER+frame.SPACING, frame.BORDER+frame.SPACING)
				--Currently only Player and Target can detach power bars, so doing it this way is okay for now
				if frame.unitframeType and frame.unitframeType == "player" then
					E:CreateMover(power.Holder, "PlayerPowerBarMover", L["Player Powerbar"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,individualUnits,player,power")
				elseif frame.unitframeType and frame.unitframeType == "target" then
					E:CreateMover(power.Holder, "TargetPowerBarMover", L["Target Powerbar"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,individualUnits,target,power")
				end
			else
				power.Holder:Size(frame.POWERBAR_WIDTH, frame.POWERBAR_HEIGHT)
				power:ClearAllPoints()
				power:Point("BOTTOMLEFT", power.Holder, "BOTTOMLEFT", frame.BORDER+frame.SPACING, frame.BORDER+frame.SPACING)
				power.Holder.mover:SetScale(1)
				power.Holder.mover:SetAlpha(1)
			end

			power:SetFrameLevel(50) --RaisedElementParent uses 100, we want lower value to allow certain icons and texts to appear above power
		elseif frame.USE_POWERBAR_OFFSET then
			if frame.ORIENTATION == "LEFT" then
				power:Point("TOPRIGHT", frame.Health, "TOPRIGHT", frame.POWERBAR_OFFSET + (frame.HAPPINESS_WIDTH or 0), -frame.POWERBAR_OFFSET)
				power:Point("BOTTOMLEFT", frame.Health, "BOTTOMLEFT", frame.POWERBAR_OFFSET, -frame.POWERBAR_OFFSET)
			elseif frame.ORIENTATION == "MIDDLE" then
				power:Point("TOPLEFT", frame, "TOPLEFT", frame.BORDER + frame.SPACING, -frame.POWERBAR_OFFSET - frame.CLASSBAR_YOFFSET)
				power:Point("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -frame.BORDER - frame.SPACING, frame.BORDER)
			else
				power:Point("TOPLEFT", frame.Health, "TOPLEFT", -frame.POWERBAR_OFFSET - (frame.HAPPINESS_WIDTH or 0), -frame.POWERBAR_OFFSET)
				power:Point("BOTTOMRIGHT", frame.Health, "BOTTOMRIGHT", -frame.POWERBAR_OFFSET, -frame.POWERBAR_OFFSET)
			end
			power:OffsetFrameLevel(-5, frame.Health) --Health uses 10
		elseif frame.USE_INSET_POWERBAR then
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)
			power:Point("BOTTOMLEFT", frame.Health, "BOTTOMLEFT", frame.BORDER + frame.BORDER * 2, frame.BORDER + frame.BORDER * 2)
			power:Point("BOTTOMRIGHT", frame.Health, "BOTTOMRIGHT", -(frame.BORDER + frame.BORDER * 2), frame.BORDER + frame.BORDER * 2)
			power:SetFrameLevel(50)
		elseif frame.USE_MINI_POWERBAR then
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)

			if frame.ORIENTATION == "LEFT" then
				power:Width(frame.POWERBAR_WIDTH - frame.BORDER * 2)
				power:Point("RIGHT", frame, "BOTTOMRIGHT", -(frame.BORDER * 2 + 4) - (frame.HAPPINESS_WIDTH or 0), (frame.POWERBAR_HEIGHT - frame.BORDER) / 2)
			elseif frame.ORIENTATION == "RIGHT" then
				power:Width(frame.POWERBAR_WIDTH - frame.BORDER*2)
				power:Point("LEFT", frame, "BOTTOMLEFT", frame.BORDER * 2 + 4 + (frame.HAPPINESS_WIDTH or 0), (frame.POWERBAR_HEIGHT - frame.BORDER) / 2)
			else
				power:Point("LEFT", frame, "BOTTOMLEFT", frame.BORDER * 2 + 4, ((frame.POWERBAR_HEIGHT-frame.BORDER)/2))
				power:Point("RIGHT", frame, "BOTTOMRIGHT", -(frame.BORDER * 2 + 4) - (frame.HAPPINESS_WIDTH or 0), (frame.POWERBAR_HEIGHT - frame.BORDER) / 2)
			end

			power:SetFrameLevel(50)
		else
			power:Point("TOPRIGHT", frame.Health.backdrop, "BOTTOMRIGHT", -frame.BORDER, -frame.SPACING * 3)
			power:Point("TOPLEFT", frame.Health.backdrop, "BOTTOMLEFT", frame.BORDER, -frame.SPACING * 3)
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)

			power:OffsetFrameLevel(-5, frame.Health)
		end

		--Hide mover until we detach again
		if not frame.POWERBAR_DETACHED then
			if power.Holder and power.Holder.mover then
				power.Holder.mover:SetScale(0.0001)
				power.Holder.mover:SetAlpha(0)
			end
		end

		if db.power.strataAndLevel and db.power.strataAndLevel.useCustomStrata then
			power:SetFrameStrata(db.power.strataAndLevel.frameStrata)
		else
			power:SetFrameStrata("LOW")
		end
		if db.power.strataAndLevel and db.power.strataAndLevel.useCustomLevel then
			power:SetFrameLevel(db.power.strataAndLevel.frameLevel)
			power.backdrop:OffsetFrameLevel(-1, power)
		end

		if frame.POWERBAR_DETACHED and db.power.parent == "UIPARENT" then
			power:SetParent(E.UIParent)
		else
			power:SetParent(frame)
		end
	elseif frame:IsElementEnabled("Power") then
		frame:DisableElement("Power")
		power:Hide()
		E:UnregisterEventForObject("PLAYER_REGEN_ENABLED", frame, UF.PowerBar_CombatUpdate)
		E:UnregisterEventForObject("PLAYER_REGEN_DISABLED", frame, UF.PowerBar_CombatUpdate)
		frame:Tag(power.value, "")
	end

	power.custom_backdrop = UF.db.colors.custompowerbackdrop and UF.db.colors.power_backdrop

	--Transparency Settings
	UF:ToggleTransparentStatusBar(UF.db.colors.transparentPower, power, power.BG, nil, UF.db.colors.invertPower, power.reverseFill)
end

local tokens = {[0] = "MANA", "RAGE", "FOCUS", "ENERGY", "RUNIC_POWER"}
function UF:PostUpdatePowerColor()
	local parent = self.origParent or self:GetParent()

	if parent.isForced then
		local color = ElvUF.colors.power[tokens[random(0, 4)]]
		if not self.colorClass then
			self:SetStatusBarColor(color[1], color[2], color[3])

			if self.BG then
				UF:UpdateBackdropTextureColor(self.BG, color[1], color[2], color[3])
			end
		end
	end
end

local ignorePets = { raidpet = true, pet = true }
local powerTypesFull = { MANA = true, FOCUS = true, ENERGY = true }
function UF:UpdatePowerVisibility(parent, unit, cur, max)
	local db = parent.db and parent.db.power
	if not db then return end

	local pastVisibility = parent.powerVisibility
	local visibility = db.autoHide or db.notInCombat or (db.onlyHealer and not ignorePets[parent.unitframeType])
	parent.powerVisibility = visibility -- so we can only call this when needed

	local barShown = self:IsShown()
	if visibility then
		local _, powerType = UnitPowerType(unit)
		local fullType = powerTypesFull[powerType]
		local autoHide = not db.autoHide or ((fullType and cur ~= max) or (not fullType and cur ~= 0))
		local onlyHealer = not db.onlyHealer or ignorePets[parent.unitframeType] or UnitGroupRolesAssigned(unit) == "HEALER"
		local notInCombat = not db.notInCombat or UnitAffectingCombat("player")

		local shouldShow = parent.isForced or (autoHide and onlyHealer and notInCombat)
		if shouldShow and not barShown then
			self:Show()

			UF:PowerBar_PostVisibility(self, parent)
		elseif not shouldShow and barShown then
			self:Hide()

			UF:PowerBar_PostVisibility(self, parent)
		end
	elseif (pastVisibility ~= visibility) and not barShown then
		self:Show()

		UF:PowerBar_PostVisibility(self, parent)
	end
end

function UF:PostUpdatePower(unit, cur, max)
	local parent = self.origParent or self:GetParent()
	if parent.isForced then
		cur = random(1, 100)
		max = 100

		self.cur = cur
		self.max = max

		self:SetMinMaxValues(0, max)
		self:SetValue(cur)
	end

	if parent.db and parent.db.power and parent.db.power.hideonnpc then
		UF:PostNamePosition(parent, unit)
	end

	if parent.USE_POWERBAR then
		UF.UpdatePowerVisibility(self, parent, unit, cur, max)
	end

	--Force update to AdditionalPower in order to reposition text if necessary
	if parent:IsElementEnabled("AdditionalPower") then
		E:Delay(0.01, parent.AdditionalPower.ForceUpdate, parent.AdditionalPower) --Delay it slightly so Power text has a chance to clear itself first
	end
end