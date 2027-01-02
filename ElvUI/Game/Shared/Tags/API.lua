local E, L, V, P, G = unpack(ElvUI)
local ElvUF = E.oUF
local Tags = ElvUF.Tags

local next, type, gmatch, gsub, format = next, type, gmatch, gsub, format
local strmatch = strmatch
local utf8lower, utf8sub = string.utf8lower, string.utf8sub

local GetComboPoints = GetComboPoints
local GetRuneCooldown = GetRuneCooldown
local UnitHasVehicleUI = UnitHasVehicleUI
local UnitIsUnit = UnitIsUnit

-- GLOBALS: Hex, _TAGS, _COLORS -- added by oUF
-- GLOBALS: GetGuildInfo, UnitClassification, UnitDetailedThreatSituation, UnitHealthMax, UnitIsConnected, UnitIsPlayer -- override for nameplates without a unit
-- GLOBALS: UnitLevel, UnitPowerMax, UnitPowerType, UnitPVPName, UnitReaction -- override for nameplates without a unit
-- GLOBALS: UnitPower, UnitHealth, UnitName, UnitClass, UnitIsDead, UnitIsGhost, UnitIsDeadOrGhost, UnitIsConnected -- override during testing groups
-- GLOBALS: GetTitleNPC, Abbrev, GetClassPower, GetQuestData, UnitEffectiveLevel, NameHealthColor -- custom ones we made

local eventRemap = { -- events that dont exist on 3.3.5a
	UNIT_HEALTH_FREQUENT = 'UNIT_HEALTH',
	UNIT_POWER_FREQUENT = 'UNIT_MANA UNIT_RAGE UNIT_FOCUS UNIT_ENERGY UNIT_RUNIC_POWER',
	UNIT_POWER_UPDATE = 'UNIT_MANA UNIT_RAGE UNIT_FOCUS UNIT_ENERGY UNIT_RUNIC_POWER',
	UNIT_MAXPOWER = 'UNIT_MAXMANA UNIT_MAXRAGE UNIT_MAXFOCUS UNIT_MAXENERGY UNIT_MAXRUNIC_POWER'
}

local RefreshNewTags -- will turn true at EOF
function E:AddTag(tagName, eventsOrSeconds, func, block, spells)
	if block then return end -- easy killer for tags

	if type(eventsOrSeconds) == 'number' then
		Tags.OnUpdateThrottle[tagName] = eventsOrSeconds
	else
		Tags.Events[tagName] = gsub(eventsOrSeconds, '%S+', eventRemap)
	end

	-- we need to trigger the newindex on oUF side to set the env
	if Tags.Methods[tagName] then
		Tags.Methods[tagName] = nil
	end

	-- when we set these the env will be from oUF
	Tags.Methods[tagName] = func

	-- if it uses UNIT_AURA we block spells unless allowed
	if spells then
		for spellID, allow in next, spells do
			Tags.Spells[spellID] = allow
		end
	end

	if RefreshNewTags then
		Tags:RefreshEvents(tagName)
		Tags:RefreshMethods(tagName)
	end
end

function E:CallTag(tag, ...)
	local func = ElvUF.Tags.Methods[tag]
	if not func then return end

	return func(...)
end

function E:TagUpdateRate(second)
	Tags:SetEventUpdateTimer(second)
end

------------------------------------------------------------------------
--	Tag Extra Events
------------------------------------------------------------------------

Tags.SharedEvents.INSTANCE_ENCOUNTER_ENGAGE_UNIT = true
Tags.SharedEvents.PARTY_MEMBER_DISABLE = true
Tags.SharedEvents.PARTY_MEMBER_ENABLE = true
Tags.SharedEvents.PET_UI_UPDATE = true
Tags.SharedEvents.PLAYER_GUILD_UPDATE = true
Tags.SharedEvents.PLAYER_TALENT_UPDATE = true
Tags.SharedEvents.QUEST_LOG_UPDATE = true

------------------------------------------------------------------------
--	Tag Functions
------------------------------------------------------------------------

Tags.Env.UnitLevel = function(unit)
	return UnitLevel(unit)
end

