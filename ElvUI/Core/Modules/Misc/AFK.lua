local E, L, V, P, G = unpack(ElvUI)
local AFK = E:GetModule('AFK')
local CH = E:GetModule('Chat')

local _G = _G
local floor, random = floor, random
local unpack = unpack
local tostring, pcall, type = tostring, pcall, type
local format, strsub, strlower, strmatch, gsub = format, strsub, strlower, strmatch, gsub

local CloseAllWindows = CloseAllWindows
local CreateFrame = CreateFrame
local GetBattlefieldStatus = GetBattlefieldStatus
local GetGuildInfo = GetGuildInfo
local GetTime = GetTime
local InCombatLockdown = InCombatLockdown
local IsInGuild = IsInGuild
local IsShiftKeyDown = IsShiftKeyDown
local MoveViewLeftStart = MoveViewLeftStart
local MoveViewLeftStop = MoveViewLeftStop
local Screenshot = Screenshot
local UIParent = UIParent
local UnitCastingInfo = UnitCastingInfo
local UnitIsAFK = UnitIsAFK

local Chat_GetChatCategory = Chat_GetChatCategory
local ChatHistory_GetAccessID = ChatHistory_GetAccessID

local CinematicFrame = _G.CinematicFrame
local MovieFrame = _G.MovieFrame
local DNDstr = _G.DND
local AFKstr = _G.AFK

local CAMERA_SPEED = 0.035
local DEFAULT_ANIMATION = 'dance'
local PART_TIME = 4000 -- ms, how long to stay with one part at least

local animations = {
	-- without a duration it plays once, otherwise it repeats and stops at the end of the pass that reaches it
	wave = { id = 67, facing = 6, wait = 40 }, -- start animation
	dance = { id = 69, facing = 6, wait = 30, duration = 300 },
	salute = { id = 113, facing = 6, wait = 30 },
	talk = { id = 60, facing = 6.2, wait = 15, duration = 10 },
	shy = { id = 83, facing = 6.2, wait = 30 },
	roar = { id = 74, facing = 6, wait = 30 }
}

