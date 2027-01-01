local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM
local LAI = E.Libs.LAI
local LCG = E.Libs.CustomGlow

--Lua functions
local ipairs, next, pairs, rawget, rawset, select, setmetatable, tonumber, type, unpack = ipairs, next, pairs, rawget, rawset, select, setmetatable, tonumber, type, unpack
local tinsert, sort, twipe = table.insert, table.sort, table.wipe
local huge, max, min = math.huge, math.max, math.min
local gsub, match = string.gsub, string.match
--WoW API / Variables
local GetInstanceInfo = GetInstanceInfo
local GetInventoryItemID = GetInventoryItemID
local GetMinimapZoneText = GetMinimapZoneText
local GetNumQuestLeaderBoards = GetNumQuestLeaderBoards
local GetNumQuestLogEntries = GetNumQuestLogEntries
local GetQuestGreenRange = GetQuestGreenRange
local GetQuestLogLeaderBoard = GetQuestLogLeaderBoard
local GetRealZoneText = GetRealZoneText
local GetSpellCooldown = GetSpellCooldown
local GetSpellInfo = GetSpellInfo
local GetTime = GetTime
local IsEquippedItem = IsEquippedItem
local IsResting = IsResting
local IsSpellKnown = IsSpellKnown
local PlaySoundFile = PlaySoundFile
local UnitAffectingCombat = UnitAffectingCombat
local UnitAura = UnitAura
local UnitCanAttack = UnitCanAttack
local UnitClassification = UnitClassification
local UnitCreatureType = UnitCreatureType
local UnitExists = UnitExists
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local UnitInParty = UnitInParty
local UnitInRaid = UnitInRaid
local UnitInVehicle = UnitInVehicle
local UnitIsCharmed = UnitIsCharmed
local UnitIsConnected = UnitIsConnected
local UnitIsInMyGuild = UnitIsInMyGuild
local UnitIsPlayer = UnitIsPlayer
local UnitIsPossessed = UnitIsPossessed
local UnitIsPVP = UnitIsPVP
local UnitIsUnit = UnitIsUnit
local UnitName = UnitName
local UnitPlayerControlled = UnitPlayerControlled
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitReaction = UnitReaction

local QUEST_MONSTERS_KILLED = QUEST_MONSTERS_KILLED

NP.StyleFilterStackPattern = '([^\n]+)\n?(%d*)$'
NP.TriggerConditions = {
	reactions = {'hated', 'hostile', 'unfriendly', 'neutral', 'friendly', 'honored', 'revered', 'exalted'},
	raidTargets = {'star', 'circle', 'diamond', 'triangle', 'moon', 'square', 'cross', 'skull'},
	offTankThreat = {[0] = -3, -2, -1}, -- exclude status 3
	tankThreat = {[0] = 3, 2, 1, 0},
	frameTypes = {
		FRIENDLY_PLAYER = "friendlyPlayer",
		FRIENDLY_NPC = "friendlyNPC",
		ENEMY_PLAYER = "enemyPlayer",
		ENEMY_NPC = "enemyNPC",
	},
	roles = {
		TANK = "tank",
		HEALER = "healer",
		DAMAGER = "damager"
	},
	keys = {
		Modifier = IsModifierKeyDown,
		Shift = IsShiftKeyDown,
		Alt = IsAltKeyDown,
		Control = IsControlKeyDown,
		LeftShift = IsLeftShiftKeyDown,
		LeftAlt = IsLeftAltKeyDown,
		LeftControl = IsLeftControlKeyDown,
		RightShift = IsRightShiftKeyDown,
		RightAlt = IsRightAltKeyDown,
		RightControl = IsRightControlKeyDown,
	},
	threat = {
		[-3] = 'offTank',
		[-2] = 'offTankGoodTransition', -- status 1
		[-1] = 'offTankBadTransition', -- status 2
		[0] = 'good',
		[1] = 'badTransition',
		[2] = 'goodTransition',
		[3] = 'bad'
	},
	totems = {},
	uniqueUnits = {}
}

do -- E.CreatureTypes; Do *not* change the value, only the key (['key'] = 'value').
	local c, locale = {}, E.locale
	if locale == 'frFR' then
		c['Aberration'] = 'Aberration'
		c['Bête'] = 'Beast'
		c['Bestiole'] = 'Critter'
		c['Démon'] = 'Demon'
		c['Draconien'] = 'Dragonkin'
		c['Élémentaire'] = 'Elemental'
		c['Nuage de gaz'] = 'Gas Cloud'
		c['Géant'] = 'Giant'
		c['Humanoïde'] = 'Humanoid'
		c['Machine'] = 'Mechanical'
		c['Non spécifié'] = 'Not specified'
		c['Totem'] = 'Totem'
		c['Mort-vivant'] = 'Undead'
		c['Mascotte sauvage'] = 'Wild Pet'
		c['Familier pacifique'] = 'Non-combat Pet'
	elseif locale == 'deDE' then
		c['Anomalie'] = 'Aberration'
		c['Wildtier'] = 'Beast'
		c['Kleintier'] = 'Critter'
		c['Dämon'] = 'Demon'
		c['Drachkin'] = 'Dragonkin'
		c['Elementar'] = 'Elemental'
		c['Gaswolke'] = 'Gas Cloud'
		c['Riese'] = 'Giant'
		c['Humanoid'] = 'Humanoid'
		c['Mechanisch'] = 'Mechanical'
		c['Nicht spezifiziert'] = 'Not specified'
		c['Totem'] = 'Totem'
		c['Untoter'] = 'Undead'
		c['Ungezähmtes Tier'] = 'Wild Pet'
		c['Haustier'] = 'Non-combat Pet'
	elseif locale == 'koKR' then
		c['돌연변이'] = 'Aberration'
		c['야수'] = 'Beast'
		c['동물'] = 'Critter'
		c['악마'] = 'Demon'
		c['용족'] = 'Dragonkin'
		c['정령'] = 'Elemental'
		c['가스'] = 'Gas Cloud'
		c['거인'] = 'Giant'
		c['인간형'] = 'Humanoid'
		c['기계'] = 'Mechanical'
		c['기타'] = 'Not specified'
		c['토템'] = 'Totem'
		c['언데드'] = 'Undead'
		c['야생 애완동물'] = 'Wild Pet'
		c['애완동물'] = 'Non-combat Pet'
	elseif locale == 'ruRU' then
		c['Аберрация'] = 'Aberration'
		c['Животное'] = 'Beast'
		c['Существо'] = 'Critter'
		c['Демон'] = 'Demon'
		c['Дракон'] = 'Dragonkin'
		c['Элементаль'] = 'Elemental'
		c['Газовое облако'] = 'Gas Cloud'
		c['Великан'] = 'Giant'
		c['Гуманоид'] = 'Humanoid'
		c['Механизм'] = 'Mechanical'
		c['Не указано'] = 'Not specified'
		c['Тотем'] = 'Totem'
		c['Нежить'] = 'Undead'
		c['дикий питомец'] = 'Wild Pet'
		c['Спутник'] = 'Non-combat Pet'
	elseif locale == 'zhCN' then
		c['畸变'] = 'Aberration'
		c['野兽'] = 'Beast'
		c['小动物'] = 'Critter'
		c['恶魔'] = 'Demon'
		c['龙类'] = 'Dragonkin'
		c['元素生物'] = 'Elemental'
		c['气体云雾'] = 'Gas Cloud'
		c['巨人'] = 'Giant'
		c['人型生物'] = 'Humanoid'
		c['机械'] = 'Mechanical'
		c['未指定'] = 'Not specified'
		c['图腾'] = 'Totem'
		c['亡灵'] = 'Undead'
		c['野生宠物'] = 'Wild Pet'
		c['非战斗宠物'] = 'Non-combat Pet'
	elseif locale == 'zhTW' then
		c['畸變'] = 'Aberration'
		c['野獸'] = 'Beast'
		c['小動物'] = 'Critter'
		c['惡魔'] = 'Demon'
		c['龍類'] = 'Dragonkin'
		c['元素生物'] = 'Elemental'
		c['氣體雲'] = 'Gas Cloud'
		c['巨人'] = 'Giant'
		c['人型生物'] = 'Humanoid'
		c['機械'] = 'Mechanical'
		c['不明'] = 'Not specified'
		c['圖騰'] = 'Totem'
		c['不死族'] = 'Undead'
		c['野生寵物'] = 'Wild Pet'
		c['非戰鬥寵物'] = 'Non-combat Pet'
	elseif locale == 'esES' then
		c['Desviación'] = 'Aberration'
		c['Bestia'] = 'Beast'
		c['Alma'] = 'Critter'
		c['Demonio'] = 'Demon'
		c['Dragon'] = 'Dragonkin'
		c['Elemental'] = 'Elemental'
		c['Nube de Gas'] = 'Gas Cloud'
		c['Gigante'] = 'Giant'
		c['Humanoide'] = 'Humanoid'
		c['Mecánico'] = 'Mechanical'
		c['No especificado'] = 'Not specified'
		c['Tótem'] = 'Totem'
		c['No-muerto'] = 'Undead'
		c['Mascota salvaje'] = 'Wild Pet'
		c['Mascota no combatiente'] = 'Non-combat Pet'
	elseif locale == 'esMX' then
		c['Desviación'] = 'Aberration'
		c['Bestia'] = 'Beast'
		c['Alma'] = 'Critter'
		c['Demonio'] = 'Demon'
		c['Dragón'] = 'Dragonkin'
		c['Elemental'] = 'Elemental'
		c['Nube de Gas'] = 'Gas Cloud'
		c['Gigante'] = 'Giant'
		c['Humanoide'] = 'Humanoid'
		c['Mecánico'] = 'Mechanical'
		c['Sin especificar'] = 'Not specified'
		c['Totém'] = 'Totem'
		c['No-muerto'] = 'Undead'
		c['Mascota salvaje'] = 'Wild Pet'
		c['Mascota mansa'] = 'Non-combat Pet'
	elseif locale == 'ptBR' then
		c['Aberração'] = 'Aberration'
		c['Fera'] = 'Beast'
		c['Bicho'] = 'Critter'
		c['Demônio'] = 'Demon'
		c['Dracônico'] = 'Dragonkin'
		c['Elemental'] = 'Elemental'
		c['Gasoso'] = 'Gas Cloud'
		c['Gigante'] = 'Giant'
		c['Humanoide'] = 'Humanoid'
		c['Mecânico'] = 'Mechanical'
		c['Não especificado'] = 'Not specified'
		c['Totem'] = 'Totem'
		c['Renegado'] = 'Undead'
		c['Mascote Selvagem'] = 'Wild Pet'
		c['Mascote não-combatente'] = 'Non-combat Pet'
	elseif locale == 'itIT' then
		c['Aberrazione'] = 'Aberration'
		c['Bestia'] = 'Beast'
		c['Animale'] = 'Critter'
		c['Demone'] = 'Demon'
		c['Dragoide'] = 'Dragonkin'
		c['Elementale'] = 'Elemental'
		c['Nube di Gas'] = 'Gas Cloud'
		c['Gigante'] = 'Giant'
		c['Umanoide'] = 'Humanoid'
		c['Meccanico'] = 'Mechanical'
		c['Non Specificato'] = 'Not specified'
		c['Totem'] = 'Totem'
		c['Non Morto'] = 'Undead'
		c['Mascotte selvatica'] = 'Wild Pet'
		c['Animale Non combattente'] = 'Non-combat Pet'
	else -- enUS
		c['Aberration'] = 'Aberration'
		c['Beast'] = 'Beast'
		c['Critter'] = 'Critter'
		c['Demon'] = 'Demon'
		c['Dragonkin'] = 'Dragonkin'
		c['Elemental'] = 'Elemental'
		c['Gas Cloud'] = 'Gas Cloud'
		c['Giant'] = 'Giant'
		c['Humanoid'] = 'Humanoid'
		c['Mechanical'] = 'Mechanical'
		c['Not specified'] = 'Not specified'
		c['Totem'] = 'Totem'
		c['Undead'] = 'Undead'
		c['Wild Pet'] = 'Wild Pet'
		c['Non-combat Pet'] = 'Non-combat Pet'
	end

	E.CreatureTypes = c
