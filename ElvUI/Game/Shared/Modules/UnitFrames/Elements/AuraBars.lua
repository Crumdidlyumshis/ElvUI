local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local LSM = E.Libs.LSM

--Lua functions
local ipairs, max, select, unpack = ipairs, math.max, select, unpack
local strmatch, tinsert = strmatch, tinsert
--WoW API / Variables
local CreateFrame = CreateFrame
local UnitIsPlayer = UnitIsPlayer
local UnitPlayerControlled = UnitPlayerControlled
local RAID_CLASS_COLORS = RAID_CLASS_COLORS

local function OnMouseUp(bar, button)
	if button == "RightButton" then
		UF.Aura_OnClick(bar)
	end
end

function UF:Construct_AuraBars(bar)
	bar:CreateBackdrop(nil, nil, nil, nil, true)
	bar:SetScript("OnMouseUp", OnMouseUp)

	bar.spark:SetTexture(E.media.blankTex)
	bar.spark:SetVertexColor(0.9, 0.9, 0.9, 0.6)
	bar.spark:Width(2)

	bar.icon:CreateBackdrop(nil, nil, nil, nil, true)
	bar.icon:SetTexCoord(unpack(E.TexCoords))

	UF.statusbars[bar] = true
	UF:Update_StatusBar(bar)

	UF:Configure_FontString(bar.timeText)
	UF:Configure_FontString(bar.nameText)

	bar.nameText:SetJustifyH("LEFT")
	bar.nameText:SetJustifyV("MIDDLE")
	bar.nameText:Point("RIGHT", bar.timeText, "LEFT", -4, 0)
	bar.nameText:SetWordWrap(false)

	bar.bg = bar:CreateTexture(nil, "BORDER")
	bar.bg:Show()

	-- support cooldown override
	if not bar.isRegisteredCooldown then
		bar.CooldownOverride = "aurabars"
		bar.isRegisteredCooldown = true

		if not E.RegisteredCooldowns.aurabars then E.RegisteredCooldowns.aurabars = {} end
		tinsert(E.RegisteredCooldowns.aurabars, bar)
	end

	E:Cooldown_Options(bar, E:GetCooldownDB("aurabars"), bar)
	UF:AuraBars_UpdateBar(bar)
end

function UF.AuraBars_UpdateTime(bar, timeLeft)
	if E:Cooldown_HideNumbers(bar) then
		bar.timeText:SetText("")
		return
	end

	local value, id, _, remainder = E:GetTimeInfo(timeLeft, bar.threshold, bar.hhmmThreshold, bar.mmssThreshold)
	local style = E.TimeFormats[id]
	if style then
		local which = (bar.textColors and 2 or 1) + (id < 3 and bar.roundTime and 2 or 0)
		if bar.textColors then
			bar.timeText:SetFormattedText(style[which], value, bar.textColors[id], remainder)
		else
			bar.timeText:SetFormattedText(style[which], value, remainder)
		end
	end

	local color = bar.timeColors[id]
	if color then
		bar.timeText:SetTextColor(color.r, color.g, color.b)
	end
end

function UF:AuraBars_UpdateBar(bar)
	local bars = bar:GetParent()
	local reverse = not not bars.reverseFill
	bar.db = bars.db

	E:SetSmoothing(bar, bars.db and bars.db.smoothbars)

	UF:SetReverseFill(bar, reverse)
	bar:SetStatusBarTexture(bar.isTransparent and "" or LSM:Fetch("statusbar", UF.db.statusbar))

	bar.spark:ClearAllPoints()
	bar.spark:Point(reverse and "LEFT" or "RIGHT", reverse and bar.ReverseTexture or bar:GetStatusBarTexture())
	bar.spark:Point("BOTTOM")
	bar.spark:Point("TOP")

	bar.icon:ClearAllPoints()
	bar.icon:Point("RIGHT", bar, "LEFT", -bars.barSpacing, 0)
	bar:SetHitRectInsets(-(bars.height + bars.barSpacing), 0, 0, 0) -- the icon shows the tooltip too

	UF:Update_FontString(bar.timeText)
	UF:Update_FontString(bar.nameText)
