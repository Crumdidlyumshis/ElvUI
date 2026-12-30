local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local LSM = E.Libs.LSM
local ElvUF = E.oUF

local unpack = unpack
local abs, min, max = math.abs, math.min, math.max
local hooksecurefunc = hooksecurefunc
local utf8sub = string.utf8sub

local CreateFrame = CreateFrame
local UnitIsPlayer = UnitIsPlayer
local UnitClass = UnitClass
local UnitReaction = UnitReaction
local UnitCanAttack = UnitCanAttack
local UnitName = UnitName

local INVERT_ANCHORPOINT = {
	TOPLEFT = "BOTTOMRIGHT",
	LEFT = "RIGHT",
	BOTTOMLEFT = "TOPRIGHT",
	RIGHT = "LEFT",
	TOPRIGHT = "BOTTOMLEFT",
	BOTTOMRIGHT = "TOPLEFT",
	CENTER = "CENTER",
	TOP = "BOTTOM",
	BOTTOM = "TOP"
}

local ticks = {}

do -- StatusBar:SetReverseFill does not exist on 3.3.5a, draw the fill with our own texture instead
	local function UpdateFill(castbar)
		if not castbar.reverseFill then return end

		local _, maxValue = castbar:GetMinMaxValues()
		local progress = maxValue > 0 and max(0, min(1, castbar:GetValue() / maxValue)) or 0

		castbar.ReverseTexture:SetTexCoord(1 - progress, 1, 0, 1)
		castbar.ReverseTexture:SetWidth(max(castbar:GetWidth() * progress, 0.001))
	end

	local function UpdateTexture(castbar, texture)
		castbar.ReverseTexture:SetTexture(texture)

		if castbar.reverseFill then
			castbar:GetStatusBarTexture():SetAlpha(0)
		end
	end

	local function UpdateColor(castbar, r, g, b, a)
		castbar.ReverseTexture:SetVertexColor(r, g, b, a or 1)

		if castbar.reverseFill then
			castbar:GetStatusBarTexture():SetAlpha(0)
		end
	end

	function UF:Castbar_SetReverseFill(castbar, reverse)
		if reverse and not castbar.ReverseTexture then
			castbar.ReverseTexture = castbar:CreateTexture(nil, "ARTWORK")
			castbar.ReverseTexture:SetPoint("TOPRIGHT")
			castbar.ReverseTexture:SetPoint("BOTTOMRIGHT")

			hooksecurefunc(castbar, "SetStatusBarTexture", UpdateTexture)
			hooksecurefunc(castbar, "SetStatusBarColor", UpdateColor)

			castbar:HookScript("OnValueChanged", UpdateFill)
			castbar:HookScript("OnMinMaxChanged", UpdateFill)
			castbar:HookScript("OnSizeChanged", UpdateFill)
		end

		castbar.reverseFill = reverse
		castbar:GetStatusBarTexture():SetAlpha(reverse and 0 or 1)

		if castbar.ReverseTexture then
			castbar.ReverseTexture:SetShown(reverse)
			UpdateFill(castbar)
		end
	end
end

