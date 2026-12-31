--
-- **LibCompat-1.0** provided few handy functions that can be embed to addons.
-- This library was originally created for Skada as of 1.8.50.
-- @author: Kader B (https://github.com/bkader/LibCompat-1.0)
--
-- Only holds what ElvUI uses, so it has its own name: other addons bring the full library.
--

local MAJOR, MINOR = "LibCompat-1.0-ElvUI", 1
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

local pairs, ipairs, select, type = pairs, ipairs, select, type
local floor = math.floor
local format = format or string.format
local strlen = strlen or string.len
local strmatch = strmatch or string.match
local strsub = strsub or string.sub
local tonumber = tonumber
local wipe = wipe
local CreateFrame = CreateFrame

local IsInGroup, IsInRaid
local GetUnitIdFromGUID
local BreakUpLargeNumbers

-------------------------------------------------------------------------------

do
	local function tIndexOf(tbl, item)
		for i, v in ipairs(tbl) do
			if item == v then
				return i
			end
		end
	end

	lib.tIndexOf = tIndexOf
end

-------------------------------------------------------------------------------

do
	local function Lerp(startValue, endValue, amount)
		return (1 - amount) * startValue + amount * endValue
	end

	function BreakUpLargeNumbers(value, dobreak)
		local retString = ""
		if value < 1000 then
			if (value - floor(value)) == 0 then
				return value
			end
			local decimal = floor(value * 100)
			retString = strsub(decimal, 1, -3)
			retString = retString .. "."
			retString = retString .. strsub(decimal, -2)
			return retString
		end

		value = floor(value)
		local strLen = strlen(value)
		if dobreak then
			if (strLen > 6) then
				retString = strsub(value, 1, -7) .. ","
			end
			if (strLen > 3) then
				retString = retString .. strsub(value, -6, -4) .. ","
			end
			retString = retString .. strsub(value, -3, -1)
		else
			retString = value
		end
		return retString
	end

	lib.Lerp = Lerp
	lib.BreakUpLargeNumbers = BreakUpLargeNumbers
end

-------------------------------------------------------------------------------

do
	local GetNumRaidMembers, GetNumPartyMembers = GetNumRaidMembers, GetNumPartyMembers
	local UnitExists, UnitGUID = UnitExists, UnitGUID

	function IsInRaid()
		return (GetNumRaidMembers() > 0)
	end

	function IsInGroup()
		return (GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0)
	end

	local function GetNumGroupMembers()
		return IsInRaid() and GetNumRaidMembers() or GetNumPartyMembers()
	end

	local function GetNumSubgroupMembers()
		return GetNumPartyMembers()
	end

	local UnitIterator
	do
		local rmem, pmem, step, count

		local function SelfIterator(excPets)
			while step do
				local unit, owner
				if step == 1 then
					unit, owner, step = "player", nil, 2
				elseif step == 2 then
					if not excPets then
						unit, owner = "playerpet", "player"
					end
					step = nil
				end
				if unit and UnitExists(unit) then
					return unit, owner
				end
			end
		end

		local function PartyIterator(excPets)
			while step do
				local unit, owner
				if step <= 2 then
					unit, owner = SelfIterator(excPets)
					step = step or 3
				elseif step == 3 then
					unit, owner, step = format("party%d", count), nil, 4
				elseif step == 4 then
					if not excPets then
						unit, owner = format("partypet%d", count), format("party%d", count)
					end
					count = count + 1
					step = count <= pmem and 3 or nil
				end
				if unit and UnitExists(unit) then
					return unit, owner
				end
			end
		end

		local function RaidIterator(excPets)
			while step do
				local unit, owner
				if step == 1 then
					unit, owner, step = format("raid%d", count), nil, 2
				elseif step == 2 then
					if not excPets then
						unit, owner = format("raidpet%d", count), format("raid%d", count)
					end
					count = count + 1
					step = count <= rmem and 1 or nil
				end
				if unit and UnitExists(unit) then
					return unit, owner
				end
			end
		end

		function UnitIterator(excPets)
			rmem, step = GetNumRaidMembers(), 1
			if rmem == 0 then
				pmem = GetNumPartyMembers()
				if pmem == 0 then
					return SelfIterator, excPets
				end
				count = 1
				return PartyIterator, excPets
			end
			count = 1
			return RaidIterator, excPets
		end
	end

	function GetUnitIdFromGUID(guid)
		for unit, owner in UnitIterator() do
			if UnitGUID(unit) == guid then
				return unit
			elseif UnitExists(unit .. "target") and UnitGUID(unit .. "target") == guid then
				return unit .. "target"
			elseif owner and UnitGUID(owner) == guid then
				return owner
			elseif owner and UnitGUID(owner .. "target") == guid then
				return owner .. "target"
			end
		end
	end

	lib.IsInRaid = IsInRaid
	lib.IsInGroup = IsInGroup
	lib.GetNumGroupMembers = GetNumGroupMembers
	lib.GetNumSubgroupMembers = GetNumSubgroupMembers
end

-------------------------------------------------------------------------------

do
	local IsRaidLeader, IsPartyLeader = IsRaidLeader, IsPartyLeader
	local GetPartyLeaderIndex, GetRaidRosterInfo = GetPartyLeaderIndex, GetRaidRosterInfo

	local function UnitIsGroupLeader(unit)
		if not IsInGroup() then
			return false
		elseif unit == "player" then
			return (IsInRaid() and IsRaidLeader() or IsPartyLeader())
		else
			local index = unit:match("%d+")
			if not index then -- to allow other units to be checked
				unit = GetUnitIdFromGUID(UnitGUID(unit))
				index = unit and unit:match("%d+")
			end
			if IsInRaid() then
				return (index and select(2, GetRaidRosterInfo(index)) == 2)
			end
			return (index and GetPartyLeaderIndex() == tonumber(index))
		end
	end

	local function UnitIsGroupAssistant(unit)
		if not IsInRaid() then
			return false
		else
			local index = unit:match("%d+")
			if not index then -- to allow other units to be checked
				unit = GetUnitIdFromGUID(UnitGUID(unit))
				index = unit and unit:match("%d+")
			end
			return (index and select(2, GetRaidRosterInfo(index)) == 1)
		end
	end

	lib.UnitIsGroupLeader = UnitIsGroupLeader
	lib.UnitIsGroupAssistant = UnitIsGroupAssistant
end

-------------------------------------------------------------------------------

do
	local LGT = LibStub("LibGroupTalents-1.0")
	local UnitClass = UnitClass
	local GetSpellInfo = GetSpellInfo
	local MAX_TALENT_TABS = MAX_TALENT_TABS or 3
	local GetActiveTalentGroup = GetActiveTalentGroup
	local GetTalentTabInfo = GetTalentTabInfo
	local LGTRoleTable = {melee = "DAMAGER", caster = "DAMAGER", healer = "HEALER", tank = "TANK"}

	-- list of class to specs
	local specsTable = {
		["MAGE"] = {62, 63, 64},
		["PRIEST"] = {256, 257, 258},
		["ROGUE"] = {259, 260, 261},
		["WARLOCK"] = {265, 266, 267},
		["WARRIOR"] = {71, 72, 73},
		["PALADIN"] = {65, 66, 70},
		["DEATHKNIGHT"] = {250, 251, 252},
		["DRUID"] = {102, 103, 104, 105},
		["HUNTER"] = {253, 254, 255},
		["SHAMAN"] = {262, 263, 264}
	}

	local function GetSpecialization(isInspect, isPet, specGroup)
		local currentSpecGroup = GetActiveTalentGroup(isInspect, isPet) or (specGroup or 1)
		local points, specname, specid = 0, nil, nil

		for i = 1, MAX_TALENT_TABS do
			local name, _, pointsSpent = GetTalentTabInfo(i, isInspect, isPet, currentSpecGroup)
			if points <= pointsSpent then
				points = pointsSpent
				specname = name
				specid = i
			end
		end
		return specid, specname, points
	end

	local function GetInspectSpecialization(unit, class)
		local spec  -- start with nil

		if unit and UnitExists(unit) then
			class = class or select(2, UnitClass(unit))
			if class and specsTable[class] then
				local talentGroup = LGT:GetActiveTalentGroup(unit)
				local maxPoints, index = 0, 0

				for i = 1, MAX_TALENT_TABS do
					local _, _, pointsSpent = LGT:GetTalentTabInfo(unit, i, talentGroup)
					if pointsSpent ~= nil then
						if maxPoints < pointsSpent then
							maxPoints = pointsSpent
							if class == "DRUID" and i >= 2 then
								if i == 3 then
									index = 4
								elseif i == 2 then
									local points = LGT:UnitHasTalent(unit, GetSpellInfo(57881))
									index = (points and points > 0) and 3 or 2
								end
							else
								index = i
							end
						end
					end
				end
				spec = specsTable[class][index]
			end
		end

		return spec
	end

	local function GetSpecializationRole(unit)
		return LGTRoleTable[LGT:GetUnitRole(unit or "player")] or "NONE"
	end

	local function GetSpecializationInfo(specIndex, isInspect, isPet, specGroup)
		local name, icon, _, background = GetTalentTabInfo(specIndex, isInspect, isPet, specGroup)
		local id, role
		if isInspect and UnitExists("target") then
			id, role = GetInspectSpecialization("target"), GetSpecializationRole("target")
		else
			id, role = GetInspectSpecialization("player"), GetSpecializationRole("player")
		end
		return id, name, "NaN", icon, background, role
	end

	local UnitGroupRolesAssigned = UnitGroupRolesAssigned
	local function _UnitGroupRolesAssigned(unit, class)
		unit = unit or "player" -- always fallback to player

		-- For LFG using "UnitGroupRolesAssigned" is enough.
		local isTank, isHealer, isDamager = UnitGroupRolesAssigned(unit)
		if isTank then
			return "TANK"
		elseif isHealer then
			return "HEALER"
		elseif isDamager then
			return "DAMAGER"
		end

		-- speedup things using classes.
		class = class or select(2, UnitClass(unit))
		if class == "HUNTER" or class == "MAGE" or class == "ROGUE" or class == "WARLOCK" then
			return "DAMAGER"
		end

		return LGTRoleTable[LGT:GetUnitRole(unit)] or "NONE"
	end

	lib.GetSpecialization = GetSpecialization
	lib.GetInspectSpecialization = GetInspectSpecialization
	lib.GetSpecializationInfo = GetSpecializationInfo

	lib.UnitGroupRolesAssigned = _UnitGroupRolesAssigned
	lib.GetUnitRole = _UnitGroupRolesAssigned

end

-------------------------------------------------------------------------------

do
	-- Credits: "Tsoukie"
	-- https://gitlab.com/Tsoukie/classicapi/-/blob/main/!!!ClassicAPI/Util/C_NewItems.lua
	-- https://gitlab.com/Tsoukie/classicapi/-/issues/26
	-- Modified by Crum

	local hooksecurefunc = hooksecurefunc
	local type = type

	local GetContainerNumSlots = GetContainerNumSlots
	local GetContainerItemInfo = GetContainerItemInfo
	local GetContainerItemID = GetContainerItemID
	local GetFramesRegisteredForEvent = GetFramesRegisteredForEvent
	local CursorHasItem = CursorHasItem
	local GetTime = GetTime

	local C_NewItems = CreateFrame("Frame")

	local INVENTORY, STACK_UI
	local MIN, MAX = 0, 4
	local Query

	local function GetSlotInfo(containerIndex, slotIndex)
		local container = INVENTORY[containerIndex]
		return (container and slotIndex) and container[slotIndex]
	end

	local function Bag(event, containerIndex)
		if containerIndex >= MIN and containerIndex <= MAX then
			if event == "BAG_CLOSED" then
				INVENTORY[containerIndex] = nil
			else
				local size = GetContainerNumSlots(containerIndex)
				if size > 0 then
					local container = INVENTORY[containerIndex]

					if not container then
						-- HACK: The default backpack may not fire.
						if containerIndex ~= 0 and not INVENTORY[0] then
							Query(event, 0)
						end

						container = {}
						INVENTORY[containerIndex] = container

						local time = GetTime()
						for i = 1, size do
							container[i] = {[3] = time}
						end
					end

					return container
				end
			end
		end
	end

	function Query(event, containerIndex)
		local container = event and Bag(event, containerIndex) or INVENTORY[containerIndex]

		if container then
			local time = event and GetTime()

			for slotIndex = 1, #container do
				local slot = container[slotIndex]

				if slot then
					if event then
						local _, stackCurrent = GetContainerItemInfo(containerIndex, slotIndex)
						local stack = slot[1]

						if stackCurrent ~= stack then
							local buffer = slot[3]

							if buffer and (time - buffer) > .5 then -- Latency?
								buffer = nil
								slot[3] = nil
							end

							if event == "CONSTRUCT" or buffer or (stackCurrent or -1) < (stack or 0) then
								if not (buffer and stack == 9998 and not stackCurrent) then
									slot[1] = stackCurrent
									slot[2] = nil

									if not stackCurrent and slot == STACK_UI.split then
										STACK_UI.split = nil -- Move unknown, clear.
									end
								end
							else
								local currentID = GetContainerItemID(containerIndex, slotIndex)
								local changed = slot[2] ~= currentID

								slot[1] = stackCurrent
								slot[2] = (changed) and nil or currentID
							end
						end
					else
						slot[2] = nil -- .ClearAll()
					end
				end
			end
		end
	end

	hooksecurefunc("PickupContainerItem", function(containerIndex, slotIndex)
		if INVENTORY then
			local slot = GetSlotInfo(containerIndex, slotIndex)

			if slot then
				if CursorHasItem() then
					STACK_UI.split = slot
				else
					local origin = STACK_UI.split

					if origin ~= slot then
						local time, stack = GetTime()

						if origin then
							if type(origin) == "number" then
								stack = 9998
							else
								origin[1] = 9999
								origin[3] = time
							end
						end

						slot[1] = stack or 9999
						slot[3] = time
					end

					STACK_UI.split = nil
				end
			else
				STACK_UI.split = nil
			end
		end
	end)

	local function Processor(self, event, ...)
		if self == "CONSTRUCT" then
			STACK_UI = StackSplitFrame -- Avoid hook to SplitContainerItem()?
			INVENTORY = {}

			for i = MIN, MAX do
				Query(self, i)
			end

			local BAG_UPDATE = {GetFramesRegisteredForEvent("BAG_UPDATE")}

			C_NewItems:RegisterEvent("BAG_UPDATE")
			C_NewItems:RegisterEvent("BAG_CLOSED")
			C_NewItems:SetScript("OnEvent", Processor)

			for i = 1, #BAG_UPDATE do
				local frame = BAG_UPDATE[i]
				frame:UnregisterEvent("BAG_UPDATE")
				frame:RegisterEvent("BAG_UPDATE")
			end
		elseif event == "BAG_CLOSED" then
			Bag(event, ...)
		else
			Query(event, ...)
		end
	end

	function C_NewItems.ClearAll()
		if not INVENTORY then return Processor("CONSTRUCT") end

		for i = MIN, MAX do
			Query(nil, i)
		end
	end

	function C_NewItems.IsNewItem(containerIndex, slotIndex)
		if not INVENTORY then return Processor("CONSTRUCT") end

		local slot = GetSlotInfo(containerIndex, slotIndex)
		return (slot and slot[2]) and true
	end

	function C_NewItems.RemoveNewItem(containerIndex, slotIndex)
		if not INVENTORY then return Processor("CONSTRUCT") end

		local slot = GetSlotInfo(containerIndex, slotIndex)
		if slot then
			slot[2] = nil
		end
	end

	lib.C_NewItems = C_NewItems
end

-------------------------------------------------------------------------------

do
	local function Mixin(obj, ...)
		for i = 1, select("#", ...) do
			local mixin = select(i, ...)
			for k, v in pairs(mixin) do
				obj[k] = v
			end
		end
		return obj
	end

	local function CreateFromMixins(...)
		return Mixin({}, ...)
	end

	local ObjectPoolMixin = {}

	function ObjectPoolMixin:OnLoad(creationFunc, resetterFunc)
		self.creationFunc, self.resetterFunc = creationFunc, resetterFunc
		self.activeObjects, self.inactiveObjects = {}, {}
		self.numActiveObjects = 0
	end

	function ObjectPoolMixin:Acquire()
		local numInactiveObjects = #self.inactiveObjects
		if numInactiveObjects > 0 then
			local obj = self.inactiveObjects[numInactiveObjects]
			self.activeObjects[obj] = true
			self.numActiveObjects = self.numActiveObjects + 1
			self.inactiveObjects[numInactiveObjects] = nil
			return obj, false
		end

		local newObj = self.creationFunc(self)
		if self.resetterFunc then
			self.resetterFunc(self, newObj)
		end
		self.activeObjects[newObj] = true
		self.numActiveObjects = self.numActiveObjects + 1
		return newObj, true
	end

	function ObjectPoolMixin:Release(obj)
		if self:IsActive(obj) then
			self.inactiveObjects[#self.inactiveObjects + 1] = obj
			self.activeObjects[obj] = nil
			self.numActiveObjects = self.numActiveObjects - 1
			if self.resetterFunc then
				self.resetterFunc(self, obj)
			end
			return true
		end
		return false
	end

	function ObjectPoolMixin:IsActive(object)
		return (self.activeObjects[object] ~= nil)
	end

	local FramePoolMixin = CreateFromMixins(ObjectPoolMixin)

	local function FramePoolFactory(framePool)
		return CreateFrame(framePool.frameType, nil, framePool.parent, framePool.frameTemplate)
	end

	function FramePoolMixin:OnLoad(frameType, parent, frameTemplate, resetterFunc)
		ObjectPoolMixin.OnLoad(self, FramePoolFactory, resetterFunc)
		self.frameType = frameType
		self.parent = parent
		self.frameTemplate = frameTemplate
	end

	local function FramePool_HideAndClearAnchors(_, frame)
		frame:Hide()
		frame:ClearAllPoints()
	end

	local function CreateFramePool(frameType, parent, frameTemplate, resetterFunc)
		local framePool = CreateFromMixins(FramePoolMixin)
		framePool:OnLoad(frameType, parent, frameTemplate, resetterFunc or FramePool_HideAndClearAnchors)
		return framePool
	end

	local TexturePoolMixin = CreateFromMixins(ObjectPoolMixin)

	local function TexturePoolFactory(texturePool)
		return texturePool.parent:CreateTexture(
			nil,
			texturePool.layer,
			texturePool.textureTemplate,
			texturePool.subLayer
		)
	end

	function TexturePoolMixin:OnLoad(parent, layer, subLayer, textureTemplate, resetterFunc)
		ObjectPoolMixin.OnLoad(self, TexturePoolFactory, resetterFunc)
		self.parent = parent
		self.layer = layer
		self.subLayer = subLayer
		self.textureTemplate = textureTemplate
	end

	local function CreateTexturePool(parent, layer, subLayer, textureTemplate, resetterFunc)
		local texturePool = CreateFromMixins(TexturePoolMixin)
		texturePool:OnLoad(parent, layer, subLayer, textureTemplate, resetterFunc or FramePool_HideAndClearAnchors)
		return texturePool
	end

	lib.CreateFramePool = CreateFramePool
	lib.CreateTexturePool = CreateTexturePool
end

-------------------------------------------------------------------------------

do
	local GetScreenResolutions = GetScreenResolutions
	local GetCurrentResolution = GetCurrentResolution
	local GetInventoryItemLink = GetInventoryItemLink
	local GetItemInfo = GetItemInfo
	local GetItemQualityColor = GetItemQualityColor
	local GetInventorySlotInfo = GetInventorySlotInfo
	local GetInventoryItemTexture = GetInventoryItemTexture
	local GetTalentInfo = GetTalentInfo
	local UnitClass = UnitClass
	local GetLocale = GetLocale
	local GetCVar = GetCVar

	local MAX_PLAYER_LEVEL_TABLE = MAX_PLAYER_LEVEL_TABLE

	local SHORTDATE = "%2$d/%1$02d/%3$02d"
	local SHORTDATENOYEAR = "%2$d/%1$02d"
	local SHORTDATENOYEAR_EU = "%1$d/%2$d"
	local SHORTDATE_EU = "%1$d/%2$d/%3$02d"
	local locale = LOCALE_enGB or (GetLocale() == "enGB") or (GetCVar("locale") == "enGB")

	local function FormatShortDate(day, month, year)
		if year then
			if locale then
				return SHORTDATE_EU:format(day, month, year);
			else
				return SHORTDATE:format(day, month, year);
			end
		else
			if locale then
				return SHORTDATENOYEAR_EU:format(day, month);
			else
				return SHORTDATENOYEAR:format(day, month);
			end
		end
	end

	local function GetPhysicalScreenSize()
		local width, height = strmatch(({GetScreenResolutions()})[GetCurrentResolution()] or GetCVar("gxResolution"), "(%d+)x(%d+)")
		return tonumber(width), tonumber(height)
	end

	local titanGrip
	local qualityColors = {}

	for i = 0, 7 do
		qualityColors[i] = {GetItemQualityColor(i)}
	end

	if select(2, UnitClass('player')) == "WARRIOR" then
		local GetTalentInfo = GetTalentInfo

		local titanGripCheck = CreateFrame("Frame")
		titanGripCheck:RegisterEvent("PLAYER_ENTERING_WORLD")
		titanGripCheck:RegisterEvent("SPELL_UPDATE_USABLE")
		titanGripCheck:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
		titanGripCheck:RegisterEvent("CHARACTER_POINTS_CHANGED")
		titanGripCheck:SetScript("OnEvent", function(self, event, ...)
			titanGrip = select(5, GetTalentInfo(2, 27)) == 1

			if event == "PLAYER_ENTERING_WORLD" or event == "SPELL_UPDATE_USABLE" then
				self:UnregisterEvent(event)
			end
		end)
	end

	local function GetAverageItemLevel()
		local items = 16
		local ilvl = 0
		local colorCount, sumR, sumG, sumB = 0, 0, 0, 0

		for slotID = 1, 18 do
			if slotID ~= INVSLOT_BODY then
				local itemLink = GetInventoryItemLink("player", slotID)

				if itemLink then
					local _, _, quality, itemLevel, _, _, _, _, itemEquipLoc = GetItemInfo(itemLink)

					if itemLevel then
						ilvl = ilvl + itemLevel

						local color = qualityColors[quality]
						sumR = sumR + color[1]
						sumG = sumG + color[2]
						sumB = sumB + color[3]

						colorCount = colorCount + 1

						if slotID == INVSLOT_MAINHAND and (itemEquipLoc ~= "INVTYPE_2HWEAPON" or titanGrip) then
							items = 17
						end
					end
				end
			end
		end

		if colorCount == 0 then
			return ilvl / items, 1, 1, 1
		else
			return ilvl / items, sumR / colorCount, sumG / colorCount, sumB / colorCount
		end
	end

	local function GetItemLevelColor(unit)
		if not unit then
			unit = "player"
		end

		local slots = {
			"HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "WristSlot",
			"HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot",
			"Trinket0Slot", "Trinket1Slot", "MainHandSlot", "SecondaryHandSlot"
		}

		local i, sumR, sumG, sumB = 0, 0, 0, 0

		for _, slotName in ipairs(slots) do
			local slotID = GetInventorySlotInfo(slotName)
			local texture = GetInventoryItemTexture(unit, slotID)
			if texture then
				local itemLink = GetInventoryItemLink(unit, slotID)
				if itemLink then
					local quality = select(3, GetItemInfo(itemLink))
					if quality then
						i = i + 1
						local r, g, b = GetItemQualityColor(quality)
						sumR = sumR + r
						sumG = sumG + g
						sumB = sumB + b
					end
				end
			end
		end

		if i > 0 then
			return sumR / i, sumG / i, sumB / i
		else
			return 1, 1, 1
		end
	end

	local oldGetLootSlotInfo = GetLootSlotInfo
	local questItemCache = {}
	local function GetLootSlotInfo(slot)
		local isQuestItem, questID, isActive = false, nil, false
		local texture, item, count, quality, locked = oldGetLootSlotInfo(slot)
		local link = GetLootSlotLink(slot)
		if link then
			local name, _, _, _, _, itemType, itemSubType = GetItemInfo(link)
			if itemType == 'Quest' or itemSubType == 'Quest' then
				isQuestItem = true

				if not questItemCache[name] then
					for i = 1, GetNumQuestLogEntries() do
						local _, _, _, _, isHeader, _, _, _, questId = GetQuestLogTitle(i)
						if not isHeader then
							for j = 1, GetNumQuestLeaderBoards(i) do
								local text = GetQuestLogLeaderBoard(j, i)
								local nameText = strmatch(text, '(.+):')
								if name == nameText then
									questItemCache[name] = {
										questID = questId,
										isActive = true
									}
									break
								end
							end
						end
						if questItemCache[name] then break end
					end
				end

				questID, isActive = questItemCache[name] and questItemCache[name].questID, questItemCache[name] and questItemCache[name].isActive
			end
		end

		return texture, item, count, quality, locked, isQuestItem, questID, isActive
	end

	-- Function to clear the quest item cache when quests change
	local function clearQuestItemCache()
		wipe(questItemCache)
	end

	-- Register events to clear the cache
	local frame = CreateFrame('Frame')
	frame:RegisterEvent('QUEST_LOG_UPDATE')
	frame:SetScript('OnEvent', clearQuestItemCache)

	local function GetEffectivePlayerMaxLevel()
		return MAX_PLAYER_LEVEL_TABLE[GetExpansionLevel()]
	end

	local function IsLevelAtEffectiveMaxLevel(level)
		return level >= GetEffectivePlayerMaxLevel()
	end

	lib.FormatShortDate = FormatShortDate
	lib.GetPhysicalScreenSize = GetPhysicalScreenSize
	lib.GetAverageItemLevel = GetAverageItemLevel
	lib.GetItemLevelColor = GetItemLevelColor
	lib.GetLootSlotInfo = GetLootSlotInfo
	lib.IsLevelAtEffectiveMaxLevel = IsLevelAtEffectiveMaxLevel
end