end

function UF:Construct_AuraBarHeader(frame)
	local auraBar = CreateFrame("Frame", frame:GetName().."AuraBars", frame)
	auraBar:OffsetFrameLevel(10, frame.RaisedElementParent) --Make them appear above any text element
	auraBar:SetSize(1, 1)

	auraBar.CustomTime = UF.AuraBars_UpdateTime
	auraBar.PreUpdate = UF.PreUpdate_AuraBars
	auraBar.PreSetPosition = UF.SortAuras
	auraBar.PostCreateBar = UF.Construct_AuraBars
	auraBar.PostUpdateBar = UF.PostUpdateBar_AuraBars
	auraBar.PostUpdate = UF.PostUpdate_AuraBars
	auraBar.CustomFilter = UF.AuraFilter

	auraBar.maxBars = 0 --oUF updates this before Configure_AuraBars, show nothing until then
	auraBar.sparkEnabled = true
	auraBar.type = "aurabar"

	return auraBar
end

local moverNames = {
	player = {"ElvUF_PlayerAuraMover", L["Player Aura Bars"]},
	target = {"ElvUF_TargetAuraMover", L["Target Aura Bars"]},
	pet = {"ElvUF_PetAuraMover", L["Pet Aura Bars"]},
	focus = {"ElvUF_FocusAuraMover", L["Focus Aura Bars"]}
}

local function GetColor(color)
	if E:CheckClassColor(color.r, color.g, color.b) then
		return E.myclass == "PRIEST" and E.PriestColors or (CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[E.myclass] or RAID_CLASS_COLORS[E.myclass])
	end

	return color
end

