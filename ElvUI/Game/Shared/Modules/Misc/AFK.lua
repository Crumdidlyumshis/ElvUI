local E, L, V, P, G = unpack(ElvUI)
local AFK = E:GetModule('AFK')
local CH = E:GetModule('Chat')

local _G = _G
local floor, random = floor, random
local next, unpack = next, unpack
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
-- Most dances are split into parts, listed are the ones that last longer than a second and a half (or the longest one).
-- The client rolls which part to play, a part looks like this: { length, first roll, last roll, least repeats, most repeats }
local lengths = {
	bloodelffemale = { wave = 2300, dance = { { 5867, 0, 10921, 1, 1 }, { 7234, 10922, 21843, 1, 1 }, { 4267, 21844, 32765, 1, 1 } }, salute = 2567, talk = { { 4000, 0, 16382, 1, 1 } }, shy = 2566, roar = 1900 },
	bloodelfmale = { wave = 1333, dance = { { 7300, 0, 10921, 1, 1 }, { 6400, 10922, 13651, 1, 1 }, { 7134, 13652, 19112, 1, 1 }, { 3833, 30035, 32764, 1, 1 } }, salute = 1833, talk = 2000, shy = 3866, roar = 1500 },
	draeneifemale = { wave = 2867, dance = { { 3667, 0, 4679, 1, 1 }, { 6000, 10922, 18721, 1, 1 }, { 7334, 21844, 32763, 1, 1 } }, salute = 3333, talk = 3000, shy = 3166, roar = 2167 },
	draeneimale = { wave = 2666, dance = { { 3166, 0, 10921, 1, 1 }, { 7333, 10922, 21843, 2, 4 }, { 3266, 21844, 32765, 1, 3 } }, salute = 2666, talk = 3334, shy = 3333, roar = 3500 },
	dwarffemale = { wave = 2000, dance = { { 1600, 10922, 21843, 1, 2 } }, salute = 1666, talk = 2000, shy = 4533, roar = 3300 },
	dwarfmale = { wave = 2000, dance = { { 3000, 0, 8190, 1, 1 } }, salute = 1667, talk = 2000, shy = 4534, roar = 3000 },
	gnomefemale = { wave = 2833, dance = { { 5500, 0, 3388, 1, 1 }, { 2967, 3389, 14687, 1, 1 }, { 6666, 14688, 25986, 1, 1 }, { 4166, 25987, 32765, 1, 1 } }, salute = 1500, talk = 4000, shy = 6600, roar = 2334 },
	gnomemale = { wave = 2833, dance = { { 5534, 0, 3275, 1, 1 }, { 2167, 3276, 9828, 1, 2 }, { 2000, 11467, 13650, 1, 1 }, { 2000, 13651, 32766, 1, 1 } }, salute = 1500, talk = 4000, shy = 6166, roar = 2334 },
	humanfemale = { wave = 2667, dance = { { 2133, 0, 10921, 1, 1 }, { 6333, 10922, 21843, 1, 1 } }, salute = 2000, talk = 2667, shy = 2000, roar = 3000 },
	humanmale = { wave = 2667, dance = { { 2133, 0, 6552, 1, 1 }, { 2667, 6553, 13105, 1, 1 }, { 1733, 19659, 26211, 1, 1 }, { 2667, 26212, 32764, 1, 1 } }, salute = 1533, talk = 2000, shy = 4533, roar = 3333 },
	nightelffemale = { wave = 2000, dance = { { 4800, 0, 10921, 1, 3 }, { 6733, 10922, 21843, 1, 1 }, { 4800, 21844, 32765, 1, 1 } }, salute = 2067, talk = 2100, shy = 3167, roar = 2067 },
	nightelfmale = { wave = 1334, dance = 8333, salute = 1733, talk = 2000, shy = 4000, roar = 2666 },
	orcfemale = { wave = 1333, dance = { { 2667, 0, 10921, 1, 3 }, { 2000, 10922, 21843, 1, 4 } }, salute = 1667, talk = 2000, shy = 4533, roar = 3300 },
	orcmale = { wave = 1667, dance = { { 2134, 0, 13108, 2, 4 }, { 2000, 19662, 22937, 1, 1 }, { 2000, 22938, 29490, 1, 2 }, { 1666, 29491, 32766, 1, 1 } }, salute = 1833, talk = 2000, shy = 4533, roar = 3000 },
	scourgefemale = { wave = 1500, dance = 4000, salute = 1666, talk = 2000, shy = 1334, roar = 2000 },
	scourgemale = { wave = 2000, dance = { { 1867, 24573, 32763, 3, 6 } }, salute = 1833, talk = 2667, shy = 3500, roar = 3400 },
	taurenfemale = { wave = 2500, dance = 10667, salute = 2000, talk = 2934, shy = 4533, roar = 3300 },
	taurenmale = { wave = 2500, dance = { { 1334, 13653, 27305, 2, 5 } }, salute = 1833, talk = 2934, shy = 4534, roar = 2667 },
	trollfemale = { wave = 2500, dance = { { 2133, 0, 8190, 2, 4 }, { 2533, 8191, 16381, 3, 5 }, { 2600, 16382, 24572, 1, 2 }, { 2666, 24573, 32763, 3, 4 } }, salute = 1833, talk = 2500, shy = 4000, roar = 2333 },
	trollmale = { wave = 2667, dance = { { 5400, 0, 1091, 1, 1 }, { 2666, 1092, 19662, 1, 1 }, { 2667, 19663, 22938, 1, 1 }, { 2667, 22939, 26214, 1, 1 }, { 2666, 26215, 29490, 1, 1 }, { 2333, 29491, 32766, 1, 1 } }, salute = 2200, talk = 2500, shy = 4834, roar = 2667 }
}

