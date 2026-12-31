local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local LSM = E.Libs.LSM
local ElvUF = E.oUF

local unpack = unpack
local next = next
local abs = math.abs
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
	castbar.TickLines = {}

	castbar:SetClampedToScreen(true)
	castbar:CreateBackdrop(nil, nil, nil, self.thinBorders, true)

	castbar.Time = castbar:CreateFontString(nil, "OVERLAY")
	castbar.Time:Point("RIGHT", castbar, "RIGHT", -4, 0)
	castbar.Time:SetTextColor(0.84, 0.75, 0.65)
	castbar.Time:SetJustifyH("RIGHT")
	castbar.Time:SetWordWrap(false)
	castbar.Time:FontTemplate()

	castbar.Text = castbar:CreateFontString(nil, "OVERLAY")
	castbar.Text:Point("LEFT", castbar, "LEFT", 4, 0)
	castbar.Text:Point("RIGHT", castbar.Time, "LEFT", -4, 0)
	castbar.Text:SetTextColor(0.84, 0.75, 0.65)
	castbar.Text:SetJustifyH("LEFT")
	castbar.Text:SetWordWrap(false)
	castbar.Text:FontTemplate()

	--Set to castbar.SafeZone
	castbar.LatencyTexture = castbar:CreateTexture(nil, "OVERLAY")
	castbar.LatencyTexture:SetTexture(E.media.blankTex)
	castbar.LatencyTexture:SetVertexColor(0.69, 0.31, 0.31, 0.75)

	castbar.Spark_ = castbar:CreateTexture(nil, "OVERLAY")
	castbar.Spark_:SetTexture(E.media.blankTex)
	castbar.Spark_:SetVertexColor(0.9, 0.9, 0.9, 0.6)
	castbar.Spark_:SetBlendMode("ADD")
	castbar.Spark_:Width(2)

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

	castbar.mergeCrafts = db.castbar.mergeCrafts

	if db.castbar.enable then
		local overlay = db.castbar.overlayOnFrame
		local anchor = ((overlay == "Health") or (overlay == "Power" and frame.USE_POWERBAR) or (overlay == "InfoPanel" and frame.USE_INFO_PANEL)) and frame[overlay]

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

		castbar:SetFrameStrata(db.castbar.strataAndLevel and db.castbar.strataAndLevel.useCustomStrata and db.castbar.strataAndLevel.frameStrata or "LOW")

		if db.castbar.strataAndLevel and db.castbar.strataAndLevel.useCustomLevel then
			castbar:SetFrameLevel(db.castbar.strataAndLevel.frameLevel)
		elseif frame.RaisedElementParent then
			castbar:OffsetFrameLevel(30, frame.RaisedElementParent)
		end

		castbar.timeToHold = db.castbar.timeToHold

		E:SetSmoothing(castbar, db.castbar.smoothbars)
		UF:SetReverseFill(castbar, db.castbar.reverse)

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
				if anchor and overlay == "InfoPanel" then
					castbar.Icon.bg:Size(db.infoPanel.height - frame.SPACING*2)
				elseif anchor then
					castbar.Icon.bg:Size(anchor:GetHeight() + frame.BORDER*2)
				else
					castbar.Icon.bg:Size(db.castbar.height - frame.SPACING*2)
				end

				castbar:Width(db.castbar.width - (db.castbar.height + frame.BORDER) - (frame.BORDER + frame.SPACING))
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
		if anchor then
			if not db.castbar.iconAttached then
				castbar:SetInside(anchor, 0, 0)
			else
				local iconWidth = db.castbar.icon and (castbar.Icon.bg:GetWidth() - frame.BORDER) or 0
				if frame.ORIENTATION == "RIGHT" then
					castbar:Point("TOPLEFT", anchor, "TOPLEFT")
					castbar:Point("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -iconWidth - frame.SPACING*3, 0)
				else
					castbar:Point("TOPLEFT", anchor, "TOPLEFT", iconWidth + frame.SPACING*3, 0)
					castbar:Point("BOTTOMRIGHT", anchor, "BOTTOMRIGHT")
				end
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

		if db.castbar.ticks then --Only player unitframe has this
			--Set tick width and color
			castbar.tickWidth = db.castbar.tickWidth
			castbar.tickColor = db.castbar.tickColor

			for _, tick in next, castbar.TickLines do
				tick:SetVertexColor(castbar.tickColor.r, castbar.tickColor.g, castbar.tickColor.b, castbar.tickColor.a)
				tick:Width(castbar.tickWidth)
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
			self.Time:SetFormattedText("%.1f |cffaf5050%.1f|r", abs(duration - self.max), self.delay)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.1f |cffaf5050%.1f|r", abs(duration - self.max), self.max, self.delay)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f |cffaf5050%.1f|r", duration, self.delay)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.1f |cffaf5050%.1f|r", duration, self.max, self.delay)
		end
	else
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f |cffaf5050%s %.1f|r", duration, "+", self.delay)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.1f |cffaf5050%s %.1f|r", duration, self.max, "+", self.delay)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f |cffaf5050%s %.1f|r", abs(duration - self.max), "+", self.delay)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.1f |cffaf5050%s %.1f|r", abs(duration - self.max), self.max, "+", self.delay)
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
			self.Time:SetFormattedText("%.1f / %.1f", abs(duration - self.max), self.max)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f", duration)
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.1f", duration, self.max)
		end
	else
		if db == "CURRENT" then
			self.Time:SetFormattedText("%.1f", duration)
		elseif db == "CURRENTMAX" then
			self.Time:SetFormattedText("%.1f / %.1f", duration, self.max)
		elseif db == "REMAINING" then
			self.Time:SetFormattedText("%.1f", abs(duration - self.max))
		elseif db == "REMAININGMAX" then
			self.Time:SetFormattedText("%.1f / %.1f", abs(duration - self.max), self.max)
		end
	end
