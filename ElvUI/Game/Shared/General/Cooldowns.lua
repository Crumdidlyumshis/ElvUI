local E, L, V, P, G = unpack(ElvUI)
local AB = E:GetModule("ActionBars")
local LSM = E.Libs.LSM

local next, ipairs, pairs = next, ipairs, pairs
local floor, tinsert, type = floor, tinsert, type

local GetTime = GetTime
local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc

local IsAddOnLoaded = IsAddOnLoaded

local ICON_SIZE = 36 --the normal size for an icon (don't change this)
local FONT_SIZE = 20 --the base font size to use at a scale of 1
local MIN_SCALE = 0.5 --the minimum scale we want to show cooldown counts at, anything below this will be hidden
local MIN_DURATION = 1500 --the minimum duration to show cooldown text for (in milliseconds)

function E:GetCooldownDB(module) -- the newer pages are stored inside of the global cooldown settings
	local db = module and ((E.db[module] and E.db[module].cooldown) or E.db.cooldown[module])
	return (type(db) == "table" and db) or E.db.cooldown
end

do	-- the client has no SetBlingTexture or SetDrawBling, so this draws the flash and hides the cooldown before the client shows its own star
	local BLING_DURATION = 1.5 -- skip the global cooldown

	local function BlingFinished(anim)
		anim.bling:Hide()
	end

	local function CreateBling(cooldown)
		local bling = CreateFrame("Frame", nil, cooldown:GetParent())
		bling:SetFrameStrata(cooldown:GetFrameStrata())
		bling:SetFrameLevel(cooldown:GetFrameLevel() + 2)
		bling:SetAllPoints(cooldown)
		bling:Hide()

		local texture = bling:CreateTexture(nil, "OVERLAY")
		texture:SetPoint("CENTER")
		texture:SetBlendMode("ADD")
		texture:SetAlpha(0)
		bling.texture = texture

		local anim = texture:CreateAnimationGroup()
		anim:SetScript("OnFinished", BlingFinished)
		anim.bling = bling
		bling.anim = anim

		local fadein = anim:CreateAnimation("Alpha")
		fadein:SetChange(1)
		fadein:SetDuration(0.15)
		fadein:SetOrder(1)

		local fadeout = anim:CreateAnimation("Alpha")
		fadeout:SetChange(-1)
		fadeout:SetDuration(0.35)
		fadeout:SetOrder(2)

		local rotation = anim:CreateAnimation("Rotation")
		rotation:SetDegrees(-90)
		rotation:SetDuration(0.35)
		rotation:SetOrder(2)

		cooldown.bling = bling

		return bling
	end

	function E:CooldownBling(cooldown, duration)
		local db = E:GetCooldownDB(cooldown.CooldownOverride)
		if db.hideBling == nil or cooldown.targetAura or not duration or duration <= BLING_DURATION then return end

		local alpha = cooldown:IsVisible() and cooldown:GetEffectiveAlpha() or 0
		cooldown.blingHidden = true
		cooldown:Hide()

		-- mainly used to prevent the bling from triggering when the actionbars are faded out
		if db.hideBling or alpha <= 0.5 then return end

		local bling = cooldown.bling or CreateBling(cooldown)
		bling.texture:SetTexture(db.altBling and E.Media.Textures.Star4 or E.Media.Textures.StarBurst)
		bling.texture:Size(cooldown:GetWidth() * 1.8)
		bling:Show()
		bling.anim:Stop()
		bling.anim:Play()
	end
end

function E:Cooldown_HideNumbers(cd)
	return cd.hideNumbers or (cd.duration and cd.minDuration and cd.duration <= cd.minDuration)
end

function E:Cooldown_TextThreshold(cd, timeLeft)
	if cd.parent and cd.parent.textThreshold and cd.endTime then
		return timeLeft >= cd.parent.textThreshold
	end
end

function E:Cooldown_BelowScale(cd)
	if cd.parent then
		if cd.parent.hideText then return true end
		if cd.parent.skipScale then return end
	end

	return cd.fontScale and (cd.fontScale < MIN_SCALE)
end

function E:Cooldown_OnUpdate(elapsed)
	if self.paused then return 0 end

	local forced = elapsed == -1
	if forced then
		self.nextUpdate = 0
	elseif self.nextUpdate > 0 and not (self.endCooldown and GetTime() >= self.endCooldown) then
		self.nextUpdate = self.nextUpdate - elapsed
		return 1
	end

	if not E:Cooldown_TimerEnabled(self) then
		E:Cooldown_TimerStop(self)
		return 2
	else
		local now = GetTime()

		if self.endCooldown and now >= self.endCooldown then
			E:Cooldown_TimerStop(self)

			if not forced and self.parent and self.parent.isRegisteredCooldown then
				E:CooldownBling(self.parent, self.duration)
			end
		elseif E:Cooldown_BelowScale(self) or E:Cooldown_HideNumbers(self) then
			self.text:SetText("")
			if not forced then
				self.nextUpdate = 500
			end
		elseif self.endTime then
			local timeLeft = (self.endTime - now) / (self.modRate or 1)
			if E:Cooldown_TextThreshold(self, timeLeft) then
				self.text:SetText("")
				if not forced then
					self.nextUpdate = 1
				end
			else
				local value, id, nextUpdate, remainder = E:GetTimeInfo(timeLeft, self.threshold, self.hhmmThreshold, self.mmssThreshold, self.modRate ~= 1 and self.modRate)
				if not forced then self.nextUpdate = nextUpdate end

				local style, targetAura = E.TimeFormats[id], self.targetAura and 10 or 0
				if style then
					local opt = (id < 3 and self.roundTime) or ((id == 3 or id == 4 or id == 7) and self.showSeconds)
					local which = (self.textColors and 2 or 1) + (opt and 2 or 0)
					if self.textColors then
						self.text:SetFormattedText(style[which], value, self.textColors[id + targetAura], remainder)
					else
						self.text:SetFormattedText(style[which], value, remainder)
					end
				end

				local color = not self.skipTextColor and self.timeColors[id + targetAura]
				if color then self.text:SetTextColor(color.r, color.g, color.b) end
			end
		end
	end
end

function E:Cooldown_OnSizeChanged(cd, width, force)
	local scale = width and (floor(width + 0.5) / ICON_SIZE)

	-- dont bother updating when the fontScale is the same, unless we are passing the force arg
	if scale and (scale == cd.fontScale) and (force ~= true) then return end
	cd.fontScale = scale

	-- this is needed because of skipScale variable, we wont allow a font size under the minscale
	if cd.fontScale and (cd.fontScale < MIN_SCALE) then
		scale = MIN_SCALE
	end

	if cd.customFont then -- override font
		cd.text:FontTemplate(cd.customFont, (scale * cd.customFontSize), cd.customFontOutline)
	elseif scale then -- default, no override
		cd.text:FontTemplate(nil, (scale * FONT_SIZE), "OUTLINE")
	else -- this should never happen but just incase
		cd.text:FontTemplate()
	end
end

function E:Cooldown_TimerEnabled(timer)
	if timer.forceEnabled then
		return true
	elseif timer.forceDisabled then
		return false
	elseif timer.reverseToggle ~= nil then
		return timer.reverseToggle
	else
		return E:CooldownEnabled()
	end
end

function E:Cooldown_TimerUpdate(timer)
	local status = E.Cooldown_OnUpdate(timer, -1)
	if not status then
		timer:Show()
	end
end

function E:Cooldown_TimerStop(timer)
	timer:Hide()
end

function E:Cooldown_Options(timer, db, parent)
	local threshold, colors, icolors, hhmm, mmss, fonts
	if parent and db.override then
		threshold = db.threshold
		icolors = db.useIndicatorColor and E.TimeIndicatorColors[parent.CooldownOverride]
		colors = E.TimeColors[parent.CooldownOverride]
	end

	if db.checkSeconds then
		hhmm, mmss = db.hhmmThreshold, db.mmssThreshold
	end

	timer.timeColors = colors or E.TimeColors
	timer.threshold = threshold or E.db.cooldown.threshold or E.TimeThreshold
	timer.textColors = icolors or (E.db.cooldown.useIndicatorColor and E.TimeIndicatorColors)
	timer.hhmmThreshold = hhmm or (E.db.cooldown.checkSeconds and E.db.cooldown.hhmmThreshold)
	timer.mmssThreshold = mmss or (E.db.cooldown.checkSeconds and E.db.cooldown.mmssThreshold)
	timer.targetAura = E.db.cooldown.targetAura and parent.targetAura
	timer.hideBlizzard = db.hideBlizzard or E.db.cooldown.hideBlizzard
	timer.roundTime = E.db.cooldown.roundTime
	timer.hideNumbers = db.hideNumbers
	timer.minDuration = (db.minDuration or MIN_DURATION) * 0.001

	if db.reverseCooldown ~= nil and parent.SetReverse then
		parent:SetReverse(db.reverseCooldown)
	end

	if db.reverse ~= nil then
		local enabled = E:CooldownEnabled()
		timer.reverseToggle = (enabled and not db.reverse) or (db.reverse and not enabled)
	else
		timer.reverseToggle = nil
	end

	if timer.CooldownOverride ~= "auras" then
		if (db ~= E.db.cooldown) and db.fonts and db.fonts.enable then
			fonts = db.fonts -- custom fonts override default fonts
		elseif E.db.cooldown.fonts and E.db.cooldown.fonts.enable then
			fonts = E.db.cooldown.fonts -- default global font override
		end

		if fonts and fonts.enable then
			timer.customFont = LSM:Fetch("font", fonts.font)
			timer.customFontSize = fonts.fontSize
			timer.customFontOutline = fonts.fontOutline
		else
			timer.customFont = nil
			timer.customFontSize = nil
			timer.customFontOutline = nil
		end
	end
end

function E:Cooldown_Position(timer, db, parent)
	if parent.CooldownOverride == "unitframe" then return end -- uses the position from the aura settings

	timer.text:ClearAllPoints()
	timer.text:Point(db.position or "CENTER", db.offsetX or 0, db.offsetY or 0)
end

function E:CreateCooldownTimer(parent)
	local timer = CreateFrame("Frame", nil, parent)
	timer:Hide()
	timer:SetAllPoints()
	timer.parent = parent
	parent.timer = timer

	local text = timer:CreateFontString(nil, "OVERLAY")
	text:Point("CENTER", 1, 1)
	text:SetJustifyH("CENTER")
	timer.text = text

	-- can be used to modify elements created from this function
	if parent.CooldownPreHook then
		parent.CooldownPreHook(parent)
	end

	-- cooldown override settings
	local db = E:GetCooldownDB(parent.CooldownOverride)
	E:Cooldown_Options(timer, db, parent)
	E:Cooldown_Position(timer, db, parent)

	-- prevent LibActionBar from showing blizzard CD when the CD timer is created
	if parent.CooldownOverride == "actionbar" then
		AB:ToggleCountDownNumbers(nil, nil, parent)
	end

	E:ToggleBlizzardCooldownText(parent, timer)

	-- keep an eye on the size so we can rescale the font if needed
	E:Cooldown_OnSizeChanged(timer, parent:GetWidth())
	parent:SetScript("OnSizeChanged", function(_, width)
		E:Cooldown_OnSizeChanged(timer, width)
	end)

	-- keep this after Cooldown_OnSizeChanged
	timer:SetScript("OnUpdate", E.Cooldown_OnUpdate)

	return timer
end

E.RegisteredCooldowns = {}
function E:OnSetCooldown(start, duration, modRate)
	if self.isHooked ~= 1 then return end

	local db = E:GetCooldownDB(self.CooldownOverride)
	if not self.forceDisabled and (start and duration) and (duration > (db.minDuration or MIN_DURATION) * 0.001) then
		local timer = self.timer or E:CreateCooldownTimer(self)
		timer.start = start
		timer.duration = duration
		timer.modRate = modRate
		timer.endTime = start + duration
		timer.endCooldown = timer.endTime - 0.05
		timer.paused = nil -- a new cooldown was called

		if self.blingHidden then
			self.blingHidden = nil
			self:Show()
		end

		E:Cooldown_TimerUpdate(timer)
	elseif self.timer then
		E:Cooldown_TimerStop(self.timer)
	end
end

function E:OnPauseCooldown()
	local timer = self.timer
	if timer then
		timer.paused = GetTime()
	end
end

function E:OnResumeCooldown()
	local timer = self.timer
	if timer and timer.paused then
		timer.endTime = timer.start + timer.duration + (GetTime() - timer.paused) -- calcuate time since paused
		timer.endCooldown = timer.endTime - 0.05

		timer.paused = nil

		E:Cooldown_TimerUpdate(self.timer)
	end
end

-- USED BY WEAKAURAS
function E:CooldownEnabled()
	return E.db.cooldown.enable
end

-- USED BY WEAKAURAS
function E:ToggleCooldown(cooldown, switch)
	cooldown.isHooked = switch and 1 or 0

	if cooldown.timer then
		if switch then
			E:Cooldown_TimerUpdate(cooldown.timer)
		else
			E:Cooldown_TimerStop(cooldown.timer)
		end
	end
end

-- USED BY WEAKAURAS
function E:RegisterCooldown(cooldown, module)
	if not cooldown.isHooked then
		hooksecurefunc(cooldown, "SetCooldown", E.OnSetCooldown)

		if cooldown.Pause then
			hooksecurefunc(cooldown, "Pause", E.OnPauseCooldown)
			hooksecurefunc(cooldown, "Resume", E.OnResumeCooldown)
		end
	end

	E:ToggleCooldown(cooldown, true)

	if not cooldown.isRegisteredCooldown then
		if module then
			cooldown.CooldownOverride = module
		else
			module = cooldown.CooldownOverride or "global"
		end

		if not E.RegisteredCooldowns[module] then
			E.RegisteredCooldowns[module] = {}
		end

		tinsert(E.RegisteredCooldowns[module], cooldown)
		cooldown.isRegisteredCooldown = true

		local db = E:GetCooldownDB(cooldown.CooldownOverride)
		if db.reverseCooldown ~= nil and cooldown.SetReverse then
			cooldown:SetReverse(db.reverseCooldown)
		end
	end
end

function E:ToggleBlizzardCooldownText(cd, timer, request)
	-- we should hide the blizzard cooldown text when ours are enabled
	if timer and cd and cd.SetHideCountdownNumbers then
		local forceHide = cd.hideText or timer.hideBlizzard
		if request then
			return forceHide or E:Cooldown_TimerEnabled(timer)
		else
			cd:SetHideCountdownNumbers(forceHide or E:Cooldown_TimerEnabled(timer))
		end
	end
end

function E:UpdateCooldownOverride(module)
	local cooldowns = (module and E.RegisteredCooldowns[module])
	if not cooldowns or not next(cooldowns) then return end

	local blizzText
	for _, parent in ipairs(cooldowns) do
		local which = parent.CooldownOverride
		local db = E:GetCooldownDB(which)
		if db then
			local timer = parent.isHooked and parent.isRegisteredCooldown and parent.timer
			local cd = timer or parent

			-- cooldown override settings
			E:Cooldown_Options(cd, db, parent)

			-- update font on cooldowns
			if timer and cd then -- has a parent, these are timers from RegisterCooldown
				E:Cooldown_OnSizeChanged(cd, parent:GetWidth(), true)
				E:Cooldown_Position(cd, db, parent)

				if cd:IsShown() then
					E:Cooldown_TimerUpdate(cd)
				end

				E:ToggleBlizzardCooldownText(parent, cd)
				if (not blizzText) and parent.CooldownOverride == "actionbar" then
					blizzText = true
				end
			elseif cd.text then
				if cd.customFont then
					cd.text:FontTemplate(cd.customFont, cd.customFontSize, cd.customFontOutline)
				elseif parent.CooldownOverride == "auras" then
					-- parent.auraType defined in `A:UpdateHeader` and `A:CreateIcon`
					local fontDB = parent.auraType and E.db.auras[parent.auraType]
					if fontDB and fontDB.timeFont then
						cd.text:FontTemplate(LSM:Fetch("font", fontDB.timeFont), fontDB.timeFontSize, fontDB.timeFontOutline)
					end
				end

				-- force update top aura cooldowns
				if parent.CooldownOverride == "auras" then
					E.Cooldown_OnUpdate(parent, -1)
				elseif cd.nextUpdate then -- let the nameplate auras update next frame
					cd.nextUpdate = 0
				end
			end
		end
	end

	if blizzText and AB.handledBars then
		for _, bar in pairs(AB.handledBars) do
			if bar then
				AB:ToggleCountDownNumbers(bar)
			end
		end
	end
end

do
	local function RGB(db) return E:CopyTable({r = 1, g = 1, b = 1}, db) end
	local function HEX(db) return E:RGBToHex(db.r, db.g, db.b) end
	local dummy9th = "|cFFffffff"

	function E:GetCooldownColors(db)
		if not db then db = E.db.cooldown end -- just incase someone calls this without a first arg use the global
		local ab = E.db.actionbar.cooldown -- used only for target aura colors, they get pushed into the main table

		return
		--> time colors (0 - 9) <-- 7 is mod rate, which is different from text colors (as mod rate has no indicator)
		RGB(db.daysColor),
		RGB(db.hoursColor),
		RGB(db.minutesColor),
		RGB(db.secondsColor),
		RGB(db.expiringColor),
		RGB(db.mmssColor),
		RGB(db.hhmmColor),
		RGB(db.modRateColor),
		RGB(ab.targetAuraColor),
		RGB(ab.expiringAuraColor),
		--> text colors (0 - 9) <--
		HEX(db.daysIndicator),
		HEX(db.hoursIndicator),
		HEX(db.minutesIndicator),
		HEX(db.secondsIndicator),
		HEX(db.expireIndicator),
		HEX(db.mmssColorIndicator),
		HEX(db.hhmmColorIndicator),
		HEX(ab.targetAuraIndicator),
		HEX(ab.expiringAuraIndicator),
		dummy9th -- this shouldn't happen but ya know :)
	end
end

function E:UpdateCooldownSettings(module)
	local db, timeColors, textColors, _ = E.db.cooldown, E.TimeColors, E.TimeIndicatorColors

	-- update the module timecolors if the config called it but ignore "global" and "all":
	-- global is the main call from config, all is the core file calls
	local isModule = module and (module ~= "global" and module ~= "all") and E:GetCooldownDB(module) ~= db
	if isModule then
		if not timeColors[module] then timeColors[module] = {} end
		if not textColors[module] then textColors[module] = {} end
		db, timeColors, textColors = E:GetCooldownDB(module), timeColors[module], textColors[module]
	end

	--> color for TIME that has X remaining <--
	timeColors[0], -- daysColor
	timeColors[1], -- hoursColor
	timeColors[2], -- minutesColor
	timeColors[3], -- secondsColor
	timeColors[4], -- expiringColor
	timeColors[5], -- mmssColor [MM:SS]
	timeColors[6], -- hhmmColor [HH:MM]
	timeColors[7], -- modRateColor
	timeColors[8], -- targetAuraColor
	timeColors[9], -- expiringAuraColor
	--> color for TEXT that has X remaining <--
	textColors[0], -- daysIndicator
	textColors[1], -- hoursIndicator
	textColors[2], -- minutesIndicator
	textColors[3], -- secondsIndicator
	textColors[4], -- expireIndicator
	textColors[5], -- mmssColorIndicator
	textColors[6], -- hhmmColorIndicator
	textColors[7], -- targetAuraIndicator
	textColors[8], -- expiringAuraIndicator
	textColors[9], -- dummy9th
	_ = E:GetCooldownColors(db)

	if module == "actionbar" then	-- special population for target aura as they only have 2 colors (expiring or not)
		for i = 10, 14 do			-- but have other states like days, mins, etc. so we need to move the colors properly
			local timec = E:CopyTable({}, timeColors[i == 14 and 9 or 8]) -- 14 is expiring otherwise use target aura color for all
			local textc = textColors[i == 14 and 8 or 7] -- same deal

			timeColors[i] = timec
			textColors[i] = textc

			E.TimeColors[i] = timec
			E.TimeIndicatorColors[i] = textc
		end
	end

	if AB.Initialized and (module == "global" or module == "actionbar") then
		AB:SetAuraCooldowns(E.db.cooldown.targetAura)
	end

	if isModule then
		E:UpdateCooldownOverride(module)
	elseif module == "global" then -- this is only a call from the config change
		for key in pairs(E.RegisteredCooldowns) do
			E:UpdateCooldownOverride(key)
		end
	elseif module == "all" then -- okay update the other override settings if it was one of the core file calls
		E:UpdateCooldownSettings("bags")
		E:UpdateCooldownSettings("nameplates")
		E:UpdateCooldownSettings("actionbar")
		E:UpdateCooldownSettings("unitframe")
		E:UpdateCooldownSettings("auras")
		E:UpdateCooldownSettings("aurabars")
		E:UpdateCooldownSettings("totemtracker")

		if IsAddOnLoaded('WeakAuras') then
			E:UpdateCooldownSettings('WeakAuras')
		end
	end
end
