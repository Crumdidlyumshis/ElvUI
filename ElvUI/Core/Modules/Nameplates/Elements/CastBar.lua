local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local UF = E:GetModule("UnitFrames")
local LSM = E.Libs.LSM

--Lua functions
local unpack = unpack
local abs = math.abs
local format, match = string.format, string.match
local utf8sub = string.utf8sub
--WoW API / Variables
local CreateFrame = CreateFrame
local GetPlayerInfoByGUID = GetPlayerInfoByGUID
local GetTime = GetTime
local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local UnitName = UnitName
local FAILED = FAILED
local INTERRUPTED = INTERRUPTED

local function resetAttributes(self)
	self.casting = nil
	self.channeling = nil
	self.notInterruptible = nil
	self.spellName = nil
end

function NP:Update_CastBarOnUpdate(elapsed)
	if self.casting or self.channeling then
		local isCasting = self.casting
		if isCasting then
			self.value = self.value + elapsed
			if self.value >= self.max then
				resetAttributes(self)
				self:Hide()
				NP:StyleFilterUpdate(self:GetParent(), "FAKE_Casting")
				return
			end
		else
			self.value = self.value - elapsed
			if self.value <= 0 then
				resetAttributes(self)
				self:Hide()
				NP:StyleFilterUpdate(self:GetParent(), "FAKE_Casting")
				return
			end
		end

		if self.delay ~= 0 then
			if self.channeling then
				if self.channelTimeFormat == "CURRENT" then
					self.Time:SetFormattedText("%.1f |cffaf5050%.2f|r", abs(self.value - self.max), self.delay)
				elseif self.channelTimeFormat == "CURRENTMAX" then
					self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%.2f|r", abs(self.value - self.max), self.max, self.delay)
				elseif self.channelTimeFormat == "REMAINING" then
					self.Time:SetFormattedText("%.1f |cffaf5050%.2f|r", self.value, self.delay)
				elseif self.channelTimeFormat == "REMAININGMAX" then
					self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%.2f|r", self.value, self.max, self.max, self.delay)
				end
			else
				if self.castTimeFormat == "CURRENT" then
					self.Time:SetFormattedText("%.1f |cffaf5050%s %.2f|r", self.value, "+", self.delay)
				elseif self.castTimeFormat == "CURRENTMAX" then
					self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%s %.2f|r", self.value, self.max, "+", self.delay)
				elseif self.castTimeFormat == "REMAINING" then
					self.Time:SetFormattedText("%.1f |cffaf5050%s %.2f|r", abs(self.value - self.max), "+", self.delay)
				elseif self.castTimeFormat == "REMAININGMAX" then
					self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%s %.2f|r", abs(self.value - self.max), self.max, "+", self.delay)
				end
			end
		else
			if self.channeling then
				if self.channelTimeFormat == "CURRENT" then
					self.Time:SetFormattedText("%.1f", abs(self.value - self.max))
				elseif self.channelTimeFormat == "CURRENTMAX" then
					self.Time:SetFormattedText("%.1f / %.2f", abs(self.value - self.max), self.max)
				elseif self.channelTimeFormat == "REMAINING" then
					self.Time:SetFormattedText("%.1f", self.value)
				elseif self.channelTimeFormat == "REMAININGMAX" then
					self.Time:SetFormattedText("%.1f / %.2f", self.value, self.max)
				end
			else
				if self.castTimeFormat == "CURRENT" then
					self.Time:SetFormattedText("%.1f", self.value)
				elseif self.castTimeFormat == "CURRENTMAX" then
					self.Time:SetFormattedText("%.1f / %.2f", self.value, self.max)
				elseif self.castTimeFormat == "REMAINING" then
					self.Time:SetFormattedText("%.1f", abs(self.value - self.max))
				elseif self.castTimeFormat == "REMAININGMAX" then
					self.Time:SetFormattedText("%.1f / %.2f", abs(self.value - self.max), self.max)
				end
			end
		end

		self:SetValue(self.value)
	elseif self.holdTime > 0 then
		self.holdTime = self.holdTime - elapsed
	else
		resetAttributes(self)
		self:Hide()
		NP:StyleFilterUpdate(self:GetParent(), "FAKE_Casting")
	end
end