end

local totemTypes = {
	air = { -- Air Totems
		[8177] = "a1",	-- Grounding Totem
		[10595] = "a2",	-- Nature Resistance Totem I
		[10600] = "a2",	-- Nature Resistance Totem II
		[10601] = "a2",	-- Nature Resistance Totem III
		[25574] = "a2",	-- Nature Resistance Totem IV
		[58746] = "a2",	-- Nature Resistance Totem V
		[58749] = "a2",	-- Nature Resistance Totem VI
		[6495] = "a3",	-- Sentry Totem
		[8512] = "a4",	-- Windfury Totem
		[3738] = "a5",	-- Wrath of Air Totem
	},
	earth = { -- Earth Totems
		[2062] = "e1",	-- Earth Elemental Totem
		[2484] = "e2",	-- Earthbind Totem
		[5730] = "e3",	-- Stoneclaw Totem I
		[6390] = "e3",	-- Stoneclaw Totem II
		[6391] = "e3",	-- Stoneclaw Totem III
		[6392] = "e3",	-- Stoneclaw Totem IV
		[10427] = "e3",	-- Stoneclaw Totem V
		[10428] = "e3",	-- Stoneclaw Totem VI
		[25525] = "e3",	-- Stoneclaw Totem VII
		[58580] = "e3",	-- Stoneclaw Totem VIII
		[58581] = "e3",	-- Stoneclaw Totem IX
		[58582] = "e3",	-- Stoneclaw Totem X
		[8071] = "e4",	-- Stoneskin Totem I -- Faction Champs
		[8154] = "e4",	-- Stoneskin Totem II
		[8155] = "e4",	-- Stoneskin Totem III
		[10406] = "e4",	-- Stoneskin Totem IV
		[10407] = "e4",	-- Stoneskin Totem V
		[10408] = "e4",	-- Stoneskin Totem VI
		[25508] = "e4",	-- Stoneskin Totem VII
		[25509] = "e4",	-- Stoneskin Totem VIII
		[58751] = "e4",	-- Stoneskin Totem IX
		[58753] = "e4",	-- Stoneskin Totem X
		[8075] = "e5",	-- Strength of Earth Totem I -- Faction Champs
		[8160] = "e5",	-- Strength of Earth Totem II
		[8161] = "e5",	-- Strength of Earth Totem III
		[10442] = "e5",	-- Strength of Earth Totem IV
		[25361] = "e5",	-- Strength of Earth Totem V
		[25528] = "e5",	-- Strength of Earth Totem VI
		[57622] = "e5",	-- Strength of Earth Totem VII
		[58643] = "e5",	-- Strength of Earth Totem VIII
		[8143] = "e6",	-- Tremor Totem
	},
	fire = { -- Fire Totems
		[2894] = "f1",	-- Fire Elemental Totem
		[8227] = "f2",	-- Flametongue Totem I -- Faction Champs
		[8249] = "f2",	-- Flametongue Totem II
		[10526] = "f2",	-- Flametongue Totem III
		[16387] = "f2",	-- Flametongue Totem IV
		[25557] = "f2",	-- Flametongue Totem V
		[58649] = "f2",	-- Flametongue Totem VI
		[58652] = "f2",	-- Flametongue Totem VII
		[58656] = "f2",	-- Flametongue Totem VIII
		[8181] = "f3",	-- Frost Resistance Totem I
		[10478] = "f3",	-- Frost Resistance Totem II
		[10479] = "f3",	-- Frost Resistance Totem III
		[25560] = "f3",	-- Frost Resistance Totem IV
		[58741] = "f3",	-- Frost Resistance Totem V
		[58745] = "f3",	-- Frost Resistance Totem VI
		[8190] = "f4",	-- Magma Totem I
		[10585] = "f4",	-- Magma Totem II
		[10586] = "f4",	-- Magma Totem III
		[10587] = "f4",	-- Magma Totem IV
		[25552] = "f4",	-- Magma Totem V
		[58731] = "f4",	-- Magma Totem VI
		[58734] = "f4",	-- Magma Totem VII
		[3599] = "f5",	-- Searing Totem I -- Faction Champs
		[6363] = "f5",	-- Searing Totem II
		[6364] = "f5",	-- Searing Totem III
		[6365] = "f5",	-- Searing Totem IV
		[10437] = "f5",	-- Searing Totem V
		[10438] = "f5",	-- Searing Totem VI
		[25533] = "f5",	-- Searing Totem VII
		[58699] = "f5",	-- Searing Totem VIII
		[58703] = "f5",	-- Searing Totem IX
		[58704] = "f5",	-- Searing Totem X
		[30706] = "f6",	-- Totem of Wrath I
		[57720] = "f6",	-- Totem of Wrath II
		[57721] = "f6",	-- Totem of Wrath III
		[57722] = "f6",	-- Totem of Wrath IV
	},
	water = { -- Water Totems
		[8170] = "w1",	-- Cleansing Totem
		[8184] = "w2",	-- Fire Resistance Totem I
		[10537] = "w2",	-- Fire Resistance Totem II
		[10538] = "w2",	-- Fire Resistance Totem III
		[25563] = "w2",	-- Fire Resistance Totem IV
		[58737] = "w2",	-- Fire Resistance Totem V
		[58739] = "w2",	-- Fire Resistance Totem VI
		[5394] = "w3",	-- Healing Stream Totem I -- Faction Champs
		[6375] = "w3",	-- Healing Stream Totem II
		[6377] = "w3",	-- Healing Stream Totem III
		[10462] = "w3",	-- Healing Stream Totem IV
		[10463] = "w3",	-- Healing Stream Totem V
		[25567] = "w3",	-- Healing Stream Totem VI
		[58755] = "w3",	-- Healing Stream Totem VII
		[58756] = "w3",	-- Healing Stream Totem VIII
		[58757] = "w3",	-- Healing Stream Totem IX
		[5675] = "w4",	-- Mana Spring Totem I
		[10495] = "w4",	-- Mana Spring Totem II
		[10496] = "w4",	-- Mana Spring Totem III
		[10497] = "w4",	-- Mana Spring Totem IV
		[25570] = "w4",	-- Mana Spring Totem V
		[58771] = "w4",	-- Mana Spring Totem VI
		[58773] = "w4",	-- Mana Spring Totem VII
		[58774] = "w4",	-- Mana Spring Totem VIII
		[16190] = "w5"	-- Mana Tide Totem
	},
	other = {
		[724] = "o1"	-- Lightwell
	}
}

local totemRanks = {
	"",
	" II",
	" III",
	" IV",
	" V",
	" VI",
	" VII",
	" VIII",
	" IX",
	" X"
}

local uniqueUnitTypes = {
	pvp = {
		[34433] = "u1", -- Shadow Fiend
	},
	pve = {
		[72052] = "u2", -- Kinetic Bomb
	}
}

G.nameplates.uniqueUnitTypes = uniqueUnitTypes

for unitType, units in pairs(uniqueUnitTypes) do
	for spellID, unit in pairs(units) do
		local name, _, texture = GetSpellInfo(spellID)
		NP.TriggerConditions.uniqueUnits[unit] = {name, unitType, texture}
		NP.UniqueUnits[name] = unit
	end
end

for totemSchool, totems in pairs(totemTypes) do
	for spellID, totemID in pairs(totems) do
		local totemName, rank, texture = GetSpellInfo(spellID)

		if not NP.TriggerConditions.totems[totemID] then
			NP.TriggerConditions.totems[totemID] = {totemName, totemSchool, texture}
		end

		rank = totemRanks[tonumber(match(rank, ("%d+")))]

		if rank then
			totemName = totemName..rank
		else
			totemName = totemName
		end

		NP.Totems[totemName] = totemID
	end
end

G.nameplates.totemTypes = totemTypes

function NP:StyleFilterAuraTimer(frame)
	frame.StyleFilterAuraTicker = nil

	if NP.VisiblePlates[frame] then
		NP:StyleFilterUpdate(frame, "FAKE_AuraWaitTimer")
	end
end

function NP:StyleFilterAuraWait(frame, updateIn)
	if frame.StyleFilterAuraTicker then
		NP:CancelTimer(frame.StyleFilterAuraTicker)
		frame.StyleFilterAuraTicker = nil
	end

	if updateIn then -- also add a tenth of a second to updateIn to prevent the timer from firing on the same second
		frame.StyleFilterAuraTicker = NP:ScheduleTimer("StyleFilterAuraTimer", updateIn + 0.1, frame)
	end
