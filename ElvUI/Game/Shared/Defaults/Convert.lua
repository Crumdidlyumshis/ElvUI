local E, L, V, P, G = unpack(ElvUI)

-- The defaults were changed to match retail. A profile only holds what differs from the defaults,
-- so the previous values are written into the profiles made before that, this keeps their look.
local type, pairs, ipairs, tonumber = type, pairs, ipairs, tonumber
local gmatch, find = string.gmatch, string.find

-- GLOBALS: ElvDB

local general = {
	{ 'databars.petExperience.width', 230 },
	{ 'general.customGlow.color.b', 0.82 },
	{ 'general.customGlow.color.g', 0.52 },
	{ 'general.customGlow.color.r', 0.09 },
	{ 'nameplates.units.ENEMY_NPC.buffs.priority', 'Blacklist,blockNoDuration,PlayerBuffs,TurtleBuffs' },
	{ 'nameplates.units.ENEMY_NPC.debuffs.priority', 'Blacklist,Personal,CCDebuffs' },
	{ 'nameplates.units.ENEMY_NPC.name.format', '[name]' },
	{ 'nameplates.units.ENEMY_PLAYER.buffs.priority', 'Blacklist,PlayerBuffs,TurtleBuffs' },
	{ 'nameplates.units.ENEMY_PLAYER.debuffs.priority', 'Blacklist,blockNoDuration,Personal,CCDebuffs,RaidDebuffs' },
	{ 'nameplates.units.ENEMY_PLAYER.name.format', '[name:abbrev:long]' },
	{ 'nameplates.units.FRIENDLY_NPC.buffs.maxDuration', 0 },
	{ 'nameplates.units.FRIENDLY_NPC.buffs.priority', 'Blacklist,blockNoDuration,Personal,TurtleBuffs' },
	{ 'nameplates.units.FRIENDLY_NPC.debuffs.priority', 'Blacklist,CCDebuffs,RaidDebuffs' },
	{ 'nameplates.units.FRIENDLY_NPC.name.format', '[name]' },
	{ 'nameplates.units.FRIENDLY_PLAYER.buffs.maxDuration', 0 },
	{ 'nameplates.units.FRIENDLY_PLAYER.buffs.priority', 'Blacklist,blockNoDuration,Personal,TurtleBuffs' },
	{ 'nameplates.units.FRIENDLY_PLAYER.debuffs.priority', 'Blacklist,blockNoDuration,Personal,CCDebuffs' },
	{ 'nameplates.units.FRIENDLY_PLAYER.name.format', '[name]' },
	{ 'nameplates.units.TARGET.classpower.enable', true },
	{ 'unitframe.colors.auraBarTurtleColor.b', 0.61 },
	{ 'unitframe.colors.auraBarTurtleColor.g', 0.39 },
	{ 'unitframe.colors.castColor.b', 0.31 },
	{ 'unitframe.colors.castColor.g', 0.31 },
	{ 'unitframe.colors.castColor.r', 0.31 },
	{ 'unitframe.colors.castInterruptedColor.b', 0.3 },
	{ 'unitframe.colors.castInterruptedColor.g', 0.3 },
	{ 'unitframe.colors.castInterruptedColor.r', 0.3 },
	{ 'unitframe.colors.classResources.comboPoints.1.r', 0.69 },
	{ 'unitframe.colors.classResources.comboPoints.2.g', 0.31 },
	{ 'unitframe.colors.classResources.comboPoints.2.r', 0.69 },
	{ 'unitframe.colors.classResources.comboPoints.3.b', 0.35 },
	{ 'unitframe.colors.classResources.comboPoints.3.g', 0.63 },
	{ 'unitframe.colors.classResources.comboPoints.3.r', 0.65 },
	{ 'unitframe.colors.classResources.comboPoints.4.b', 0.35 },
	{ 'unitframe.colors.classResources.comboPoints.4.g', 0.63 },
	{ 'unitframe.colors.classResources.comboPoints.4.r', 0.65 },
	{ 'unitframe.colors.classResources.comboPoints.5.b', 0.33 },
	{ 'unitframe.colors.classResources.comboPoints.5.g', 0.59 },
	{ 'unitframe.colors.classResources.comboPoints.5.r', 0.33 },
	{ 'unitframe.colors.healPrediction.absorbs.a', 0.25 },
	{ 'unitframe.colors.healPrediction.others.a', 0.25 },
	{ 'unitframe.colors.healPrediction.personal.a', 0.25 },
	{ 'unitframe.colors.power.ENERGY.b', 0.35 },
	{ 'unitframe.colors.power.ENERGY.g', 0.63 },
	{ 'unitframe.colors.power.ENERGY.r', 0.65 },
	{ 'unitframe.colors.power.FOCUS.b', 0.27 },
	{ 'unitframe.colors.power.FOCUS.g', 0.43 },
	{ 'unitframe.colors.power.FOCUS.r', 0.71 },
	{ 'unitframe.modifiers.SHIFT', 'Blacklist' },
	{ 'tooltip.healthBar.short', true },
}