end

function UF:HideTicks(frame)
	for _, tick in next, frame.TickLines do
		tick:Hide()
	end
end

function UF:SetCastTicks(frame, numTicks)
	UF:HideTicks(frame)

	if numTicks and numTicks <= 0 then return end

	local offset = frame:GetWidth() / numTicks

	for i = 1, numTicks - 1 do
		local tick = frame.TickLines[i]
		if not tick then
			tick = frame:CreateTexture(nil, "OVERLAY")
			tick:SetTexture(E.media.blankTex)
			tick:Width(frame.tickWidth)
			frame.TickLines[i] = tick
		end

		tick:SetVertexColor(frame.tickColor.r, frame.tickColor.g, frame.tickColor.b, frame.tickColor.a)
		tick:ClearAllPoints()
		tick:Point("TOP")
		tick:Point("BOTTOM")
		tick:Point("RIGHT", frame, "LEFT", offset * i, 0)
		tick:Show()
	end
end

function UF:GetInterruptColor(db, unit)
	local colors = ElvUF.colors
	local customColor = db and db.castbar and db.castbar.customColor
	local custom, r, g, b = customColor and customColor.enable and customColor, colors.castColor[1], colors.castColor[2], colors.castColor[3]

	if self.notInterruptible and (UnitIsPlayer(unit) or (unit ~= "player" and UnitCanAttack("player", unit))) then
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
	local target = db.castbar.displayTarget and ((parent.unitframeType == "player" and self.curTarget) or (parent.unitframeType ~= "player" and UnitName(unit.."target")))
	if target and target ~= "" and (parent.unitframeType == "player" or target ~= UnitName(unit)) then
		-- a name only works as a unit for group members on 3.3.5a
		local targetUnit = (parent.unitframeType ~= "player" and unit.."target") or (target == UnitName("target") and "target") or target
		local color = db.castbar.displayTargetClass and UF:GetCasterColor(targetUnit)
		self.Text:SetFormattedText("%s: |c%s%s|r", name, color or "FFdddddd", target)
	elseif name ~= spellName then
		self.Text:SetText(name)
	end

	self.unit = unit

	if self.channeling and db.castbar.ticks and unit == "player" then
		local unitframe = E.global.unitframe
		local baseTicks = unitframe.ChannelTicks[self.spellName]

		if baseTicks then
			UF:SetCastTicks(self, baseTicks)
			self.hadTicks = true
		else
			UF:HideTicks(self)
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
		UF:HideTicks(self)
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