function NP:Update_CastBarColor(frame)
	local castBar = frame.CastBar

	if not castBar.notInterruptible then
		if castBar.interrupted then
			castBar:SetStatusBarColor(self.db.colors.castInterruptedColor.r, self.db.colors.castInterruptedColor.g, self.db.colors.castInterruptedColor.b)
		else
			castBar:SetStatusBarColor(self.db.colors.castColor.r, self.db.colors.castColor.g, self.db.colors.castColor.b)
		end
		castBar.Icon.texture:SetDesaturated(false)
	else
		castBar:SetStatusBarColor(self.db.colors.castNoInterruptColor.r, self.db.colors.castNoInterruptColor.g, self.db.colors.castNoInterruptColor.b)

		if self.db.colors.castbarDesaturate then
			castBar.Icon.texture:SetDesaturated(true)
		end
	end

	local color = frame.CastbarColorChanged -- set by Style Filters
	if color and not castBar.interrupted then
		castBar:SetStatusBarColor(color.r, color.g, color.b, color.a)
	end
end

function NP:Update_CastBarText(frame, unit, spellName)
	local db = self.db.units[frame.UnitType].castbar
	local castBar = frame.CastBar

	local length = db.nameLength
	local name = (length and length > 0 and utf8sub(spellName, 1, length)) or spellName

	-- the cast target of other players isn't always their target, can be misleading if they mouseover cast
	local target = db.displayTarget and (frame.UnitType == "ENEMY_NPC" or frame.UnitType == "FRIENDLY_NPC") and UnitName(unit.."target")
	if target and target ~= "" and target ~= frame.UnitName then
		local color = (db.displayTargetClass and UF:GetCasterColor(unit.."target")) or "FFdddddd"
		if db.targetStyle == "SEPARATE" then
			castBar.Name:SetText(name)
			castBar.TargetText:SetFormattedText("|c%s%s|r", color, target)
		else
			castBar.Name:SetFormattedText("%s: |c%s%s|r", name, color, target)
			castBar.TargetText:SetText("")
		end
	else
		castBar.Name:SetText(name)
		castBar.TargetText:SetText("")
	end
end

function NP:Update_TestCastBar(frame)
	local db = self.db.units[frame.UnitType].castbar
	if not db.enable or not frame.Health:IsShown() then return end

	local castBar = frame.CastBar
	local length = db.nameLength
	local name = (length and length > 0 and utf8sub(L["Casting"], 1, length)) or L["Casting"]

	if db.displayTarget then
		local color = (db.displayTargetClass and UF:GetCasterColor("player")) or "FFdddddd"
		if db.targetStyle == "SEPARATE" then
			castBar.Name:SetText(name)
			castBar.TargetText:SetFormattedText("|c%s%s|r", color, E.myname)
		else
			castBar.Name:SetFormattedText("%s: |c%s%s|r", name, color, E.myname)
			castBar.TargetText:SetText("")
		end
	else
		castBar.Name:SetText(name)
		castBar.TargetText:SetText("")
	end

	castBar.Time:SetText("3.1")
	castBar.Icon.texture:SetTexture([[Interface\Icons\Spell_Holy_Penance]])
	castBar:SetMinMaxValues(0, 1)
	castBar:SetValue(0.6)
	castBar:Show()

	self:Update_CastBarColor(frame)
end

function NP:Update_InterruptSource(frame) -- the cast and the combat log event come in any order
	local castBar = frame.CastBar
	local source = castBar.interruptSource
	if source and castBar.interruptTime and abs(castBar.interruptTime - castBar.sourceTime) < 0.5 then
		castBar.Name:SetText(source)
		castBar.interruptSource, castBar.interruptTime = nil, nil
	end
end

function NP:COMBAT_LOG_EVENT_UNFILTERED(_, _, event, sourceGUID, sourceName, _, targetGUID)
	if event ~= "SPELL_INTERRUPT" or not targetGUID or not sourceName or sourceName == "" then return end

	local frame = NP:SearchNameplateByGUID(targetGUID)
	local db = frame and NP.db.units[frame.UnitType].castbar
	if db and db.enable and db.sourceInterrupt and db.timeToHold > 0 then
		local name = match(sourceName, "([^%-]+).*")
		if db.sourceInterruptClassColor then
			local _, class = GetPlayerInfoByGUID(sourceGUID)
			local color = E:ClassColor(class)

			name = format("|c%s%s|r", color and color.colorStr or "FFdddddd", name)
		end

		frame.CastBar.interruptSource = format("%s [%s]", INTERRUPTED, name)
		frame.CastBar.sourceTime = GetTime()

		NP:Update_InterruptSource(frame)
	end
end

