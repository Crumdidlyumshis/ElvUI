local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM
local ElvUF = E.oUF
local Tags = ElvUF.Tags

--Lua functions
local _G = _G
local ipairs, pairs, pcall, rawget = ipairs, pairs, pcall, rawget
local format, gmatch, gsub, strfind = format, gmatch, gsub, strfind
--WoW API / Variables
local GetGuildInfo = GetGuildInfo
local UnitClass = UnitClass
local UnitExists = UnitExists
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local UnitIsPlayer = UnitIsPlayer
local UnitName = UnitName
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UNKNOWN = UNKNOWN

--[[
	Nameplates have no units on 3.3.5a. The target, mouseover and group members do have one, so their tags work like on unit frames.
	Any other nameplate uses the unit below, for which the functions used by the tags return what the nameplate itself shows.
]]
local PLATE_UNIT = "nameplate"
local plate -- the nameplate which is updating its tags

NP.GuildByName = {}
NP.TitleByName = {}

local function IsPlayerPlate()
	return plate.UnitType == "FRIENDLY_PLAYER" or plate.UnitType == "ENEMY_PLAYER"
end

local plateFuncs = {
	UnitName = function() return plate.UnitName or UNKNOWN end,
	UnitPVPName = function() return plate.UnitName or UNKNOWN end,
	UnitClass = function()
		local class = plate.UnitClass
		return class and E:LocalizedClassName(class, 2), class
	end,
	UnitLevel = function()
		local level = NP:UnitLevel(plate)
		return level == "??" and -1 or level
	end,
	UnitHealth = function() return plate.oldHealthBar:GetValue() end,
	UnitHealthMax = function()
		local _, maxHealth = plate.oldHealthBar:GetMinMaxValues()
		return maxHealth
	end,
	UnitPower = function() return 0 end,
	UnitPowerMax = function() end, -- not known
	UnitPowerType = function() end, -- not known
	UnitIsPlayer = IsPlayerPlate,
	UnitIsConnected = function() return 1 end,
	UnitReaction = function() return plate.UnitReaction end,
	UnitClassification = function()
		return (plate.BossIcon:IsShown() and "worldboss") or (plate.EliteIcon:IsShown() and "elite") or "normal"
	end,
	GetGuildInfo = function() return IsPlayerPlate() and NP.GuildByName[plate.UnitName] or nil end,
	GetTitleNPC = function(_, custom)
		local title = not IsPlayerPlate() and NP.TitleByName[plate.UnitName]
		return title and (custom and format(custom, title) or title) or nil
	end
}

for name, func in pairs(plateFuncs) do
	local original = rawget(Tags.Env, name)
	Tags.Env[name] = function(unit, ...)
		if unit == PLATE_UNIT then
			return func(unit, ...)
		end

		return (original or _G[name])(unit, ...)
	end
end

-- these have the unit as the second argument
do
	local UnitCanAttack = UnitCanAttack
	Tags.Env.UnitCanAttack = function(unit, other)
		if other == PLATE_UNIT then
			return plate.UnitReaction and plate.UnitReaction <= 4
		end

		return UnitCanAttack(unit, other)
	end

	local UnitDetailedThreatSituation = UnitDetailedThreatSituation
	Tags.Env.UnitDetailedThreatSituation = function(unit, other)
		if other == PLATE_UNIT then
			return nil, plate.ThreatStatus
		end

		return UnitDetailedThreatSituation(unit, other)
	end
end

-- tags which are the functions of the game itself
local gameFuncs = {
	[UnitClass] = plateFuncs.UnitClass,
	[UnitHealth] = plateFuncs.UnitHealth,
	[UnitHealthMax] = plateFuncs.UnitHealthMax,
	[UnitPower] = plateFuncs.UnitPower,
	[UnitPowerMax] = plateFuncs.UnitPowerMax
}