end

-- the auras of the player and pet are read from the unit, the others are the ones we know about
function NP:StyleFilterAuraData(frame, index, filter, unit)
	if unit then
		local name, _, _, count, debuffType, _, expiration, caster, _, _, spellID = UnitAura(unit, index, filter)
		return name, count, debuffType, expiration, caster and UnitGUID(caster), spellID
	end

	local isAura, name, _, count, debuffType, _, expiration, sourceGUID, spellID = LAI:GUIDAura(frame.guid, index, filter)
	if isAura then
		return name, count, debuffType, expiration, sourceGUID, spellID
	end
end

function NP:StyleFilterDispelCheck(frame, filter)
	local index, now = 1, GetTime()
	local name, _, debuffType, expiration = NP:StyleFilterAuraData(frame, index, filter)
	while name do
		if not expiration or expiration == 0 or expiration > now then
			if filter == "HELPFUL" then
				if debuffType == "Magic" then
					return true
				end
			elseif E:IsDispellableByMe(debuffType) then
				return true
			end
		end

		index = index + 1
		name, _, debuffType, expiration = NP:StyleFilterAuraData(frame, index, filter)
	end
end

function NP:StyleFilterAuraCheck(frame, names, filter, mustHaveAll, missing, minTimeLeft, maxTimeLeft, fromMe, fromPet, onMe, onPet)
	local total, count, now = 0, 0, GetTime()
	local unit = (onMe and "player") or (onPet and "pet") or nil
	local myGUID, vehicleGUID, petGUID = UnitGUID("player"), UnitGUID("vehicle"), UnitGUID("pet")
	local hasMinTime = minTimeLeft and minTimeLeft ~= 0
	local hasMaxTime = maxTimeLeft and maxTimeLeft ~= 0

	for name, value in pairs(names) do
		if value == true then --only if they are turned on
			total = total + 1 --keep track of the names

			local spellName, stacks = match(name, NP.StyleFilterStackPattern)
			local spell, index, matched = tonumber(spellName), 1
			stacks = tonumber(stacks) -- send stacks to nil or int

			local auraName, auraCount, _, expiration, sourceGUID, spellID = NP:StyleFilterAuraData(frame, index, filter, unit)
			while auraName do -- check the auras of the unit, not the icons, those can be filtered or turned off
				local timeLeft = (expiration and expiration > 0 and expiration - now) or huge -- without a duration it never runs out
				local isMe, isPet = sourceGUID and (sourceGUID == myGUID or sourceGUID == vehicleGUID), sourceGUID and sourceGUID == petGUID
				local fromAllow = (fromMe and isMe) or (fromPet and isPet) or (not fromMe and not fromPet)
				if timeLeft > 0 and fromAllow and (auraName == spellName or (spell and spellID == spell)) and (not stacks or (auraCount and auraCount >= stacks)) then
					if (not hasMinTime or timeLeft > minTimeLeft) and (not hasMaxTime or timeLeft < maxTimeLeft) then
						matched = true
					end

					if timeLeft ~= huge then -- if we use a min/max time setting; we must check again when it's reached
						local minWait, maxWait = hasMinTime and timeLeft - minTimeLeft, hasMaxTime and timeLeft - maxTimeLeft
						if minWait and minWait > 0 then frame.StyleFilterAuraWaitTime = min(minWait, frame.StyleFilterAuraWaitTime or minWait) end
						if maxWait and maxWait > 0 then frame.StyleFilterAuraWaitTime = min(maxWait, frame.StyleFilterAuraWaitTime or maxWait) end
					end
				end

				index = index + 1
				auraName, auraCount, _, expiration, sourceGUID, spellID = NP:StyleFilterAuraData(frame, index, filter, unit)
			end

			if matched then
				count = count + 1 --keep track of how many matches we have
			end
		end
	end

	if total == 0 then
		return nil --If no auras are checked just pass nil, we dont need to run the filter here.
	else
		return ((mustHaveAll and not missing) and total == count)	-- [x] Check for all [ ] Missing: total needs to match count
		or ((not mustHaveAll and not missing) and count > 0)		-- [ ] Check for all [ ] Missing: count needs to be greater than zero
		or ((not mustHaveAll and missing) and count == 0)			-- [ ] Check for all [x] Missing: count needs to be zero
		or ((mustHaveAll and missing) and total ~= count)			-- [x] Check for all [x] Missing: count must not match total
	end
end

function NP:StyleFilterCooldownCheck(names, mustHaveAll)
	local total, count = 0, 0
	local _, gcd = GetSpellCooldown(61304)
	if not gcd then gcd = 1.5 end

	for name, value in pairs(names) do
		if value == "ONCD" or value == "OFFCD" then --only if they are turned on
			local spellID = tonumber(name)
			local _, duration = GetSpellCooldown((spellID and GetSpellInfo(spellID)) or name)
			if duration then -- GetSpellCooldown will return nil if not known by your class
				total = total + 1 --keep track of the names

				if (duration > gcd and value == "ONCD")
				or (duration <= gcd and value == "OFFCD") then
					count = count + 1
					--print(((duration > gcd and value == "ONCD") and name.."passes because it is on cd.") or ((duration <= gcd and value == "OFFCD") and name.." passes because it is off cd."))
				end
			end
		end
	end

	if total == 0 then
		return nil
	else
		return (mustHaveAll and total == count) or (not mustHaveAll and count > 0)
	end
end

local function UnitClassColor(frame)
	return frame.UnitClass and E:ClassColor(frame.UnitClass) or nil
end

-- keep the glow while the filters are checked again, otherwise it would start over every time
function NP:StyleFilterClearGlow(frame)
	if frame.GlowActive then
		LCG.HideOverlayGlow(frame.Health, frame.GlowStyle)
		frame.GlowActive, frame.GlowStyle = nil, nil
	end
end

function NP:StyleFilterSetChanges(frame, actions, HealthColorChanged, BorderChanged, FlashingHealth, TextureChanged, ScaleChanged, FrameLevelChanged, AlphaChanged, NameColorChanged, NameOnlyChanged, VisibilityChanged, IconChanged, IconOnlyChanged, CastbarColorChanged, PowerColorChanged, GlowChanged, PortraitChanged, TagsChanged)
	if VisibilityChanged then
		frame.StyleChanged = true
		frame.VisibilityChanged = true
		frame:Hide()
		return --We hide it. Lets not do other things (no point)
	end
	if FrameLevelChanged then
		frame.StyleChanged = true
		frame.FrameLevelChanged = actions.frameLevel -- we pass this to `ResetNameplateFrameLevel`
	end
	if HealthColorChanged then
		frame.StyleChanged = true
		frame.HealthColorChanged = true
		local hc = (actions.color.healthClass and UnitClassColor(frame)) or actions.color.healthColor
		frame.Health:SetStatusBarColor(hc.r, hc.g, hc.b, hc.a or 1)
		frame.CutawayHealth:SetStatusBarColor(hc.r * 1.5, hc.g * 1.5, hc.b * 1.5, hc.a or 1)
	end
	if PowerColorChanged then
		frame.StyleChanged = true
		frame.PowerColorChanged = (actions.color.powerClass and UnitClassColor(frame)) or actions.color.powerColor -- we pass this to `Update_PowerColor`
		NP:Update_Power(frame)
	end
	if BorderChanged then --Lets lock this to the values we want (needed for when the media border color changes)
		frame.StyleChanged = true
		frame.BorderChanged = true
		local bc = (actions.color.borderClass and UnitClassColor(frame)) or actions.color.borderColor
		frame.Health.bordertop:SetTexture(bc.r, bc.g, bc.b, bc.a or 1)
		frame.Health.borderbottom:SetTexture(bc.r, bc.g, bc.b, bc.a or 1)
		frame.Health.borderleft:SetTexture(bc.r, bc.g, bc.b, bc.a or 1)
		frame.Health.borderright:SetTexture(bc.r, bc.g, bc.b, bc.a or 1)
	end
	if FlashingHealth then
		frame.StyleChanged = true
		frame.FlashingHealth = true
		if not TextureChanged then
			frame.FlashTexture:SetTexture(LSM:Fetch("statusbar", NP.db.statusbar))
		end
		local fc = (actions.flash.class and UnitClassColor(frame)) or actions.flash.color
		frame.FlashTexture:SetVertexColor(fc.r, fc.g, fc.b)
		frame.FlashTexture:SetAlpha(fc.a or 1)
		frame.FlashTexture:Show()
		E:Flash(frame.FlashTexture, actions.flash.speed * 0.1, true)
	end
	if TextureChanged then
		frame.StyleChanged = true
		frame.TextureChanged = true
		local tex = LSM:Fetch("statusbar", actions.texture.texture)
		frame.Health.Highlight:SetTexture(tex)
		frame.Health:SetStatusBarTexture(tex)
		if FlashingHealth then
			frame.FlashTexture:SetTexture(tex)
		end
	end
	if GlowChanged then
		frame.StyleChanged = true
		frame.GlowChanged = true
		if frame.GlowActive ~= actions.glow then
			NP:StyleFilterClearGlow(frame)
			frame.GlowActive, frame.GlowStyle = actions.glow, actions.glow.style
			LCG.ShowOverlayGlow(frame.Health, actions.glow)
		end
	end
	if ScaleChanged then
		frame.StyleChanged = true
		frame.ScaleChanged = true
		local scale = (frame.ThreatScale or 1)
		frame.ActionScale = actions.scale
		if frame.isTarget and NP.db.useTargetScale then
			scale = scale * NP.db.targetScale
		end
		NP:ScalePlate(frame, scale * actions.scale)
	end
	if AlphaChanged then
		frame.StyleChanged = true
		frame.AlphaChanged = true
		NP:PlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), actions.alpha / 100)
	end
	if NameColorChanged then
		frame.StyleChanged = true
		frame.NameColorChanged = true
		local nameText = frame.oldName:GetText()
		if nameText and nameText ~= "" then
			frame.Name:SetTextColor(actions.color.nameColor.r, actions.color.nameColor.g, actions.color.nameColor.b, actions.color.nameColor.a)
			if NP.db.nameColoredGlow then
				frame.Name.NameOnlyGlow:SetVertexColor(actions.color.nameColor.r - 0.1, actions.color.nameColor.g - 0.1, actions.color.nameColor.b - 0.1, 1)
			end
		end
	end
	if CastbarColorChanged then
		frame.StyleChanged = true
		frame.CastbarColorChanged = actions.color.castbarColor -- we pass this to `Update_CastBarColor`
		NP:Update_CastBarColor(frame)
	end
	if NameOnlyChanged then
		frame.StyleChanged = true
		frame.NameOnlyChanged = true
		--hide the bars
		if frame.CastBar:IsShown() then frame.CastBar:Hide() end
		if frame.Health:IsShown() then frame.Health:Hide() end
		--hide the target indicator
		NP:Configure_Glow(frame)
		NP:Update_Glow(frame)
		--position the name and update its color
		frame.Name:ClearAllPoints()
		frame.Name:SetJustifyH("CENTER")
		frame.Name:SetPoint("TOP", frame)
		frame.Name:SetParent(frame)
		if NP.db.units[frame.UnitType].level.enable then
			frame.Level:ClearAllPoints()
			frame.Level:SetPoint("LEFT", frame.Name, "RIGHT")
			frame.Level:SetJustifyH("LEFT")
			frame.Level:SetParent(frame)
			frame.Level:SetFormattedText("")
		end
		if not NameColorChanged or not IconOnlyChanged then
			NP:Update_Name(frame, true)
		end
		NP:Update_Title(frame)
		NP:Update_Power(frame)
		NP:Update_Portrait(frame)
		NP:Update_RaidIcon(frame)
	end
	if IconChanged and (NP.Totems[frame.UnitName] or NP.UniqueUnits[frame.UnitName]) then
		frame.StyleChanged = true
		frame.IconChanged = true
		NP:Configure_IconFrame(frame)
		NP:Update_IconFrame(frame)
	end
	if IconOnlyChanged and (NP.Totems[frame.UnitName] or NP.UniqueUnits[frame.UnitName]) then
		frame.StyleChanged = true
		frame.IconOnlyChanged = true
		NP:Configure_IconFrame(frame, true)
		NP:Update_IconFrame(frame)
		if frame.CastBar:IsShown() then frame.CastBar:Hide() end
		if frame.Health:IsShown() then frame.Health:Hide() end
		frame.Level:SetText()
		frame.Name:SetText()
		frame.Title:SetText()
		frame.Power:Hide()
		frame.Portrait:Hide()
		NP:Configure_Glow(frame)
		NP:Update_Glow(frame)
		NP:Update_RaidIcon(frame)
		NP:Configure_NameOnlyGlow(frame)
	end
	if PortraitChanged then
		frame.StyleChanged = true
		frame.PortraitChanged = true
		NP:Update_Portrait(frame)
	end
	if TagsChanged then -- Keeps Tag changes after NameOnly
		frame.StyleChanged = true
		frame.TagsChanged = frame.TagsChanged or {}
		for tag, element in pairs({name = frame.Name, level = frame.Level, title = frame.Title, health = frame.Health.Text, power = frame.Power.Text}) do
			if actions.tags[tag] and actions.tags[tag] ~= "" then
				frame.TagsChanged[element] = actions.tags[tag]
				NP:Update_TagText(frame, element, element.dbFormat, element.dbWrap)
			end
		end
	end