-- Length (ms) of the animations from the models, there is no way to ask the client for these on 3.3.5a.
-- Most dances are split into parts: { length, first roll, last roll, links }, the client rolls which one to play.
-- Each part repeats without a visible seam but looks different from the others, so the links say when to switch:
-- { next part, time to leave this one, time to enter the next one }, where the poses are closest to each other.
local lengths = {
	bloodelffemale = { wave = 2300, dance = {
		{ 5867, 0, 10921, { { 3, 150, 250 } } },
		{ 7234, 10922, 21843, { { 3, 150, 250 } } },
		{ 4267, 21844, 32765, { { 1, 250, 150 }, { 2, 250, 150 } } }
	}, salute = 2567, talk = { { 4000, 0, 16382 }, { 2067, 16383, 32765 } }, shy = 2566, roar = 1900 },
	bloodelfmale = { wave = 1333, dance = {
		{ 7300, 0, 10921, { { 3, 7200, 650 } } },
		{ 6400, 10922, 13651, { { 5, 6050, 0 } } },
		{ 7134, 13652, 19112, { { 1, 650, 7200 }, { 5, 150, 3700 } } },
		{ 867, 19113, 30034, { { 5, 700, 2600 } } },
		{ 3833, 30035, 32764, { { 2, 3833, 6050 }, { 3, 3700, 150 }, { 4, 2600, 700 } } }
	}, salute = 1833, talk = 2000, shy = 3866, roar = 1500 },
	draeneifemale = { wave = 2867, dance = {
		{ 3667, 0, 4679, { { 3, 750, 6150 } } },
		{ 6000, 10922, 18721, { { 3, 1600, 2750 } } },
		{ 7334, 21844, 32763, { { 1, 6150, 750 }, { 2, 2750, 1600 } } }
	}, salute = 3333, talk = 3000, shy = 3166, roar = 2167 },
	draeneimale = { wave = 2666, dance = {
		{ 3166, 0, 10921, { { 2, 3100, 2650 } } },
		{ 7333, 10922, 21843, { { 1, 2650, 3100 }, { 3, 4650, 100 } } },
		{ 3266, 21844, 32765, { { 2, 100, 4650 } } }
	}, salute = 2666, talk = 3334, shy = 3333, roar = 3500 },
	dwarffemale = { wave = 2000, dance = {
		{ 800, 0, 10921, { { 2, 700, 1450 } } },
		{ 1600, 10922, 21843, { { 1, 1450, 700 }, { 3, 1400, 150 } } },
		{ 866, 21844, 32765, { { 2, 150, 1400 } } }
	}, salute = 1666, talk = 2000, shy = 4533, roar = 3300 },
	dwarfmale = { wave = 2000, dance = {
		{ 3000, 0, 8190, { { 2, 150, 150 }, { 3, 400, 200 } } },
		{ 1000, 8191, 16381, { { 1, 150, 150 } } },
		{ 1000, 16382, 24572, { { 1, 200, 400 }, { 4, 750, 0 } } },
		{ 1133, 24573, 32763, { { 3, 1133, 750 } } }
	}, salute = 1667, talk = 2000, shy = 4534, roar = 3000 },
	gnomefemale = { wave = 2833, dance = {
		{ 5500, 0, 3388, { { 4, 5500, 0 } } },
		{ 2967, 3389, 14687, { { 4, 50, 50 } } },
		{ 6666, 14688, 25986, { { 4, 50, 50 } } },
		{ 4166, 25987, 32765, { { 1, 4166, 0 }, { 2, 50, 50 }, { 3, 50, 50 } } }
	}, salute = 1500, talk = 4000, shy = 6600, roar = 2334 },
	gnomemale = { wave = 2833, dance = {
		{ 5534, 0, 3275, { { 2, 5500, 0 }, { 3, 5500, 0 }, { 4, 5500, 0 }, { 5, 5534, 0 } } },
		{ 2167, 3276, 9828, { { 1, 2167, 5500 } } },
		{ 1000, 9829, 11466, { { 1, 1000, 5500 }, { 5, 1000, 0 } } },
		{ 2000, 11467, 13650, { { 1, 2000, 5500 }, { 5, 2000, 0 } } },
		{ 2000, 13651, 32766, { { 1, 2000, 0 }, { 3, 2000, 0 }, { 4, 2000, 0 } } }
	}, salute = 1500, talk = 4000, shy = 6166, roar = 2334 },
	humanfemale = { wave = 2667, dance = {
		{ 2133, 0, 10921, { { 2, 900, 3900 } } },
		{ 6333, 10922, 21843, { { 1, 3900, 900 }, { 3, 1000, 1300 } } },
		{ 1333, 21844, 32765, { { 2, 1300, 1000 } } }
	}, salute = 2000, talk = 2667, shy = 2000, roar = 3000 },
	humanmale = { wave = 2667, dance = {
		{ 2133, 0, 6552, { { 2, 200, 2200 }, { 3, 800, 300 }, { 4, 250, 50 }, { 5, 800, 800 } } },
		{ 2667, 6553, 13105, { { 1, 2200, 200 } } },
		{ 934, 13106, 19658, { { 1, 300, 800 }, { 4, 250, 50 }, { 5, 300, 800 } } },
		{ 1733, 19659, 26211, { { 1, 50, 250 }, { 3, 50, 250 }, { 5, 100, 250 } } },
		{ 2667, 26212, 32764, { { 1, 800, 800 }, { 3, 800, 300 }, { 4, 250, 100 } } }
	}, salute = 1533, talk = 2000, shy = 4533, roar = 3333 },
	nightelffemale = { wave = 2000, dance = {
		{ 4800, 0, 10921, { { 2, 350, 5750 } } },
		{ 6733, 10922, 21843, { { 1, 5750, 350 }, { 3, 50, 550 } } },
		{ 4800, 21844, 32765, { { 2, 550, 50 } } }
	}, salute = 2067, talk = 2100, shy = 3167, roar = 2067 },
	nightelfmale = { wave = 1334, dance = 8333, salute = 1733, talk = 2000, shy = 4000, roar = 2666 },
	orcfemale = { wave = 1333, dance = {
		{ 2667, 0, 10921, { { 2, 2500, 1650 } } },
		{ 2000, 10922, 21843, { { 1, 1650, 2500 }, { 3, 250, 1150 } } },
		{ 1333, 21844, 32765, { { 2, 1150, 250 } } }
	}, salute = 1667, talk = 2000, shy = 4533, roar = 3300 },
	orcmale = { wave = 1667, dance = {
		{ 2134, 0, 7280, { { 2, 50, 450 }, { 3, 650, 50 }, { 5, 650, 0 } } },
		{ 933, 13109, 14561, { { 1, 450, 50 }, { 3, 50, 50 }, { 5, 100, 100 } } },
		{ 2000, 19662, 21842, { { 1, 50, 650 }, { 2, 50, 50 }, { 5, 2000, 0 } } },
		{ 2000, 22938, 29123, { { 5, 50, 1600 } } },
		{ 1666, 29491, 32763, { { 1, 1666, 650 }, { 2, 100, 100 }, { 3, 1666, 0 }, { 4, 1600, 50 } } }
	}, salute = 1833, talk = 2000, shy = 4533, roar = 3000 },
	scourgefemale = { wave = 1500, dance = 4000, salute = 1666, talk = 2000, shy = 1334, roar = 2000 },
	scourgemale = { wave = 2000, dance = {
		{ 533, 0, 8190, { { 2, 250, 200 }, { 3, 250, 0 } } },
		{ 1067, 8191, 16381, { { 1, 200, 250 }, { 3, 800, 350 }, { 4, 750, 700 } } },
		{ 1067, 16382, 24572, { { 1, 1067, 250 }, { 2, 350, 800 } } },
		{ 1867, 24573, 32763, { { 2, 700, 750 } } }
	}, salute = 1833, talk = 2667, shy = 3500, roar = 3400 },
	taurenfemale = { wave = 2500, dance = 10667, salute = 2000, talk = 2934, shy = 4533, roar = 3300 },
	taurenmale = { wave = 2500, dance = {
		{ 1067, 0, 13652, { { 3, 750, 1200 } } },
		{ 1334, 13653, 27305, { { 3, 1150, 1050 } } },
		{ 1333, 27306, 32766, { { 1, 1200, 750 }, { 2, 1050, 1150 } } }
	}, salute = 1833, talk = 2934, shy = 4534, roar = 2667 },
	trollfemale = { wave = 2500, dance = {
		{ 2133, 0, 8190, { { 2, 2100, 550 }, { 3, 2100, 100 } } },
		{ 2533, 8191, 16381, { { 1, 550, 2100 }, { 4, 1250, 950 } } },
		{ 2600, 16382, 24572, { { 1, 100, 2100 } } },
		{ 2666, 24573, 32763, { { 2, 950, 1250 } } }
	}, salute = 1833, talk = 2500, shy = 4000, roar = 2333 },
	trollmale = { wave = 2667, dance = {
		{ 5400, 0, 1091, { { 2, 1600, 1400 } } },
		{ 2666, 1092, 19662, { { 1, 1400, 1600 }, { 3, 50, 0 }, { 6, 300, 300 } } },
		{ 2667, 19663, 22938, { { 2, 2667, 50 }, { 4, 2667, 2650 } } },
		{ 2667, 22939, 26214, { { 3, 2650, 0 } } },
		{ 2666, 26215, 29490, { { 6, 2650, 0 } } },
		{ 2333, 29491, 32766, { { 2, 300, 300 }, { 5, 2333, 2650 } } }
	}, salute = 2200, talk = 2500, shy = 4834, roar = 2667 }
}

