local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")

--Lua functions
local find, match = string.find, string.match
local select, tonumber = select, tonumber
--WoW API / Variables
local CreateFrame = CreateFrame
local GetNumRaidMembers = GetNumRaidMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local IsPartyLeader = IsPartyLeader
local UnitAffectingCombat = UnitAffectingCombat
local UnitInParty = UnitInParty
local UnitInRaid = UnitInRaid
local UnitIsPartyLeader = UnitIsPartyLeader

local function CheckLeader(unit)
	if unit == "player" then
		return IsPartyLeader()
	elseif unit ~= "player" and (UnitInParty(unit) or UnitInRaid(unit)) then
		local gtype, index = match(unit, "(%D+)(%d+)")
		index = tonumber(index)
		if gtype == "party" and GetNumRaidMembers() == 0 then
			return GetPartyLeaderIndex() == index
		elseif gtype == "raid" and GetNumRaidMembers() > 0 then
			return select(2, GetRaidRosterInfo(index)) == 2
		elseif not gtype then -- target
			return UnitIsPartyLeader(unit)
		end
	end
end

local function UpdateOverride(self)
	local element = self.LeaderIndicator

	if element.PreUpdate then
		element:PreUpdate()
	end

	local isLeader = CheckLeader(self.unit)

	if isLeader and not (element.combatHide and UnitAffectingCombat(self.unit)) then
		element:Show()
	else
		element:Hide()
	end

	if element.PostUpdate then
		return element:PostUpdate(isLeader)
	end
end

function UF:Construct_RaidRoleFrames(frame)
	local anchor = CreateFrame("Frame", nil, frame.RaisedElementParent)
	frame.LeaderIndicator = anchor:CreateTexture(nil, "OVERLAY")
	frame.AssistantIndicator = anchor:CreateTexture(nil, "OVERLAY")
	frame.MasterLooterIndicator = anchor:CreateTexture(nil, "OVERLAY")
	frame.RaidRoleIndicator = anchor:CreateTexture(nil, "OVERLAY")

	anchor:Size(36, 12)
	frame.LeaderIndicator:Size(12)
	frame.AssistantIndicator:Size(12)
	frame.MasterLooterIndicator:Size(12)
	frame.RaidRoleIndicator:Size(12)

	frame.LeaderIndicator.Override = UpdateOverride

	frame.LeaderIndicator.PostUpdate = UF.RaidRoleUpdate
	frame.AssistantIndicator.PostUpdate = UF.RaidRoleUpdate
	frame.MasterLooterIndicator.PostUpdate = UF.RaidRoleUpdate
	frame.RaidRoleIndicator.PostUpdate = UF.RaidRoleUpdate

	return anchor
end

function UF:Configure_RaidRoleIcons(frame)
	local raidRoleFrameAnchor = frame.RaidRoleFramesAnchor

	local db = frame.db.raidRoleIcons
	if db.enable then
		raidRoleFrameAnchor:Show()

		frame.LeaderIndicator.combatHide = db.combatHide
		frame.AssistantIndicator.combatHide = db.combatHide
		frame.MasterLooterIndicator.combatHide = db.combatHide
		frame.RaidRoleIndicator.combatHide = db.combatHide

		if not frame:IsElementEnabled("LeaderIndicator") then
			frame:EnableElement("LeaderIndicator")
			frame:EnableElement("AssistantIndicator")
			frame:EnableElement("MasterLooterIndicator")
			frame:EnableElement("RaidRoleIndicator")
		end

		raidRoleFrameAnchor:ClearAllPoints()
		raidRoleFrameAnchor:Point(db.position, frame, db.xOffset, db.yOffset)
	elseif frame:IsElementEnabled("LeaderIndicator") then
		raidRoleFrameAnchor:Hide()
		frame:DisableElement("LeaderIndicator")
		frame:DisableElement("AssistantIndicator")
		frame:DisableElement("MasterLooterIndicator")
		frame:DisableElement("RaidRoleIndicator")
	end
end

function UF:RaidRoleUpdate()
	local anchor = self:GetParent()
	local frame = anchor and anchor:GetParent():GetParent()
	if not frame then return end

	local db = frame.db and frame.db.raidRoleIcons
	if db then
		local leader = frame.LeaderIndicator
		local assistant = frame.AssistantIndicator
		local masterLooter = frame.MasterLooterIndicator
		local raidRole = frame.RaidRoleIndicator

		local pos, x, y = db.position or "TOPLEFT", db.xOffset or 0, db.yOffset or 4
		local size = 12 * (db.scale or 1)

		local right = find(pos, "RIGHT")
		local pos1 = right and "RIGHT" or "LEFT"
		local pos2 = right and "LEFT" or "RIGHT"

		leader:Size(size)
		leader:ClearAllPoints()
		leader:Point(pos, anchor, x, y)

		assistant:Size(size)
		assistant:ClearAllPoints()
		assistant:Point(pos, anchor, x, y)

		local isMAMT = raidRole:IsShown()
		if isMAMT then -- assist / tank
			raidRole:Size(size)
			raidRole:ClearAllPoints()
			raidRole:Point(pos1, leader, pos2)
		end

		if masterLooter:IsShown() then
			masterLooter:Size(size)
			masterLooter:ClearAllPoints()

			if isMAMT then
				masterLooter:Point(pos1, raidRole, pos2)
			else
				masterLooter:Point(pos1, leader, pos2)
			end
		end
	end
end