end

do
	local lastPlayed = {}
	function NP:StyleFilterPlaySound(frame, sound)
		if not frame.StyleFilterSounds then
			frame.StyleFilterSounds = {}
		end

		-- the changes are applied again on every update, only play the sound when the filter starts to match
		local sounds, file = frame.StyleFilterSounds, LSM:Fetch("sound", sound.soundFile)
		if file and sounds[file] == nil then
			local now = GetTime()
			if sound.overlap or not lastPlayed[file] or (now - lastPlayed[file]) > 1 then -- 3.3.5a can't tell if a sound is still playing
				PlaySoundFile(file)
				lastPlayed[file] = now
			end
		end

		if file then
			sounds[file] = true
		end
	end
end

function NP:StyleFilterClearChanges(frame, HealthColorChanged, BorderChanged, FlashingHealth, TextureChanged, ScaleChanged, FrameLevelChanged, AlphaChanged, NameColorChanged, NameOnlyChanged, VisibilityChanged, IconChanged, IconOnlyChanged, CastbarColorChanged, PowerColorChanged, GlowChanged, PortraitChanged, TagsChanged)
	frame.StyleChanged = nil
	if TagsChanged then
		frame.TagsChanged = nil
		for element in pairs(TagsChanged) do
			NP:Update_TagText(frame, element, element.dbFormat, element.dbWrap)
		end
	end
	if PowerColorChanged then
		frame.PowerColorChanged = nil
		NP:Update_Power(frame)
	end
	if GlowChanged then
		frame.GlowChanged = nil -- `StyleFilterClear` hides it
	end
	if PortraitChanged then
		frame.PortraitChanged = nil
		NP:Update_Portrait(frame)
	end
	if VisibilityChanged then
		frame.VisibilityChanged = nil
		NP:PlateFade(frame, NP.db.fadeIn and 1 or 0, 0, 1) -- fade those back in so it looks clean
		frame:Show()
	end
	if FrameLevelChanged then
		frame.FrameLevelChanged = nil
	end
	if HealthColorChanged then
		frame.HealthColorChanged = nil
		frame.Health:SetStatusBarColor(frame.Health.r, frame.Health.g, frame.Health.b)
		frame.CutawayHealth:SetStatusBarColor(frame.Health.r * 1.5, frame.Health.g * 1.5, frame.Health.b * 1.5, 1)
	end
	if BorderChanged then
		frame.BorderChanged = nil
		local r, g, b = unpack(E.media.bordercolor)
		frame.Health.bordertop:SetTexture(r, g, b)
		frame.Health.borderbottom:SetTexture(r, g, b)
		frame.Health.borderleft:SetTexture(r, g, b)
		frame.Health.borderright:SetTexture(r, g, b)
	end
	if FlashingHealth then
		frame.FlashingHealth = nil
		E:StopFlash(frame.FlashTexture)
		frame.FlashTexture:Hide()
	end
	if TextureChanged then
		frame.TextureChanged = nil
		local tex = LSM:Fetch("statusbar", NP.db.statusbar)
		frame.Health.Highlight:SetTexture(tex)
		frame.Health:SetStatusBarTexture(tex)
	end
	if ScaleChanged then
		frame.ScaleChanged = nil
		frame.ActionScale = nil
		local scale = frame.ThreatScale or 1
		if frame.isTarget and NP.db.useTargetScale then
			scale = scale * NP.db.targetScale
		end
		NP:ScalePlate(frame, scale)
	end
	if AlphaChanged then
		frame.AlphaChanged = nil
		NP:PlateFade(frame, NP.db.fadeIn and 1 or 0, (frame.FadeObject and frame.FadeObject.endAlpha) or 0.5, 1)
	end
	if NameColorChanged then
		frame.NameColorChanged = nil
		frame.Name:SetTextColor(frame.Name.r, frame.Name.g, frame.Name.b)
	end
	if CastbarColorChanged then
		frame.CastbarColorChanged = nil
		NP:Update_CastBarColor(frame)
	end
	if NameOnlyChanged then
		frame.NameOnlyChanged = nil
		frame.TopLevelFrame = nil --We can safely clear this here because it is set upon `UpdateElement_Auras` if needed
		if NP:IsHealthShown(frame) then
			frame.Health:Show()
			NP:Configure_Glow(frame)
			NP:Update_Glow(frame)
		end
		frame.Name:ClearAllPoints()
		frame.Level:ClearAllPoints()
		if NP.db.units[frame.UnitType].name.enable then
			NP:Update_Name(frame)
			frame.Name:SetTextColor(frame.Name.r, frame.Name.g, frame.Name.b)
		else
			NP:Update_TagText(frame, frame.Name)
		end
		if NP.db.units[frame.UnitType].level.enable then
			NP:Update_Level(frame)
		end
		NP:Update_Title(frame)
		NP:Update_Power(frame)
		NP:Update_Portrait(frame)
		NP:Update_RaidIcon(frame)
	end
	if IconChanged then
		frame.IconChanged = nil
		frame.IconFrame:Hide()
	end
	if IconOnlyChanged then
		frame.IconOnlyChanged = nil
		NP:Update_IconFrame(frame)
		if NP.db.units[frame.UnitType].iconFrame and NP.db.units[frame.UnitType].iconFrame.enable then
			NP:Configure_IconFrame(frame)
		end
		if NP:IsHealthShown(frame) then
			frame.Health:Show()
			NP:Configure_Glow(frame)
			NP:Update_Glow(frame)
		end
		frame.Name:ClearAllPoints()
		frame.Level:ClearAllPoints()
		if NP.db.units[frame.UnitType].name.enable then
			NP:Update_Name(frame)
			frame.Name:SetTextColor(frame.Name.r, frame.Name.g, frame.Name.b)
		else
			NP:Update_TagText(frame, frame.Name)
		end
		if NP.db.units[frame.UnitType].level.enable then
			NP:Update_Level(frame)
		end
		NP:Update_Title(frame)
		NP:Update_Power(frame)
		NP:Update_Portrait(frame)
		NP:Update_RaidIcon(frame)
		NP:Configure_NameOnlyGlow(frame)
	end
end

do -- quests only name the units which have to be killed
	NP.QuestUnits = {}

	local pattern = "^%s*"..gsub(gsub(gsub(QUEST_MONSTERS_KILLED, "%%%d?%$?s", "\1"), "%%%d?%$?d", "\2"), "([%(%)%.%%%+%-%*%?%[%^%$])", "%%%1")
	pattern = gsub(gsub(pattern, "\1", "(.-)"), "\2", "%%d+")

	function NP:CacheQuestUnits()
		twipe(NP.QuestUnits)

		for questIndex = 1, (GetNumQuestLogEntries()) do
			for i = 1, GetNumQuestLeaderBoards(questIndex) do
				local text, objective, finished = GetQuestLogLeaderBoard(i, questIndex)
				local name = text and objective == "monster" and not finished and match(text, pattern)
				if name then
					local have, need = match(text, "(%d+)%s*/%s*(%d+)")
					NP.QuestUnits[name] = (NP.QuestUnits[name] or 0) + (need and max(need - have, 0) or 1)
				end
			end
		end
	end