function UF:Configure_AuraBars(frame)
	if not frame.VARIABLES_SET then return end

	local bars = frame.AuraBars
	local db = frame.db.aurabar
	bars.db = db

	if db.enable then
		local below = db.anchorPoint == "BELOW"
		local detached = db.attachTo == "DETACHED"

		--The height and width of the options include the borders
		bars.border = E:Scale(frame.BORDER)
		bars.height = max(1, E:Scale(db.height) - (bars.border * 2))
		bars.maxBars = db.maxBars
		bars.growth = below and "DOWN" or "UP"
		bars.initialAnchor = below and "TOPLEFT" or "BOTTOMLEFT"
		bars.barSpacing = bars.border + E:Scale(frame.SPACING*3)
		bars.spacing = bars.barSpacing + E:Scale(db.spacing)
		bars.xOffset = bars.border + bars.height + bars.barSpacing
		bars.yOffset = bars.border + E:Scale(1) -- 1 is connecting pixel
		bars.reverseFill = db.reverseFill
		bars.forceShow = frame.forceShowAuras
		bars.friendlyAuraType = db.friendlyAuraType
		bars.enemyAuraType = db.enemyAuraType
		bars.scaleTime = db.uniformThreshold
		bars.disableMouse = db.clickThrough
		bars.tooltipAnchor = db.tooltipAnchorType
		bars.tooltipAnchorX = db.tooltipAnchorX
		bars.tooltipAnchorY = db.tooltipAnchorY
		bars.buffColor = GetColor(UF.db.colors.auraBarBuff)
		bars.debuffColor = GetColor(UF.db.colors.auraBarDebuff)

		if not frame:IsElementEnabled("AuraBars") then
			frame:EnableElement("AuraBars")
		end

		for _, bar in ipairs(bars) do
			UF:AuraBars_UpdateBar(bar)
		end

		if not bars.Holder then
			local holder = CreateFrame("Frame", nil, bars)
			holder:Point("BOTTOM", frame, "TOP", 0, 0)
			holder:Size(db.detachedWidth, db.height)
			bars.Holder = holder

			local mover = moverNames[frame.unitframeType]
			E:CreateMover(holder, mover[1], mover[2], nil, nil, nil, "ALL,SOLO", nil, "unitframe,individualUnits,"..frame.unitframeType..",auraGroup,aurabar")
		end

		bars:ClearAllPoints()
		bars:Show()

		if detached then
			E:EnableMover(bars.Holder.mover.name)
			bars.Holder:Size(db.detachedWidth, db.height)

			bars.attachedTo, bars.widthOffset = bars.Holder, 0
			bars:Point(bars.initialAnchor, bars.Holder, bars.initialAnchor, 0, below and 1 or -1)
		else
			E:DisableMover(bars.Holder.mover.name)

			local attachTo = frame
			if db.attachTo == "BUFFS" then
				attachTo = frame.Buffs
			elseif db.attachTo == "DEBUFFS" then
				attachTo = frame.Debuffs
			elseif db.attachTo == "PLAYER_AURABARS" and ElvUF_Player then
				attachTo = ElvUF_Player.AuraBars
			end

			local anchorPoint, anchorTo = "BOTTOM", "TOP"
			if below then
				anchorPoint, anchorTo = "TOP", "BOTTOM"
			end

			local spacing = (((db.attachTo == "FRAME" and 3) or (db.attachTo == "PLAYER_AURABARS" and 4) or 2) * frame.SPACING)
			local border = (((db.attachTo == "FRAME" or db.attachTo == "PLAYER_AURABARS") and 2 or 1) * frame.BORDER)
			local yOffset = spacing - border + db.yOffset
			if below then
				yOffset = -yOffset
			end

			local xOffset = (db.attachTo == "FRAME" and frame.SPACING or 0)
			local offsetLeft = xOffset + ((db.attachTo == "FRAME" and ((anchorTo == "TOP" and frame.ORIENTATION ~= "LEFT") or (anchorTo == "BOTTOM" and frame.ORIENTATION == "LEFT"))) and frame.POWERBAR_OFFSET or 0)
			local offsetRight = -xOffset - ((db.attachTo == "FRAME" and ((anchorTo == "TOP" and frame.ORIENTATION ~= "RIGHT") or (anchorTo == "BOTTOM" and frame.ORIENTATION == "RIGHT"))) and frame.POWERBAR_OFFSET or 0)

			bars.attachedTo, bars.widthOffset = attachTo, E:Scale(offsetRight) - E:Scale(offsetLeft)
			bars:Point(anchorPoint.."LEFT", attachTo, anchorTo.."LEFT", offsetLeft, yOffset)
			bars:Point(anchorPoint.."RIGHT", attachTo, anchorTo.."RIGHT", offsetRight, yOffset)
		end
	elseif frame:IsElementEnabled("AuraBars") then
		frame:DisableElement("AuraBars")
		bars:Hide()

		if bars.Holder then
			E:DisableMover(bars.Holder.mover.name)
		end
	end
end

function UF:PreUpdate_AuraBars()
	if not self.db then return end

	local width = self.attachedTo:GetWidth() + self.widthOffset
	self:SetWidth(width) -- other bars can be attached to these
	self.width = max(1, width - self.xOffset - self.border)
end

function UF:PostUpdate_AuraBars()
	local visible = self.visibleAuras -- other bars can be attached to these, so keep the height of what is shown
	self:Height(visible > 0 and (self.yOffset + self.border + (visible * self.height) + ((visible - 1) * self.spacing)) or 1)
end

function UF:GetFilterNameInfo(name)
	local block = strmatch(name, "^block([^,]*)")
	local allow = strmatch(name, "^allow([^,]*)")

	if block or allow then
		name = block or allow
	end

	local friend = strmatch(name, "^Friendly:([^,]*)")
	local enemy = strmatch(name, "^Enemy:([^,]*)")

	return friend or enemy or name, friend, enemy, block, allow
end

do
	local specialOldNames = { -- also in Options Core
		nonPersonal = "NonPersonal",
		notCastByUnit = "NotCastByUnit",
		notDispellable = "NotDispellable"
	}

	local cache = {}
	function UF:GetFilterData(filter) -- this runs for each aura, so only split a name once
		local data = cache[filter]
		if not data then
			local real, friend, enemy, block, allow = UF:GetFilterNameInfo(filter)
			data = { real = real, name = specialOldNames[real] or real, block = block, allow = allow, enemy = enemy, friend = friend }

			cache[filter] = data
		end

		return data
	end
end