function UF:Construct_Castbar(frame, moverName)
	local castbar = CreateFrame("StatusBar", nil, frame)
	castbar:OffsetFrameLevel(30, frame.RaisedElementParent) --Make it appear above everything else
	self.statusbars[castbar] = true
	castbar.CustomDelayText = self.CustomCastDelayText
	castbar.CustomTimeText = self.CustomTimeText
	castbar.PostCastStart = self.PostCastStart
	castbar.PostCastStop = self.PostCastStop
	castbar.PostCastInterruptible = self.PostCastInterruptible
	castbar.PostCastFail = UF.PostCastFail

	castbar:SetClampedToScreen(true)
	castbar:CreateBackdrop(nil, nil, nil, self.thinBorders, true)

	castbar.Time = castbar:CreateFontString(nil, "OVERLAY")
	castbar.Time:Point("RIGHT", castbar, "RIGHT", -4, 0)
	castbar.Time:SetTextColor(0.84, 0.75, 0.65)
	castbar.Time:SetJustifyH("RIGHT")
	castbar.Time:FontTemplate()

	castbar.Text = castbar:CreateFontString(nil, "OVERLAY")
	castbar.Text:Point("LEFT", castbar, "LEFT", 4, 0)
	castbar.Text:SetTextColor(0.84, 0.75, 0.65)
	castbar.Text:SetJustifyH("LEFT")
	castbar.Text:SetWordWrap(false)
	castbar.Text:FontTemplate()

	castbar.Spark_ = castbar:CreateTexture(nil, "OVERLAY")
	castbar.Spark_:SetTexture(E.media.blankTex)
	castbar.Spark_:SetBlendMode("ADD")
	castbar.Spark_:SetVertexColor(0.9, 0.9, 0.9, 0.6)
	castbar.Spark_:Width(2)

	--Set to castbar.SafeZone
	castbar.LatencyTexture = castbar:CreateTexture(nil, "OVERLAY")
	castbar.LatencyTexture:SetTexture(E.media.blankTex)
	castbar.LatencyTexture:SetVertexColor(0.69, 0.31, 0.31, 0.75)

	castbar.bg = castbar:CreateTexture(nil, "BORDER")
	castbar.bg:SetAllPoints()
	castbar.bg:SetTexture(E.media.blankTex)
	castbar.bg:Show()

	local button = CreateFrame("Frame", nil, castbar)
	local holder = CreateFrame("Frame", nil, castbar)
	button:SetTemplate(nil, nil, nil, self.thinBorders, true)

	castbar.Holder = holder
	--these are placeholder so the mover can be created.. it will be changed.
	castbar.Holder:Point("TOPLEFT", frame, "BOTTOMLEFT", 0, -(frame.BORDER - frame.SPACING))
	castbar:Point("BOTTOMLEFT", castbar.Holder, "BOTTOMLEFT", frame.BORDER, frame.BORDER)
	button:Point("RIGHT", castbar, "LEFT", -E.Spacing*3, 0)

	if moverName then
		local name = frame:GetName()
		local configName = string.lower(string.gsub(name, "^ElvUF_", ""))
		E:CreateMover(castbar.Holder, name.."CastbarMover", moverName, nil, -6, nil, "ALL,SOLO", nil, "unitframe,individualUnits,"..configName..",castbar")
	end

	local icon = button:CreateTexture(nil, "ARTWORK")
	local offset = frame.BORDER --use frame.BORDER since it may be different from E.Border due to forced thin borders
	icon:SetInside(nil, offset, offset)
	icon.bg = button

	--Set to castbar.Icon
	castbar.ButtonIcon = icon

	return castbar
end