end

-- only the target, mouseover, focus, group members and arena opponents have a unit
function NP:StyleFilterUnit(frame)
	return frame.unit and UnitExists(frame.unit) and frame.unit or nil
end

function NP:StyleFilterThreatUpdate(frame, unit)
	local isTank = E.myrole == "TANK"
	local targetUnit = isTank and unit and unit.."target"
	local offTank = targetUnit and UnitExists(targetUnit) and not UnitIsUnit(targetUnit, "player") and E.GroupRoles[UnitGUID(targetUnit)] == "TANK"

	return frame.ThreatStatus, isTank, offTank
end

function NP:StyleFilterDifficulty()
	local _, instanceType, difficultyID, _, _, playerDifficulty, isDynamic = GetInstanceInfo()
	if instanceType == "raid" then -- 1 and 2 are normal, 3 and 4 are heroic
		return (difficultyID > 2 or (isDynamic and playerDifficulty == 1)) and "heroic" or "normal"
	else
		return difficultyID == 2 and "heroic" or "normal"
	end
end

-- enemies only tell the name of the spell, so a spell id has to match by its name
function NP:StyleFilterCastingSpell(spells, spellName)
	if not spellName then return end
	if spells[spellName] then return true end

	for spell, value in pairs(spells) do
		local spellID = value and tonumber(spell)
		if spellID and GetSpellInfo(spellID) == spellName then
			return true
		end
	end
end