-- There is no blending between two parts, so only switch where the model is in almost the same pose in both of them:
-- { part, time, other part, its time }, works in both directions. The others change the part after standing for a while.
local switches = {
	gnomefemale = { { 1, 5445, 2, 2904 }, { 1, 5412, 3, 6633 }, { 1, 5445, 4, 4125 }, { 2, 0, 3, 0 }, { 2, 0, 4, 0 }, { 3, 0, 4, 33 } },
	gnomemale = { { 1, 5478, 2, 2112 }, { 1, 2145, 3, 1353 }, { 1, 5478, 4, 0 }, { 2, 2112, 3, 1947 }, { 2, 2112, 4, 0 }, { 3, 0, 4, 1947 } },
	humanmale = { { 1, 1881, 4, 825 } },
	nightelffemale = { { 2, 6633, 3, 0 } },
	orcmale = { { 2, 0, 4, 0 } },
	trollmale = { { 1, 1947, 2, 1749 }, { 1, 3762, 3, 990 }, { 1, 165, 4, 2607 }, { 2, 0, 3, 2607 }, { 2, 0, 4, 2607 }, { 2, 264, 6, 264 }, { 3, 2607, 4, 2607 }, { 3, 2607, 5, 2475 }, { 5, 2574, 6, 2277 } }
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

	return info and info[model.curAnimation], model.curAnimation == 'dance' and switches[name]
end

function AFK:SetPart(model, parts, links, index)
	if not index then -- start with any other than the last one
		index = random(#parts)

		if index == model.lastPart then
			index = (index % #parts) + 1
		end
	end

	local part = parts[index]
	model.part, model.lastPart = part, index
	model.partRepeats = random(part[4], part[5])
	model.nextPart = nil

	if links then
		local count = 0
		for _, link in next, links do
			local reverse = link[3] == index
			if reverse or link[1] == index then
				count = count + 1

				if random(count) == 1 then
					model.nextPart = reverse and link[1] or link[3]
					model.leaveTime = reverse and link[4] or link[2]
					model.enterTime = reverse and link[2] or link[4]
				end
			end
		end
	end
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
	model.animPass = 1
	model.part = nil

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
		if AFK.isAFK then return end -- already up, a second start would restart the dance later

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

	local length, links = AFK:GetLength(self)
	if not length then return end -- not a player model, shapeshifted for example

	local parts = type(length) == 'table' and length
	if parts and not self.part then
		AFK:SetPart(self, parts, links)
	end

	local part = self.part
	local partLength = part and part[1] or length
	local lastTime = self.animTime

	self.animTime = self.animTime + (elapsed * 1000)

	if self.animTime >= partLength * self.animPass then -- finished this pass
		if (GetTime() - self.startTime) >= (self.duration or 0) then
			self.isIdle = true -- the client returns to standing by itself

			AFK.animTimer = AFK:ScheduleTimer('SetAnimation', self.idleDuration)

			return
		end

		if not part and self.curAnimation == 'dance' then -- keep the time going, the client repeats a dance with only one part
			self.animPass = floor(self.animTime / partLength) + 1 -- with the length of the model in use, other model packs can differ
		else -- everything else stops on the last frame
			self.animTime = self.animTime % partLength
			lastTime = lastTime - partLength

			if part then
				self.partRepeats = self.partRepeats - 1
			end
		end
	end

	if self.nextPart and self.partRepeats <= 0 then
		local leaveTime = self.leaveTime
		if leaveTime > self.animTime then
			leaveTime = leaveTime - partLength -- could be just before the end of the last pass
		end

		if leaveTime > lastTime then
			local enterTime = self.enterTime + (self.animTime - leaveTime)

			AFK:SetPart(self, parts, links, self.nextPart)
			part = self.part

			self.animTime = enterTime % part[1]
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