function UF:Configure_Castbar(frame)
	if not frame.VARIABLES_SET then return end
	local castbar = frame.Castbar
	local db = frame.db

	if db.castbar.enable then
		if not frame:IsElementEnabled("Castbar") then
			frame:EnableElement("Castbar")
		end

		castbar:Width(db.castbar.width - ((frame.BORDER+frame.SPACING)*2))
		castbar:Height(db.castbar.height - ((frame.BORDER+frame.SPACING)*2))
		castbar.Holder:Width(db.castbar.width)
		castbar.Holder:Height(db.castbar.height)

		local color = E.db.unitframe.colors.borderColor
		castbar.ButtonIcon.bg:SetBackdropBorderColor(color.r, color.g, color.b)

		local oSC = castbar.Holder:GetScript("OnSizeChanged")
		if oSC then oSC(castbar.Holder) end

		if db.castbar.strataAndLevel and db.castbar.strataAndLevel.useCustomStrata then
			castbar:SetFrameStrata(db.castbar.strataAndLevel.frameStrata)
		end

		if db.castbar.strataAndLevel and db.castbar.strataAndLevel.useCustomLevel then
			castbar:SetFrameLevel(db.castbar.strataAndLevel.frameLevel)
		end

		castbar.timeToHold = db.castbar.timeToHold

		E:SetSmoothing(castbar, db.castbar.smoothbars)
		UF:Castbar_SetReverseFill(castbar, db.castbar.reverse)

		--Latency
		if frame.unitframeType == "player" and db.castbar.latency then
			castbar.SafeZone = castbar.LatencyTexture
			castbar.LatencyTexture:Show()
		else
			castbar.SafeZone = nil
			castbar.LatencyTexture:Hide()
		end

		--Font Options
		local customFont = db.castbar.customTextFont
		if customFont.enable then
			castbar.Text:FontTemplate(LSM:Fetch("font", customFont.font), customFont.fontSize, customFont.fontStyle)
		else
			UF:Update_FontString(castbar.Text)
		end

		customFont = db.castbar.customTimeFont
		if customFont.enable then
			castbar.Time:FontTemplate(LSM:Fetch("font", customFont.font), customFont.fontSize, customFont.fontStyle)
		else
			UF:Update_FontString(castbar.Time)
		end

		local textColor = E:UpdateClassColor(db.castbar.textColor)
		castbar.Text:SetTextColor(textColor.r, textColor.g, textColor.b)
		castbar.Time:SetTextColor(textColor.r, textColor.g, textColor.b)

		castbar.Text:Point("LEFT", castbar, "LEFT", db.castbar.xOffsetText, db.castbar.yOffsetText)
		castbar.Time:Point("RIGHT", castbar, "RIGHT", db.castbar.xOffsetTime, db.castbar.yOffsetTime)

		castbar.Text:SetAlpha(db.castbar.hideName and 0 or 1)
		castbar.Time:SetAlpha(db.castbar.hideTime and 0 or 1)

		--Icon
		if db.castbar.icon then
			castbar.Icon = castbar.ButtonIcon
			castbar.Icon:SetTexCoords()

			if not db.castbar.iconAttached then
				castbar.Icon.bg:Size(db.castbar.iconSize)
			else
				if db.castbar.insideInfoPanel and frame.USE_INFO_PANEL then
					castbar.Icon.bg:Size(db.infoPanel.height - frame.SPACING*2)
				else
					castbar.Icon.bg:Size(db.castbar.height - frame.SPACING*2)
				end

				castbar:Width(db.castbar.width - castbar.Icon.bg:GetWidth() - (frame.BORDER + frame.SPACING*5))
			end

			castbar.Icon.bg:Show()
		else
			castbar.ButtonIcon.bg:Hide()
			castbar.Icon = nil
		end

		if db.castbar.spark then
			castbar.Spark = castbar.Spark_
			castbar.Spark:ClearAllPoints()
			castbar.Spark:Point(db.castbar.reverse and 'LEFT' or 'RIGHT', db.castbar.reverse and castbar.ReverseTexture or castbar:GetStatusBarTexture())
			castbar.Spark:Point('BOTTOM')
			castbar.Spark:Point('TOP')
		elseif castbar.Spark then
			castbar.Spark:Hide()
			castbar.Spark = nil
		end

		castbar:ClearAllPoints()
		if db.castbar.insideInfoPanel and frame.USE_INFO_PANEL then
			if not db.castbar.iconAttached then
				castbar:SetInside(frame.InfoPanel, 0, 0)
			else
				local iconWidth = db.castbar.icon and (castbar.Icon.bg:GetWidth() - frame.BORDER) or 0
				if frame.ORIENTATION == "RIGHT" then
					castbar:Point("TOPLEFT", frame.InfoPanel, "TOPLEFT")
					castbar:Point("BOTTOMRIGHT", frame.InfoPanel, "BOTTOMRIGHT", -iconWidth - frame.SPACING*3, 0)
				else
					castbar:Point("TOPLEFT", frame.InfoPanel, "TOPLEFT", iconWidth + frame.SPACING*3, 0)
					castbar:Point("BOTTOMRIGHT", frame.InfoPanel, "BOTTOMRIGHT")
				end
			end

			if db.castbar.spark then
				castbar.Spark:Height(db.infoPanel and db.infoPanel.height * 2) -- Grab the height from the infopanel.
			end

			if castbar.Holder.mover then
				E:DisableMover(castbar.Holder.mover:GetName())
			end
		else
			local isMoved = E:HasMoverBeenMoved(frame:GetName().."CastbarMover") or not castbar.Holder.mover
			if not isMoved then
				castbar.Holder.mover:ClearAllPoints()
			end

			local positions = db.castbar.positionsGroup
			if positions then
				castbar.Holder:ClearAllPoints()
				castbar.Holder:Point(E.InversePoints[positions.anchorPoint], frame, positions.anchorPoint, positions.xOffset, positions.yOffset - (frame.BORDER - frame.SPACING))
			end

			castbar:ClearAllPoints()
			if frame.ORIENTATION ~= "RIGHT" then
				castbar:Point("BOTTOMRIGHT", castbar.Holder, "BOTTOMRIGHT", -(frame.BORDER+frame.SPACING), frame.BORDER+frame.SPACING)
				if not isMoved then
					castbar.Holder.mover:Point("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -(frame.BORDER - frame.SPACING))
				end
			else
				castbar:Point("BOTTOMLEFT", castbar.Holder, "BOTTOMLEFT", frame.BORDER+frame.SPACING, frame.BORDER+frame.SPACING)
				if not isMoved then
					castbar.Holder.mover:Point("TOPLEFT", frame, "BOTTOMLEFT", 0, -(frame.BORDER - frame.SPACING))
				end
			end

			if castbar.Holder.mover then
				E:EnableMover(castbar.Holder.mover:GetName())
			end
		end

		if not db.castbar.iconAttached and db.castbar.icon then
			local attachPoint = db.castbar.iconAttachedTo == "Frame" and frame or frame.Castbar
			local anchorPoint = db.castbar.iconPosition
			castbar.Icon.bg:ClearAllPoints()
			castbar.Icon.bg:Point(INVERT_ANCHORPOINT[anchorPoint], attachPoint, anchorPoint, db.castbar.iconXOffset, db.castbar.iconYOffset)
		elseif db.castbar.icon then
			castbar.Icon.bg:ClearAllPoints()
			if frame.ORIENTATION == "RIGHT" then
				castbar.Icon.bg:Point("LEFT", castbar, "RIGHT", frame.SPACING*3, 0)
			else
				castbar.Icon.bg:Point("RIGHT", castbar, "LEFT", -frame.SPACING*3, 0)
			end
		end

		--Adjust tick heights
		castbar.tickHeight = castbar:GetHeight()

		if db.castbar.ticks then --Only player unitframe has this
			--Set tick width and color
			castbar.tickWidth = db.castbar.tickWidth
			castbar.tickColor = db.castbar.tickColor

			for i = 1, #ticks do
				ticks[i]:SetVertexColor(castbar.tickColor.r, castbar.tickColor.g, castbar.tickColor.b, castbar.tickColor.a)
				ticks[i]:Width(castbar.tickWidth)
			end
		end

		local customColor = db.castbar.customColor
		if customColor and customColor.enable then
			E:UpdateClassColor(customColor.color)
			E:UpdateClassColor(customColor.colorNoInterrupt)
			E:UpdateClassColor(customColor.colorInterrupted)

			castbar.custom_backdrop = customColor.useCustomBackdrop and E:UpdateClassColor(customColor.colorBackdrop)
			UF:ToggleTransparentStatusBar(customColor.transparent, castbar, castbar.bg, true, customColor.invertColors, db.castbar.reverse)
		else
			castbar.custom_backdrop = UF.db.colors.customcastbarbackdrop and UF.db.colors.castbar_backdrop
			UF:ToggleTransparentStatusBar(UF.db.colors.transparentCastbar, castbar, castbar.bg, true, UF.db.colors.invertCastbar, db.castbar.reverse)
		end
	else
		if not db.castbar.enable and frame:IsElementEnabled("Castbar") then
			frame:DisableElement("Castbar")

			if castbar.Holder.mover then
				E:DisableMover(castbar.Holder.mover:GetName())
			end
		end
	end
end

function UF:CustomCastDelayText(duration)
	local db = self:GetParent().db
	if not (db and db.castbar) then return end
	db = db.castbar.format

	if self.channeling then
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f |cffaf5050%.2f|r", abs(duration - self.max), self.delay)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%.2f|r", abs(duration - self.max), self.max, self.delay)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f |cffaf5050%.2f|r", duration, self.delay)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%.2f|r", duration, self.max, self.delay)
		end
	else
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f |cffaf5050%s %.2f|r", duration, "+", self.delay)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%s %.2f|r", duration, self.max, "+", self.delay)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f |cffaf5050%s %.2f|r", abs(duration - self.max), "+", self.delay)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.2f |cffaf5050%s %.2f|r", abs(duration - self.max), self.max, "+", self.delay)
		end
	end