local ignoreKeys = {
	LALT = true,
	LSHIFT = true,
	RSHIFT = true,
}
local printKeys = {
	PRINTSCREEN = true,
}

if E.isMacClient then
	printKeys[_G.KEY_PRINTSCREEN_MAC] = true
end

-- create these early and set the chat as moveable so the drag sticks
local afk = CreateFrame('Frame', 'ElvUIAFKFrame')
local chat = CreateFrame('ScrollingMessageFrame', 'ElvUIAFKChat', afk)
local bottom = CreateFrame('Frame', nil, afk)
chat:SetMovable(true)

AFK.AFKMode = afk
afk.chat = chat
afk.bottom = bottom

function AFK:GetAnimation(key)
	if not key then key = E.db.general.afkAnimation end -- check selected animation

	local animation = animations[key] and key or DEFAULT_ANIMATION
	return animations[animation], animation
end

do	-- SetSequenceTime plays a random part of an animation, every time it is called. It rolls with the same
	-- generator as random, so follow the generator to know the next roll and only call it when that is our part.
	local MULTIPLIER, INCREMENT, MODULUS, SHIFT = 214013, 2531011, 2^31, 2^16
	local MAX_STEPS, MAX_ROLLS = 500, 2000
	local state

	local function NextState(value)
		return (value * MULTIPLIER + INCREMENT) % MODULUS
	end

	local function Roll()
		return floor(random() * 32767 + 0.5)
	end

	local function FindState()
		local first, second = Roll(), Roll()

		if state then -- something else could have rolled since last time
			local value = state
			for _ = 1, MAX_STEPS do
				value = NextState(value)

				if floor(value / SHIFT) == first then
					local nextValue = NextState(value)
					if floor(nextValue / SHIFT) == second then
						return nextValue
					end
				end
			end
		end

		local third = Roll()
		for low = 0, SHIFT - 1 do
			local value = NextState(first * SHIFT + low)
			if floor(value / SHIFT) == second then
				value = NextState(value)

				if floor(value / SHIFT) == third then
					return value
				end
			end
		end
	end

	function AFK:RollPart(low, high)
		state = FindState()
		if not state then return end

		for _ = 1, MAX_ROLLS do
			local value = NextState(state)
			local roll = floor(value / SHIFT)

			state = value

			if roll >= low and roll <= high then
				return true -- the next roll is ours
			end

			random()
		end
	end