local function CallTag(frame, func, realUnit, customArgs)
	local unit = frame.unit
	if unit and UnitExists(unit) then
		return func(unit, realUnit, customArgs)
	end

	plate = frame

	-- tags can ask for something a nameplate doesn't know, those stay empty
	local success, text = pcall(gameFuncs[func] or func, PLATE_UNIT, nil, customArgs)
	return success and text or nil
end

local function UpdateTag(element)
	local frame = element.parent
	if frame.IconOnlyChanged or (element == frame.Level and (frame.NameOnlyChanged or NP.db.units[frame.UnitType].nameOnly)) then
		element:SetText()
		return
	end

	element:TagFunc()

	if element.tagWrap then
		local text = element:GetText()
		if text and text ~= "" then
			element:SetFormattedText(element.tagWrap, text)
		end
	end
end

local function GetTagEvents(tagFormat)
	local events = ""
	for tag in gmatch(tagFormat, "%[(.-)%]") do
		tag = gsub(gsub(gsub(tag, "{.*$", ""), "^.->", ""), "<.*$", "")
		events = format("%s %s", events, Tags.Events[tag] or "")
	end

	return events
end

function NP:Construct_Tags(frame)
	frame.isNamePlate = true
	frame.__elements = {}
	frame.colors = ElvUF.colors
	frame.ColorGradient = ElvUF.ColorGradient
	frame.Tag = Tags.Tag
	frame.Untag = Tags.Untag
	frame.CallTag = CallTag
end

function NP:Update_TagText(frame, element, tagFormat, wrap)
	if not tagFormat then
		if element.tagFormat then
			frame:Untag(element)
			element:SetText()
			element.tagFormat, element.tagWrap, element.tagEvents = nil, nil, nil
		end

		return
	end

	element.tagWrap = wrap

	if element.tagFormat ~= tagFormat then
		element.tagFormat = tagFormat
		element.tagEvents = GetTagEvents(tagFormat)

		frame:Tag(element, tagFormat)
		element.TagFunc = element.UpdateTag
		element.UpdateTag = UpdateTag
	end

	element:UpdateTag()
end

function NP:Update_Tags(frame, event)
	for _, element in ipairs(frame.TagElements) do
		if element.tagFormat and (not event or strfind(element.tagEvents, event, 1, true)) then
			element:UpdateTag()
		end
	end
end

-- guilds and titles are only known from units, remember them for the nameplates without one
function NP:CacheTitle(unit)
	local name = UnitName(unit)
	if not name or name == UNKNOWN then return end

	local cache, text
	if UnitIsPlayer(unit) then
		cache, text = NP.GuildByName, GetGuildInfo(unit)
	else
		cache, text = NP.TitleByName, Tags.Env.GetTitleNPC(unit)
	end

	if cache[name] ~= text then
		cache[name] = text

		for frame in pairs(NP.VisiblePlates) do
			if frame.UnitName == name then
				NP:Update_Tags(frame)
			end
		end
	end
end

function NP:Update_Title(frame)
	local db = NP.db.units[frame.UnitType].title
	local title = frame.Title
	if not db.enable then
		if title.tagFormat then
			NP:Update_TagText(frame, title)
			title:Hide()
		end

		return
	end

	title:ClearAllPoints()
	if frame.Health:IsShown() then
		title:SetPoint(E.InversePoints[db.position], db.parent == "Nameplate" and frame or frame[db.parent], db.position, db.xOffset, db.yOffset)
		title:SetParent(frame.Health)
	else
		title:SetPoint("TOP", frame.Name, "BOTTOM")
		title:SetParent(frame)
	end

	NP:Update_TagText(frame, title, db.format)
	title:Show()
end

function NP:Configure_Title(frame)
	local db = NP.db.units[frame.UnitType].title
	frame.Title:FontTemplate(LSM:Fetch("font", db.font), db.fontSize, db.fontOutline)
end

function NP:Construct_Title(frame)
	local title = frame:CreateFontString(nil, "OVERLAY")
	title:SetWordWrap(false)

	return title
end