Tags.Env.Abbrev = function(name)
	local letters, text = '', gsub(name, '%s<.+>$', '') -- clean titles
	local lastWord = strmatch(text, '.+%s(.+)$')
	if lastWord then
		for word in gmatch(text, '.-%s') do
			local firstLetter = utf8sub(gsub(word, '^[%s%p]*', ''), 1, 1)
			if firstLetter ~= utf8lower(firstLetter) then
				letters = format('%s%s. ', letters, firstLetter)
			end
		end

		name = format('%s%s', letters, lastWord)
	end

	return name
end

local ClassPowers = {
	DEATHKNIGHT	= SPELL_POWER_RUNES,
}

Tags.Env.GetClassPower = function(unit)
	local isme = UnitIsUnit(unit, 'player')

	local spec, unitClass, Min, Max, r, g, b
	if isme then
		spec = E.myspec
		unitClass = E.myclass
	end

	-- try special powers or combo points
	local barType = ClassPowers[unitClass]
	if barType then
		local dk = unitClass == 'DEATHKNIGHT'
		Min = (dk and 0) or UnitPower(unit, barType)
		Max = (dk and 6) or UnitPowerMax(unit, barType)

		if dk and isme then
			for i = 1, Max do
				local _, _, runeReady = GetRuneCooldown(i)
				if runeReady then
					Min = Min + 1
				end
			end
		end

		if Min > 0 then
			local power = ElvUF.colors.ClassBars[unitClass]
			local color = (dk and (ElvUF.colors.class.DEATHKNIGHT or power[spec ~= 5 and spec or 1])) or power
			r, g, b = color.r, color.g, color.b
		end
	elseif isme then
		Min = GetComboPoints(UnitHasVehicleUI('player') and 'vehicle' or 'player', 'target')
		Max = MAX_COMBO_POINTS

		local combo = ElvUF.colors.ComboPoints
		if combo then
			local c1, c2, c3 = combo[1], combo[2], combo[3]
			r, g, b = E:ColorGradient(Min / Max, c1.r, c1.g, c1.b, c2.r, c2.g, c2.b, c3.r, c3.g, c3.b)
		end
	end

	return Min or 0, Max or 0, r or 1, g or 1, b or 1
end