function NP:StyleFilterConditionCheck(frame, filter, trigger)
	local passed -- skip StyleFilterPass when triggers are empty
	local unit = NP:StyleFilterUnit(frame)
	local isPlayer = frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "ENEMY_PLAYER"
	local info = not isPlayer and NP.InfoByName[frame.UnitName] or nil

	-- Name
	if trigger.names and next(trigger.names) then
		for _, value in pairs(trigger.names) do
			if value then -- only run if at least one is selected
				local name = trigger.names[frame.UnitName]
				if (not trigger.negativeMatch and name) or (trigger.negativeMatch and not name) then passed = true else return end
				break -- we can execute this once on the first enabled option then kill the loop
			end
		end
	end

	-- Health
	if trigger.healthThreshold then
		local health = (trigger.healthUsePlayer and UnitHealth("player")) or frame.oldHealthBar:GetValue() or 0
		local maxHealth = (trigger.healthUsePlayer and UnitHealthMax("player")) or select(2, frame.oldHealthBar:GetMinMaxValues()) or 0
		local percHealth = (maxHealth and (maxHealth > 0) and health/maxHealth) or 0

		local underHealth = trigger.underHealthThreshold and (trigger.underHealthThreshold ~= 0)
		local overHealth = trigger.overHealthThreshold and (trigger.overHealthThreshold ~= 0)

		local underThreshold = underHealth and (trigger.underHealthThreshold > percHealth)
		local overThreshold = overHealth and (trigger.overHealthThreshold < percHealth)

		if underHealth and overHealth then
			if underThreshold and overThreshold then passed = true else return end
		elseif underThreshold or overThreshold then passed = true else return end
	end

	-- Power
	if trigger.powerThreshold then
		local powerUnit = (trigger.powerUsePlayer and "player") or unit
		if not powerUnit then return end

		local power, maxPower = UnitPower(powerUnit), UnitPowerMax(powerUnit)
		local percPower = (maxPower and (maxPower > 0) and power/maxPower) or 0

		local underPower = trigger.underPowerThreshold and (trigger.underPowerThreshold ~= 0)
		local overPower = trigger.overPowerThreshold and (trigger.overPowerThreshold ~= 0)

		local underThreshold = underPower and (trigger.underPowerThreshold > percPower)
		local overThreshold = overPower and (trigger.overPowerThreshold < percPower)

		if underPower and overPower then
			if underThreshold and overThreshold then passed = true else return end
		elseif underThreshold or overThreshold then passed = true else return end
	end

	-- Target Existence
	if trigger.requireTarget or trigger.noTarget then
		local target = UnitExists("target")
		if (trigger.requireTarget and target) or (trigger.noTarget and not target) then passed = true else return end
	end

	do -- Nameplate Amount Displaying
		local below, above = trigger.amountBelow or 0, trigger.amountAbove or 0
		local hasBelow, hasAbove = below > 0, above > 0
		if hasBelow or hasAbove then
			local numPlates = 0
			for _ in pairs(NP.VisiblePlates) do
				numPlates = numPlates + 1
			end

			local isBelow = hasBelow and numPlates < below
			local isAbove = hasAbove and numPlates > above
			if hasBelow and hasAbove then
				if isBelow and isAbove then passed = true else return end
			elseif isBelow or isAbove then passed = true else
				return
	end end end

	-- Class and Specialization
	if trigger.class and next(trigger.class) then
		local Class = trigger.class[E.myclass]
		if not Class or (Class.specs and next(Class.specs) and not Class.specs[E.myspecID]) then
			return
		else
			passed = true
		end
	end

	-- Player Vehicle
	if trigger.inVehicle or trigger.outOfVehicle then
		local inVehicle = UnitInVehicle("player")
		if (trigger.inVehicle and inVehicle) or (trigger.outOfVehicle and not inVehicle) then passed = true else return end
	end

	-- Key Modifier
	if trigger.keyMod and trigger.keyMod.enable then
		for key, value in pairs(trigger.keyMod) do
			local isDown = NP.TriggerConditions.keys[key]
			if value and isDown then
				if isDown() then passed = true else return end
			end
		end
	end

	-- Slots
	if trigger.slots then
		for slot, value in pairs(trigger.slots) do
			if value then -- only run if at least one is selected
				if GetInventoryItemID("player", slot) then passed = true else return end
			end
		end
	end

	-- Items
	if trigger.items then
		for item, value in pairs(trigger.items) do
			if value then -- only run if at least one is selected
				local hasItem = IsEquippedItem(tonumber(item) or item)
				if (not trigger.negativeMatch and hasItem) or (trigger.negativeMatch and not hasItem) then passed = true else return end
			end
		end
	end

	-- Known Spells
	if trigger.known and trigger.known.spells then
		for spell, value in pairs(trigger.known.spells) do
			if value then -- only run if at least one is selected
				local spellID = tonumber(spell)
				local name = (spellID and GetSpellInfo(spellID)) or (not spellID and spell)
				if name then
					local known = (spellID and IsSpellKnown(spellID)) or GetSpellInfo(name) -- by name it only returns spells from the spellbook
					if (not trigger.known.notKnown and known) or (trigger.known.notKnown and not known) then passed = true else return end
				end
			end
		end
	end

	-- In Party, In Raid, My Guild; there are no units for nameplates but these accept the name of a player
	if trigger.inParty or trigger.notInParty or trigger.inRaid or trigger.notInRaid or trigger.inMyGuild or trigger.notMyGuild then
		local name = (frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "ENEMY_PLAYER") and frame.UnitName

		if trigger.inParty or trigger.notInParty then
			local inParty = name and UnitInParty(name)
			if (trigger.inParty and inParty) or (trigger.notInParty and not inParty) then passed = true else return end
		end

		if trigger.inRaid or trigger.notInRaid then
			local inRaid = name and UnitInRaid(name)
			if (trigger.inRaid and inRaid) or (trigger.notInRaid and not inRaid) then passed = true else return end
		end

		if trigger.inMyGuild or trigger.notMyGuild then
			local myGuild = name and UnitIsInMyGuild(name)
			if (trigger.inMyGuild and myGuild) or (trigger.notMyGuild and not myGuild) then passed = true else return end
		end
	end

	-- Unit Combat
	if trigger.inCombatUnit or trigger.outOfCombatUnit then
		local inCombat = unit and UnitAffectingCombat(unit)
		if unit and ((trigger.inCombatUnit and inCombat) or (trigger.outOfCombatUnit and not inCombat)) then passed = true else return end
	end

	-- Unit Target
	if trigger.targetMe or trigger.notTargetMe then
		local targetMe = unit and UnitIsUnit(unit.."target", "player")
		if unit and ((trigger.targetMe and targetMe) or (trigger.notTargetMe and not targetMe)) then passed = true else return end
	end

	-- Unit Focus
	if trigger.isFocus or trigger.notFocus then
		local isFocus = unit and UnitIsUnit(unit, "focus")
		if (trigger.isFocus and isFocus) or (trigger.notFocus and not isFocus) then passed = true else return end
	end

	-- Unit Pet; without a unit we know it by the name
	if trigger.isPet or trigger.isNotPet then
		local isPet = (unit and UnitIsUnit(unit, "pet")) or (not unit and frame.UnitType == "FRIENDLY_NPC" and frame.UnitName == UnitName("pet"))
		if (trigger.isPet and isPet) or (trigger.isNotPet and not isPet) then passed = true else return end
	end

	-- Unit Player Controlled or Another Players Pet
	if trigger.isPlayerControlled or trigger.isNotPlayerControlled then
		local playerControlled = unit and UnitPlayerControlled(unit) and not UnitIsPlayer(unit)
		if unit and ((trigger.isPlayerControlled and playerControlled) or (trigger.isNotPlayerControlled and not playerControlled)) then passed = true else return end
	end

	if trigger.isOthersPet or trigger.notOthersPet then
		local othersPet = unit and UnitPlayerControlled(unit) and not UnitIsPlayer(unit) and not UnitIsUnit(unit, "pet")
		if unit and ((trigger.isOthersPet and othersPet) or (trigger.notOthersPet and not othersPet)) then passed = true else return end
	end

	-- Unit Possessed
	if trigger.isPossessed or trigger.notPossessed then
		local possessed = unit and UnitIsPossessed(unit)
		if unit and ((trigger.isPossessed and possessed) or (trigger.notPossessed and not possessed)) then passed = true else return end
	end

	-- Unit Charmed
	if trigger.isCharmed or trigger.notCharmed then
		local charmed = unit and UnitIsCharmed(unit)
		if unit and ((trigger.isCharmed and charmed) or (trigger.notCharmed and not charmed)) then passed = true else return end
	end

	-- Unit Connected
	if trigger.isConnected or trigger.notConnected then
		local connected = unit and UnitIsConnected(unit)
		if unit and ((trigger.isConnected and connected) or (trigger.notConnected and not connected)) then passed = true else return end
	end

	-- Unit PvP
	if trigger.isPvP or trigger.isNotPvP then
		local isPvP = unit and UnitIsPVP(unit)
		if unit and ((trigger.isPvP and isPvP) or (trigger.isNotPvP and not isPvP)) then passed = true else return end
	end

	-- Unit Vehicle
	if trigger.inVehicleUnit or trigger.outOfVehicleUnit then
		local inVehicle = unit and UnitInVehicle(unit)
		if unit and ((trigger.inVehicleUnit and inVehicle) or (trigger.outOfVehicleUnit and not inVehicle)) then passed = true else return end
	end

	-- Player Can Attack
	if trigger.playerCanAttack or trigger.playerCanNotAttack then
		local canAttack
		if unit then
			canAttack = UnitCanAttack("player", unit)
		else
			canAttack = frame.UnitReaction and frame.UnitReaction <= 4
		end

		if (trigger.playerCanAttack and canAttack) or (trigger.playerCanNotAttack and not canAttack) then passed = true else return end
	end

	-- NPC Title
	if trigger.hasTitleNPC or trigger.noTitleNPC then
		local npcTitle = not isPlayer and NP.TitleByName[frame.UnitName]
		if (trigger.hasTitleNPC and npcTitle) or (trigger.noTitleNPC and not npcTitle and (isPlayer or info)) then passed = true else return end
	end

	-- Classification
	if trigger.classification and (trigger.classification.worldboss or trigger.classification.rareelite or trigger.classification.elite or trigger.classification.rare or trigger.classification.normal or trigger.classification.trivial) then
		if trigger.classification[(unit and UnitClassification(unit)) or NP:UnitClassification(frame)] then passed = true else return end
	end

	-- Faction; players without a unit are on our side when they are friendly
	if trigger.faction and (trigger.faction.Alliance or trigger.faction.Horde or trigger.faction.Neutral) then
		local faction
		if unit then
			faction = UnitFactionGroup(unit) or "Neutral"
		elseif isPlayer then
			local myFaction = UnitFactionGroup("player")
			faction = (frame.UnitType == "FRIENDLY_PLAYER" and myFaction) or (myFaction == "Alliance" and "Horde") or "Alliance"
		else
			faction = info and info.faction
		end

		if faction and trigger.faction[faction] then passed = true else return end
	end

	-- Creature Type
	if trigger.creatureType and trigger.creatureType.enable then
		local creatureType = (unit and E.CreatureTypes[UnitCreatureType(unit) or ""]) or (isPlayer and "Humanoid") or (info and info.creatureType)
		if creatureType and trigger.creatureType[creatureType] then passed = true else return end
	end

	-- Quest Unit
	if trigger.isQuest or trigger.notQuest then
		local isQuest = not isPlayer and NP.QuestUnits[frame.UnitName]
		if (trigger.isQuest and isQuest) or (trigger.notQuest and not isQuest) then passed = true else return end
	end

	-- Tap Denied
	if trigger.isTapDenied or trigger.isNotTapDenied then
		local tapDenied = frame.UnitReaction == 1
		if (trigger.isTapDenied and tapDenied) or (trigger.isNotTapDenied and not tapDenied) then passed = true else return end
	end

	-- Trivial
	if trigger.isTrivial or trigger.notTrivial then
		local level = tonumber((NP:UnitLevel(frame)))
		local isTrivial = level and (E.mylevel - level) > GetQuestGreenRange()
		if (trigger.isTrivial and isTrivial) or (trigger.notTrivial and not isTrivial) then passed = true else return end
	end

	-- Threat
	if trigger.threat and trigger.threat.enable then
		local checkOffTank = trigger.threat.offTank or trigger.threat.offTankGoodTransition or trigger.threat.offTankBadTransition
		local checkThreat = trigger.threat.good or trigger.threat.goodTransition or trigger.threat.badTransition or trigger.threat.bad
		if checkOffTank or checkThreat then
			local status, isTank, offTank = NP:StyleFilterThreatUpdate(frame, unit)
			local value = (checkOffTank and offTank and NP.TriggerConditions.offTankThreat[status]) or checkThreat and ((isTank and NP.TriggerConditions.tankThreat[status]) or status) or nil
			if value and trigger.threat[NP.TriggerConditions.threat[value]] then passed = true else return end
		end
	end

	-- Location
	local location = trigger.location
	if location and (location.zoneNamesEnabled or location.subZoneNamesEnabled) then
		if location.zoneNamesEnabled and next(location.zoneNames) then
			if location.zoneNames[GetRealZoneText()] then passed = true else return end
		end
		if location.subZoneNamesEnabled and next(location.subZoneNames) then
			if location.subZoneNames[GetMinimapZoneText()] then passed = true else return end
		end
	end

	-- Player Combat
	if trigger.inCombat or trigger.outOfCombat then
		local inCombat = UnitAffectingCombat("player")
		if (trigger.inCombat and inCombat) or (trigger.outOfCombat and not inCombat) then passed = true else return end
	end

	-- Player Target
	if trigger.isTarget or trigger.notTarget then
		if (trigger.isTarget and frame.isTarget) or (trigger.notTarget and not frame.isTarget) then passed = true else return end
	end

	-- Unit Role
	if trigger.unitRole and (trigger.unitRole.tank or trigger.unitRole.healer or trigger.unitRole.damager) then
		local role = unit and E.GroupRoles[UnitGUID(unit)]
		if role and trigger.unitRole[NP.TriggerConditions.roles[role]] then passed = true else return end
	end

	-- Group Role
	if trigger.role and (trigger.role.tank or trigger.role.healer or trigger.role.damager) then
		if trigger.role[NP.TriggerConditions.roles[E.myrole]] then passed = true else return end
	end

	-- Instance Type
	if trigger.instanceType.none or trigger.instanceType.party or trigger.instanceType.raid or trigger.instanceType.arena or trigger.instanceType.pvp then
		local _, instanceType = GetInstanceInfo()
		if trigger.instanceType[instanceType] then
			passed = true

			-- Instance Difficulty
			if instanceType == "raid" or instanceType == "party" then
				local D = trigger.instanceDifficulty[(instanceType == "party" and "dungeon") or instanceType]
				for _, value in pairs(D) do
					if value and not D[NP:StyleFilterDifficulty()] then return end
				end
			end
		else return end
	elseif trigger.instanceType.sanctuary then
		if UnitIsPVPSanctuary("player") then passed = true else return end
	end

	-- Level
	if trigger.level then
		local myLevel = E.mylevel
		local level = NP:UnitLevel(frame)
		level = level == "??" and -1 or tonumber(level)
		local curLevel = (trigger.curlevel and trigger.curlevel ~= 0 and (trigger.curlevel == level))
		local minLevel = (trigger.minlevel and trigger.minlevel ~= 0 and (trigger.minlevel <= level))
		local maxLevel = (trigger.maxlevel and trigger.maxlevel ~= 0 and (trigger.maxlevel >= level))
		local matchMyLevel = trigger.mylevel and (level == myLevel)
		if curLevel or minLevel or maxLevel or matchMyLevel then passed = true else return end
	end

	-- Resting State
	if trigger.isResting or trigger.notResting then
		local resting = IsResting()
		if (trigger.isResting and resting) or (trigger.notResting and not resting) then passed = true else return end
	end

	-- Unit Type
	if trigger.nameplateType and trigger.nameplateType.enable then
		if trigger.nameplateType[NP.TriggerConditions.frameTypes[frame.UnitType]] then passed = true else return end
	end

	-- Reaction (or Reputation) Type
	if trigger.reactionType and trigger.reactionType.enable then
		local reaction = frame.UnitReaction
		if trigger.reactionType.reputation then
			reaction = (unit and UnitReaction(unit, "player")) or (info and info.reputation)
			if reaction and trigger.reactionType[NP.TriggerConditions.reactions[reaction]] then passed = true else return end
		elseif ((reaction == 1 or reaction == 2 or reaction == 3) and trigger.reactionType.hostile) or (reaction == 4 and trigger.reactionType.neutral) or (reaction == 5 and trigger.reactionType.friendly) then passed = true else return end
	end

	-- Raid Target
	if trigger.raidTarget.star or trigger.raidTarget.circle or trigger.raidTarget.diamond or trigger.raidTarget.triangle or trigger.raidTarget.moon or trigger.raidTarget.square or trigger.raidTarget.cross or trigger.raidTarget.skull then
		if trigger.raidTarget[NP.TriggerConditions.raidTargets[frame.RaidIconType]] then passed = true else return end
	end

	-- Casting
	if trigger.casting then
		local b, c = frame.CastBar, trigger.casting

		-- Spell
		if c.spells then
			for _, value in pairs(c.spells) do
				if value then -- only run if at least one is selected
					local castingSpell = NP:StyleFilterCastingSpell(c.spells, b.spellName)
					if (c.notSpell and not castingSpell) or (castingSpell and not c.notSpell) then passed = true else return end
					break -- we can execute this once on the first enabled option then kill the loop
				end
			end
		end

		-- Not Status
		if c.notCasting or c.notChanneling then
			if c.notCasting and c.notChanneling then
				if not b.casting and not b.channeling then passed = true else return end
			elseif (c.notCasting and not b.casting) or (c.notChanneling and not b.channeling) then passed = true else return end
		end

		-- Is Status
		if c.isCasting or c.isChanneling then
			if (c.isCasting and b.casting) or (c.isChanneling and b.channeling) then passed = true else return end
		end

		-- Interruptible
		if c.interruptible or c.notInterruptible then
			if (b.casting or b.channeling) and ((c.interruptible and not b.notInterruptible)
			or (c.notInterruptible and b.notInterruptible)) then passed = true else return end
		end
	end

	-- Cooldown
	if trigger.cooldowns and trigger.cooldowns.names and next(trigger.cooldowns.names) then
		local cooldown = NP:StyleFilterCooldownCheck(trigger.cooldowns.names, trigger.cooldowns.mustHaveAll)
		if cooldown ~= nil then -- ignore if none are set to ONCD or OFFCD
			if cooldown then passed = true else return end
		end
	end

	-- Has Stealable
	if trigger.buffs and (trigger.buffs.hasStealable or trigger.buffs.hasNoStealable) then
		local isStealable = NP:StyleFilterDispelCheck(frame, "HELPFUL")
		if (trigger.buffs.hasStealable and isStealable) or (trigger.buffs.hasNoStealable and not isStealable) then passed = true else return end
	end

	-- Buffs
	if frame.Buffs and trigger.buffs and trigger.buffs.names and next(trigger.buffs.names) then
		local buff = NP:StyleFilterAuraCheck(frame, trigger.buffs.names, "HELPFUL", trigger.buffs.mustHaveAll, trigger.buffs.missing, trigger.buffs.minTimeLeft, trigger.buffs.maxTimeLeft, trigger.buffs.fromMe, trigger.buffs.fromPet, trigger.buffs.onMe, trigger.buffs.onPet)
		if buff ~= nil then -- ignore if none are selected
			if buff then passed = true else return end
		end
	end

	-- Has Dispellable
	if trigger.debuffs and (trigger.debuffs.hasDispellable or trigger.debuffs.hasNoDispellable) then
		local canDispel = NP:StyleFilterDispelCheck(frame, "HARMFUL")
		if (trigger.debuffs.hasDispellable and canDispel) or (trigger.debuffs.hasNoDispellable and not canDispel) then passed = true else return end
	end

	-- Debuffs
	if frame.Debuffs and trigger.debuffs and trigger.debuffs.names and next(trigger.debuffs.names) then
		local debuff = NP:StyleFilterAuraCheck(frame, trigger.debuffs.names, "HARMFUL", trigger.debuffs.mustHaveAll, trigger.debuffs.missing, trigger.debuffs.minTimeLeft, trigger.debuffs.maxTimeLeft, trigger.debuffs.fromMe, trigger.debuffs.fromPet, trigger.debuffs.onMe, trigger.debuffs.onPet)
		if debuff ~= nil then -- ignore if none are selected
			if debuff then passed = true else return end
		end
	end

	-- Totems
	if frame.UnitName and trigger.totems.enable then
		local totem = NP.Totems[frame.UnitName]
		if totem then if trigger.totems[totem] then passed = true else return end end
	end

	-- Unique Units
	if frame.UnitName and trigger.uniqueUnits.enable then
		local unit = NP.UniqueUnits[frame.UnitName]
		if unit then if trigger.uniqueUnits[unit] then passed = true else return end end
	end

	-- Plugin Callback
	if NP.StyleFilterCustomChecks then
		for _, customCheck in pairs(NP.StyleFilterCustomChecks) do
			local custom = customCheck(frame, filter, trigger)
			if custom ~= nil then -- ignore if nil return
				if custom then passed = true else return end
			end
		end
	end

	-- Pass it along
	if passed then
		NP:StyleFilterPass(frame, filter.actions)
	end
