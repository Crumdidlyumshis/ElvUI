local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule('UnitFrames')
local SpellRange = E.Libs.SpellRange

local next = next
local tonumber = tonumber
local find = string.find

local CheckInteractDistance = CheckInteractDistance
local UnitCanAttack = UnitCanAttack
local UnitInParty = UnitInParty
local UnitInRaid = UnitInRaid
local UnitInRange = UnitInRange
local UnitIsConnected = UnitIsConnected
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsUnit = UnitIsUnit

local list = {}
UF.RangeSpells = list

function UF:UpdateRangeList(db)
	local spells = {}
	for spell, value in next, db do
		if value then
			spells[tonumber(spell) or spell] = true -- support spells by name
		end
	end

	return spells
end

function UF:UpdateRangeSpells()
	local db = E.global.unitframe.rangeCheck
	if db then
		list[1] = UF:UpdateRangeList(db.ENEMY[E.myclass])
		list[2] = UF:UpdateRangeList(db.FRIENDLY[E.myclass])
		list[3] = UF:UpdateRangeList(db.RESURRECT[E.myclass])
		list[4] = UF:UpdateRangeList(db.PET[E.myclass])
	end
end

function UF:UnitSpellRange(unit, spells)
	for spell in next, spells do
		if SpellRange.IsSpellInRange(spell, unit) == 1 then
			return true
		end
	end

	return false
end

local function getUnit(unit)
	if not find(unit, 'party') or not find(unit, 'raid') then
		for i = 1, 4 do
			if UnitIsUnit(unit, 'party'..i) then
				return 'party'..i
			end
		end

		for i = 1, 40 do
			if UnitIsUnit(unit, 'raid'..i) then
				return 'raid'..i
			end
		end
	else
		return unit
	end
end

local function friendlyIsInRange(unit)
	if (not UnitIsUnit(unit, 'player')) and (UnitInParty(unit) or UnitInRaid(unit)) then
		unit = getUnit(unit) -- swap the unit with `raid#` or `party#` when its NOT `player`, UnitIsUnit is true, and its not using `raid#` or `party#` already
	end

	local inRange, checkedRange = UnitInRange(unit)
	if checkedRange and not inRange then
		return false -- blizz checked and said the unit is out of range
	end

	if CheckInteractDistance(unit, 1) then
		return true -- within 28 yards (arg2 as 1 is Compare Achievements distance)
	end

	if UnitIsDeadOrGhost(unit) and next(list[3]) then -- dead with rez spells
		return UF:UnitSpellRange(unit, list[3])
	end

	return UF:UnitSpellRange(unit, list[2]) -- you have some healy spell
end

local function petIsInRange(unit)
	if CheckInteractDistance(unit, 2) then
		return true -- within 8 yards (arg2 as 2 is Trade distance)
	end

	return UF:UnitSpellRange(unit, list[2]) or UF:UnitSpellRange(unit, list[4])
end

local function enemyIsInRange(unit)
	if CheckInteractDistance(unit, 2) then
		return true -- within 8 yards (arg2 as 2 is Trade distance)
	end

	return UF:UnitSpellRange(unit, list[1])
end

function UF:UpdateRange(unit)
	if not self.Fader then return end
	local alpha

	unit = unit or self.unit

	if self.forceInRange or unit == 'player' then
		alpha = self.Fader.MaxAlpha
	elseif self.forceNotInRange then
		alpha = self.Fader.MinAlpha
	elseif unit then
		if UnitCanAttack('player', unit) then
			alpha = (enemyIsInRange(unit) and self.Fader.MaxAlpha) or self.Fader.MinAlpha
		elseif UnitIsUnit(unit, 'pet') then
			alpha = (petIsInRange(unit) and self.Fader.MaxAlpha) or self.Fader.MinAlpha
		else
			alpha = (UnitIsConnected(unit) and friendlyIsInRange(unit) and self.Fader.MaxAlpha) or self.Fader.MinAlpha
		end
	else
		alpha = self.Fader.MaxAlpha
	end

	self.Fader.RangeAlpha = alpha
end