end

function UF:CustomTimeText(duration)
	local db = self:GetParent().db
	if not (db and db.castbar) then return end
	db = db.castbar.format

	if self.channeling then
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f", abs(duration - self.max))
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.2f", abs(duration - self.max), self.max)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f", duration)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.2f", duration, self.max)
		end
	else
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f", duration)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.2f", duration, self.max)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f", abs(duration - self.max))
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.2f", abs(duration - self.max), self.max)
		end
	end
end

function UF:HideTicks()
	for i = 1, #ticks do
		ticks[i]:Hide()
	end
end

function UF:SetCastTicks(frame, numTicks)
	UF:HideTicks()
	if numTicks and numTicks <= 0 then return end
	local w = frame:GetWidth()
	local d = w / numTicks

	for i = 1, numTicks do
		if not ticks[i] then
			ticks[i] = frame:CreateTexture(nil, "OVERLAY")
			ticks[i]:SetTexture(E.media.normTex)
			E:RegisterStatusBar(ticks[i])
			ticks[i]:SetVertexColor(frame.tickColor.r, frame.tickColor.g, frame.tickColor.b, frame.tickColor.a)
			ticks[i]:Width(frame.tickWidth)
		end

		ticks[i]:Height(frame.tickHeight)
		ticks[i]:ClearAllPoints()
		ticks[i]:Point("RIGHT", frame, "LEFT", d * i, 0)
		ticks[i]:Show()
	end
end