end

local function HasTags(tags)
	for _, tag in pairs(tags) do
		if tag ~= "" then return true end
	end
end

function NP:StyleFilterPass(frame, actions)
	local healthBarEnabled = NP:IsHealthShown(frame)
	local healthBarShown = healthBarEnabled and frame.Health:IsShown()

	if actions.sound and actions.sound.enable and actions.sound.soundFile ~= "" then
		NP:StyleFilterPlaySound(frame, actions.sound)
	end

	NP:StyleFilterSetChanges(frame, actions,
		(healthBarShown and actions.color and actions.color.health), --HealthColorChanged
		(healthBarShown and actions.color and actions.color.border and frame.Health.backdrop), --BorderChanged
		(healthBarShown and actions.flash and actions.flash.enable and frame.FlashTexture), --FlashingHealth
		(healthBarShown and actions.texture and actions.texture.enable), --TextureChanged
		(healthBarShown and actions.scale and actions.scale ~= 1), --ScaleChanged
		(actions.frameLevel and actions.frameLevel ~= 0), --FrameLevelChanged
		(actions.alpha and actions.alpha ~= -1), --AlphaChanged
		(actions.color and actions.color.name), --NameColorChanged
		(actions.nameOnly), --NameOnlyChanged
		(actions.hide), --VisibilityChanged
		(actions.icon), --IconChanged
		(actions.iconOnly), --IconOnlyChanged
		(actions.color and actions.color.castbar), --CastbarColorChanged
		(actions.color and actions.color.power), --PowerColorChanged
		(healthBarShown and actions.glow and actions.glow.enable), --GlowChanged
		(actions.usePortrait), --PortraitChanged
		(actions.tags and HasTags(actions.tags)) --TagsChanged
	)
end

function NP:StyleFilterClear(frame, keepGlow)
	if frame and frame.StyleChanged then
		NP:StyleFilterClearChanges(frame, frame.HealthColorChanged, frame.BorderChanged, frame.FlashingHealth, frame.TextureChanged, frame.ScaleChanged, frame.FrameLevelChanged, frame.AlphaChanged, frame.NameColorChanged, frame.NameOnlyChanged, frame.VisibilityChanged, frame.IconChanged, frame.IconOnlyChanged, frame.CastbarColorChanged, frame.PowerColorChanged, frame.GlowChanged, frame.PortraitChanged, frame.TagsChanged)
	end

	if frame and not keepGlow then
		NP:StyleFilterClearGlow(frame)
	end
end

function NP:StyleFilterSort(place)
	if self[2] and place[2] then
		return self[2] > place[2] --Sort by priority: 1=first, 2=second, 3=third, etc
	end
end

function NP:StyleFilterClearVariables(nameplate)
	nameplate.ActionScale = nil
	nameplate.ThreatScale = nil
end

NP.StyleFilterTriggerList = {}
NP.StyleFilterTriggerEvents = {}

do -- events which are only used by Style Filters
	local watchEvents = {
		"ACTIVE_TALENT_GROUP_CHANGED",
		"MODIFIER_STATE_CHANGED",
		"PARTY_MEMBER_DISABLE",
		"PARTY_MEMBER_ENABLE",
		"PARTY_MEMBERS_CHANGED",
		"PLAYER_EQUIPMENT_CHANGED",
		"PLAYER_FOCUS_CHANGED",
		"PLAYER_TALENT_UPDATE",
		"QUEST_LOG_UPDATE",
		"RAID_ROSTER_UPDATE",
		"SPELLS_CHANGED",
		"UNIT_ENTERED_VEHICLE",
		"UNIT_EXITED_VEHICLE",
		"UNIT_FACTION",
		"UNIT_FLAGS",
		"UNIT_PET",
		"UNIT_TARGET",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA"
	}

	local watcher = CreateFrame("Frame")
	watcher:SetScript("OnEvent", function(_, event, unit)
		if event == "UNIT_AURA" then -- for auras on the player and pet
			if unit ~= "player" and unit ~= "pet" then return end
			event = "FAKE_PlayerAura"
		elseif match(event, "^UNIT_") then
			NP:StyleFilterUnitUpdate(event, unit)
			return
		elseif event == "QUEST_LOG_UPDATE" then
			NP:CacheQuestUnits()
		elseif event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_TALENT_UPDATE" then
			E:CheckRole() -- make sure the spec is updated before we check it
		end

		NP:ForEachVisiblePlate("StyleFilterUpdate", event)
	end)

	function NP:StyleFilterWatchEvents()
		for _, event in ipairs(watchEvents) do
			if NP.StyleFilterTriggerEvents[event] then
				watcher:RegisterEvent(event)
			else
				watcher:UnregisterEvent(event)
			end
		end

		if NP.StyleFilterTriggerEvents.FAKE_PlayerAura then
			watcher:RegisterEvent("UNIT_AURA")
		else
			watcher:UnregisterEvent("UNIT_AURA")
		end

		if NP.StyleFilterTriggerEvents.QUEST_LOG_UPDATE then
			NP:CacheQuestUnits()
		end
	end
end

function NP:StyleFilterUnitUpdate(event, unit)
	if not NP.StyleFilterTriggerEvents[event] then return end

	for frame in pairs(NP.VisiblePlates) do
		if unit == "player" or (frame.unit and UnitIsUnit(frame.unit, unit)) then
			NP:StyleFilterUpdate(frame, event)
		end
	end
end