E.TagInfo = {
	-- Class
		['class'] = { category = "Class", description = "Displays the class of the unit, if that unit is a player" },
		['class:icon'] = { category = "Class", description = "Displays the class icon of the unit, if that unit is a player" },
		['smartclass'] = { category = "Class", description = "Displays the player's class or creature's type" },
		['spec'] = { category = "Class", description = "Displays the specialization icon of the unit as text" },
		['spec:icon'] = { category = "Class", description = "Displays the specialization icon of the unit, if that unit is a player" },
	-- Classification
		['affix'] = { category = "Classification", description = "Displays low level critter mobs" },
		['classification:icon'] = { category = "Classification", description = "Displays the unit's classification in icon form (golden icon for 'ELITE' silver icon for 'RARE')" },
		['classification'] = { category = "Classification", description = "Displays the unit's classification (e.g. 'ELITE' and 'RARE')" },
		['creature'] = { category = "Classification", description = "Displays the creature type of the unit" },
		['plus'] = { category = "Classification", description = "Displays the character '+' if the unit is an elite or rare-elite" },
		['rare'] = { category = "Classification", description = "Displays 'Rare' when the unit is a rare or rareelite" },
		['shortclassification'] = { category = "Classification", description = "Displays the unit's classification in short form (e.g. '+' for ELITE and 'R' for RARE)" },
	-- Classpower
		['classpower:current-max-percent'] = { category = "Classpower", description = "Displays the unit's current and max amount of special power, separated by a dash (% when not full power)" },
		['classpower:current-max'] = { category = "Classpower", description = "Displays the unit's current and max amount of special power, separated by a dash" },
		['classpower:current-percent'] = { category = "Classpower", description = "Displays the unit's current and percentage amount of special power, separated by a dash" },
		['classpower:current'] = { category = "Classpower", description = "Displays the unit's current amount of special power" },
		['classpower:deficit'] = { category = "Classpower", description = "Displays the unit's special power as a deficit (Total Special Power - Current Special Power = -Deficit)" },
		['classpower:percent'] = { category = "Classpower", description = "Displays the unit's current amount of special power as a percentage" },
		['classpower:current-max-percent:shortvalue'] = { category = "Classpower", description = "" },
		['classpower:current-max:shortvalue'] = { category = "Classpower", description = "" },
		['classpower:current-percent:shortvalue'] = { category = "Classpower", description = "" },
		['classpower:current:shortvalue'] = { category = "Classpower", description = "" },
		['classpower:deficit:shortvalue'] = { category = "Classpower", description = "" },
		['runes'] = { category = "Classpower", description = "Displays the runes (Death Knight)" },
		['soulshards'] = { category = "Classpower", description = "Displays the soulshards (Warlock)" },
	-- Colors
		['classificationcolor'] = { category = "Colors", description = "Changes the text color, depending on the unit's classification" },
		['classpowercolor'] = { category = "Colors", description = "Changes the color of the special power based upon its type" },
		['difficulty'] = { category = "Colors", description = "Changes color of the next tag based on how difficult the unit is compared to the players level" },
		['difficultycolor'] = { category = "Colors", description = "Colors the following tags by difficulty, red for impossible, orange for hard, green for easy" },
		['healthcolor'] = { category = "Colors", description = "Changes the text color, depending on the unit's current health" },
		['selectioncolor'] = { category = "Colors", description = "Colors the text, depending on the type of the unit's selection" },
		['raidcolor'] = { category = "Colors", description = "Changes the text color, depending on the unit's class" },
		['classcolor'] = { category = "Colors", description = "Colors names by player class or NPC reaction (Ex: [classcolor][name])" },
		['namecolor'] = { hidden = true, category = "Colors", description = "Deprecated version of [classcolor]" },
		['powercolor'] = { category = "Colors", description = "Colors the power text based upon its type" },
		['manacolor'] = { category = "Colors", description = "Colors the power text based on the mana color" },
		['factioncolor'] = { category = "Colors", description = "Colors names by Faction (Alliance, Horde, Neutral)" },
		['reactioncolor'] = { category = "Colors", description = "Colors names by NPC reaction (Bad/Neutral/Good)" },
		['threatcolor'] = { category = "Colors", description = "Changes the text color, depending on the unit's threat situation" },
		['happiness:color'] = { category = "Colors", description = "Changes the text color, depending on the pet happiness" },
	-- Guild
		['guild:brackets:translit'] = { category = "Guild", description = "Displays the guild name with < > and transliteration (e.g. <GUILD>)" },
		['guild:brackets'] = { category = "Guild", description = "Displays the guild name with < > brackets (e.g. <GUILD>)" },
		['guild:rank'] = { category = "Guild", description = "Displays the guild rank" },
		['guild:translit'] = { category = "Guild", description = "Displays the guild name with transliteration for cyrillic letters" },
		['guild'] = { category = "Guild", description = "Displays the guild name" },
	-- Health
		['curhp'] = { category = "Health", description = "Displays the current HP without decimals" },
		['health:current:name'] = { category = "Health", description = "Displays the current health as a shortvalue and the name at full health" },
		['deficit:name'] = { category = "Health", description = "Displays the health as a deficit and the name at full health" },
		['health:current-max-nostatus:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current and max health, without status" },
		['health:current-max-nostatus'] = { category = "Health", description = "Displays the current and maximum health of the unit, separated by a dash, without status" },
		['health:current-max-percent-nostatus:shortvalue'] = { category = "Health", description = "Shortvalue of current and max hp (% when not full hp, without status)" },
		['health:current-max-percent-nostatus'] = { category = "Health", description = "Displays the current and max hp of the unit, separated by a dash (% when not full hp), without status" },
		['health:current-max-percent:shortvalue'] = { category = "Health", description = "Shortvalue of current and max hp (% when not full hp)" },
		['health:current-max-percent'] = { category = "Health", description = "Displays the current and max hp of the unit, separated by a dash (% when not full hp)" },
		['health:current-max:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current and max hp, separated by a dash" },
		['health:current-max'] = { category = "Health", description = "Displays the current and maximum health of the unit, separated by a dash" },
		['health:current-nostatus:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current health without status" },
		['health:current-nostatus'] = { category = "Health", description = "Displays the current health of the unit, without status" },
		['health:current-percent-nostatus:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current hp (% when not full hp), without status" },
		['health:current-percent-nostatus'] = { category = "Health", description = "Displays the current hp of the unit (% when not full hp), without status" },
		['health:current-percent:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current hp (% when not full hp)" },
		['health:current-percent'] = { category = "Health", description = "Displays the current hp of the unit (% when not full hp)" },
		['health:current:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's current health (e.g. 81k instead of 81200)" },
		['health:current'] = { category = "Health", description = "Displays the current health of the unit" },
		['health:deficit-nostatus:shortvalue'] = { category = "Health", description = "Shortvalue of the health deficit, without status" },
		['health:deficit-nostatus'] = { category = "Health", description = "Displays the health of the unit as a deficit, without status" },
		['health:deficit-percent:name-long'] = { category = "Health", description = "Displays the health deficit as a percentage and the name of the unit (limited to 20 letters)" },
		['health:deficit-percent:name-medium'] = { category = "Health", description = "Displays the health deficit as a percentage and the name of the unit (limited to 15 letters)" },
		['health:deficit-percent:name-short'] = { category = "Health", description = "Displays the health deficit as a percentage and the name of the unit (limited to 10 letters)" },
		['health:deficit-percent:name-veryshort'] = { category = "Health", description = "Displays the health deficit as a percentage and the name of the unit (limited to 5 letters)" },
		['health:deficit-percent:name'] = { category = "Health", description = "Displays the health deficit as a percentage and the full name of the unit" },
		['health:deficit-percent:nostatus'] = { category = "Health", description = "Displays the health deficit as a percentage, without status" },
		['health:deficit:shortvalue'] = { category = "Health", description = "Shortvalue of the health deficit (e.g. -41k instead of -41300)" },
		['health:deficit'] = { category = "Health", description = "Displays the health of the unit as a deficit (Total Health - Current Health = -Deficit)" },
		['health:max:shortvalue'] = { category = "Health", description = "Shortvalue of the unit's maximum health" },
		['health:max'] = { category = "Health", description = "Displays the maximum health of the unit" },
		['health:percent-nostatus'] = { category = "Health", description = "Displays the unit's current health as a percentage, without status" },
		['health:percent'] = { category = "Health", description = "Displays the current health of the unit as a percentage" },
		['incomingheals:others'] = { category = "Health", description = "Displays only incoming heals from other units" },
		['incomingheals:personal'] = { category = "Health", description = "Displays only personal incoming heals" },
		['incomingheals'] = { category = "Health", description = "Displays all incoming heals" },
		['maxhp'] = { category = "Health", description = "Displays max HP without decimals" },
		['missinghp'] = { category = "Health", description = "Displays the missing health of the unit in whole numbers, when not at full health" },
		['perhp'] = { category = "Health", description = "Displays percentage HP without decimals or the % sign. You can display the percent sign by adjusting the tag to [perhp<%]." },
	--Hunter
		['diet'] = { category = "Hunter", description = "Displays the diet of your pet (Fish, Meat, ...)" },
		['happiness:discord'] = { category = "Hunter", description = "Displays the pet happiness like a Discord emoji" },
		['happiness:full'] = { category = "Hunter", description = "Displays the pet happiness as a word (e.g. 'Happy')" },
		['happiness:icon'] = { category = "Hunter", description = "Displays the pet happiness like the default Blizzard icon" },
	-- Level
		['level'] = { category = "Level", description = "Displays the level of the unit" },
		['smartlevel'] = { category = "Level", description = "Only display the unit's level if it is not the same as yours" },
	-- Mana
		['additionalmana:current-max-percent'] = { category = "Mana", description = "Displays the current and max additional mana of the unit, separated by a dash (% when not full)" },
		['additionalmana:current-max'] = { category = "Mana", description = "Displays the unit's current and maximum additional mana, separated by a dash" },
		['additionalmana:current-percent'] = { category = "Mana", description = "Displays the current additional mana of the unit and % when not full" },
		['additionalmana:current'] = { category = "Mana", description = "Displays the unit's current additional mana" },
		['additionalmana:deficit'] = { category = "Mana", description = "Displays the player's additional mana as a deficit" },
		['additionalmana:percent'] = { category = "Mana", description = "Displays the player's additional mana as a percentage" },
		['additionalmana:current-max-percent:shortvalue'] = { category = "Mana", description = "" },
		['additionalmana:current-max:shortvalue'] = { category = "Mana", description = "" },
		['additionalmana:current-percent:shortvalue'] = { category = "Mana", description = "" },
		['additionalmana:current:shortvalue'] = { category = "Mana", description = "" },
		['additionalmana:deficit:shortvalue'] = { category = "Mana", description = "" },
		['permana'] = { category = "Mana", description = "Displays the unit's mana percentage without decimals" },
		['curmana'] = { category = "Mana", description = "Displays the unit's current mana" },
		['mana:current-max-percent:healeronly'] = { category = "Mana", description = "Displays the current and max mana of the unit, separated by a dash (% when not full) if their role is set to healer" },
		['mana:current-max-percent'] = { category = "Mana", description = "Displays the current and max mana of the unit, separated by a dash (% when not full)" },
		['mana:current-max:healeronly'] = { category = "Mana", description = "Displays the unit's current and maximum mana, separated by a dash if their role is set to healer" },
		['mana:current-max'] = { category = "Mana", description = "Displays the unit's current and maximum mana, separated by a dash" },
		['mana:current-percent:healeronly'] = { category = "Mana", description = "Displays the current mana of the unit and % when not full if their role is set to healer" },
		['mana:current-percent'] = { category = "Mana", description = "Displays the current mana of the unit and % when not full" },
		['mana:current:healeronly'] = { category = "Mana", description = "Displays the unit's current mana if their role is set to healer" },
		['mana:current'] = { category = "Mana", description = "Displays the unit's current mana" },
		['mana:deficit:healeronly'] = { category = "Mana", description = "Displays the player's mana as a deficit if their role is set to healer" },
		['mana:deficit'] = { category = "Mana", description = "Displays the player's mana as a deficit" },
		['mana:percent:healeronly'] = { category = "Mana", description = "Displays the player's mana as a percentage if their role is set to healer" },
		['mana:percent'] = { category = "Mana", description = "Displays the player's mana as a percentage" },
		['maxmana'] = { category = "Mana", description = "Displays the max amount of mana the unit can have" },
		['mana:current-max-percent:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:current-max-percent:shortvalue'] = { category = "Mana", description = "" },
		['mana:current-max:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:current-max:shortvalue'] = { category = "Mana", description = "" },
		['mana:current-percent:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:current-percent:shortvalue'] = { category = "Mana", description = "" },
		['mana:current:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:current:shortvalue'] = { category = "Mana", description = "" },
		['mana:deficit:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:deficit:shortvalue'] = { category = "Mana", description = "" },
		['mana:max:shortvalue:healeronly'] = { category = "Mana", description = "" },
		['mana:max:shortvalue'] = { category = "Mana", description = "" },
	-- Miscellaneous
		['sex'] = { category = "Miscellaneous", description = "Displays the gender of the unit" },
		['race'] = { category = "Miscellaneous", description = "Displays the race" },
	-- Names
		['name:abbrev:long'] = { category = "Names", description = "Displays the name of the unit with abbreviation (limited to 20 letters)" },
		['name:abbrev:medium'] = { category = "Names", description = "Displays the name of the unit with abbreviation (limited to 15 letters)" },
		['name:abbrev:short'] = { category = "Names", description = "Displays the name of the unit with abbreviation (limited to 10 letters)" },
		['name:abbrev:veryshort'] = { category = "Names", description = "Displays the name of the unit with abbreviation (limited to 5 letters)" },
		['name:abbrev'] = { category = "Names", description = "Displays the name of the unit with abbreviation (e.g. 'Shadowfury Witch Doctor' becomes 'S. W. Doctor')" },
		['name:first'] = { category = "Names", description = "Displays the first word of the unit's name" },
		['name:last'] = { category = "Names", description = "Displays the last word of the unit's name" },
		['name:long:status'] = { category = "Names", description = "Replace the name of the unit with 'DEAD' or 'OFFLINE' if applicable (limited to 20 letters)" },
		['name:long:translit'] = { category = "Names", description = "Displays the name of the unit with transliteration for cyrillic letters (limited to 20 letters)" },
		['name:long'] = { category = "Names", description = "Displays the name of the unit (limited to 20 letters)" },
		['name:medium:status'] = { category = "Names", description = "Replace the name of the unit with 'DEAD' or 'OFFLINE' if applicable (limited to 15 letters)" },
		['name:medium:translit'] = { category = "Names", description = "Displays the name of the unit with transliteration for cyrillic letters (limited to 15 letters)" },
		['name:medium'] = { category = "Names", description = "Displays the name of the unit (limited to 15 letters)" },
		['name:short:status'] = { category = "Names", description = "Replace the name of the unit with 'DEAD' or 'OFFLINE' if applicable (limited to 10 letters)" },
		['name:short:translit'] = { category = "Names", description = "Displays the name of the unit with transliteration for cyrillic letters (limited to 10 letters)" },
		['name:short'] = { category = "Names", description = "Displays the name of the unit (limited to 10 letters)" },
		['name:title'] = { category = "Names", description = "Displays player name and title" },
		['name:veryshort:status'] = { category = "Names", description = "Replace the name of the unit with 'DEAD' or 'OFFLINE' if applicable (limited to 5 letters)" },
		['name:veryshort:translit'] = { category = "Names", description = "Displays the name of the unit with transliteration for cyrillic letters (limited to 5 letters)" },
		['name:veryshort'] = { category = "Names", description = "Displays the name of the unit (limited to 5 letters)" },
		['name'] = { category = "Names", description = "Displays the full name of the unit without any letter limitation" },
		['name:health'] = { hidden = true, category = "Names", description = "" },
		['npctitle:brackets'] = { category = "Names", description = "Displays the NPC title with brackets (e.g. <General Goods Vendor>)" },
		['npctitle'] = { category = "Names", description = "Displays the NPC title (e.g. General Goods Vendor)" },
		['title'] = { category = "Names", description = "Displays player title" },
	-- Party and Raid
		['group'] = { category = "Party and Raid", description = "Displays the group number the unit is in (1-8)" },
		['group:raid'] = { category = "Party and Raid", description = "Displays the group number the unit is in (1-8): Only while in a raid." },
		['leader'] = { category = "Party and Raid", description = "Displays 'L' if the unit is the group/raid leader" },
		['leaderlong'] = { category = "Party and Raid", description = "Displays 'Leader' if the unit is the group/raid leader" },
	-- Power
		['curpp'] = { category = "Power", description = "Displays the unit's current power without decimals" },
		['maxpp'] = { category = "Power", description = "Displays the max amount of power of the unit in whole numbers without decimals" },
		['missingpp'] = { category = "Power", description = "Displays the missing power of the unit in whole numbers when not at full power" },
		['perpp'] = { category = "Power", description = "Displays the unit's percentage power without decimals" },
		['power:current-max-percent:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the current power and max power, separated by a dash (% when not full power) if their role is set to healer" },
		['power:current-max-percent:shortvalue'] = { category = "Power", description = "Shortvalue of the current power and max power, separated by a dash (% when not full power)" },
		['power:current-max-percent:healeronly'] = { category = "Power", description = "Displays the current power and max power, separated by a dash (% when not full power) if their role is set to healer" },
		['power:current-max-percent'] = { category = "Power", description = "Displays the current power and max power, separated by a dash (% when not full power)" },
		['power:current-max:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the current power and max power, separated by a dash if their role is set to healer" },
		['power:current-max:shortvalue'] = { category = "Power", description = "Shortvalue of the current power and max power, separated by a dash" },
		['power:current-max:healeronly'] = { category = "Power", description = "Displays the current power and max power, separated by a dash if their role is set to healer" },
		['power:current-max'] = { category = "Power", description = "Displays the current power and max power, separated by a dash" },
		['power:current-percent:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the current power and power as a percentage, separated by a dash if their role is set to healer" },
		['power:current-percent:shortvalue'] = { category = "Power", description = "Shortvalue of the current power and power as a percentage, separated by a dash" },
		['power:current-percent:healeronly'] = { category = "Power", description = "Displays the current power and power as a percentage, separated by a dash if their role is set to healer" },
		['power:current-percent'] = { category = "Power", description = "Displays the current power and power as a percentage, separated by a dash" },
		['power:current:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the unit's current amount of power (e.g. 4k instead of 4000) if their role is set to healer" },
		['power:current:shortvalue'] = { category = "Power", description = "Shortvalue of the unit's current amount of power (e.g. 4k instead of 4000)" },
		['power:current:healeronly'] = { category = "Power", description = "Displays the unit's current amount of power if their role is set to healer" },
		['power:current'] = { category = "Power", description = "Displays the unit's current amount of power" },
		['power:deficit:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the power as a deficit (Total Power - Current Power = -Deficit) if their role is set to healer" },
		['power:deficit:shortvalue'] = { category = "Power", description = "Shortvalue of the power as a deficit (Total Power - Current Power = -Deficit)" },
		['power:deficit:healeronly'] = { category = "Power", description = "Displays the power as a deficit (Total Power - Current Power = -Deficit) if their role is set to healer" },
		['power:deficit'] = { category = "Power", description = "Displays the power as a deficit (Total Power - Current Power = -Deficit)" },
		['power:max:shortvalue:healeronly'] = { category = "Power", description = "Shortvalue of the unit's maximum power if their role is set to healer" },
		['power:max:shortvalue'] = { category = "Power", description = "Shortvalue of the unit's maximum power" },
		['power:max:healeronly'] = { category = "Power", description = "Displays the unit's maximum power if their role is set to healer" },
		['power:max'] = { category = "Power", description = "Displays the unit's maximum power" },
		['power:percent:healeronly'] = { category = "Power", description = "Displays the unit's power as a percentage if their role is set to healer" },
		['power:percent'] = { category = "Power", description = "Displays the unit's power as a percentage" },
	-- PvP
		['arena:number'] = { category = "PvP", description = "Displays the arena number 1-5" },
		['faction:icon'] = { category = "PvP", description = "Displays the 'Alliance' or 'Horde' texture" },
		['faction'] = { category = "PvP", description = "Displays 'Alliance' or 'Horde'" },
		['pvp'] = { category = "PvP", description = "Displays 'PvP' if the unit is pvp flagged" },
		['pvptimer'] = { category = "PvP", description = "Displays remaining time on pvp-flagged status" },
		['pvp:icon'] = { category = "PvP", description = "Displays player pvp rank icon" },
		['pvp:rank'] = { category = "PvP", description = "Displays player pvp rank number" },
		['pvp:title'] = { category = "PvP", description = "Displays player pvp title" },
	-- Quest
		['quest:info'] = { category = "Quest", description = "Displays the quest objectives" },
		['quest:title'] = { category = "Quest", description = "Displays the quest title" },
		['quest:count'] = { category = "Quest", description = "Displays the quest count" },
		['quest:full'] = { category = "Quest", description = "Quest full" },
		['quest:text'] = { category = "Quest", description = "Quest text" },
	-- Range
		['distance'] = { category = "Range", description = "Displays the distance" },
		['nearbyplayers:4'] = { category = "Range", description = "Displays all players within 4 yards" },
		['nearbyplayers:8'] = { category = "Range", description = "Displays all players within 8 yards" },
		['nearbyplayers:10'] = { category = "Range", description = "Displays all players within 10 yards" },
		['nearbyplayers:15'] = { category = "Range", description = "Displays all players within 15 yards" },
		['nearbyplayers:20'] = { category = "Range", description = "Displays all players within 20 yards" },
		['nearbyplayers:25'] = { category = "Range", description = "Displays all players within 25 yards" },
		['nearbyplayers:30'] = { category = "Range", description = "Displays all players within 30 yards" },
		['nearbyplayers:35'] = { category = "Range", description = "Displays all players within 35 yards" },
		['nearbyplayers:40'] = { category = "Range", description = "Displays all players within 40 yards" },
	-- Realm
		['realm:dash:translit'] = { category = "Realm", description = "Displays the server name with transliteration for cyrillic letters and a dash in front" },
		['realm:dash'] = { category = "Realm", description = "Displays the server name with a dash in front (e.g. -Realm)" },
		['realm:translit'] = { category = "Realm", description = "Displays the server name with transliteration for cyrillic letters" },
		['realm'] = { category = "Realm", description = "Displays the server name" },
	-- Speed
		['speed:percent-moving-raw'] = { category = "Speed" },
		['speed:percent-moving'] = { category = "Speed" },
		['speed:percent-raw'] = { category = "Speed" },
		['speed:percent'] = { category = "Speed" },
		['speed:yardspersec-moving-raw'] = { category = "Speed" },
		['speed:yardspersec-moving'] = { category = "Speed" },
		['speed:yardspersec-raw'] = { category = "Speed" },
		['speed:yardspersec'] = { category = "Speed" },
	-- Status
		['afk'] = { category = "Status", description = "Displays <AFK> if the unit is afk" },
		['dead'] = { category = "Status", description = "Displays <DEAD> if the unit is dead" },
		['ElvUI-Users'] = { category = "Status", description = "Displays current ElvUI users" },
		['offline'] = { category = "Status", description = "Displays 'OFFLINE' if the unit is disconnected" },
		['resting'] = { category = "Status", description = "Displays 'zzz' if the unit is resting" },
		['status:icon'] = { category = "Status", description = "Displays AFK/DND as an orange(afk) / red(dnd) icon" },
		['status:text'] = { category = "Status", description = "Displays <AFK> and <DND>" },
		['status'] = { category = "Status", description = "Displays zzz, dead, ghost, offline" },
		['statustimer'] = { category = "Status", description = "Displays a timer for how long a unit has had the status (e.g 'DEAD - 0:34')" },
	-- Target
		['classcolor:target'] = { category = "Target", description = "[classcolor] but for the current target of the unit" },
		['target:abbrev:long'] = { category = "Target", description = "Displays the name of the unit's target with abbreviation (limited to 20 letters)" },
		['target:abbrev:medium'] = { category = "Target", description = "Displays the name of the unit's target with abbreviation (limited to 15 letters)" },
		['target:abbrev:short'] = { category = "Target", description = "Displays the name of the unit's target with abbreviation (limited to 10 letters)" },
		['target:abbrev:veryshort'] = { category = "Target", description = "Displays the name of the unit's target with abbreviation (limited to 5 letters)" },
		['target:abbrev'] = { category = "Target", description = "Displays the name of the unit's target with abbreviation (e.g. 'Shadowfury Witch Doctor' becomes 'S. W. Doctor')" },
		['target:long:translit'] = { category = "Target", description = "Displays the current target of the unit with transliteration for cyrillic letters (limited to 20 letters)" },
		['target:long'] = { category = "Target", description = "Displays the current target of the unit (limited to 20 letters)" },
		['target:medium:translit'] = { category = "Target", description = "Displays the current target of the unit with transliteration for cyrillic letters (limited to 15 letters)" },
		['target:medium'] = { category = "Target", description = "Displays the current target of the unit (limited to 15 letters)" },
		['target:short:translit'] = { category = "Target", description = "Displays the current target of the unit with transliteration for cyrillic letters (limited to 10 letters)" },
		['target:short'] = { category = "Target", description = "Displays the current target of the unit (limited to 10 letters)" },
		['target:translit'] = { category = "Target", description = "Displays the current target of the unit with transliteration for cyrillic letters" },
		['target:veryshort:translit'] = { category = "Target", description = "Displays the current target of the unit with transliteration for cyrillic letters (limited to 5 letters)" },
		['target:veryshort'] = { category = "Target", description = "Displays the current target of the unit (limited to 5 letters)" },
		['target:last'] = { category = "Target", description = "Displays the last word of the unit's target's name" },
		['target'] = { category = "Target", description = "Displays the current target of the unit" },
	-- Threat
		['threat:current'] = { category = "Threat", description = "Displays the current threat as a value" },
		['threat:lead'] = { category = "Threat", description = "Displays the current threat as a percent of the next highest unit" },
		['threat:percent'] = { category = "Threat", description = "Displays the current threat as a percent" },
		['threat'] = { category = "Threat", description = "Displays the current threat situation (Aggro is secure tanking, -- is losing threat and ++ is gaining threat)" },
}

--[[
	tagName = Tag Name
	category = Category that you want it to fall in
	description = self explainitory
	order = This is optional. It's used for sorting the tags by order and not by name. The +10 is not a rule. I reserve the first 10 slots.
]]

function E:AddTagInfo(tagName, category, description, order, hidden)
	if type(order) == 'number' then order = order + 10 else order = nil end

	local info = E.TagInfo[tagName]
	if not info then
		info = {}

		E.TagInfo[tagName] = info
	end

	info.category = category or 'Miscellaneous'
	info.description = description or ''
	info.order = order or nil
	info.hidden = hidden or nil

	return info
end

RefreshNewTags = true