function UF:CheckFilter(name, caster, spellID, isFriend, isPlayer, isUnit, allowDuration, noDuration, canDispell, ...)
	if not allowDuration then return false end

	local castByPlayer = caster and UnitPlayerControlled(caster)
	for i = 1, select("#", ...) do
		local data = UF:GetFilterData((select(i, ...)))
		local skip = (data.friend and not isFriend) or (data.enemy and isFriend)
		if not skip then -- skip when the friend check doesnt pass
			local custom = E.global.unitframe.aurafilters[data.real]
			if custom then -- Custom Filters
				local list = custom.spells
				local spell = list and (list[spellID] or list[name])
				if spell and spell.enable then
					if not data.allow and not data.block then
						return custom.type ~= "Blacklist", spell.priority
					else
						return not data.block, spell.priority
					end
				end
			else -- Special Filters
				local filterName = data.name
				if (filterName == "Personal" and isPlayer)
				or (filterName == "NonPersonal" and not isPlayer)
				or (filterName == "Mount" and E.MountIDs[spellID])
				or (filterName == "Boss" and caster and strmatch(caster, "^boss%d"))
				or (filterName == "MyPet" and caster == "pet")
				or (filterName == "OtherPet" and castByPlayer and caster ~= "pet" and not UnitIsPlayer(caster))
				or (filterName == "CastByUnit" and caster and isUnit)
				or (filterName == "NotCastByUnit" and caster and not isUnit)
				or (filterName == "Dispellable" and canDispell)
				or (filterName == "NoDuration" and noDuration)
				or (filterName == "NotDispellable" and not canDispell)
				or (filterName == "CastByNPC" and not castByPlayer)
				or (filterName == "CastByPlayers" and castByPlayer) then
					return not data.block
				end
			end
		end
	end
end

function UF:PostUpdateBar_AuraBars(_, bar, _, _, _, _, debuffType) -- unit, bar, index, position, duration, expiration, debuffType, isStealable
	local spellID, spellName = bar.spellID, bar.spell
	local auraColors = E.global.unitframe.AuraBarColors
	local custom = auraColors[spellID] or auraColors[spellName]
	local colors = custom and custom.enable and custom.color

	if not colors and UF.db.colors.auraBarTurtle and (E.global.unitframe.aurafilters.TurtleBuffs.spells[spellID] or E.global.unitframe.aurafilters.TurtleBuffs.spells[spellName]) then
		colors = UF.db.colors.auraBarTurtleColor
	end

	if not colors then
		if bar.filter == "HARMFUL" then
			colors = (UF.db.colors.auraBarByType and debuffType ~= "none" and DebuffTypeColor[debuffType]) or self.debuffColor
		else
			colors = self.buffColor
		end
	end

	local text = (self.db and self.db.abbrevName and E.TagFunctions.Abbrev(spellName)) or spellName
	if bar.count > 1 then
		bar.nameText:SetFormattedText("[%d] %s", bar.count, text)
	else
		bar.nameText:SetText(text)
	end

	bar.custom_backdrop = UF.db.colors.customaurabarbackdrop and UF.db.colors.aurabar_backdrop

	if (UF.db.colors.transparentAurabars and not bar.isTransparent) or (bar.isTransparent and (not UF.db.colors.transparentAurabars or bar.invertColors ~= UF.db.colors.invertAurabars)) then
		UF:ToggleTransparentStatusBar(UF.db.colors.transparentAurabars, bar, bar.bg, nil, UF.db.colors.invertAurabars, self.reverseFill)
	elseif not bar.bg:GetTexture() then
		UF:Update_StatusBar(bar.bg, UF.db.colors.transparentAurabars and E.media.blankTex or LSM:Fetch("statusbar", UF.db.statusbar))
	end

	UF:SetStatusBarBackdropPoints(bar, self.reverseFill and bar.ReverseTexture or bar:GetStatusBarTexture(), bar.bg, nil, self.reverseFill)

	bar:SetStatusBarColor(colors.r, colors.g, colors.b)

	if not bar.hookedColor then
		UF.UpdateBackdropTextureColor(bar, colors.r, colors.g, colors.b)
	end
end