end

function AFK:GetLength(model)
	local path = model:GetModel()
	local name = type(path) == 'string' and strmatch(strlower(path), '([^\\/]+)%.%w+$')
	local info = name and lengths[name]

	return info and info[model.curAnimation]
end

function AFK:SetPart(model, parts, index)
	local links = parts[index][4]
	local link = links and links[random(#links)]
	if link and #links > 1 and link[1] == model.animPart then -- not right back to the one before
		link = links[(link == links[1] and 2) or 1]
	end

	model.animPart = index
	model.animLink = link
	model.partTime = 0

	return parts[index]
end

function AFK:SetAnimation(key)
	local options, animation = AFK:GetAnimation(key)

	local model = bottom.model
	model.curAnimation = animation
	model.duration = options.duration
	model.idleDuration = options.wait
	model.startTime = GetTime()
	model.isIdle = nil
	model.animID = options.id
	model.animTime = 0
	model.animPart = nil

	model:SetFacing(options.facing)
end

function AFK:UpdateTimer()
	local time = GetTime() - self.startTime
	bottom.time:SetFormattedText('%02d:%02d', floor(time/60), time % 60)
end

function AFK:CameraSpin(status)
	if status and E.db.general.afkSpin then
		MoveViewLeftStart(CAMERA_SPEED)
	else
		MoveViewLeftStop()
	end
end

function AFK:SetAFK(status)
	if status then
		AFK:CameraSpin(status)

		CloseAllWindows()

		afk:Show()
		UIParent:Hide()

		if IsInGuild() then
			local guildName, guildRankName = GetGuildInfo('player')
			bottom.guild:SetFormattedText('%s-%s', guildName, guildRankName)
		else
			bottom.guild:SetText(L["No Guild"])
		end

		bottom.model:SetUnit('player')
		AFK:SetAnimation('wave')

		AFK.startTime = GetTime()
		AFK.timer = AFK:ScheduleRepeatingTimer('UpdateTimer', 1)

		bottom.LogoTop:SetVertexColor(unpack(E.media.rgbvaluecolor))
		chat:RegisterEvent('CHAT_MSG_WHISPER')
		chat:RegisterEvent('CHAT_MSG_BN_WHISPER')
		chat:RegisterEvent('CHAT_MSG_BN_CONVERSATION')
		chat:RegisterEvent('CHAT_MSG_GUILD')

		AFK.isAFK = true
	elseif AFK.isAFK then
		UIParent:Show()
		afk:Hide()

		AFK:CameraSpin()
		AFK:CancelTimer(AFK.timer)
		AFK:CancelTimer(AFK.animTimer)

		bottom.time:SetText('00:00')
		chat:UnregisterAllEvents()
		chat:Clear()

		AFK.isAFK = false
	end
end

function AFK:OnEvent(event, arg1)
	if event == 'PLAYER_REGEN_ENABLED' then
		AFK:UnregisterEvent(event)
	elseif event == 'UPDATE_BATTLEFIELD_STATUS' or event == 'PLAYER_REGEN_DISABLED' or event == 'LFG_PROPOSAL_SHOW' then
		if event ~= 'UPDATE_BATTLEFIELD_STATUS' or (GetBattlefieldStatus(arg1) == 'confirm') then
			AFK:SetAFK(false)
		end

		if event == 'PLAYER_REGEN_DISABLED' then
			AFK:RegisterEvent('PLAYER_REGEN_ENABLED', 'OnEvent')
		end

		return
	elseif (not E.db.general.afk) or (event == 'PLAYER_FLAGS_CHANGED' and arg1 ~= 'player') or (InCombatLockdown() or CinematicFrame:IsShown() or MovieFrame:IsShown()) then
		return
	elseif UnitCastingInfo('player') then
		AFK:ScheduleTimer('OnEvent', 30)
		return -- Don't activate afk if player is crafting stuff, check back in 30 seconds
	end

	AFK:SetAFK(UnitIsAFK('player'))
end

function AFK:Chat_OnMouseWheel(delta)
	if delta == 1 then
		if IsShiftKeyDown() then
			self:ScrollToTop()
		else
			self:ScrollUp()
		end
	elseif delta == -1 then
		if IsShiftKeyDown() then
			self:ScrollToBottom()
		else
			self:ScrollDown()
		end
	end
end

function AFK:Chat_OnEvent(event, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10, arg11, arg12, arg13)
	local chatType = strsub(event, 10)
	local info = _G.ChatTypeInfo[chatType]

	local coloredName
	if event == 'CHAT_MSG_BN_WHISPER' then
		coloredName = CH:GetBNFriendColor(arg2, arg13)
	else
		coloredName = CH:GetColoredName(event, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10, arg11, arg12, arg13)
	end

	local chatTarget
	local chatGroup = Chat_GetChatCategory(chatType)
	if chatGroup == 'BN_CONVERSATION' then
		chatTarget = tostring(arg8)
	elseif chatGroup == 'WHISPER' or chatGroup == 'BN_WHISPER' then
		if not(strsub(arg2, 1, 2) == '|K') then
			chatTarget = arg2:upper()
		else
			chatTarget = arg2
		end
	end

	local playerLink
	if chatType ~= 'BN_WHISPER' and chatType ~= 'BN_CONVERSATION' then
		playerLink = '|Hplayer:'..arg2..':'..arg11..':'..chatGroup..(chatTarget and ':'..chatTarget or '')..'|h'
	else
		playerLink = '|HBNplayer:'..arg2..':'..arg13..':'..arg11..':'..chatGroup..(chatTarget and ':'..chatTarget or '')..'|h'
	end

	--Escape any % characters, as it may otherwise cause an 'invalid option in format' error
	arg1 = gsub(arg1, '%%', '%%%%')

	--Remove groups of many spaces
	arg1 = gsub(arg1, '     +', '    ')

	local success, body = pcall(format, _G['CHAT_'..chatType..'_GET']..arg1, playerLink..'['..coloredName..']'..'|h')
	if not success then
		E:Print('An error happened in the AFK Chat module. Please screenshot this message and report it. Info:', chatType, arg1, _G['CHAT_'..chatType..'_GET'])
		return
	end

	local accessID = ChatHistory_GetAccessID(chatGroup, chatTarget)
	local typeID = ChatHistory_GetAccessID(chatType, chatTarget, arg12 == '' and arg13 or arg12)
	if CH.db.shortChannels then
		body = body:gsub('|Hchannel:(.-)|h%[(.-)%]|h', CH.ShortChannel)
		body = body:gsub('^(.-|h) '..L["whispers"], '%1')
		body = body:gsub('<'..AFKstr..'>', '[|cffFF9900'..L["AFK"]..'|r] ')
		body = body:gsub('<'..DNDstr..'>', '[|cffFF3333'..L["DND"]..'|r] ')
		body = body:gsub('%[BN_CONVERSATION:', '%['..'')
	end

	self:AddMessage(body, info.r, info.g, info.b, info.id, false, accessID, typeID)
end

function AFK:Toggle()
	if E.db.general.afk then
		AFK:RegisterEvent('PLAYER_FLAGS_CHANGED', 'OnEvent')
		AFK:RegisterEvent('PLAYER_REGEN_DISABLED', 'OnEvent')
		AFK:RegisterEvent('LFG_PROPOSAL_SHOW', 'OnEvent')
		AFK:RegisterEvent('UPDATE_BATTLEFIELD_STATUS', 'OnEvent')

		E:SetCVar('autoClearAFK', '1')
	else
		AFK:UnregisterEvent('PLAYER_FLAGS_CHANGED')
		AFK:UnregisterEvent('PLAYER_REGEN_DISABLED')
		AFK:UnregisterEvent('LFG_PROPOSAL_SHOW')
		AFK:UnregisterEvent('UPDATE_BATTLEFIELD_STATUS')
	end

	if E.db.general.afkChat then
		chat:SetScript('OnEvent', AFK.Chat_OnEvent)
	else
		chat:SetScript('OnEvent', nil)
		chat:Clear()
	end
end

function AFK:ResetChatPosition(force)
	if force then
		chat:SetUserPlaced(false)
	end

	if not chat:IsUserPlaced() then
		chat:ClearAllPoints()
		chat:Point('TOPLEFT', afk, 'TOPLEFT', 4, -4)
	end
end

function AFK:OnKeyDown(key)
	if ignoreKeys[key] then return end

	if printKeys[key] then
		Screenshot()
	elseif AFK.isAFK then
		AFK:SetAFK(false)
		AFK:ScheduleTimer('OnEvent', 60)
	end
end

function AFK:Model_OnUpdate(elapsed)
	if self.isIdle or not self.animID then return end

	local length = AFK:GetLength(self)
	if not length then return end -- not a player model, shapeshifted for example

	local parts = type(length) == 'table' and length
	local part = parts and (parts[self.animPart] or AFK:SetPart(self, parts, random(#parts)))
	local partLength = part and part[1] or length

	local milliseconds = elapsed * 1000
	local lastTime = self.animTime
	self.animTime = lastTime + milliseconds

	local finished = (GetTime() - self.startTime) >= (self.duration or 0)
	local link = part and self.animLink
	if link then
		self.partTime = self.partTime + milliseconds
	end

	if link and not finished and self.partTime >= PART_TIME and lastTime < link[2] and self.animTime >= link[2] then
		part = AFK:SetPart(self, parts, link[1])
		self.animTime = (link[3] + self.animTime - link[2]) % part[1]
	elseif self.animTime >= partLength then -- finished this pass
		if finished then
			self.isIdle = true -- the client returns to standing by itself

			AFK.animTimer = AFK:ScheduleTimer('SetAnimation', self.idleDuration)

			return
		end

		self.animTime = (self.animTime - partLength) % partLength

		if parts and not link then
			part = AFK:SetPart(self, parts, random(#parts))
			self.animTime = self.animTime % part[1]
		end
	end

	-- the client puts a unit back to standing on every update, so move the sequence along ourselves
	if not part or AFK:RollPart(part[2], part[3]) then
		self:SetSequenceTime(self.animID, self.animTime)
	end
end

function AFK:Initialize()
	AFK.Initialized = true

	afk:SetFrameLevel(1)
	afk:SetScale(E.uiscale)
	afk:SetAllPoints(UIParent)
	afk:EnableKeyboard(true)
	afk:SetScript('OnKeyDown', AFK.OnKeyDown)
	afk:Hide()

	chat:Size(500, 200)
	chat:FontTemplate()
	chat:SetJustifyH('LEFT')
	chat:SetMaxLines(500)
	chat:EnableMouseWheel(true)
	chat:SetFading(false)
	chat:EnableMouse(true)
	chat:RegisterForDrag('LeftButton')
	chat:SetScript('OnDragStart', chat.StartMoving)
	chat:SetScript('OnDragStop', chat.StopMovingOrSizing)
	chat:SetScript('OnMouseWheel', AFK.Chat_OnMouseWheel)
	AFK:ResetChatPosition()

	bottom:SetFrameLevel(0)
	bottom:SetTemplate('Transparent')
	bottom:Point('BOTTOM', afk, 'BOTTOM', 0, -E.Border)
	bottom:Width(E.screenWidth + (E.Border*2))
	bottom:Height(E.screenHeight * 0.10)

	local logoTop = afk:CreateTexture(nil, 'OVERLAY')
	logoTop:Size(320, 150)
	logoTop:Point('CENTER', bottom, 'CENTER', 0, 50)
	logoTop:SetTexture(E.Media.Textures.LogoTop)
	bottom.LogoTop = logoTop

	local logoBottom = afk:CreateTexture(nil, 'OVERLAY')
	logoBottom:Size(320, 150)
	logoBottom:Point('CENTER', bottom, 'CENTER', 0, 50)
	logoBottom:SetTexture(E.Media.Textures.LogoBottom)
	bottom.LogoBottom = logoBottom

	local factionGroup, size, offsetX, offsetY, nameOffsetX, nameOffsetY = E.myfaction, 140, -20, -16, -10, -28
	local faction = bottom:CreateTexture(nil, 'OVERLAY')
	faction:Point('BOTTOMLEFT', bottom, 'BOTTOMLEFT', offsetX, offsetY)
	faction:SetTexture(format([[Interface\Timer\%s-Logo]], factionGroup))
	faction:Size(size, size)
	bottom.faction = faction

	local classColor = E.myClassColor
	local name = bottom:CreateFontString(nil, 'OVERLAY')
	name:FontTemplate(nil, 20)
	name:SetFormattedText('%s-%s', E.myname, E.myrealm)
	name:Point('TOPLEFT', bottom.faction, 'TOPRIGHT', nameOffsetX, nameOffsetY)
	name:SetTextColor(classColor.r, classColor.g, classColor.b)
	bottom.name = name

	local guild = bottom:CreateFontString(nil, 'OVERLAY')
	guild:FontTemplate(nil, 20)
	guild:SetText(L["No Guild"])
	guild:Point('TOPLEFT', bottom.name, 'BOTTOMLEFT', 0, -6)
	guild:SetTextColor(0.7, 0.7, 0.7)
	bottom.guild = guild

	local afkTime = bottom:CreateFontString(nil, 'OVERLAY')
	afkTime:FontTemplate(nil, 20)
	afkTime:SetText('00:00')
	afkTime:Point('TOPLEFT', bottom.guild, 'BOTTOMLEFT', 0, -6)
	afkTime:SetTextColor(0.7, 0.7, 0.7)
	bottom.time = afkTime

	--Use this frame to control position of the model
	local modelHolder = CreateFrame('Frame', nil, bottom)
	modelHolder:Size(E.screenHeight)
	modelHolder:SetScale(E.uiscale)
	modelHolder:Point('BOTTOMRIGHT', bottom, 'BOTTOMRIGHT', 0, 0)
	bottom.modelHolder = modelHolder

	local model = CreateFrame('PlayerModel', nil, modelHolder)
	model:SetAllPoints()
	model:SetScript('OnUpdate', AFK.Model_OnUpdate)
	bottom.model = model

	AFK:Toggle()

	AFK.isActive = false
end

E:RegisterModule(AFK:GetName())