function NP:StyleFilterConfigure()
	twipe(NP.StyleFilterTriggerList)
	twipe(NP.StyleFilterTriggerEvents)

	for filterName, filter in pairs(E.global.nameplates.filters) do
		local t = filter.triggers
		if t and E.db.nameplates and E.db.nameplates.filters then
			if E.db.nameplates.filters[filterName] and E.db.nameplates.filters[filterName].triggers and E.db.nameplates.filters[filterName].triggers.enable then
				tinsert(NP.StyleFilterTriggerList, {filterName, t.priority or 1})

				NP.StyleFilterTriggerEvents.UpdateElement_All = 1
				NP.StyleFilterTriggerEvents.NAME_PLATE_UNIT_ADDED = 1
				NP.StyleFilterTriggerEvents.FAKE_AuraWaitTimer = 0 -- for minTimeLeft and maxTimeLeft aura trigger, and the last change of an aura

				if t.casting then
					if next(t.casting.spells) then
						for _, value in pairs(t.casting.spells) do
							if value then
								NP.StyleFilterTriggerEvents.FAKE_Casting = 0
								break
					end end end

					if (t.casting.interruptible or t.casting.notInterruptible)
					or (t.casting.isCasting or t.casting.isChanneling or t.casting.notCasting or t.casting.notChanneling) then
						NP.StyleFilterTriggerEvents.FAKE_Casting = 0
					end
				end

				if t.raidTarget and (t.raidTarget.star or t.raidTarget.circle or t.raidTarget.diamond or t.raidTarget.triangle or t.raidTarget.moon or t.raidTarget.square or t.raidTarget.cross or t.raidTarget.skull) then
					NP.StyleFilterTriggerEvents.RAID_TARGET_UPDATE = 1
				end

				-- real events
				NP.StyleFilterTriggerEvents.PLAYER_TARGET_CHANGED = 1

				if t.healthThreshold then
					NP.StyleFilterTriggerEvents.UNIT_HEALTH = 1
					NP.StyleFilterTriggerEvents.UNIT_MAXHEALTH = 1
				end

				if t.powerThreshold then
					NP.StyleFilterTriggerEvents.UNIT_MANA = 1
					NP.StyleFilterTriggerEvents.UNIT_ENERGY = 1
					NP.StyleFilterTriggerEvents.UNIT_FOCUS = 1
					NP.StyleFilterTriggerEvents.UNIT_RAGE = 1
					NP.StyleFilterTriggerEvents.UNIT_RUNIC_POWER = 1
					NP.StyleFilterTriggerEvents.UNIT_DISPLAYPOWER = 1
				end

				if t.names and next(t.names) then
					for _, value in pairs(t.names) do
						if value then
							NP.StyleFilterTriggerEvents.UNIT_NAME_UPDATE = 1
							break
				end end end

				if t.inCombat or t.outOfCombat then
					NP.StyleFilterTriggerEvents.PLAYER_REGEN_DISABLED = 1
					NP.StyleFilterTriggerEvents.PLAYER_REGEN_ENABLED = 1
				end

				if (t.amountBelow and t.amountBelow > 0) or (t.amountAbove and t.amountAbove > 0) then
					NP.StyleFilterTriggerEvents.FAKE_PlateAmount = 1
				end

				if (t.class and next(t.class)) or (t.role and (t.role.tank or t.role.healer or t.role.damager)) then
					NP.StyleFilterTriggerEvents.ACTIVE_TALENT_GROUP_CHANGED = 1
					NP.StyleFilterTriggerEvents.PLAYER_TALENT_UPDATE = 1
				end

				if t.inVehicle or t.outOfVehicle or t.inVehicleUnit or t.outOfVehicleUnit then
					NP.StyleFilterTriggerEvents.UNIT_ENTERED_VEHICLE = 1
					NP.StyleFilterTriggerEvents.UNIT_EXITED_VEHICLE = 1
				end

				if t.keyMod and t.keyMod.enable then
					NP.StyleFilterTriggerEvents.MODIFIER_STATE_CHANGED = 1
				end

				if (t.slots and next(t.slots)) or (t.items and next(t.items)) then
					NP.StyleFilterTriggerEvents.PLAYER_EQUIPMENT_CHANGED = 1
				end

				-- the nameplate got or lost its unit
				local class, faction, role = t.classification, t.faction, t.unitRole
				if (t.inCombatUnit or t.outOfCombatUnit or t.targetMe or t.notTargetMe or t.isFocus or t.notFocus or t.isPet or t.isNotPet)
				or (t.isPlayerControlled or t.isNotPlayerControlled or t.isOthersPet or t.notOthersPet or t.isPossessed or t.notPossessed or t.isCharmed or t.notCharmed)
				or (t.isConnected or t.notConnected or t.isPvP or t.isNotPvP or t.inVehicleUnit or t.outOfVehicleUnit or t.playerCanAttack or t.playerCanNotAttack)
				or (t.hasTitleNPC or t.noTitleNPC or (t.powerThreshold and not t.powerUsePlayer) or (t.threat and t.threat.enable) or (t.creatureType and t.creatureType.enable))
				or (t.reactionType and t.reactionType.enable and t.reactionType.reputation) or (role and (role.tank or role.healer or role.damager))
				or (faction and (faction.Alliance or faction.Horde or faction.Neutral))
				or (class and (class.worldboss or class.rareelite or class.elite or class.rare or class.normal or class.trivial)) then
					NP.StyleFilterTriggerEvents.FAKE_UnitChanged = 1
				end

				if t.inCombatUnit or t.outOfCombatUnit or t.isPossessed or t.notPossessed or t.isCharmed or t.notCharmed or t.isPvP or t.isNotPvP or t.playerCanAttack or t.playerCanNotAttack then
					NP.StyleFilterTriggerEvents.UNIT_FLAGS = 1
					NP.StyleFilterTriggerEvents.UNIT_FACTION = 1
				end

				if t.targetMe or t.notTargetMe or (t.threat and t.threat.enable and (t.threat.offTank or t.threat.offTankGoodTransition or t.threat.offTankBadTransition)) then
					NP.StyleFilterTriggerEvents.UNIT_TARGET = 1
				end

				if t.isFocus or t.notFocus then
					NP.StyleFilterTriggerEvents.PLAYER_FOCUS_CHANGED = 1
				end

				if t.isPet or t.isNotPet then
					NP.StyleFilterTriggerEvents.UNIT_PET = 1
				end

				if t.isConnected or t.notConnected then
					NP.StyleFilterTriggerEvents.PARTY_MEMBER_DISABLE = 1
					NP.StyleFilterTriggerEvents.PARTY_MEMBER_ENABLE = 1
				end

				if t.isQuest or t.notQuest then
					NP.StyleFilterTriggerEvents.QUEST_LOG_UPDATE = 1
				end

				if t.known and t.known.spells and next(t.known.spells) then
					NP.StyleFilterTriggerEvents.SPELLS_CHANGED = 1
				end

				if t.inParty or t.notInParty or t.inRaid or t.notInRaid or (role and (role.tank or role.healer or role.damager)) then
					NP.StyleFilterTriggerEvents.PARTY_MEMBERS_CHANGED = 1
					NP.StyleFilterTriggerEvents.RAID_ROSTER_UPDATE = 1
				end

				if t.threat and t.threat.enable then
					NP.StyleFilterTriggerEvents.UNIT_THREAT_SITUATION_UPDATE = 1
				end

				if t.location and (t.location.zoneNamesEnabled or t.location.subZoneNamesEnabled) then
					NP.StyleFilterTriggerEvents.ZONE_CHANGED = 1
					NP.StyleFilterTriggerEvents.ZONE_CHANGED_INDOORS = 1
					NP.StyleFilterTriggerEvents.ZONE_CHANGED_NEW_AREA = 1
				end

				if t.isResting or t.notResting then
					NP.StyleFilterTriggerEvents.PLAYER_UPDATE_RESTING = 1
				end

				if t.cooldowns and t.cooldowns.names and next(t.cooldowns.names) then
					for _, value in pairs(t.cooldowns.names) do
						if value == "ONCD" or value == "OFFCD" then
							NP.StyleFilterTriggerEvents.SPELL_UPDATE_COOLDOWN = 1
							break
				end end end

				if (t.buffs and (t.buffs.hasStealable or t.buffs.hasNoStealable)) or (t.debuffs and (t.debuffs.hasDispellable or t.debuffs.hasNoDispellable)) then
					NP.StyleFilterTriggerEvents.UNIT_AURA = true
				end

				if (t.buffs and (t.buffs.onMe or t.buffs.onPet)) or (t.debuffs and (t.debuffs.onMe or t.debuffs.onPet)) then
					NP.StyleFilterTriggerEvents.FAKE_PlayerAura = true
				end

				if t.buffs and t.buffs.names and next(t.buffs.names) then
					for _, value in pairs(t.buffs.names) do
						if value then
							NP.StyleFilterTriggerEvents.UNIT_AURA = true
							break
				end end end

				if t.debuffs and t.debuffs.names and next(t.debuffs.names) then
					for _, value in pairs(t.debuffs.names) do
						if value then
							NP.StyleFilterTriggerEvents.UNIT_AURA = true
							break
				end end end
			end
		end
	end

	NP:StyleFilterWatchEvents()

	if next(NP.StyleFilterTriggerList) then
		sort(NP.StyleFilterTriggerList, NP.StyleFilterSort) -- sort by priority
	else
		NP:ForEachPlate("StyleFilterClear")
	end
end

function NP:StyleFilterUpdate(frame, event)
	if frame == NP.TestFrame then return end

	local hasEvent = NP.StyleFilterTriggerEvents[event]
	if not hasEvent then
		return
	elseif hasEvent == true then -- skip on 1 or 0
		if not frame.StyleFilterWaitTime then
			frame.StyleFilterWaitTime = GetTime()
		elseif GetTime() > (frame.StyleFilterWaitTime + 0.1) then
			frame.StyleFilterWaitTime = nil
		else
			if event == "UNIT_AURA" or event == "FAKE_PlayerAura" then -- but don't miss the last change
				NP:StyleFilterAuraWait(frame, 0)
			end

			return -- block calls faster than 0.1 second
		end
	end

	NP:StyleFilterClear(frame, true)

	if frame.StyleFilterSounds then
		for file in pairs(frame.StyleFilterSounds) do
			frame.StyleFilterSounds[file] = false
		end
	end

	frame.StyleFilterAuraWaitTime = nil

	for filterNum in ipairs(NP.StyleFilterTriggerList) do
		local filter = E.global.nameplates.filters[NP.StyleFilterTriggerList[filterNum][1]]
		if filter then
			NP:StyleFilterConditionCheck(frame, filter, filter.triggers)
		end
	end

	if not frame.GlowChanged then
		NP:StyleFilterClearGlow(frame)
	end

	NP:StyleFilterAuraWait(frame, frame.StyleFilterAuraWaitTime)

	if frame.StyleFilterSounds then
		for file, active in pairs(frame.StyleFilterSounds) do
			if not active then
				frame.StyleFilterSounds[file] = nil
			end
		end
	end
end

function NP:StyleFilterAddCustomCheck(name, func)
	if not NP.StyleFilterCustomChecks then
		NP.StyleFilterCustomChecks = {}
	end

	NP.StyleFilterCustomChecks[name] = func
end

function NP:StyleFilterRemoveCustomCheck(name)
	if not NP.StyleFilterCustomChecks then
		return
	end

	NP.StyleFilterCustomChecks[name] = nil
end

function NP:PLAYER_LOGOUT()
	NP:StyleFilterClearDefaults(E.global.nameplates.filters)
end

function NP:StyleFilterClearDefaults(tbl)
	for filterName, filterTable in pairs(tbl) do
		if G.nameplates.filters[filterName] then
			local defaultTable = E:CopyTable({}, E.StyleFilterDefaults)
			E:CopyTable(defaultTable, G.nameplates.filters[filterName])
			E:RemoveDefaults(filterTable, defaultTable)
		else
			E:RemoveDefaults(filterTable, E.StyleFilterDefaults)
		end
	end
end

function NP:StyleFilterCopyDefaults(tbl)
	return E:CopyDefaults(tbl or {}, E.StyleFilterDefaults)
end

function NP:StyleFilterInitialize()
	for _, filterTable in pairs(E.global.nameplates.filters) do
		NP:StyleFilterCopyDefaults(filterTable)
	end
end