function NP:Update_CastBar(frame, event, unit)
	if frame == NP.TestFrame then
		NP:Update_TestCastBar(frame)
		return
	end

	local castBar = frame.CastBar
	if unit then
		if not event then
			if UnitChannelInfo(unit) then
				event = "UNIT_SPELLCAST_CHANNEL_START"
			elseif UnitCastingInfo(unit) then
				event = "UNIT_SPELLCAST_START"
			end
		end
	elseif castBar:IsShown() then
		resetAttributes(castBar)
		castBar:Hide()
	end

	if self.db.units[frame.UnitType].castbar.enable ~= true then return end
	if not frame.Health:IsShown() then return end

	if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
		local name, _, _, texture, startTime, endTime, _, _, notInterruptible = UnitCastingInfo(unit)
		event = "UNIT_SPELLCAST_START"
		if not name then
			name, _, _, texture, startTime, endTime, _, notInterruptible = UnitChannelInfo(unit)
			event = "UNIT_SPELLCAST_CHANNEL_START"
		end

		if not name then
			resetAttributes(castBar)
			castBar:Hide()
			return
		end

		endTime = endTime / 1000
		startTime = startTime / 1000

		castBar.max = endTime - startTime
		castBar.startTime = startTime
		castBar.delay = 0
		castBar.casting = event == "UNIT_SPELLCAST_START"
		castBar.channeling = event == "UNIT_SPELLCAST_CHANNEL_START"
		castBar.notInterruptible = notInterruptible
		castBar.holdTime = 0
		castBar.interrupted = nil
		castBar.spellName = name

		if castBar.casting then
			castBar.value = GetTime() - startTime
		else
			castBar.value = endTime - GetTime()
		end

		castBar:SetMinMaxValues(0, castBar.max)
		castBar:SetValue(castBar.value)

		castBar.Icon.texture:SetTexture(texture)
		castBar.Spark:Show()
		self:Update_CastBarText(frame, unit, name)
		castBar.Time:SetText()

		castBar:Show()
	elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
		if castBar:IsShown() then
			resetAttributes(castBar)
		end
	elseif event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_INTERRUPTED" then
		if castBar:IsShown() then
			castBar.Spark:Hide()
			castBar.Name:SetText(event == "UNIT_SPELLCAST_FAILED" and FAILED or INTERRUPTED)
			castBar.TargetText:SetText("")

			castBar.interruptTime = event == "UNIT_SPELLCAST_INTERRUPTED" and GetTime() or nil
			self:Update_InterruptSource(frame)

			castBar.holdTime = self.db.units[frame.UnitType].castbar.timeToHold --How long the castbar should stay visible after being interrupted, in seconds
			castBar.interrupted = true

			resetAttributes(castBar)
			castBar:SetValue(castBar.max)
		end
	elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
		if frame:IsShown() then
			local name, startTime, endTime, _
			if event == "UNIT_SPELLCAST_DELAYED" then
				name, _, _, _, startTime, endTime = UnitCastingInfo(unit)
			else
				name, _, _, _, startTime, endTime = UnitChannelInfo(unit)
			end

			if not name then
				resetAttributes(castBar)
				castBar:Hide()
				return
			end

			endTime = endTime / 1000
			startTime = startTime / 1000

			local delta
			if castBar.casting then
				delta = startTime - castBar.startTime
				castBar.value = GetTime() - startTime
			else
				delta = castBar.startTime - startTime
				castBar.value = endTime - GetTime()
			end

			if delta < 0 then
				delta = 0
			end

			self:Update_CastBarText(frame, unit, name)
			castBar.max = endTime - startTime
			castBar.startTime = startTime
			castBar.delay = castBar.delay + delta
			castBar:SetMinMaxValues(0, castBar.max)
			castBar:SetValue(castBar.value)
		end
	elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
		castBar.notInterruptible = event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE"
	end

	self:Update_CastBarColor(frame)
	self:StyleFilterUpdate(frame, "FAKE_Casting")
end