local units = { -- the last value is the list of units
	{ 'aurabar.priority', 'Blacklist,Personal,blockNoDuration,PlayerBuffs,RaidDebuffs', 'target' },
	{ 'aurabar.priority', 'Blacklist,blockNoDuration,Personal,PlayerBuffs,RaidDebuffs', 'focus' },
	{ 'aurabar.priority', 'Blacklist,blockNoDuration,Personal,RaidDebuffs,PlayerBuffs', 'player' },
	{ 'aurabar.sortDirection', 'ASCENDING', 'focus pet player target' },
	{ 'buffIndicator.enable', true, 'assist pet tank' },
	{ 'buffIndicator.petSpecific', true, 'pet' },
	{ 'buffs.countXOffset', 1, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.countYOffset', 1, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.enable', false, 'party raid raid40 raidpet' },
	{ 'buffs.growthX', 'AUTO', 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.growthY', 'AUTO', 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.maxDuration', 0, 'raidpet' },
	{ 'buffs.maxDuration', 300, 'arena' },
	{ 'buffs.perrow', 4, 'party' },
	{ 'buffs.priority', 'Blacklist,CastByUnit,Whitelist', 'boss' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs', 'pet' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs,CastByUnit,Dispellable', 'focus' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs,Dispellable', 'targettarget' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs,Dispellable,CastByUnit', 'focustarget' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs,Whitelist,blockNoDuration,nonPersonal', 'player' },
	{ 'buffs.priority', 'Blacklist,Personal,PlayerBuffs,blockNoDuration,nonPersonal', 'raidpet' },
	{ 'buffs.priority', 'Blacklist,Personal,nonPersonal', 'target targettargettarget' },
	{ 'buffs.priority', 'Blacklist,PlayerBuffs,CastByUnit,Whitelist', 'pettarget' },
	{ 'buffs.priority', 'Blacklist,TurtleBuffs,PlayerBuffs,Dispellable', 'arena' },
	{ 'buffs.spacing', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.stackAuras', false, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.tooltipAnchorX', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'buffs.tooltipAnchorY', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'castbar.iconSize', 26, 'pet' },
	{ 'castbar.iconSize', 32, 'arena boss focus party' },
	{ 'castbar.overlayOnFrame', 'InfoPanel', 'arena boss focus party pet player target' },
	{ 'castbar.positionsGroup.anchorPoint', 'BOTTOMLEFT', 'arena boss party' },
	{ 'castbar.width', 130, 'pet' },
	{ 'debuffs.attachTo', 'BUFFS', 'assist tank' },
	{ 'debuffs.attachTo', 'FRAME', 'targettarget' },
	{ 'debuffs.countXOffset', 1, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.countYOffset', 1, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.desaturate', true, 'arena' },
	{ 'debuffs.growthX', 'AUTO', 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.growthY', 'AUTO', 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.maxDuration', 300, 'party raid raid40' },
	{ 'debuffs.numrows', 2, 'boss' },
	{ 'debuffs.perrow', 4, 'party' },
	{ 'debuffs.priority', 'Blacklist,Personal,RaidDebuffs', 'pettarget' },
	{ 'debuffs.priority', 'Blacklist,Personal,RaidDebuffs,CCDebuffs,Dispellable,Whitelist', 'targettarget' },
	{ 'debuffs.priority', 'Blacklist,Personal,RaidDebuffs,CCDebuffs,Friendly:Dispellable', 'target' },
	{ 'debuffs.priority', 'Blacklist,Personal,RaidDebuffs,CastByUnit,Whitelist', 'boss' },
	{ 'debuffs.priority', 'Blacklist,Personal,RaidDebuffs,Dispellable,Whitelist', 'focus focustarget' },
	{ 'debuffs.priority', 'Blacklist,Personal,Whitelist,RaidDebuffs,blockNoDuration,nonPersonal', 'raidpet' },
	{ 'debuffs.priority', 'Blacklist,Personal,nonPersonal', 'player targettargettarget' },
	{ 'debuffs.priority', 'Blacklist,RaidDebuffs,CCDebuffs,Dispellable', 'raid' },
	{ 'debuffs.priority', 'Blacklist,RaidDebuffs,CCDebuffs,Dispellable,Whitelist', 'party raid40' },
	{ 'debuffs.priority', 'Blacklist,RaidDebuffs,Dispellable,Whitelist', 'pet' },
	{ 'debuffs.priority', 'Blacklist,blockNoDuration,Personal,CCDebuffs,Whitelist', 'arena' },
	{ 'debuffs.spacing', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.stackAuras', false, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.tooltipAnchorX', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'debuffs.tooltipAnchorY', 0, 'arena assist boss focus focustarget party pet pettarget player raid raid40 raidpet tank target targettarget targettargettarget' },
	{ 'disableTargetGlow', false, 'pettarget targettargettarget' },
	{ 'groupBy', 'GROUP', 'party' },
	{ 'groupBy', 'PETNAME', 'raidpet' },
	{ 'growthY', 'DOWN', 'assist tank' },
	{ 'healPrediction.enable', false, 'focustarget pettarget' },
	{ 'healPrediction.enable', true, 'raidpet' },
	{ 'health.text_format', '[healthcolor][health:current-percent]', 'party player target' },
	{ 'health.text_format', '[healthcolor][health:current]', 'arena boss' },
	{ 'health.text_format', '[healthcolor][health:deficit]', 'raid raid40 raidpet' },
	{ 'health.xOffset', 0, 'raid raid40 raidpet' },
	{ 'name.position', 'TOP', 'raidpet' },
	{ 'name.text_format', '[namecolor][name:medium] [difficultycolor][smartlevel] [shortclassification]', 'target' },
	{ 'name.text_format', '[namecolor][name:medium] [difficultycolor][smartlevel]', 'party' },
	{ 'name.text_format', '[namecolor][name:medium]', 'arena assist boss focus focustarget pet pettarget tank targettarget targettargettarget' },
	{ 'name.text_format', '[namecolor][name:short]', 'raid raid40 raidpet' },
	{ 'name.yOffset', -2, 'raidpet' },
	{ 'numGroups', 2, 'raidpet' },
	{ 'petsGroup.anchorPoint', 'TOPLEFT', 'party' },
	{ 'petsGroup.height', 22, 'party' },
	{ 'petsGroup.name.text_format', '[namecolor][name:short]', 'party' },
	{ 'petsGroup.width', 100, 'party' },
	{ 'petsGroup.xOffset', -1, 'party' },
	{ 'portrait.overlayAlpha', 0.35, 'arena boss focus focustarget party pet pettarget player raid raid40 raidpet target targettarget targettargettarget' },
	{ 'portrait.width', 35, 'boss' },
	{ 'power.enable', false, 'focustarget pettarget' },
	{ 'power.height', 7, 'arena boss focus focustarget pet pettarget targettarget targettargettarget' },
	{ 'power.text_format', '[powercolor][power:current]', 'arena boss party player target' },
	{ 'rdebuffs.enable', false, 'party' },
	{ 'rdebuffs.font', 'Homespun', 'assist party raid raid40 raidpet tank' },
	{ 'rdebuffs.fontOutline', 'MONOCHROMEOUTLINE', 'assist party raid raid40 raidpet tank' },
	{ 'rdebuffs.onlyMatchSpellID', false, 'assist party raid raid40 raidpet tank' },
	{ 'rdebuffs.size', 22, 'raid40' },
	{ 'rdebuffs.yOffset', 2, 'raid raidpet' },
	{ 'roleIcon.enable', false, 'raid' },
	{ 'roleIcon.position', 'TOPRIGHT', 'party raid raid40' },
	{ 'roleIcon.xOffset', 0, 'party raid raid40' },
	{ 'roleIcon.yOffset', 0, 'party raid raid40' },
	{ 'targetsGroup.anchorPoint', 'TOPLEFT', 'party' },
	{ 'targetsGroup.height', 22, 'party' },
	{ 'targetsGroup.name.text_format', '[namecolor][name:medium]', 'assist tank' },
	{ 'targetsGroup.name.text_format', '[namecolor][name:short]', 'party' },
	{ 'targetsGroup.width', 100, 'party' },
	{ 'targetsGroup.xOffset', -1, 'party' },
	{ 'visibility', '[@raid6,exists][nogroup] hide;show', 'party' },
	{ 'visibility', '[group:raid] show; hide', 'raidpet' },
}

local function KeepValue(db, path, value)
	local key
	for part in gmatch(path, '[^%.]+') do
		if key then
			if db[key] == nil then db[key] = {} end

			db = db[key]

			if type(db) ~= 'table' then return end
		end

		key = tonumber(part) or part
	end

	if db[key] == nil then
		db[key] = value
	end
end

-- AUTO followed the anchor point, retail does not know it and breaks when such a profile gets imported
function E:ConvertAuraGrowth(db)
	local unitDB = db.unitframe and db.unitframe.units
	if not unitDB then return end

	for unit, defaults in pairs(P.unitframe.units) do
		for _, auraType in ipairs({ 'buffs', 'debuffs' }) do
			local auras = unitDB[unit] and unitDB[unit][auraType]
			if auras then
				local anchorPoint = auras.anchorPoint or defaults[auraType].anchorPoint
				if auras.growthX == 'AUTO' then
					auras.growthX = find(anchorPoint, 'LEFT') and 'RIGHT' or 'LEFT'
				end
				if auras.growthY == 'AUTO' then
					auras.growthY = find(anchorPoint, 'TOP') and 'UP' or 'DOWN'
				end
			end
		end
	end
end

function E:ConvertProfiles() -- all of them, any can be exported
	local fixBorders = ElvDB.RetailDefaults == 1
	for _, db in pairs(ElvDB.profiles or {}) do
		E:ConvertAuraGrowth(db)

		-- KeepOldDefaults wrote this too at first, thin borders did not matter here but retail got thick ones
		if fixBorders and db.unitframe and db.unitframe.thinBorders == false then
			db.unitframe.thinBorders = nil
		end
	end

	ElvDB.RetailDefaults = 2
end

function E:KeepOldDefaults()
	if not ElvDB then ElvDB = {} end
	if ElvDB.RetailDefaults then
		if ElvDB.RetailDefaults == true then ElvDB.RetailDefaults = 1 end
		return
	end

	ElvDB.RetailDefaults = 2

	local profiles = ElvDB.profiles
	if not profiles then return end

	for _, db in pairs(profiles) do
		for _, info in ipairs(general) do
			KeepValue(db, info[1], info[2])
		end

		for _, info in ipairs(units) do
			for unit in gmatch(info[3], '%S+') do
				KeepValue(db, 'unitframe.units.'..unit..'.'..info[1], info[2])
			end
		end
	end
end