function UF:GetInterruptColor(db, unit)
	local colors = ElvUF.colors
	local customColor = db and db.castbar and db.castbar.customColor
	local custom, r, g, b = customColor and customColor.enable and customColor, colors.castColor[1], colors.castColor[2], colors.castColor[3]

	if (self.notInterruptible and unit ~= "player") and UnitCanAttack("player", unit) then
		if custom and custom.colorNoInterrupt then
			return custom.colorNoInterrupt.r, custom.colorNoInterrupt.g, custom.colorNoInterrupt.b
		else
			return colors.castNoInterrupt[1], colors.castNoInterrupt[2], colors.castNoInterrupt[3]
		end
	elseif ((custom and custom.useClassColor) or (not custom and UF.db.colors.castClassColor)) and UnitIsPlayer(unit) then
		local _, Class = UnitClass(unit)
		local t = Class and colors.class[Class]
		if t then return t[1], t[2], t[3] end
	elseif (custom and custom.useReactionColor) or (not custom and UF.db.colors.castReactionColor) then
		local Reaction = UnitReaction(unit, "player")
		local t = Reaction and colors.reaction[Reaction]
		if t then return t[1], t[2], t[3] end
	elseif custom then
		return custom.color.r, custom.color.g, custom.color.b
	end

	return r, g, b
end

function UF:GetCasterColor(unit)
	if not unit then return end

	local _, className = UnitClass(unit)
	local classColor = className and E:ClassColor(className)
	if classColor then
		return classColor.colorStr
	end
end

function UF:PostCastStart(unit)
	local parent = self:GetParent()
	local db = parent.db
	if not db or not db.castbar then return end

	if unit == "vehicle" then unit = "player" end

	local spellName = self.spellName
	local length = db.castbar.nameLength
	local name = (length and length > 0 and utf8sub(spellName, 1, length)) or spellName
	local target = db.castbar.displayTarget and ((parent.unitframeType == "player" and self.curTarget) or ((parent.unitframeType == "pet" or parent.unitframeType == "boss") and UnitName(unit.."target")))
	if target and target ~= "" and (parent.unitframeType == "player" or target ~= UnitName(unit)) then
		local color = db.castbar.displayTargetClass and UF:GetCasterColor(target)
		self.Text:SetFormattedText("%s: |c%s%s|r", name, color or "FFdddddd", target)
	elseif name ~= spellName then
		self.Text:SetText(name)
	end

	-- Get length of Time, then calculate available length for Text
	local timeWidth = self.Time:GetStringWidth()
	local textSpace = self:GetWidth() - db.castbar.xOffsetText + db.castbar.xOffsetTime - 2
	local textWidth = textSpace - timeWidth
	local textStringWidth = self.Text:GetStringWidth()

	if timeWidth == 0 or textStringWidth == 0 then
		E:Delay(0.05, function() -- Delay may need tweaking
			textWidth = textSpace - self.Time:GetStringWidth()
			textStringWidth = self.Text:GetStringWidth()
			if textWidth > 0 then self.Text:Width(min(textWidth, textStringWidth)) end
		end)
	else
		self.Text:Width(min(textWidth, textStringWidth))
	end

	self.unit = unit

	if self.channeling and db.castbar.ticks and unit == "player" then
		local unitframe = E.global.unitframe
		local baseTicks = unitframe.ChannelTicks[self.spellName]

		if baseTicks then
			UF:SetCastTicks(self, baseTicks)
			self.hadTicks = true
		else
			UF:HideTicks()
		end
	end

	if self.SafeZone then
		if db.castbar.reverse then
			self.SafeZone:ClearAllPoints()
			self.SafeZone:Point("TOP")
			self.SafeZone:Point("BOTTOM")
			self.SafeZone:Point(self.casting and "LEFT" or "RIGHT")
		end

		self.SafeZone:Show()
	end

	self:SetStatusBarColor(UF.GetInterruptColor(self, db, unit))
end

function UF:PostCastStop(unit)
	if self.hadTicks and unit == "player" then
		UF:HideTicks()
		self.hadTicks = false
	end
end

function UF:PostCastFail()
	local db = self:GetParent().db
	local customColor = db and db.castbar and db.castbar.customColor
	local color = (customColor and customColor.enable and customColor.colorInterrupted) or UF.db.colors.castInterruptedColor
	self:SetStatusBarColor(color.r, color.g, color.b)

	if self.SafeZone then
		self.SafeZone:Hide()
	end
end

function UF:PostCastInterruptible(unit)
	if unit == "vehicle" or unit == "player" then return end

	local db = self:GetParent().db
	if not db or not db.castbar then return end

	self:SetStatusBarColor(UF.GetInterruptColor(self, db, unit))
end