function NP:Configure_CastBar(frame)
	local db = self.db.units[frame.UnitType].castbar
	local castBar = frame.CastBar

	castBar:Size(db.width, db.height)
	castBar:ClearAllPoints()
	castBar:SetPoint(E.InversePoints[db.anchorPoint], frame, db.anchorPoint, db.xOffset, db.yOffset)

	if db.showIcon then
		castBar.Icon:Size(db.iconSize)
		castBar.Icon:ClearAllPoints()
		castBar.Icon:SetPoint(db.iconPosition == "RIGHT" and "BOTTOMLEFT" or "BOTTOMRIGHT", castBar, db.iconPosition == "RIGHT" and "BOTTOMRIGHT" or "BOTTOMLEFT", db.iconOffsetX, db.iconOffsetY)
		castBar.Icon:Show()
	else
		castBar.Icon:Hide()
	end

	castBar.Time:ClearAllPoints()
	castBar.Name:ClearAllPoints()

	castBar.Spark:SetPoint("CENTER", castBar:GetStatusBarTexture(), "RIGHT", 0, 0)
	castBar.Spark:SetHeight(db.height * 2)

	if db.textPosition == "BELOW" then
		castBar.Time:SetPoint("TOPRIGHT", castBar, "BOTTOMRIGHT", db.timeXOffset, db.timeYOffset)
		castBar.Name:SetPoint("TOPLEFT", castBar, "BOTTOMLEFT", db.textXOffset, db.textYOffset)
	elseif db.textPosition == "ABOVE" then
		castBar.Time:SetPoint("BOTTOMRIGHT", castBar, "TOPRIGHT", db.timeXOffset, db.timeYOffset)
		castBar.Name:SetPoint("BOTTOMLEFT", castBar, "TOPLEFT", db.textXOffset, db.textYOffset)
	else
		castBar.Time:SetPoint("RIGHT", castBar, "RIGHT", db.timeXOffset, db.timeYOffset)
		castBar.Name:SetPoint("LEFT", castBar, "LEFT", db.textXOffset, db.textYOffset)
	end

	castBar.Name:FontTemplate(LSM:Fetch("font", db.font), db.fontSize, db.fontOutline)
	castBar.Time:FontTemplate(LSM:Fetch("font", db.font), db.fontSize, db.fontOutline)

	if db.hideSpellName then
		castBar.Name:Hide()
	else
		castBar.Name:Show()
	end
	if db.hideTime then
		castBar.Time:Hide()
	else
		castBar.Time:Show()
	end

	if db.displayTarget and not db.hideSpellName and db.targetStyle == "SEPARATE" then
		castBar.TargetText:ClearAllPoints()
		castBar.TargetText:Point(E.InversePoints[db.targetAnchorPoint], castBar, db.targetAnchorPoint, db.targetXOffset, db.targetYOffset)
		castBar.TargetText:FontTemplate(LSM:Fetch("font", db.targetFont), db.targetFontSize, db.targetFontOutline)
		castBar.TargetText:SetJustifyH(db.targetJustifyH)
		castBar.TargetText:Show()
	else
		castBar.TargetText:Hide()
	end

	castBar:SetStatusBarTexture(LSM:Fetch("statusbar", self.db.statusbar))

	E:SetSmoothing(castBar, db.smoothbars)

	castBar.castTimeFormat = db.castTimeFormat
	castBar.channelTimeFormat = db.channelTimeFormat
end

function NP:Construct_CastBar(parent)
	local frame = CreateFrame("StatusBar", "$parentCastBar", parent)
	NP:StyleFrame(frame)
	frame:SetScript("OnUpdate", NP.Update_CastBarOnUpdate)

	frame.Icon = CreateFrame("Frame", nil, frame)
	frame.Icon.texture = frame.Icon:CreateTexture(nil, "BORDER")
	frame.Icon.texture:SetAllPoints()
	frame.Icon.texture:SetTexCoords()
	NP:StyleFrame(frame.Icon)

	frame.Time = frame:CreateFontString(nil, "OVERLAY")
	frame.Time:SetJustifyH("RIGHT")
	frame.Time:SetWordWrap(false)

	frame.Name = frame:CreateFontString(nil, "OVERLAY")
	frame.Name:SetJustifyH("LEFT")
	frame.Name:SetWordWrap(false)

	frame.TargetText = frame:CreateFontString(nil, "OVERLAY")
	frame.TargetText:FontTemplate(LSM:Fetch("font", self.db.font), self.db.fontSize, self.db.fontOutline)
	frame.TargetText:SetJustifyH("LEFT")

	frame.Spark = frame:CreateTexture(nil, "OVERLAY")
	frame.Spark:SetTexture([[Interface\CastingBar\UI-CastingBar-Spark]])
	frame.Spark:SetBlendMode("ADD")
	frame.Spark:SetSize(15, 15)

	frame.holdTime = 0
	frame.interrupted = nil

	frame:Hide()

	return frame
end