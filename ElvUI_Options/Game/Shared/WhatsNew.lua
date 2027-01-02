local E = unpack(ElvUI)

local gmatch = gmatch
local ipairs = ipairs
local pairs = pairs
local type = type

-- settings which are new since the last release, these get the icon the Whats New button is looking for
local whatsNew = {
	general = {
		'blizzardImprovements.queueStatus',
		'general.tagUpdateRate',
		'fonts.errortext',
		'fonts.mailbody',
		'fonts.objective',
		'fonts.pvpsubzone',
		'fonts.pvpzone',
		'fonts.questsmall',
		'fonts.questtext',
		'fonts.questtitle',
		'fonts.worldsubzone',
		'fonts.worldzone'
	},
	actionbar = {
		'general.castGroup.checkFocusCast',
		'general.castGroup.checkSelfCast',
		'general.colorGroup.colorSwipeNormal',
		'general.generalGroup.flashAnimation',
		'general.generalGroup.handleOverlay',
		'playerBars.bar7',
		'playerBars.bar8',
		'playerBars.bar9',
		'playerBars.bar10'
	},
	auras = {
		'debuffColors',
		'buffs.tooltip',
		'debuffs.tooltip'
	},
	bags = {
		'bagBar.justBackpack',
		'bagBar.showCount',
		'colorGroup.assignment',
		'colorGroup.general.showAssignedColor',
		'general.autoToggle',
		'general.spinnerGroup'
	},
	chat = {
		'alerts.alertChannels',
		'general.copyChatLines',
		'general.countCharacters',
		'general.lfgIcons',
		'general.timestampGroup.timeStampLocalTime',
		'general.voicechatGroup',
		'panels.hideChatToggles',
		'panels.panels.panelSnapping'
	},
	cooldown = {
		'actionbar.auraGroup',
		'aurabars',
		'auraindicator',
		'totemtracker'
	},
	databars = {
		'experience.questGroup',
		'experience.showLevel'
	},
	datatexts = {
		'customCurrency',
		'panels.newPanel',
		'settings',
		'settings.Gold.maxLimit',
		'settings.Guild.maxLimit',
		'settings.System.showTooltip'
	},
	maps = {
		'minimap.cluster',
		'minimap.icons.addons',
		'worldMap.generalGroup.smallerWorldMapScale'
	},
	nameplates = {
		'enemyNPCGroup.questIcon',
		'friendlyNPCGroup.questIcon',
		'colorsGroup.classification',
		'colorsGroup.RUNES',
		'colorsGroup.general.auraByDispels',
		'colorsGroup.general.auraByType',
		'colorsGroup.general.lowHealthColor',
		'colorsGroup.threat.offTankColor',
		'colorsGroup.threat.soloColor',
		'generalGroup.enviromentConditions',
		'generalGroup.threatGroup.beingTankedByPet',
		'generalGroup.threatGroup.useSoloColor'
	},
	tooltip = {
		'general.anchorToBags',
		'general.fadeOut',
		'general.gender',
		'general.inspectDataEnable',
		'general.itemQuality',
		'general.showElvUIUsers',
		'general.showMount'
	},
	unitframe = {
		'allColorsGroup.auras.auraByDispels',
		'allColorsGroup.auras.auraByType',
		'allColorsGroup.healthBreak',
		'allColorsGroup.healthGroup.invertHealth',
		'allColorsGroup.powerGroup.powerPrediction',
		'frameGlowGroup.focusGlow',
		'generalOptionsGroup.targetSound'
	}
}

for _, unit in ipairs({'friendlyPlayerGroup', 'enemyPlayerGroup', 'friendlyNPCGroup', 'enemyNPCGroup'}) do
	for _, option in ipairs({'portraitGroup', 'powerGroup', 'pvpindicator', 'titleGroup'}) do
		whatsNew.nameplates[#whatsNew.nameplates + 1] = unit..'.'..option
	end
end

-- this one is a checkbox of a list, the icon goes last to keep the list sorted
local skins = E.Options.args.skins.args.general.values
skins.parchmentRemoverEnable = skins.parchmentRemoverEnable..' '..E.NewSign

for section, options in pairs(whatsNew) do
	for _, path in ipairs(options) do
		local option = E.Options.args[section]
		for key in gmatch(path, '[^%.]+') do
			option = option and option.args and option.args[key]
		end

		if option and type(option.name) == 'string' then
			option.name = E.NewSign..option.name
		end
	end
end
