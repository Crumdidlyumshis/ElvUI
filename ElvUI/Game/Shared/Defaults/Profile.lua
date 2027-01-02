local E, L, V, P, G = unpack(ElvUI)

local CopyTable = CopyTable -- Our function doesn't exist yet.
local next = next

P.gridSize = 64
P.gridLineWidth = 1
P.layoutSetting = "tank"
P.hideTutorial = true
P.dbConverted = nil -- use this to let DBConversions run once per profile

--Core
P.general = {
	messageRedirect = _G.DEFAULT_CHAT_FRAME:GetName(),
	smoothingAmount = 0.33, -- AMOUNT should match in general/smoothie file
	stickyFrames = true,
	loginmessage = true,
	interruptAnnounce = 'NONE',
	autoRepair = 'NONE',
	autoTrackReputation = false,
	autoAcceptInvite = false,
	hideErrorFrame = true,
	hideZoneText = false,
	enhancedPvpMessages = true,
	objectiveFrameHeight = 480,
	objectiveFrameAutoHide = true,
	vehicleSeatIndicatorSize = 128,
	resurrectSound = false,
	questRewardMostValueIcon = true,
	questXPPercent = true,
	durabilityScale = 0.6,
	gameMenuScale = 1,
	lockCameraDistanceMax = true,
	cameraDistanceMax = 50,
	afk = true,
	afkAnimation = 'dance',
	afkChat = true,
	afkSpin = true,
	cropIcon = 2,
	objectiveTracker = true,
	numberPrefixStyle = 'ENGLISH',
	tagUpdateRate = 0.2, -- eventTimerThreshold
	decimalLength = 1,
	fontSize = 12,
	font = 'PT Sans Narrow',
	fontStyle = 'OUTLINE',
	topPanel = false,
	bottomPanel = true,
	bottomPanelSettings = {
		transparent = true,
		height = 22,
		width = 0
	},
	topPanelSettings = {
		transparent = true,
		height = 22,
		width = 0
	},
	raidUtility = {
		showTooltip = true
	},
	fonts = {
		cooldown = { enable = true, font = 'Expressway', size = 20, outline = 'SHADOWOUTLINE' },
		errortext = { enable = true, font = 'Expressway', size = 18, outline = 'SHADOW' },
		worldzone = { enable = false, font = 'Expressway', size = 26, outline = 'OUTLINE' },
		worldsubzone = { enable = false, font = 'Expressway', size = 24, outline = 'OUTLINE' },
		pvpzone = { enable = false, font = 'Expressway', size = 26, outline = 'OUTLINE' },
		pvpsubzone = { enable = false, font = 'Expressway', size = 24, outline = 'OUTLINE' },
		objective = { enable = false, font = 'Expressway', size = 14, outline = 'SHADOW' },
		mailbody = { enable = false, font = 'Expressway', size = 14, outline = 'SHADOW' },
		questtitle = { enable = false, font = 'Expressway', size = 18, outline = 'NONE' },
		questtext = { enable = false, font = 'Expressway', size = 14, outline = 'NONE' },
		questsmall = { enable = false, font = 'Expressway', size = 13, outline = 'NONE' },
	},
	classColors = {
		HUNTER = { b = 0.44, g = 0.82, r = 0.66 },
		WARRIOR = { b = 0.42, g = 0.60, r = 0.77 },
		ROGUE = { b = 0.40, g = 0.95, r = 1 },
		MAGE = { b = 0.92, g = 0.78, r = 0.24 },
		PRIEST = { b = 1, g = 1, r = 1 },
		SHAMAN = { b = 0.86, g = 0.43, r = 0 },
		WARLOCK = { b = 0.93, g = 0.53, r = 0.52 },
		DEATHKNIGHT = { b = 0.22, g = 0.11, r = 0.76 },
		DRUID = { b = 0.03, g = 0.48, r = 1 },
		PALADIN = { b = 0.72, g = 0.54, r = 0.95 }
	},
	debuffColors = { -- handle colors of LibDispel
		none = { r = 0.8, g = 0, b = 0 },
		Magic = { r = 0.2, g = 0.6, b = 1 },
		Curse = { r = 0.6, g = 0, b = 1 },
		Disease = { r = 0.6, g = 0.4, b = 0 },
		Poison = { r = 0, g = 0.6, b = 0 },

		-- These dont exist in Blizzards color table
		EnemyNPC = { r = 0.9, g = 0.1, b = 0.1 },
		BadDispel = { r = 0.05, g = 0.85, b = 0.94 },
		Bleed = { r = 1, g = 0.2, b = 0.6 },
		Stealable = { r = 0.93, g = 0.91, b = 0.55 },
	},
	bordercolor = { r = 0, g = 0, b = 0 }, -- updated in E.Initialize
	backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
	backdropfadecolor = { r = .06, g = .06, b = .06, a = 0.8 },
	valuecolor = { r = 0.09, g = 0.52, b = 0.82 },
	itemLevel = {
		displayCharacterInfo = true,
		displayInspectInfo = true,
		enchantAbbrev = true,
		showItemLevel = true,
		showEnchants = true,
		showGems = true,
		showOnItem = true,
		itemLevelRarity = true,
		itemLevelFont = 'PT Sans Narrow',
		itemLevelFontSize = 12,
		itemLevelFontOutline = 'OUTLINE',
		totalLevelFont = 'PT Sans Narrow',
		totalLevelFontSize = 18,
		totalLevelFontOutline = 'OUTLINE',
		textPosition = 'BOTTOM',
		textOffsetX = 0,
		textOffsetY = 2,
	},
	customGlow = {
		style = 'Pixel Glow',
		color = { r = 0.95, g = 0.95, b = 0, a = 0.9 },
		startAnimation = true,
		useColor = false,
		duration = 1,
		speed = 0.3,
		lines = 8,
		size = 1,
	},
	minimap = {
		size = 175,
		scale = 1,
		circle = false,
		rotate = false,
		clusterDisable = true,
		clusterBackdrop = true,
		locationText = "MOUSEOVER",
		locationFontSize = 14,
		locationFontOutline = "OUTLINE",
		locationFont = "Expressway",
		timeFontSize = 14,
		timeFontOutline = "OUTLINE",
		timeFont = "Expressway",
		resetZoom = {
			enable = false,
			time = 3,
		},
		icons = {
			addons = {
				enable = true,
			},
			tracking = {
				scale = 0.65,
				position = "BOTTOMLEFT",
				xOffset = 3,
				yOffset = 3,
			},
			calendar = {
				scale = 1,
				position = "TOPRIGHT",
				xOffset = 0,
				yOffset = 0,
				hide = true,
			},
			mail = {
				scale = 1,
				texture = "Mail3",
				position = "TOPRIGHT",
				xOffset = 3,
				yOffset = 4,
			},
			lfgEye = {
				scale = 1,
				position = "BOTTOMRIGHT",
				xOffset = 3,
				yOffset = -3
			},
			battlefield = {
				scale = 1.1,
				position = "BOTTOMRIGHT",
				xOffset = 4,
				yOffset = -4,
			},
			difficulty = {
				scale = 1,
				position = "TOPLEFT",
				xOffset = 0,
				yOffset = 0,
			}
		}
	},
	lootRoll = {
		width = 325,
		height = 30,
		spacing = 4,
		maxBars = 5,
		buttonSize = 20,
		leftButtons = false,
		qualityName = false,
		qualityItemLevel = false,
		qualityStatusBar = true,
		qualityStatusBarBackdrop = true,
		statusBarColor = { r = 0, g = .4, b = 1 },
		statusBarTexture = 'ElvUI Norm',
		style = 'halfbar',
		nameFont = 'Expressway',
		nameFontSize = 12,
		nameFontOutline = 'OUTLINE',
	},
	totems = { -- totem tracker
		growthDirection = "VERTICAL",
		sortDirection = "DESCENDING",
		size = 40,
		height = 40,
		spacing = 4,
		keepSizeRatio = true,
	},
	queueStatus = {
		enable = true,
		scale = 0.5,
		position = 'BOTTOMRIGHT',
		xOffset = -2,
		yOffset = 2,
		font = 'Expressway',
		fontSize = 11,
		fontOutline = 'OUTLINE',
		frameStrata = 'MEDIUM',
		frameLevel = 20
	},
	guildBank = {
		itemQuality = true,
		itemLevel = true,
		itemLevelThreshold = 1,
		itemLevelFont = 'Homespun',
		itemLevelFontSize = 10,
		itemLevelFontOutline = 'MONOCHROMEOUTLINE',
		itemLevelCustomColorEnable = false,
		itemLevelCustomColor = { r = 1, g = 1, b = 1 },
		itemLevelPosition = 'BOTTOMRIGHT',
		itemLevelxOffset = 0,
		itemLevelyOffset = 2,
		countFont = 'Homespun',
		countFontSize = 10,
		countFontOutline = 'MONOCHROMEOUTLINE',
		countFontColor = { r = 1, g = 1, b = 1 },
		countPosition = 'BOTTOMRIGHT',
		countxOffset = 0,
		countyOffset = 2,
	}
}

--DataBars
P.databars = {
	transparent = true,
	statusbar = "ElvUI Norm",
	customTexture = false,
	colors = {
		reputationAlpha = 1,
		useCustomFactionColors = false,
		petExperience = { r = 1, g = 1, b = .41, a = .8 },
		experience = { r = 0, g = .4, b = 1, a = .8 },
		rested = { r = 1, g = 0, b = 1, a = .4 },
		quest = { r = 0, g = 1, b = 0, a = .4 },
		factionColors = {
			{ r = .8, g = .3, b = .22 },	-- 1
			{ r = .8, g = .3, b = .22 },	-- 2
			{ r = .75, g = .27, b = 0 },	-- 3
			{ r = .9, g = .7, b = 0 },		-- 4
			{ r = 0, g = .6, b = .1 },		-- 5
			{ r = 0, g = .6, b = .1 },		-- 6
			{ r = 0, g = .6, b = .1 },		-- 7
			{ r = 0, g = .6, b = .1 },		-- 8
		}
	}
}

for _, databar in next, {"experience", "reputation", "threat", "petExperience"} do
	P.databars[databar] = {
		enable = true,
		width = 222,
		height = 10,
		textFormat = "NONE",
		fontSize = 11,
		font = "PT Sans Narrow",
		fontOutline = "SHADOW",
		xOffset = 0,
		yOffset = 0,
		displayText = true,
		anchorPoint = "CENTER",
		mouseover = false,
		clickThrough = false,
		hideInCombat = false,
		orientation = "AUTOMATIC",
		reverseFill = false,
		reverseFill = false,
		showBubbles = false,
		frameStrata = "LOW",
		frameLevel = 1
	}
end

P.databars.threat.hideInCombat = nil -- always on in code
P.databars.threat.tankStatus = true
P.databars.threat.smoothbars = true

P.databars.experience.hideAtMaxLevel = true
P.databars.experience.showLevel = false
P.databars.experience.width = 348
P.databars.experience.fontSize = 12
P.databars.experience.showQuestXP = true
P.databars.experience.questTrackedOnly = false
P.databars.experience.questCompletedOnly = false
P.databars.experience.questCurrentZoneOnly = false

P.databars.reputation.enable = false
P.databars.reputation.hideBelowMaxLevel = false

P.databars.petExperience.hideAtMaxLevel = true
P.databars.petExperience.width = 222

--Bags
P.bags = {
	sortInverted = true,
	bagSize = 34,
	bagButtonSpacing = 1,
	bankButtonSpacing = 1,
	bankSize = 34,
	bagWidth = 600,
	bankWidth = 800,
	currencyFormat = 'ICON_TEXT_ABBR',
	moneyFormat = 'SMART',
	moneyCoins = true,
	questIcon = true,
	junkIcon = false,
	junkDesaturate = false,
	newItemGlow = true,
	ignoredItems = {},
	itemLevel = true,
	itemLevelThreshold = 1,
	itemLevelFont = 'Homespun',
	itemLevelFontSize = 10,
	itemLevelFontOutline = 'MONOCHROMEOUTLINE',
	itemLevelCustomColorEnable = false,
	itemLevelCustomColor = { r = 1, g = 1, b = 1, a = 1 },
	itemLevelPosition = 'BOTTOMRIGHT',
	itemLevelxOffset = 0,
	itemLevelyOffset = 2,
	itemInfo = true,
	itemInfoFont = 'Homespun',
	itemInfoFontSize = 10,
	itemInfoFontOutline = 'MONOCHROMEOUTLINE',
	itemInfoColor = { r = 0, g = 0.75, b = 0.98, a = 1 },
	countFont = 'Homespun',
	countFontSize = 10,
	countFontOutline = 'MONOCHROMEOUTLINE',
	countFontColor = { r = 1, g = 1, b = 1, a = 1 },
	countPosition = 'BOTTOMRIGHT',
	countxOffset = 0,
	countyOffset = 2,
	reverseSlots = false,
	clearSearchOnClose = false,
	disableBagSort = false,
	disableBankSort = false,
	showAssignedColor = true,
	strata = 'HIGH',
	qualityColors = true,
	specialtyColors = true,
	showBindType = false,
	transparent = false,
	showAssignedIcon = true,
	colors = {
		profession = {
			ammoPouch		= { r = 1.00, g = 0.69, b = 0.41, a = 1 },
			enchanting		= { r = 0.72, g = 0.22, b = 0.74, a = 1 },
			engineering		= { r = 0.91, g = 0.46, b = 0.18, a = 1 },
			gems			= { r = 0.03, g = 0.65, b = 0.75, a = 1 },
			herbs			= { r = 0.28, g = 0.74, b = 0.07, a = 1 },
			inscription		= { r = 0.32, g = 0.34, b = 0.98, a = 1 },
			keyring			= { r = 0.67, g = 0.87, b = 0.37, a = 1 },
			leatherworking	= { r = 0.74, g = 0.55, b = 0.20, a = 1 },
			mining			= { r = 0.54, g = 0.40, b = 0.04, a = 1 },
			quiver			= { r = 1.00, g = 0.69, b = 0.41, a = 1 },
			soulBag			= { r = 1.00, g = 0.69, b = 0.41, a = 1 },
		},
		assignment = {
			equipment		= { r = 0.00, g = 0.50, b = 0.47, a = 1 },
			consumables		= { r = 0.45, g = 0.74, b = 0.52, a = 1 },
			tradegoods		= { r = 0.74, g = 0.23, b = 0.49, a = 1 },
			quest			= { r = 0.60, g = 0.20, b = 0.20, a = 1 },
			junk			= { r = 0.26, g = 0.26, b = 0.26, a = 1 },
		},
		items = {
			questStarter	= { r = 1.00, g = 0.96, b = 0.41, a = 1 },
			questItem		= { r = 0.90, g = 0.30, b = 0.30, a = 1 },
		}
	},
	vendorGrays = {
		enable = false,
		interval = 0.2,
		details = false,
		progressBar = true,
	},
	splitContainer = {
		bagSpacing = 5,
		bankSpacing = 5,
		player = false,
		bank = false,
		alwaysProfessionBags = false,
		alwaysProfessionBank = false,
	},
	shownBags = {},
	autoToggle = {
		enable = true,
		bank = true,
		mail = true,
		vendor = true,
		auctionHouse = true,
		professions = false,
		guildBank = false,
		trade = false,
	},
	spinner = {
		enable = true,
		size = 48,
		color = { r = 1, g = 0.82, b = 0, a = 1 }
	},
	bagBar = {
		growthDirection = 'VERTICAL',
		sortDirection = 'ASCENDING',
		size = 30,
		spacing = 4,
		backdropSpacing = 4,
		showBackdrop = false,
		mouseover = false,
		showCount = true,
		justBackpack = false,
		visibility = 'show',
		font = 'PT Sans Narrow',
		fontOutline = 'OUTLINE',
		fontSize = 12,
	}
}

for i = -3, 12 do
	local name = "bag"..i
	P.bags.shownBags[name] = true

	if i >= 1 then
		P.bags.splitContainer[name] = false
	end
end

--NamePlate
P.nameplates = {
	statusbar = "ElvUI Norm",
	clickThrough = {
		friendly = false,
		enemy = false,
	},
	clickSize = {
		friendlyWidth = 150,
		friendlyHeight = 30,
		enemyWidth = 150,
		enemyHeight = 30,
	},
	font = "PT Sans Narrow",
	fontSize = 11,
	fontOutline = "OUTLINE",

	useTargetScale = true,
	targetScale = 1.15,
	nonTargetTransparency = 0.40,

	motionType = "OVERLAP",

	lowHealthThreshold = 0.4,

	showFriendlyCombat = "DISABLED",
	showEnemyCombat = "DISABLED",

	nameColoredGlow = false,
	highlight = true,

	cutaway = {
		health = {
			enabled = false,
			fadeOutTime = 0.6,
			forceBlankTexture = true,
			lengthBeforeFade = 0.3
		},
		power = {
			enabled = false,
			fadeOutTime = 0.6,
			forceBlankTexture = true,
			lengthBeforeFade = 0.3
		}
	},

	alwaysShowTargetHealth = true,

	colors = {
		auraByDispels = true,
		auraByType = true,
		preferGlowColor = true,
		glowColor = {r = 1, g = 1, b = 1, a = 1},
		lowHealthColor = {r = 1, g = 1, b = 0.3, a = 1},
		lowHealthHalf = {r = 1, g = 0.3, b = 0.3, a = 1},
		tapped = {r = 0.6, g = 0.6, b = 0.6, a = 1},
		castColor = {r = 0.4, g = 0.4, b = 0.4, a = 0.9},
		castNoInterruptColor = {r = 0.78, g = 0.25, b = 0.25, a = 0.9},
		castInterruptedColor = {r = 0.20, g = 0.20, b = 0.20, a = 0.9},
		castbarDesaturate = true,
		chargingRunes = true,
		healPrediction = {
			personal = {r = 0, g = 1, b = 0.5, a = 0.5},
			others = {r = 0, g = 1, b = 0, a = 0.5},
		},
		classification = {
			worldboss = {r = 0.81, g = 0.69, b = 0, a = 1},
			rareelite = {r = 0, g = 0.74, b = 0.61, a = 1},
			rare = {r = 0.27, g = 0.72, b = 0, a = 1},
			eliteBoss = {r = 0.85, g = 0.25, b = 0.65, a = 1},
			eliteMini = {r = 0.47, g = 0.25, b = 0.76, a = 1},
			caster = {r = 0, g = 0.50, b = 0.78, a = 1},
		},
		reactions = {
			friendlyPlayer = {r = 0.31, g = 0.45, b = 0.63},
			good = {r = 0, g = 0.60, b = 0.10},
			neutral = {r = 0.90, g = 0.70, b = 0},
			bad = {r = 0.80, g = 0.30, b = 0.21},
		},
		threat = {
			goodColor = {r = 0.2, g = 0.86, b = 0.2},
			badColor = {r = 1, g = 0.2, b = 0.2},
			goodTransition = {r = 1, g = 0.86, b = 0.2},
			badTransition = {r = 1, g = 0.6, b = 0.2},
			offTankColor = {r = 0.8, g = 0.2, b = 0.8},
			offTankColorGoodTransition = {r = 0.2, g = 0.4, b = 0.8},
			offTankColorBadTransition = {r = 0.4, g = 0.2, b = 0.8},
			soloColor = {r = 0.2, g = 0.86, b = 0.6},
		},
		power = {
			ENERGY = {r = 1, g = 0.96, b = 0.41, a = 1},
			FOCUS = {r = 1, g = 0.50, b = 0.25, a = 1},
			MANA = {r = 0.31, g = 0.45, b = 0.63, a = 1},
			RAGE = {r = 0.78, g = 0.25, b = 0.25, a = 1},
			RUNIC_POWER = {r = 0, g = 0.82, b = 1, a = 1},
		},
		classResources = {
			comboPoints = {
				[1] = {r = 0.75, g = 0.31, b = 0.31, a = 1},
				[2] = {r = 0.78, g = 0.56, b = 0.31, a = 1},
				[3] = {r = 0.81, g = 0.81, b = 0.31, a = 1},
				[4] = {r = 0.56, g = 0.78, b = 0.31, a = 1},
				[5] = {r = 0.43, g = 0.76, b = 0.31, a = 1}
			},
			DEATHKNIGHT = {
				[1] = {r = 1, g = 0.25, b = 0.25, a = 1},
				[2] = {r = 0.25, g = 1, b = 0.25, a = 1},
				[3] = {r = 0.25, g = 1, b = 1, a = 1},
				[4] = {r = 0.8, g = 0.4, b = 1, a = 1}
			}
		}
	},
	cooldown = {
		override = true,
		reverse = false,
		threshold = 3,
		expiringColor = {r = 1, g = 0, b = 0},
		secondsColor = {r = 1, g = 1, b = 1},
		minutesColor = {r = 1, g = 1, b = 1},
		hoursColor = {r = 1, g = 1, b = 1},
		daysColor = {r = 1, g = 1, b = 1},
		expireIndicator = {r = 1, g = 1, b = 1},
		secondsIndicator = {r = 1, g = 1, b = 1},
		minutesIndicator = {r = 1, g = 1, b = 1},
		hoursIndicator = {r = 1, g = 1, b = 1},
		daysIndicator = {r = 1, g = 1, b = 1},
		hhmmColorIndicator = {r = 1, g = 1, b = 1},
		mmssColorIndicator = {r = 1, g = 1, b = 1},

		checkSeconds = false,
		targetAuraDuration = 3600,
		modRateColor = { r = 0.6, g = 1, b = 0.4 },
		hhmmColor = {r = 0.43, g = 0.43, b = 0.43},
		mmssColor = {r = 0.56, g = 0.56, b = 0.56},
		hhmmThreshold = -1,
		mmssThreshold = -1,

		fonts = {
			enable = false,
			font = "PT Sans Narrow",
			fontOutline = "OUTLINE",
			fontSize = 18
		}
	},
	fadeIn = true,
	threat = {
		enable = true,
		beingTankedByPet = true,
		beingTankedByTank = true,
		goodScale = 1,
		badScale = 1,
		indicator = false,
		useSoloColor = false,
		useThreatClassification = true,
		useThreatColor = true
	},
	filters = {
		ElvUI_Boss = {triggers = {enable = false}},
		ElvUI_Target = {triggers = {enable = false}},
		ElvUI_NonTarget = {triggers = {enable = true}},
		ElvUI_Totem = {triggers = {enable = true}}
	},
	visibility = {
		showAll = true,
		showOnlyNames = false,
		enemy = {
			guardians = false,
			minions = false,
			minus = true,
			pets = false,
			totems = false,
		},
		friendly = {
			guardians = false,
			minions = false,
			npcs = true,
			pets = false,
			totems = false,
		},
	},
	enviromentConditions = {
		enemyEnabled = false,
		enemy = {
			party = true,
			raid = true,
			arena = true,
			pvp = true,
			resting = true,
			world = true,
		},
		friendlyEnabled = false,
		friendly = {
			party = false,
			raid = false,
			arena = true,
			pvp = false,
			resting = true,
			world = true,
		},
		stackingEnabled = false,
		stackingNameplates = {
			party = true,
			raid = true,
			arena = true,
			pvp = true,
			resting = false,
			world = true,
		},
	},
	units = {
		TARGET = {
			enable = true,
			glowStyle = "style2",
			arrow = "Arrow9",
			arrowScale = 0.8,
			arrowSpacing = 3,
			classpower = {
				enable = false,
				classColor = false,
				width = 150,
				height = 7,
				xOffset = 0,
				yOffset = 30
			},
		},
		FRIENDLY_PLAYER = {
			markHealers = true,
			health = {
				smoothbars = false,
				enable = true,
				height = 10,
				glowStyle = "TARGET_THREAT",
				text = {
					enable = true,
					format = "[health:percent]",
					position = "CENTER",
					parent = "Nameplate",
					xOffset = 0,
					yOffset = 0,
					font = "PT Sans Narrow",
					fontOutline = "OUTLINE",
					fontSize = 11,
				},
				useClassColor = true,
			},
			name = {
				enable = true,
				useClassColor = true,
				format = "[classcolor][name]",
				position = "TOPLEFT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			level = {
				enable = true,
				format = "[difficultycolor][level]",
				position = "TOPRIGHT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			castbar = {
				smoothbars = false,
				sourceInterrupt = true,
				sourceInterruptClassColor = true,
				textXOffset = 0,
				textYOffset = 0,
				timeXOffset = 0,
				timeYOffset = 0,
				enable = true,
				width = 150,
				height = 8,
				nameLength = 0,
				displayTarget = false,
				displayTargetClass = true,
				targetStyle = "APPEND",
				targetAnchorPoint = "CENTER",
				targetJustifyH = "LEFT",
				targetXOffset = 0,
				targetYOffset = 0,
				targetFont = "PT Sans Narrow",
				targetFontOutline = "OUTLINE",
				targetFontSize = 11,
				hideSpellName = false,
				hideTime = false,
				textPosition = "BELOW",
				castTimeFormat = "CURRENT",
				channelTimeFormat = "CURRENT",
				timeToHold = 0,
				iconPosition = "RIGHT",
				iconSize = 30,
				iconOffsetX = 0,
				iconOffsetY = 0,
				showIcon = true,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = -10,
				font = "PT Sans Narrow",
				fontSize = 11,
				fontOutline = "OUTLINE"
			},
			buffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				growthX = "RIGHT",
				growthY = "UP",
				spacing = 1,
				yOffset = 5,
				xOffset = 0,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Whitelist,blockNoDuration,Personal,TurtleBuffs", --NamePlate FriendlyPlayer Buffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			debuffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 35,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				growthX = "LEFT",
				growthY = "UP",
				onlyShowPlayer = false,
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable", --NamePlate FriendlyPlayer Debuffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			raidTargetIndicator = {
				enable = true,
				size = 24,
				position = "LEFT",
				xOffset = -4,
				yOffset = 0
			}
		},
		ENEMY_PLAYER = {
			markHealers = true,
			health = {
				smoothbars = false,
				enable = true,
				height = 10,
				glowStyle = "TARGET_THREAT",
				text = {
					enable = true,
					format = "[health:percent]",
					position = "CENTER",
					parent = "Nameplate",
					xOffset = 0,
					yOffset = 0,
					font = "PT Sans Narrow",
					fontOutline = "OUTLINE",
					fontSize = 11
				},
				useClassColor = true
			},
			name = {
				enable = true,
				useClassColor = true,
				format = "[classcolor][name:abbrev:long]",
				position = "TOPLEFT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			level = {
				enable = true,
				format = "[difficultycolor][level]",
				position = "TOPRIGHT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			castbar = {
				smoothbars = false,
				sourceInterrupt = true,
				sourceInterruptClassColor = true,
				textXOffset = 0,
				textYOffset = 0,
				timeXOffset = 0,
				timeYOffset = 0,
				enable = true,
				width = 150,
				height = 8,
				nameLength = 0,
				displayTarget = false,
				displayTargetClass = true,
				targetStyle = "APPEND",
				targetAnchorPoint = "CENTER",
				targetJustifyH = "LEFT",
				targetXOffset = 0,
				targetYOffset = 0,
				targetFont = "PT Sans Narrow",
				targetFontOutline = "OUTLINE",
				targetFontSize = 11,
				hideSpellName = false,
				hideTime = false,
				textPosition = "BELOW",
				castTimeFormat = "CURRENT",
				channelTimeFormat = "CURRENT",
				timeToHold = 0,
				iconPosition = "RIGHT",
				iconSize = 30,
				iconOffsetX = 0,
				iconOffsetY = 0,
				showIcon = true,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = -10,
				font = "PT Sans Narrow",
				fontSize = 11,
				fontOutline = "OUTLINE"
			},
			buffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 5,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				growthX = "RIGHT",
				growthY = "UP",
				onlyShowPlayer = false,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				spacing = 1,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Whitelist,Dispellable,TurtleBuffs", --NamePlate EnemyPlayer Buffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			debuffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 35,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				growthX = "LEFT",
				growthY = "UP",
				onlyShowPlayer = false,
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,blockNoDuration,Personal", --NamePlate EnemyPlayer Debuffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			raidTargetIndicator = {
				enable = true,
				size = 24,
				position = "LEFT",
				xOffset = -4,
				yOffset = 0
			},
		},
		FRIENDLY_NPC = {
			health = {
				smoothbars = false,
				enable = true,
				height = 10,
				glowStyle = "TARGET_THREAT",
				text = {
					enable = true,
					format = "[health:percent]",
					position = "CENTER",
					parent = "Nameplate",
					xOffset = 0,
					yOffset = 0,
					font = "PT Sans Narrow",
					fontOutline = "OUTLINE",
					fontSize = 11
				}
			},
			name = {
				enable = true,
				format = "[reactioncolor][name]",
				position = "TOPLEFT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			level = {
				enable = true,
				format = "[difficultycolor][level][shortclassification]",
				position = "TOPRIGHT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			castbar = {
				smoothbars = false,
				sourceInterrupt = true,
				sourceInterruptClassColor = true,
				textXOffset = 0,
				textYOffset = 0,
				timeXOffset = 0,
				timeYOffset = 0,
				enable = true,
				width = 150,
				height = 8,
				nameLength = 0,
				displayTarget = false,
				displayTargetClass = true,
				targetStyle = "APPEND",
				targetAnchorPoint = "CENTER",
				targetJustifyH = "LEFT",
				targetXOffset = 0,
				targetYOffset = 0,
				targetFont = "PT Sans Narrow",
				targetFontOutline = "OUTLINE",
				targetFontSize = 11,
				hideSpellName = false,
				hideTime = false,
				textPosition = "BELOW",
				castTimeFormat = "CURRENT",
				channelTimeFormat = "CURRENT",
				timeToHold = 0,
				iconPosition = "RIGHT",
				iconSize = 30,
				iconOffsetX = 0,
				iconOffsetY = 0,
				showIcon = true,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = -10,
				font = "PT Sans Narrow",
				fontSize = 11,
				fontOutline = "OUTLINE"
			},
			buffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 5,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				growthX = "RIGHT",
				growthY = "UP",
				onlyShowPlayer = false,
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Whitelist,blockNoDuration,Personal", --NamePlate FriendlyNPC Buffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			debuffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 35,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				growthX = "LEFT",
				growthY = "UP",
				onlyShowPlayer = false,
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,blockNoDuration,CCDebuffs", --NamePlate FriendlyNPC Debuffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			eliteIcon = {
				enable = false,
				size = 20,
				position = "RIGHT",
				xOffset = 15,
				yOffset = 0
			},
			raidTargetIndicator = {
				enable = true,
				size = 24,
				position = "LEFT",
				xOffset = -4,
				yOffset = 0
			},
			iconFrame = {
				enable = false,
				size = 24,
				parent = "Nameplate",
				position = "CENTER",
				xOffset = 0,
				yOffset = 42
			}
		},
		ENEMY_NPC = {
			health = {
				smoothbars = false,
				enable = true,
				height = 10,
				glowStyle = "TARGET_THREAT",
				text = {
					enable = true,
					format = "[health:percent]",
					position = "CENTER",
					parent = "Nameplate",
					xOffset = 0,
					yOffset = 0,
					font = "PT Sans Narrow",
					fontOutline = "OUTLINE",
					fontSize = 11
				}
			},
			name = {
				enable = true,
				format = "[reactioncolor][name]",
				position = "TOPLEFT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			level = {
				enable = true,
				format = "[difficultycolor][level][shortclassification]",
				position = "TOPRIGHT",
				parent = "Nameplate",
				xOffset = 0,
				yOffset = -7,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 11
			},
			castbar = {
				smoothbars = false,
				sourceInterrupt = true,
				sourceInterruptClassColor = true,
				textXOffset = 0,
				textYOffset = 0,
				timeXOffset = 0,
				timeYOffset = 0,
				enable = true,
				width = 150,
				height = 8,
				nameLength = 0,
				displayTarget = false,
				displayTargetClass = true,
				targetStyle = "APPEND",
				targetAnchorPoint = "CENTER",
				targetJustifyH = "LEFT",
				targetXOffset = 0,
				targetYOffset = 0,
				targetFont = "PT Sans Narrow",
				targetFontOutline = "OUTLINE",
				targetFontSize = 11,
				hideSpellName = false,
				hideTime = false,
				textPosition = "BELOW",
				castTimeFormat = "CURRENT",
				channelTimeFormat = "CURRENT",
				timeToHold = 0,
				iconPosition = "RIGHT",
				iconSize = 30,
				iconOffsetX = 0,
				iconOffsetY = 0,
				showIcon = true,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = -10,
				font = "PT Sans Narrow",
				fontSize = 11,
				fontOutline = "OUTLINE"
			},
			buffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 5,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				growthX = "RIGHT",
				growthY = "UP",
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Whitelist,Dispellable,blockNoDuration,RaidBuffsElvUI", --NamePlate EnemyNPC Buffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			debuffs = {
				enable = true,
				numAuras = 5,
				size = 27,
				keepSizeRatio = true,
				height = 23,
				numRows = 1,
				yOffset = 35,
				xOffset = 0,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				growthX = "LEFT",
				growthY = "UP",
				spacing = 1,
				cooldownOrientation = "VERTICAL",
				reverseCooldown = false,
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 9,
				countPosition = "BOTTOMRIGHT",
				countXOffset = 0,
				countYOffset = 2,
				durationFont = "PT Sans Narrow",
				durationFontOutline = "OUTLINE",
				durationFontSize = 11,
				durationPosition = "CENTER",
				durationXOffset = 0,
				durationYOffset = 0,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,blockNoDuration,Personal", --NamePlate EnemyNPC Debuffs
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				desaturate = true,
				stackAuras = true
			},
			eliteIcon = {
				enable = false,
				size = 20,
				position = "RIGHT",
				xOffset = 15,
				yOffset = 0
			},
			raidTargetIndicator = {
				enable = true,
				size = 24,
				position = "LEFT",
				xOffset = -4,
				yOffset = 0
			},
			iconFrame = {
				enable = false,
				size = 24,
				parent = "Nameplate",
				position = "CENTER",
				xOffset = 0,
				yOffset = 42
			}
		}
	}
}

for unit, titleFormat in next, {FRIENDLY_PLAYER = "[guild:brackets]", ENEMY_PLAYER = "[guild:brackets]", FRIENDLY_NPC = "[npctitle]", ENEMY_NPC = "[npctitle]"} do
	P.nameplates.units[unit].enable = true
	P.nameplates.units[unit].health.width = 150
	P.nameplates.units[unit].health.healPrediction = true
	P.nameplates.units[unit].health.useClassificationColor = false
	P.nameplates.units[unit].health.useClassificationColorInInstance = false
	P.nameplates.units[unit].nameOnly = unit == "FRIENDLY_NPC"
	P.nameplates.units[unit].smartAuraPosition = 'DISABLED'
	P.nameplates.units[unit].power = {
		enable = false,
		smoothbars = false,
		useClassColor = false,
		hideWhenEmpty = false,
		width = 150,
		height = 8,
		xOffset = 0,
		yOffset = -10,
		anchorPoint = "CENTER",
		text = {
			enable = false,
			format = "[power:percent]",
			position = "CENTER",
			parent = "Nameplate",
			xOffset = 0,
			yOffset = -10,
			font = "PT Sans Narrow",
			fontOutline = "OUTLINE",
			fontSize = 11
		}
	}
	P.nameplates.units[unit].portrait = {
		enable = false,
		classicon = true,
		keepSizeRatio = true,
		position = "RIGHT",
		height = 28,
		width = 28,
		xOffset = 3,
		yOffset = -5
	}
	P.nameplates.units[unit].pvpindicator = {
		enable = false,
		position = "RIGHT",
		size = 36,
		xOffset = 0,
		yOffset = 0
	}
	if unit == "FRIENDLY_NPC" or unit == "ENEMY_NPC" then
		P.nameplates.units[unit].questIcon = {
			enable = true,
			hideIcon = false,
			position = "RIGHT",
			size = 20,
			xOffset = 0,
			yOffset = 0,
			font = "PT Sans Narrow",
			fontOutline = "OUTLINE",
			textPosition = "BOTTOMRIGHT",
			textXOffset = 2,
			textYOffset = 2,
			fontSize = 12
		}
	end

	local auras = CopyTable(P.nameplates.units[unit].debuffs)
	auras.enable = unit ~= "FRIENDLY_NPC"
	auras.priority = auras.enable and "Blacklist,CCDebuffs" or ""
	auras.anchorPoint = auras.enable and "RIGHT" or "TOPLEFT"
	auras.numAuras = auras.enable and 2 or 5
	auras.xOffset = auras.enable and 2 or 0
	auras.yOffset = auras.enable and 0 or 5
	auras.growthX = "RIGHT"
	P.nameplates.units[unit].auras = auras

	for _, auraType in next, {"auras", "buffs", "debuffs"} do
		P.nameplates.units[unit][auraType].sourceText = {
			enable = false,
			class = true,
			xOffset = 0,
			yOffset = 0,
			length = 0, -- max 12, 0 is off
			position = "TOP",
			font = "PT Sans Narrow",
			fontOutline = "OUTLINE",
			fontSize = 10
		}
	end

	P.nameplates.units[unit].title = {
		enable = false,
		format = titleFormat,
		position = "TOPRIGHT",
		parent = "Nameplate",
		xOffset = 0,
		yOffset = -7,
		font = "PT Sans Narrow",
		fontOutline = "OUTLINE",
		fontSize = 11
	}
end

local TopAuras = {
	barColor = { r = 0, g = .8, b = 0 },
	barColorGradient = false,
	barSize = 2,
	barNoDuration = true,
	barPosition = 'BOTTOM',
	barShow = false,
	barSpacing = 2,
	barTexture = 'ElvUI Norm',
	countFont = 'Homespun',
	countFontOutline = 'MONOCHROMEOUTLINE',
	countFontSize = 10,
	countXOffset = 0,
	countYOffset = 0,
	timeFont = 'Homespun',
	timeFontOutline = 'MONOCHROMEOUTLINE',
	timeFontSize = 10,
	timeXOffset = 0,
	timeYOffset = 0,
	fadeThreshold = 6,
	growthDirection = 'LEFT_DOWN',
	horizontalSpacing = 6,
	maxWraps = 3,
	seperateOwn = 1,
	showDuration = true,
	size = 32,
	height = 32,
	keepSizeRatio = true,
	sortDir = '-',
	sortMethod = 'TIME',
	verticalSpacing = 16,
	wrapAfter = 12,
	smoothbars = false,
	tooltipAnchorType = 'ANCHOR_BOTTOMLEFT',
	tooltipAnchorX = -5,
	tooltipAnchorY = -5,
}

--Auras
P.auras = {
	buffs = CopyTable(TopAuras),
	debuffs = CopyTable(TopAuras),
	colorEnchants = true,
	colorDebuffs = true,
}

P.auras.debuffs.maxWraps = 1

--Chat
P.chat = {
	url = true,
	panelSnapLeftID = nil, -- set by the snap code
	panelSnapRightID = nil, -- same deal
	panelSnapping = true,
	shortChannels = true,
	hyperlinkHover = true,
	throttleInterval = 45,
	scrollDownInterval = 15,
	fade = true,
	inactivityTimer = 100,
	font = "PT Sans Narrow",
	fontOutline = "SHADOW",
	fontSize = 10,
	sticky = true,
	emotionIcons = true,
	keywordSound = "None",
	noAlertInCombat = false,
	flashClientIcon = true,
	chatHistory = true,
	lfgIcons = true,
	maxLines = 100,
	channelAlerts = {
		CHANNEL = {},
		GUILD = "None",
		OFFICER = "None",
		INSTANCE = "None",
		PARTY = "None",
		RAID = "None",
		WHISPER = "Whisper Alert",
	},
	showHistory = {
		WHISPER = true,
		GUILD = true,
		PARTY = true,
		RAID = true,
		INSTANCE = true,
		CHANNEL = true,
		SAY = true,
		YELL = true,
		EMOTE = true
	},
	historySize = 100,
	editboxHistorySize = 20,
	countCharacters = true,
	tabSelector = "ARROW1",
	tabSelectedTextEnabled = true,
	tabSelectedTextColor = { r = 1, g = 1, b = 1, a = 1 },
	tabSelectorColor = { r = .3, g = 1, b = .3, a = 1 },
	timeStampFormat = "NONE",
	timeStampLocalTime = false,
	keywords = "ElvUI",
	separateSizes = false,
	panelWidth = 412,
	panelHeight = 180,
	panelWidthRight = 412,
	panelHeightRight = 180,
	panelBackdropNameLeft = "",
	panelBackdropNameRight = "",
	panelBackdrop = "SHOWBOTH",
	panelTabBackdrop = false,
	panelTabTransparency = false,
	LeftChatDataPanelAnchor = "BELOW_CHAT",
	RightChatDataPanelAnchor = "BELOW_CHAT",
	editBoxPosition = "BELOW_CHAT",
	fadeUndockedTabs = false,
	fadeTabsNoBackdrop = true,
	fadeChatToggles = true,
	hideChatToggles = false,
	hideCopyButton = false,
	useAltKey = false,
	classColorMentionsChat = true,
	enableCombatRepeat = true,
	numAllowedCombatRepeat = 5,
	useCustomTimeColor = true,
	customTimeColor = {r = 0.7, g = 0.7, b = 0.7, a = 1},
	numScrollMessages = 3,
	tabFont = "PT Sans Narrow",
	tabFontSize = 12,
	tabFontOutline = "SHADOW",
	copyChatLines = false,
	panelColor = {r = .06, g = .06, b = .06, a = 0.8},
	pinVoiceButtons = true,
	hideVoiceButtons = false,
	desaturateVoiceIcons = true,
	mouseoverVoicePanel = false,
	voicePanelAlpha = 0.25
}

--Datatexts
P.datatexts = {
	font = "PT Sans Narrow",
	fontSize = 12,
	fontOutline = "SHADOW",
	wordWrap = false,
	panels = {
		LeftChatDataPanel = {
			enable = true,
			battleground = true,
			backdrop = true,
			border = true,
			panelTransparency = false,
			"ElvUI",
			"Durability",
			"Mail"
		},
		RightChatDataPanel = {
			enable = true,
			battleground = true,
			backdrop = true,
			border = true,
			panelTransparency = false,
			"System",
			"Time",
			"Gold"
		},
		MinimapPanel = {
			enable = true,
			battleground = false,
			backdrop = true,
			border = true,
			panelTransparency = false,
			numPoints = 2,
			"Guild",
			"Friends"
		}
	},
	battlePanel = {
		LeftChatDataPanel = {
			"PvP: Kills",
			"PvP: Honorable Kills",
			"PvP: Deaths",
		},
		RightChatDataPanel = {
			"PvP: Damage Done",
			"PvP: Heals",
			"PvP: Honor Gained",
		},
		MinimapPanel = {}
	},
	noCombatClick = false,
	noCombatHover = false,
}

--Tooltip
P.tooltip = {
	showElvUIUsers = false,
	cursorAnchor = false,
	cursorAnchorType = "ANCHOR_CURSOR",
	cursorAnchorX = 0,
	cursorAnchorY = 0,
	anchorToBags = "TOPRIGHT",
	xOffset = 0,
	yOffset = 18,
	inspectDataEnable = true,
	alwaysShowRealm = false,
	targetInfo = true,
	playerTitles = true,
	guildRanks = true,
	itemQuality = false,
	modifierCount = true,
	modifierID = "SHOW",
	role = true,
	gender = false,
	showMount = true,
	allowTagPVP = false,
	allowTagFaction = false,
	font = "PT Sans Narrow",
	fontOutline = "SHADOW",
	textFontSize = 12, -- is fontSize (has old name)
	headerFont = "PT Sans Narrow",
	headerFontOutline = "SHADOW",
	headerFontSize = 13,
	smallTextFontSize = 12,
	colorAlpha = 0.8,
	fadeOut = true,
	itemCount = {
		bags = true,
		stack = false
	},
	visibility = {
		bags = "SHOW",
		unitFrames = "SHOW",
		actionbars = "SHOW",
		combatOverride = "SHOW",
	},
	healthBar = {
		text = true,
		short = false,
		height = 12,
		font = "PT Sans Narrow",
		fontSize = 12,
		fontOutline = "SHADOW",
		statusPosition = "BOTTOM",
	},
	useCustomFactionColors = false,
	factionColors = {
		{r = 0.8, g = 0.3, b = 0.22},
		{r = 0.8, g = 0.3, b = 0.22},
		{r = 0.75, g = 0.27, b = 0},
		{r = 0.9, g = 0.7, b = 0},
		{r = 0, g = 0.6, b = 0.1},
		{r = 0, g = 0.6, b = 0.1},
		{r = 0, g = 0.6, b = 0.1},
		{r = 0, g = 0.6, b = 0.1},
	}
}

--UnitFrame
P.unitframe = {
	targetSound = false,
	statusbar = "ElvUI Norm",
	font = "Homespun",
	fontSize = 10,
	fontOutline = "MONOCHROMEOUTLINE",
	debuffHighlighting = "FILL",
	targetOnMouseDown = false,
	smartRaidFilter = true,
	modifiers = {
		SHIFT = "NONE",
		CTRL = "NONE",
		ALT = "NONE",
	},
	thinBorders = true,
	cooldown = {
		override = true,
		reverse = false,
		threshold = 3,
		expiringColor = {r = 1, g = 0, b = 0},
		secondsColor = {r = 1, g = 1, b = 1},
		minutesColor = {r = 1, g = 1, b = 1},
		hoursColor = {r = 1, g = 1, b = 1},
		daysColor = {r = 1, g = 1, b = 1},
		expireIndicator = {r = 1, g = 1, b = 1},
		secondsIndicator = {r = 1, g = 1, b = 1},
		minutesIndicator = {r = 1, g = 1, b = 1},
		hoursIndicator = {r = 1, g = 1, b = 1},
		daysIndicator = {r = 1, g = 1, b = 1},
		hhmmColorIndicator = {r = 1, g = 1, b = 1},
		mmssColorIndicator = {r = 1, g = 1, b = 1},

		checkSeconds = false,
		targetAuraDuration = 3600,
		modRateColor = { r = 0.6, g = 1, b = 0.4 },
		hhmmColor = {r = 0.43, g = 0.43, b = 0.43},
		mmssColor = {r = 0.56, g = 0.56, b = 0.56},
		hhmmThreshold = -1,
		mmssThreshold = -1,

		fonts = {
			enable = false,
			font = "PT Sans Narrow",
			fontOutline = "OUTLINE",
			fontSize = 18
		}
	},
	colors = {
		borderColor = {r = 0, g = 0, b = 0},
		healthclass = false,
		forcehealthreaction = false,
		powerclass = false,
		colorhealthbyvalue = true,
		healthbackdropbyvalue = false,
		customhealthbackdrop = false,
		custompowerbackdrop = false,
		customcastbarbackdrop = false,
		customaurabarbackdrop = false,
		customclasspowerbackdrop = false,
		useDeadBackdrop = false,
		classbackdrop = false,
		healthMultiplier = 0,
		auraByType = true,
		auraByDispels = true,
		auraBarByType = true,
		auraBarTurtle = true,
		auraBarTurtleColor = {r = 0.56, g = 0.4, b = 0.62},
		transparentHealth = false,
		transparentPower = false,
		transparentCastbar = false,
		transparentAurabars = false,
		transparentClasspower = false,
		invertCastbar = false,
		invertAurabars = false,
		invertHealth = false,
		invertPower = false,
		invertClasspower = false,
		castColor = {r = 0.4, g = 0.4, b = 0.4},
		castNoInterrupt = {r = 0.78, g = 0.25, b = 0.25},
		castInterruptedColor = {r = 0.2, g = 0.2, b = 0.2},
		castClassColor = false,
		castReactionColor = false,
		health = {r = 0.31, g = 0.31, b = 0.31},
		healthBreak = {
			enabled = false,
			high = 0.7,
			low = 0.3,
			multiplier = 0,
			onlyFriendly = false,
			colorBackdrop = false,
			good = {r = 0.2, g = 0.8, b = 0.2},
			neutral = {r = 0.85, g = 0.85, b = 0.15},
			bad = {r = 0.8, g = 0.2, b = 0.2},
			threshold = {
				bad = true,
				neutral = true,
				good = true
			}
		},
		health_backdrop = {r = 0.8, g = 0.01, b = 0.01},
		health_backdrop_dead = {r = 0.8, g = 0.01, b = 0.01},
		castbar_backdrop = {r = 0.5, g = 0.5, b = 0.5},
		classpower_backdrop = {r = 0.5, g = 0.5, b = 0.5},
		aurabar_backdrop = {r = 0.5, g = 0.5, b = 0.5},
		power_backdrop = {r = 0.5, g = 0.5, b = 0.5},
		tapped = {r = 0.55, g = 0.57, b = 0.61},
		disconnected = {r = 0.84, g = 0.75, b = 0.65},
		auraBarBuff = {r = 0.31, g = 0.31, b = 0.31},
		auraBarDebuff = {r = 0.8, g = 0.1, b = 0.1},
		power = {
			MANA = {r = 0.31, g = 0.45, b = 0.63},
			RAGE = {r = 0.78, g = 0.25, b = 0.25},
			FOCUS = {r = 1, g = 0.5, b = 0.25},
			ENERGY = {r = 1, g = 0.96, b = 0.41},
			RUNIC_POWER = {r = 0, g = 0.82, b = 1}
		},
		happiness = {
			{r = .69, g = .31, b = .31},
			{r = .65, g = .63, b = .35},
			{r = .33, g = .59, b = .33},
		},
		reaction = {
			[1] = {r = 0.80, g = 0.30, b = 0.21}, -- Hated
			[2] = {r = 0.80, g = 0.30, b = 0.21}, -- Hostile
			[3] = {r = 0.74, g = 0.27, b = 0.00}, -- Unfriendly
			[4] = {r = 0.90, g = 0.70, b = 0.00}, -- Neutral
			[5] = {r = 0.00, g = 0.60, b = 0.10}, -- Friendly
			[6] = {r = 0.00, g = 0.60, b = 0.10}, -- Honored
			[7] = {r = 0.00, g = 0.60, b = 0.10}, -- Revered
			[8] = {r = 0.00, g = 0.74, b = 0.95}, -- Exhalted
		},
		threat = {
			[ 0] = {r = 0.5, g = 0.5, b = 0.5}, -- low
			[ 1] = {r = 1.0, g = 1.0, b = 0.5}, -- overnuking
			[ 2] = {r = 1.0, g = 0.5, b = 0.0}, -- losing threat
			[ 3] = {r = 1.0, g = 0.2, b = 0.2}, -- tanking securely
		},
		selection = {
			[ 0] = {r = 1.00, g = 0.18, b = 0.18}, -- HOSTILE
			[ 1] = {r = 1.00, g = 0.51, b = 0.20}, -- UNFRIENDLY
			[ 2] = {r = 1.00, g = 0.85, b = 0.20}, -- NEUTRAL
			[ 3] = {r = 0.20, g = 0.71, b = 0.00}, -- FRIENDLY
			[ 5] = {r = 0.40, g = 0.53, b = 1.00}, -- PLAYER_EXTENDED
			[ 6] = {r = 0.40, g = 0.20, b = 1.00}, -- PARTY
			[ 7] = {r = 0.73, g = 0.20, b = 1.00}, -- PARTY_PVP
			[ 8] = {r = 0.20, g = 1.00, b = 0.42}, -- FRIEND
			[ 9] = {r = 0.60, g = 0.60, b = 0.60}, -- DEAD
			[13] = {r = 0.10, g = 0.58, b = 0.28}, -- BATTLEGROUND_FRIENDLY_PVP
		},
		healPrediction = {
			personal = {r = 0, g = 1, b = 0.5, a = 0.5},
			others = {r = 0, g = 1, b = 0, a = 0.5},
			absorbs = {r = 1, g = 1, b = 0, a = 0.5},
			maxOverflow = 0,
		},
		powerPrediction = {
			enable = false,
			color = {r = 1, g = 0.2, b = 0.2, a = 1},
		},
		chargingRunes = true,
		classResources = {
			comboPoints = {
				[1] = {r = 0.75, g = 0.31, b = 0.31},
				[2] = {r = 0.78, g = 0.56, b = 0.31},
				[3] = {r = 0.81, g = 0.81, b = 0.31},
				[4] = {r = 0.56, g = 0.78, b = 0.31},
				[5] = {r = 0.43, g = 0.76, b = 0.31}
			},
			DEATHKNIGHT = {
				[1] = {r = 1, g = 0, b = 0},
				[2] = {r = 0, g = 1, b = 0},
				[3] = {r = 0, g = 1, b = 1},
				[4] = {r = 0.9, g = 0.1, b = 1}
			}
		},
		frameGlow = {
			mainGlow = {
				enable = false,
				class = false,
				color = {r = 1, g = 1, b = 1, a = 1}
			},
			targetGlow = {
				enable = true,
				class = true,
				color = {r = 1, g = 1, b = 1, a = 1}
			},
			focusGlow = {
				enable = false,
				class = false,
				color = {r = 1, g = 1, b = 1, a = 1}
			},
			mouseoverGlow = {
				enable = true,
				class = false,
				texture = "ElvUI Blank",
				color = {r = 1, g = 1, b = 1, a = 0.1}
			}
		},
		debuffHighlight = {
			Magic = {r = 0.2, g = 0.6, b = 1, a = 0.45},
			Curse = {r = 0.6, g = 0, b = 1, a = 0.45},
			Disease = {r = 0.6, g = 0.4, b = 0, a = 0.45},
			Poison = {r = 0, g = 0.6, b = 0, a = 0.45},
			blendMode = "ADD"
		}
	},
	units = {
		player = {
			enable = true,
			orientation = "LEFT",
			width = 270,
			height = 54,
			lowmana = 30,
			healPrediction = {
				enable = true
			},
			threatStyle = "GLOW",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "LEFT",
				xOffset = 2,
				yOffset = 0,
				attachTextTo = "Health"
			},
			fader = {
				enable = false,
				--range = true, [player doesn't get this option]
				hover = true,
				combat = true,
				playertarget = true,
				--unittarget = false, [player doesn't get this option]
				focus = false,
				health = true,
				power = true,
				vehicle = true,
				casting = true,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "||cFF007ACC[perpp<%]||r",
				width = "fill",
				height = 10,
				offset = 0,
				position = "RIGHT",
				powerPrediction = false,
				hideonnpc = false,
				xOffset = -2,
				yOffset = 0,
				attachTextTo = "Health",
				detachFromFrame = false,
				detachedWidth = 250,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				},
				parent = "FRAME"
			},
			infoPanel = {
				enable = false,
				height = 20,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "",
				xOffset = 0,
				yOffset = 0,
				attachTextTo = "Health"
			},
			pvp = {
				position = "BOTTOM",
				text_format = "||cFFB04F4F[pvptimer][mouseover]||r",
				xOffset = 0,
				yOffset = 0
			},
			RestIcon = {
				enable = true,
				defaultColor = true,
				color = {r = 1, g = 1, b = 1, a = 1},
				anchorPoint = "TOPLEFT",
				xOffset = -3,
				yOffset = 6,
				size = 22,
				texture = "DEFAULT"
			},
			raidRoleIcons = {
				enable = true,
				position = "TOPLEFT"
			},
			CombatIcon = {
				enable = true,
				defaultColor = true,
				color = {r = 1, g = 0.2, b = 0.2, a = 1},
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = 0,
				size = 20,
				texture = "DEFAULT"
			},
			pvpIcon = {
				enable = false,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = 0,
				scale = 1
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 8,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "DEBUFFS",
				anchorPoint = "TOPLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Whitelist,blockNoDuration,Personal,NonPersonal", --Player Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 8,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Personal,NonPersonal", --Player Debuffs
				xOffset = 0,
				yOffset = 0
			},
			castbar = {
				enable = true,
				width = 270,
				height = 18,
				icon = true,
				latency = true,
				format = "REMAINING",
				ticks = true,
				spark = true,
				displayTarget = false,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				tickWidth = 1,
				tickColor = {r = 0, g = 0, b = 0, a = 0.8},
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			classbar = {
				enable = true,
				fill = "fill",
				height = 10,
				autoHide = false,
				additionalPowerText = true,
				detachFromFrame = false,
				detachedWidth = 250,
				parent = "FRAME",
				verticalOrientation = false,
				orientation = "HORIZONTAL",
				spacing = 5,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			aurabar = {
				enable = true,
				anchorPoint = "ABOVE",
				attachTo = "DEBUFFS",
				detachedWidth = 270,
				maxBars = 6,
				minDuration = 0,
				maxDuration = 120,
				priority = "Blacklist,blockNoDuration,Personal,RaidDebuffs", --Player AuraBars
				friendlyAuraType = "HELPFUL",
				enemyAuraType = "HARMFUL",
				height = 20,
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				abbrevName = false,
				clickThrough = false,
				reverseFill = false,
				smoothbars = false,
				tooltipAnchorType = "ANCHOR_BOTTOMRIGHT",
				tooltipAnchorX = 5,
				tooltipAnchorY = -5,
				uniformThreshold = 0,
				yOffset = 0,
				spacing = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		target = {
			enable = true,
			width = 270,
			height = 54,
			orientation = "RIGHT",
			threatStyle = "GLOW",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			healPrediction = {
				enable = true
			},
			middleClickFocus = true,
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "RIGHT",
				xOffset = -2,
				yOffset = 0,
				attachTextTo = "Health"
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "||cFF007ACC[perpp<%]||r",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				xOffset = 2,
				yOffset = 0,
				detachFromFrame = false,
				detachedWidth = 250,
				attachTextTo = "Health",
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				},
				parent = "FRAME"
			},
			infoPanel = {
				enable = false,
				height = 20,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium] [difficultycolor][smartlevel] [shortclassification]",
				xOffset = 0,
				yOffset = 0,
				attachTextTo = "Health"
			},
			pvpIcon = {
				enable = false,
				anchorPoint = "CENTER",
				xOffset = 0,
				yOffset = 0,
				scale = 1
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 8,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Personal,NonPersonal", --Target Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 8,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "BUFFS",
				anchorPoint = "TOPRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Friendly:Dispellable,Personal", --Target Debuffs
				xOffset = 0,
				yOffset = 0
			},
			castbar = {
				enable = true,
				width = 270,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			combobar = {
				enable = true,
				fill = "fill",
				height = 10,
				autoHide = true,
				detachFromFrame = false,
				detachedWidth = 250,
				parent = "FRAME",
				orientation = "HORIZONTAL",
				spacing = 5,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			aurabar = {
				enable = true,
				anchorPoint = "ABOVE",
				attachTo = "DEBUFFS",
				detachedWidth = 270,
				maxBars = 6,
				minDuration = 0,
				maxDuration = 120,
				priority = "Blacklist,blockNoDuration,Personal,RaidDebuffs", --Target AuraBars
				friendlyAuraType = "HELPFUL",
				enemyAuraType = "HARMFUL",
				height = 20,
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				abbrevName = false,
				clickThrough = false,
				reverseFill = false,
				smoothbars = false,
				tooltipAnchorType = "ANCHOR_BOTTOMRIGHT",
				tooltipAnchorX = 5,
				tooltipAnchorY = -5,
				uniformThreshold = 0,
				yOffset = 0,
				spacing = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			GPSArrow = {
				enable = false,
				size = 45,
				xOffset = 0,
				yOffset = 0,
				onMouseOver = true,
				outOfRange = true
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		targettarget = {
			enable = true,
			threatStyle = "NONE",
			orientation = "MIDDLE",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 130,
			height = 36,
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				xOffset = -2,
				yOffset = 0
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				xOffset = 2,
				yOffset = 0
			},
			infoPanel = {
				enable = false,
				height = 14,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				xOffset = 0,
				yOffset = 0,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,Dispellable", --TargetTarget Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "BUFFS",
				anchorPoint = "BOTTOMRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Friendly:Dispellable,Personal,CCDebuffs", --TargetTarget Debuffs
				xOffset = 0,
				yOffset = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		targettargettarget = {
			enable = false,
			orientation = "MIDDLE",
			threatStyle = "NONE",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 130,
			height = 36,
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				xOffset = -2,
				yOffset = 0
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				xOffset = 2,
				yOffset = 0
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				xOffset = 0,
				yOffset = 0
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,NonPersonal", --TargetTargetTarget Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,NonPersonal", --TargetTargetTarget Debuffs
				xOffset = 0,
				yOffset = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		focus = {
			enable = true,
			threatStyle = "GLOW",
			orientation = "MIDDLE",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 190,
			height = 36,
			healPrediction = {
				enable = true
			},
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				xOffset = -2,
				yOffset = 0,
				attachTextTo = "Health",
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				xOffset = 2,
				yOffset = 0,
				attachTextTo = "Health"
			},
			infoPanel = {
				enable = false,
				height = 14,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				xOffset = 0,
				yOffset = 0,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,NonPersonal", --Focus Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Friendly:Dispellable,Personal,CCDebuffs", --Focus Debuffs
				xOffset = 0,
				yOffset = 0
			},
			castbar = {
				enable = true,
				width = 190,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			aurabar = {
				enable = false,
				anchorPoint = "ABOVE",
				attachTo = "DEBUFFS",
				detachedWidth = 190,
				maxBars = 3,
				minDuration = 0,
				maxDuration = 120,
				priority = "Blacklist,blockNoDuration,Personal,RaidDebuffs", --Focus AuraBars
				friendlyAuraType = "HELPFUL",
				enemyAuraType = "HARMFUL",
				height = 20,
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				abbrevName = false,
				clickThrough = false,
				reverseFill = false,
				smoothbars = false,
				tooltipAnchorType = "ANCHOR_BOTTOMRIGHT",
				tooltipAnchorX = 5,
				tooltipAnchorY = -5,
				uniformThreshold = 0,
				yOffset = 0,
				spacing = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			GPSArrow = {
				enable = true,
				size = 45,
				xOffset = 0,
				yOffset = 0,
				onMouseOver = true,
				outOfRange = true
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		focustarget = {
			enable = false,
			threatStyle = "NONE",
			orientation = "MIDDLE",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 190,
			height = 26,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				xOffset = -2,
				yOffset = 0,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				xOffset = 2,
				yOffset = 0
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,NonPersonal", --FocusTarget Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Friendly:Dispellable,Personal,CCDebuffs", --FocusTarget Debuffs
				xOffset = 0,
				yOffset = 0
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		pet = {
			enable = true,
			orientation = "MIDDLE",
			threatStyle = "GLOW",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 130,
			height = 36,
			healPrediction = {
				enable = true
			},
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				yOffset = 0,
				xOffset = -2,
				colorHappiness = true,
				colorPetByUnitClass = false,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				yOffset = 0,
				xOffset = 2
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			happiness = {
				enable = false,
				autoHide = false,
				width = 10
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Whitelist,Personal", --Pet Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Dispellable,CCDebuffs", --Pet Debuffs
				xOffset = 0,
				yOffset = 0
			},
			aurabar = {
				enable = false,
				anchorPoint = "ABOVE",
				attachTo = "FRAME",
				detachedWidth = 130,
				maxBars = 6,
				minDuration = 0,
				maxDuration = 120,
				priority = "",
				friendlyAuraType = "HELPFUL",
				enemyAuraType = "HARMFUL",
				height = 20,
				sortDirection = "DESCENDING",
				sortMethod = "TIME_REMAINING",
				abbrevName = false,
				clickThrough = false,
				reverseFill = false,
				smoothbars = false,
				tooltipAnchorType = "ANCHOR_BOTTOMRIGHT",
				tooltipAnchorX = 5,
				tooltipAnchorY = -5,
				uniformThreshold = 0,
				yOffset = 2,
				spacing = 2
			},
			buffIndicator = {
				enable = false,
				size = 8,
				fontSize = 10
			},
			castbar = {
				enable = true,
				width = 270,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		pettarget = {
			enable = false,
			threatStyle = "NONE",
			orientation = "MIDDLE",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 130,
			height = 26,
			disableMouseoverGlow = false,
			disableTargetGlow = true,
			disableFocusGlow = true,
			health = {
				text_format = "",
				position = "RIGHT",
				yOffset = 0,
				xOffset = -2,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 10,
				offset = 0,
				position = "LEFT",
				hideonnpc = false,
				yOffset = 0,
				xOffset = 2
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = false,
				perrow = 7,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,NonPersonal", --PetTarget Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "BOTTOMRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Dispellable,RaidDebuffs", --PetTarget Debuffs
				xOffset = 0,
				yOffset = 0
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		boss = {
			enable = true,
			growthDirection = "DOWN",
			orientation = "RIGHT",
			smartAuraPosition = "DISABLED",
			colorOverride = "USE_DEFAULT",
			width = 216,
			height = 46,
			spacing = 25,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "LEFT",
				yOffset = 0,
				xOffset = 2,
				attachTextTo = "Health",
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "||cFF007ACC[perpp<%]||r",
				width = "fill",
				height = 10,
				offset = 0,
				position = "RIGHT",
				hideonnpc = false,
				yOffset = 0,
				xOffset = -2,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			infoPanel = {
				enable = false,
				height = 16,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			buffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,RaidBuffsElvUI", --Boss Buffs
				xOffset = 0,
				yOffset = 20,
				sizeOverride = 22
			},
			debuffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Personal,CCDebuffs", --Boss Debuffs
				xOffset = 0,
				yOffset = -3,
				sizeOverride = 22
			},
			castbar = {
				enable = true,
				width = 215,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		arena = {
			enable = true,
			growthDirection = "DOWN",
			orientation = "RIGHT",
			smartAuraPosition = "DISABLED",
			spacing = 25,
			width = 246,
			height = 47,
			healPrediction = {
				enable = true
			},
			colorOverride = "USE_DEFAULT",
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "LEFT",
				yOffset = 0,
				xOffset = 2,
				attachTextTo = "Health",
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "||cFF007ACC[perpp<%]||r",
				width = "fill",
				height = 10,
				offset = 0,
				attachTextTo = "Health",
				position = "RIGHT",
				hideonnpc = false,
				yOffset = 0,
				xOffset = -2
			},
			infoPanel = {
				enable = false,
				height = 17,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Whitelist,Dispellable,TurtleBuffs", --Arena Buffs
				sizeOverride = 27,
				xOffset = 0,
				yOffset = 16
			},
			debuffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Personal,CCDebuffs", --Arena Debuffs
				sizeOverride = 27,
				xOffset = 0,
				yOffset = -16
			},
			castbar = {
				enable = true,
				width = 256,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			pvpTrinket = {
				enable = true,
				position = "RIGHT",
				size = 46,
				xOffset = 1,
				yOffset = 0
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		party = {
			enable = true,
			threatStyle = "GLOW",
			orientation = "LEFT",
			visibility = "[@raid6,exists][@party1,noexists] hide;show",
			growthDirection = "UP_RIGHT",
			horizontalSpacing = 0,
			verticalSpacing = 3,
			numGroups = 1,
			groupsPerRowCol = 1,
			groupBy = "INDEX",
			sortDir = "ASC",
			raidWideSorting = false,
			invertGroupingOrder = false,
			startFromCenter = false,
			showPlayer = true,
			healPrediction = {
				enable = false
			},
			colorOverride = "USE_DEFAULT",
			width = 184,
			height = 54,
			groupSpacing = 0,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "LEFT",
				orientation = "HORIZONTAL",
				attachTextTo = "Health",
				yOffset = 0,
				xOffset = 2,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "||cFF007ACC[perpp<%]||r",
				attachTextTo = "Health",
				width = "fill",
				height = 7,
				offset = 0,
				position = "RIGHT",
				hideonnpc = false,
				yOffset = 0,
				xOffset = -2
			},
			infoPanel = {
				enable = false,
				height = 15,
				transparent = false
			},
			name = {
				position = "CENTER",
				attachTextTo = "Health",
				text_format = "[classcolor][name:medium] [difficultycolor][smartlevel]",
				yOffset = 0,
				xOffset = 0,
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 8,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,TurtleBuffs", --Party Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = true,
				perrow = 5,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "RIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,RaidDebuffs,CCDebuffs", --Party Debuffs
				xOffset = 0,
				yOffset = 0,
				sizeOverride = 52
			},
			buffIndicator = {
				enable = true,
				size = 8,
				fontSize = 10,
				profileSpecific = false
			},
			rdebuffs = {
				enable = true,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			castbar = {
				enable = false,
				width = 256,
				height = 18,
				icon = true,
				format = "REMAINING",
				spark = true,
				iconSize = 42,
				iconAttached = true,
				overlayOnFrame = "None",
				iconAttachedTo = "Frame",
				iconPosition = "LEFT",
				iconXOffset = -10,
				iconYOffset = 0,
				timeToHold = 0,
				strataAndLevel = {
					useCustomStrata = false,
					frameStrata = "LOW",
					useCustomLevel = false,
					frameLevel = 1
				}
			},
			roleIcon = {
				enable = true,
				position = "BOTTOMRIGHT",
				attachTo = "Health",
				xOffset = -1,
				yOffset = 1,
				size = 15,
				tank = true,
				healer = true,
				damager = true,
				combatHide = false
			},
			raidRoleIcons = {
				enable = true,
				position = "TOPLEFT"
			},
			petsGroup = {
				enable = false,
				colorPetByUnitClass = false,
				width = 120,
				height = 28,
				anchorPoint = "RIGHT",
				xOffset = 1,
				yOffset = 0,
				name = {
					position = "CENTER",
					text_format = "[classcolor][name:short]",
					yOffset = 0,
					xOffset = 0
				}
			},
			targetsGroup = {
				enable = false,
				width = 120,
				height = 28,
				anchorPoint = "RIGHT",
				xOffset = 1,
				yOffset = 0,
				name = {
					position = "CENTER",
					text_format = "[classcolor][name:medium] [difficultycolor][smartlevel]",
					yOffset = 0,
					xOffset = 0
				},
				raidicon = {
					enable = true,
					size = 18,
					attachTo = "TOP",
					attachToObject = "Frame",
					xOffset = 0,
					yOffset = 8
				}
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			GPSArrow = {
				enable = true,
				size = 45,
				xOffset = 0,
				yOffset = 0,
				onMouseOver = true,
				outOfRange = true
			},
			readycheckIcon = {
				enable = true,
				size = 12,
				attachTo = "Health",
				position = "BOTTOM",
				xOffset = 0,
				yOffset = 2
			},
			resurrectIcon = {
				enable = true,
				size = 30,
				attachTo = "CENTER",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 0
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		raid = {
			enable = true,
			threatStyle = "GLOW",
			orientation = "MIDDLE",
			visibility = "[@raid6,noexists][@raid26,exists] hide;show",
			growthDirection = "RIGHT_DOWN",
			horizontalSpacing = 3,
			verticalSpacing = 3,
			numGroups = 5,
			groupsPerRowCol = 1,
			groupBy = "GROUP",
			sortDir = "ASC",
			showPlayer = true,
			healPrediction = {
				enable = false
			},
			colorOverride = "USE_DEFAULT",
			width = 80,
			height = 44,
			groupSpacing = 0,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "BOTTOM",
				orientation = "HORIZONTAL",
				attachTextTo = "Health",
				yOffset = 2,
				xOffset = 2,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = true,
				text_format = "",
				width = "fill",
				height = 7,
				offset = 0,
				position = "BOTTOMRIGHT",
				hideonnpc = false,
				yOffset = 2,
				xOffset = -2
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				attachTextTo = "Health",
				text_format = "[classcolor][name:short]",
				yOffset = 0,
				xOffset = 0
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,TurtleBuffs", --Raid Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "RIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,RaidDebuffs", --Raid Debuffs
				xOffset = 0,
				yOffset = 0
			},
			buffIndicator = {
				enable = true,
				size = 8,
				fontSize = 10,
				profileSpecific = false
			},
			rdebuffs = {
				enable = true,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			roleIcon = {
				enable = true,
				position = "BOTTOMRIGHT",
				attachTo = "Health",
				xOffset = -1,
				yOffset = 1,
				size = 15,
				tank = true,
				healer = true,
				damager = true,
				combatHide = false
			},
			raidRoleIcons = {
				enable = true,
				position = "TOPLEFT"
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			GPSArrow = {
				enable = true,
				size = 40,
				xOffset = 0,
				yOffset = 0,
				onMouseOver = true,
				outOfRange = true
			},
			readycheckIcon = {
				enable = true,
				size = 12,
				attachTo = "Health",
				position = "BOTTOM",
				xOffset = 0,
				yOffset = 2
			},
			resurrectIcon = {
				enable = true,
				size = 30,
				attachTo = "CENTER",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 0
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		raid40 = {
			enable = true,
			threatStyle = "GLOW",
			orientation = "MIDDLE",
			visibility = "[@raid26,noexists] hide;show",
			growthDirection = "RIGHT_DOWN",
			horizontalSpacing = 3,
			verticalSpacing = 3,
			numGroups = 8,
			groupsPerRowCol = 1,
			groupBy = "GROUP",
			sortDir = "ASC",
			showPlayer = true,
			healPrediction = {
				enable = false
			},
			colorOverride = "USE_DEFAULT",
			width = 80,
			height = 27,
			groupSpacing = 0,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "BOTTOM",
				orientation = "HORIZONTAL",
				attachTextTo = "Health",
				yOffset = 2,
				xOffset = 2,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			power = {
				enable = false,
				text_format = "",
				width = "fill",
				height = 7,
				offset = 0,
				position = "BOTTOMRIGHT",
				hideonnpc = false,
				yOffset = 2,
				xOffset = -2
			},
			infoPanel = {
				enable = false,
				height = 12,
				transparent = false
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:short]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,TurtleBuffs", --Raid40 Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "RIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,RaidDebuffs", --Raid40 Debuffs
				xOffset = 0,
				yOffset = 0
			},
			rdebuffs = {
				enable = false,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			raidRoleIcons = {
				enable = true,
				position = "TOPLEFT"
			},
			buffIndicator = {
				enable = true,
				size = 8,
				fontSize = 10,
				profileSpecific = false
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			GPSArrow = {
				enable = true,
				size = 45,
				xOffset = 0,
				yOffset = 0,
				onMouseOver = true,
				outOfRange = true
			},
			readycheckIcon = {
				enable = true,
				size = 12,
				attachTo = "Health",
				position = "BOTTOM",
				xOffset = 0,
				yOffset = 2
			},
			resurrectIcon = {
				enable = true,
				size = 30,
				attachTo = "CENTER",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 0
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		raidpet = {
			enable = false,
			orientation = "MIDDLE",
			threatStyle = "GLOW",
			visibility = "[@raid1,exists] show; hide",
			growthDirection = "DOWN_RIGHT",
			horizontalSpacing = 3,
			verticalSpacing = 3,
			numGroups = 8,
			groupsPerRowCol = 1,
			groupBy = "GROUP",
			sortDir = "ASC",
			raidWideSorting = true,
			invertGroupingOrder = false,
			startFromCenter = false,
			healPrediction = {
				enable = false
			},
			colorOverride = "USE_DEFAULT",
			width = 80,
			height = 30,
			groupSpacing = 0,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			health = {
				text_format = "||cFF29CC00[perhp<%]||r",
				position = "BOTTOM",
				orientation = "HORIZONTAL",
				yOffset = 2,
				xOffset = 2,
				attachTextTo = "Health",
				colorPetByUnitClass = false,
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:short]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			portrait = {
				enable = false,
				width = 45,
				overlay = false,
				fullOverlay = false,
				style = "3D",
				rotation = 0,
				overlayAlpha = 0.5
			},
			buffs = {
				enable = true,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "LEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 300,
				priority = "Blacklist,Whitelist", --RaidPet Buffs
				xOffset = 0,
				yOffset = 0
			},
			debuffs = {
				enable = false,
				perrow = 3,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "RIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "Blacklist,Dispellable,RaidDebuffs", --RaidPet Debuffs
				xOffset = 0,
				yOffset = 0
			},
			buffIndicator = {
				enable = true,
				size = 8,
				fontSize = 10,
			},
			rdebuffs = {
				enable = true,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		tank = {
			enable = true,
			orientation = "LEFT",
			threatStyle = "GLOW",
			colorOverride = "USE_DEFAULT",
			width = 120,
			height = 28,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			buffs = {
				enable = false,
				perrow = 6,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "",
				xOffset = 0,
				yOffset = 2
			},
			debuffs = {
				enable = false,
				perrow = 6,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "",
				xOffset = 0,
				yOffset = 1
			},
			buffIndicator = {
				enable = false,
				size = 8,
				fontSize = 10,
				profileSpecific = false
			},
			rdebuffs = {
				enable = true,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			targetsGroup = {
				enable = true,
				anchorPoint = "RIGHT",
				xOffset = 1,
				yOffset = 0,
				width = 120,
				height = 28,
				colorOverride = "USE_DEFAULT",
				name = {
					position = "CENTER",
					text_format = "[classcolor][name:medium]",
					yOffset = 0,
					xOffset = 0,
					attachTextTo = "Health"
				},
				raidicon = {
					enable = true,
					size = 18,
					attachTo = "TOP",
					attachToObject = "Frame",
					xOffset = 0,
					yOffset = 8
				}
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		},
		assist = {
			enable = true,
			orientation = "LEFT",
			threatStyle = "GLOW",
			colorOverride = "USE_DEFAULT",
			width = 120,
			height = 28,
			disableMouseoverGlow = false,
			disableTargetGlow = false,
			disableFocusGlow = false,
			name = {
				position = "CENTER",
				text_format = "[classcolor][name:medium]",
				yOffset = 0,
				xOffset = 0,
				attachTextTo = "Health"
			},
			fader = {
				enable = true,
				range = true,
				hover = false,
				combat = false,
				playertarget = false,
				unittarget = false,
				focus = false,
				health = false,
				power = false,
				vehicle = false,
				casting = false,
				smooth = 0.33,
				minAlpha = 0.35,
				maxAlpha = 1,
				delay = 0
			},
			buffs = {
				enable = false,
				perrow = 6,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPLEFT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "",
				xOffset = 0,
				yOffset = 2
			},
			debuffs = {
				enable = false,
				perrow = 6,
				numrows = 1,
				keepSizeRatio = true,
				height = 30,
				attachTo = "FRAME",
				anchorPoint = "TOPRIGHT",
				countFont = "PT Sans Narrow",
				countFontOutline = "OUTLINE",
				countFontSize = 12,
				durationPosition = "CENTER",
				sortMethod = "TIME_REMAINING",
				sortDirection = "DESCENDING",
				clickThrough = false,
				minDuration = 0,
				maxDuration = 0,
				priority = "",
				xOffset = 0,
				yOffset = 1
			},
			buffIndicator = {
				enable = false,
				size = 8,
				fontSize = 10,
				profileSpecific = false
			},
			rdebuffs = {
				enable = true,
				showDispellableDebuff = true,
				onlyMatchSpellID = true,
				fontSize = 10,
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				size = 26,
				xOffset = 0,
				yOffset = 0,
				duration = {
					position = "CENTER",
					xOffset = 0,
					yOffset = 0,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				},
				stack = {
					position = "BOTTOMRIGHT",
					xOffset = 0,
					yOffset = 2,
					color = {r = 1, g = 0.9, b = 0, a = 1}
				}
			},
			raidicon = {
				enable = true,
				size = 18,
				attachTo = "TOP",
				attachToObject = "Frame",
				xOffset = 0,
				yOffset = 8
			},
			targetsGroup = {
				enable = true,
				anchorPoint = "RIGHT",
				xOffset = 1,
				yOffset = 0,
				width = 120,
				height = 28,
				colorOverride = "USE_DEFAULT",
				name = {
					position = "CENTER",
					text_format = "[classcolor][name:medium]",
					yOffset = 0,
					xOffset = 0,
					attachTextTo = "Frame"
				},
				raidicon = {
					enable = true,
					size = 18,
					attachTo = "TOP",
					attachToObject = "Frame",
					xOffset = 0,
					yOffset = 8
				}
			},
			cutaway = {
				health = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				},
				power = {
					enabled = false,
					fadeOutTime = 0.6,
					lengthBeforeFade = 0.3,
					forceBlankTexture = true
				}
			}
		}
	}
}

for _, unit in next, {"player", "target", "focus", "pet", "boss", "arena", "party"} do
	local db = P.unitframe.units[unit].castbar
	db.customColor = {
		enable = false,
		transparent = false,
		invertColors = false,
		useClassColor = false,
		useCustomBackdrop = false,
		useReactionColor = false,
		color = {r = 0.31, g = 0.31, b = 0.31},
		colorNoInterrupt = {r = 0.78, g = 0.25, b = 0.25},
		colorInterrupted = {r = 0.30, g = 0.30, b = 0.30},
		colorBackdrop = {r = 0.5, g = 0.5, b = 0.5, a = 1}
	}
	db.customTextFont = {
		enable = false,
		font = "PT Sans Narrow",
		fontSize = 12,
		fontStyle = "OUTLINE"
	}
	db.customTimeFont = CopyTable(db.customTextFont)
	db.hideName = false
	db.hideTime = false
	db.nameLength = 0
	db.reverse = false
	db.smoothbars = false
	db.textColor = {r = 0.84, g = 0.75, b = 0.65, a = 1}
	db.xOffsetText = 4
	db.xOffsetTime = -4
	db.yOffsetText = 0
	db.yOffsetTime = 0

	if unit == "player" or unit == "pet" or unit == "boss" then
		db.displayTarget = false
		db.displayTargetClass = true
	elseif unit == "arena" or unit == "party" then
		db.positionsGroup = {anchorPoint = "BOTTOM", xOffset = 0, yOffset = 0}
	end
end
P.unitframe.units.boss.castbar.positionsGroup = {anchorPoint = "BOTTOM", xOffset = 0, yOffset = 0}

for _, unit in next, {"party", "raid", "raid40", "raidpet"} do
	for i, classTag in next, {"DEATHKNIGHT", "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR"} do
		P.unitframe.units[unit]["CLASS"..i] = classTag
	end
end

for _, db in next, P.unitframe.units do
	if db.power then
		db.power.autoHide = false
		db.power.onlyHealer = false
		db.power.notInCombat = false
	end

	for _, auraType in next, {"buffs", "debuffs"} do
		local auras = db[auraType]
		if auras then
			auras.countPosition = "BOTTOMRIGHT"
			auras.countXOffset = 0
			auras.countYOffset = 2
			auras.desaturate = true
			auras.stackAuras = true
			auras.growthX = "RIGHT"
			auras.growthY = "UP"
			auras.spacing = 1
			auras.tooltipAnchorType = "ANCHOR_BOTTOMRIGHT"
			auras.tooltipAnchorX = 5
			auras.tooltipAnchorY = -5
			auras.strataAndLevel = {
				useCustomStrata = false,
				frameStrata = "LOW",
				useCustomLevel = false,
				frameLevel = 1
			}
			auras.sourceText = {
				enable = false,
				class = true,
				xOffset = 0,
				yOffset = 0,
				length = 0, -- max 12, 0 is off
				position = "TOP",
				font = "PT Sans Narrow",
				fontOutline = "OUTLINE",
				fontSize = 10
			}
		end
	end
end

for _, unit in next, {"target", "targettarget", "targettargettarget", "focus", "focustarget", "pet", "pettarget", "tank", "assist"} do
	P.unitframe.units[unit].debuffs.growthX = "LEFT"
end
P.unitframe.units.target.buffs.growthX = "LEFT"
P.unitframe.units.arena.debuffs.desaturate = false

--Cooldown
P.cooldown = {
	threshold = 3,
	roundTime = true,
	targetAura = true,
	hideBlizzard = false,
	useIndicatorColor = false,

	hideNumbers = false,
	minDuration = 1500, -- ms
	position = 'CENTER',
	offsetX = 0,
	offsetY = 0,

	expiringColor = { r = 1, g = 0.2, b = 0.2 },
	secondsColor = { r = 1, g = 1, b = 0.2 },
	minutesColor = { r = 1, g = 1, b = 1 },
	hoursColor = { r = 0.4, g = 1, b = 1 },
	daysColor = { r = 0.4, g = 0.4, b = 1 },

	expireIndicator = { r = 0.8, g = 0.8, b = 0.8 },
	secondsIndicator = { r = 0.8, g = 0.8, b = 0.8 },
	minutesIndicator = { r = 0.8, g = 0.8, b = 0.8 },
	hoursIndicator = { r = 0.8, g = 0.8, b = 0.8 },
	daysIndicator = { r = 0.8, g = 0.8, b = 0.8 },
	hhmmColorIndicator = { r = 1, g = 1, b = 1 },
	mmssColorIndicator = { r = 1, g = 1, b = 1 },

	checkSeconds = false,
	targetAuraDuration = 3600,
	modRateColor = { r = 0.6, g = 1, b = 0.4 },
	hhmmColor = { r = 0.43, g = 0.43, b = 0.43 },
	mmssColor = { r = 0.56, g = 0.56, b = 0.56 },
	hhmmThreshold = -1,
	mmssThreshold = -1,

	fonts = {
		enable = false,
		font = 'PT Sans Narrow',
		fontOutline = 'OUTLINE',
		fontSize = 18,
	},
}

--Actionbar
local ACTION_SLOTS = _G.NUM_PET_ACTION_SLOTS or 10
local STANCE_SLOTS = _G.NUM_STANCE_SLOTS or 10

P.actionbar = {
	colorSwipeNormal = { r = 0, g = 0, b = 0, a = 0.8 },
	hotkeyTextPosition = 'TOPRIGHT',
	macroTextPosition = 'TOPRIGHT',
	countTextPosition = 'BOTTOMRIGHT',
	countTextXOffset = 0,
	countTextYOffset = 2,
	desaturateOnCooldown = false,
	equippedItem = false,
	equippedItemColor = { r = 0.4, g = 1.0, b = 0.4 },
	flashAnimation = false,
	flyoutSize = 32, -- match buttonsize default, blizz default is 28
	font = 'Homespun',
	fontColor = { r = 1, g = 1, b = 1 },
	fontOutline = 'MONOCHROMEOUTLINE',
	fontSize = 10,
	globalFadeAlpha = 0,
	handleOverlay = true,
	keyDown = false,
	lockActionBars = true,
	movementModifier = 'SHIFT',
	noPowerColor = { r = 0.5, g = 0.5, b = 1 },
	noRangeColor = { r = 0.8, g = 0.1, b = 0.1 },
	notUsableColor = { r = 0.4, g = 0.4, b = 0.4 },
	checkSelfCast = true,
	checkFocusCast = true,
	rightClickSelfCast = false,
	transparent = false,
	usableColor = { r = 1, g = 1, b = 1 },
	useRangeColorText = false,
	barPet = {
		enabled = true,
		mouseover = false,
		clickThrough = false,
		buttons = ACTION_SLOTS,
		buttonsPerRow = 1,
		point = 'TOPRIGHT',
		backdrop = true,
		heightMult = 1,
		widthMult = 1,
		keepSizeRatio = true,
		buttonSize = 32,
		buttonHeight = 32,
		buttonSpacing = 2,
		backdropSpacing = 2,
		alpha = 1,
		inheritGlobalFade = false,
		visibility = "[pet,novehicleui,nobonusbar:5] show;hide"
	},
	stanceBar = {
		enabled = true,
		style = 'darkenInactive',
		mouseover = false,
		clickThrough = false,
		buttonsPerRow = STANCE_SLOTS,
		buttons = STANCE_SLOTS,
		point = 'TOPLEFT',
		backdrop = false,
		heightMult = 1,
		widthMult = 1,
		keepSizeRatio = true,
		buttonSize = 32,
		buttonHeight = 32,
		buttonSpacing = 2,
		backdropSpacing = 2,
		alpha = 1,
		inheritGlobalFade = false,
		visibility = "[vehicleui] hide; show"
	},
	totemBar = {
		enable = true,
		alpha = 1,
		spacing = 4,
		keepSizeRatio = true,
		buttonSize = 32,
		buttonHeight = 32,
		flyoutDirection = 'UP',
		flyoutSize = 28,
		flyoutHeight = 28,
		flyoutSpacing = 2,
		font = 'PT Sans Narrow',
		fontOutline = 'OUTLINE',
		fontSize = 12,
		mouseover = false,
		visibility = '[vehicleui] hide;show',
		frameStrata = 'LOW',
		frameLevel = 5,
	},
	microbar = {
		enabled = false,
		mouseover = false,
		useIcons = true,
		buttonsPerRow = 12,
		buttonSize = 20,
		keepSizeRatio = false,
		point = 'TOPLEFT',
		buttonHeight = 28,
		buttonSpacing = 2,
		alpha = 1,
		visibility = 'show',
		backdrop = false,
		backdropSpacing = 2,
		heightMult = 1,
		widthMult = 1,
		frameStrata = 'LOW',
		frameLevel = 1,
	},
	vehicleExitButton = {
		enable = true,
		size = 32,
		level = 1,
		strata = 'MEDIUM',
	}
}

local AB_Bar = {
	enabled = false,
	mouseover = false,
	clickThrough = false,
	keepSizeRatio = true,
	buttons = 12,
	buttonsPerRow = 12,
	point = 'BOTTOMLEFT',
	backdrop = false,
	heightMult = 1,
	widthMult = 1,
	buttonSize = 32,
	buttonHeight = 32,
	buttonSpacing = 2,
	backdropSpacing = 2,
	alpha = 1,
	inheritGlobalFade = false,
	showGrid = true,
	flyoutDirection = 'AUTOMATIC',
	paging = {},
	countColor = { r = 1, g = 1, b = 1 },
	countFont = 'Homespun',
	countFontOutline = 'MONOCHROMEOUTLINE',
	countFontSize = 10,
	countFontXOffset = 0,
	countFontYOffset = 2,
	counttext = true,
	countTextPosition = 'BOTTOMRIGHT',
	hotkeyColor = { r = 1, g = 1, b = 1 },
	hotkeyFont = 'Homespun',
	hotkeyFontOutline = 'MONOCHROMEOUTLINE',
	hotkeyFontSize = 10,
	hotkeytext = true,
	hotkeyTextPosition = 'TOPRIGHT',
	hotkeyTextXOffset = 0,
	hotkeyTextYOffset = -3,
	macroColor = { r = 1, g = 1, b = 1 },
	macrotext = false,
	macroFont = 'Homespun',
	macroFontOutline = 'MONOCHROMEOUTLINE',
	macroFontSize = 10,
	macroTextPosition = 'TOPRIGHT',
	macroTextXOffset = 0,
	macroTextYOffset = -3,
	useCountColor = false,
	useHotkeyColor = false,
	useMacroColor = false,
	frameStrata = 'LOW',
	frameLevel = 1,
}
for i = 1, 10 do
	local barN = 'bar'..i
	P.actionbar[barN] = CopyTable(AB_Bar)

	P.actionbar[barN].visibility = '[vehicleui] hide; show'
end

for _, bar in next, {'barPet', 'stanceBar', 'vehicleExitButton'} do
	local db = P.actionbar[bar]
	db.frameStrata = 'LOW'
	db.frameLevel = 1

	if bar == 'barPet' then
		db.countColor = { r = 1, g = 1, b = 1 }
		db.countFont = 'Homespun'
		db.countFontOutline = 'MONOCHROMEOUTLINE'
		db.countFontSize = 10
		db.countFontXOffset = 0
		db.countFontYOffset = 2
		db.counttext = true
		db.countTextPosition = 'BOTTOMRIGHT'
		db.useCountColor = false
	end

	db.hotkeyColor = { r = 1, g = 1, b = 1 }
	db.hotkeyFont = 'Homespun'
	db.hotkeyFontOutline = 'MONOCHROMEOUTLINE'
	db.hotkeyFontSize = 10
	db.hotkeytext = true
	db.hotkeyTextPosition = 'TOPRIGHT'
	db.hotkeyTextXOffset = 0
	db.hotkeyTextYOffset = -3
	db.useHotkeyColor = false
end

P.actionbar.bar1.enabled = true
P.actionbar.bar1.visibility = ''

P.actionbar.bar1.paging.ROGUE = '[bonusbar:1] 7; [bonusbar:2] 8;'
P.actionbar.bar1.paging.WARLOCK = '[form:2] 7;' -- Metamorphosis is form 2 on 3.3.5a
P.actionbar.bar1.paging.DRUID = '[bonusbar:1,nostealth] 7; [bonusbar:1,stealth] 8; [bonusbar:2] 10; [bonusbar:3] 9; [bonusbar:4] 10;'
P.actionbar.bar1.paging.PRIEST = '[bonusbar:1] 7;'
P.actionbar.bar1.paging.WARRIOR = '[bonusbar:1] 7; [bonusbar:2] 8; [bonusbar:3] 9;'

P.actionbar.bar3.enabled = true
P.actionbar.bar3.buttons = 6
P.actionbar.bar3.buttonsPerRow = 6

P.actionbar.bar4.enabled = true
P.actionbar.bar4.buttonsPerRow = 1
P.actionbar.bar4.point = 'TOPRIGHT'
P.actionbar.bar4.backdrop = true

P.actionbar.bar5.enabled = true
P.actionbar.bar5.buttons = 6
P.actionbar.bar5.buttonsPerRow = 6

local UF_StrataAndLevel = {
	useCustomStrata = false,
	frameStrata = "LOW",
	useCustomLevel = false,
	frameLevel = 1
}

local UF_Auras = {
	enable = false,
	filter = "HELPFUL",
	anchorPoint = "TOPLEFT",
	attachTo = "FRAME",
	clickThrough = false,
	countPosition = "BOTTOMRIGHT",
	countFont = "PT Sans Narrow",
	countFontOutline = "OUTLINE",
	countFontSize = 12,
	countXOffset = 0,
	countYOffset = 2,
	durationPosition = "CENTER",
	desaturate = true,
	stackAuras = true,
	growthX = "RIGHT",
	growthY = "UP",
	numrows = 1,
	perrow = 8,
	sortDirection = "DESCENDING",
	sortMethod = "TIME_REMAINING",
	xOffset = 0,
	yOffset = 0,
	minDuration = 0,
	maxDuration = 0,
	priority = "",
	sizeOverride = 0,
	keepSizeRatio = true,
	height = 30,
	spacing = 1,
	tooltipAnchorType = "ANCHOR_BOTTOMRIGHT",
	tooltipAnchorX = 5,
	tooltipAnchorY = -5
}

local function UF_SubGroup(group)
	group.threatStyle = "GLOW"
	group.threatPrimary = true
	group.disableMouseoverGlow = false
	group.disableTargetGlow = true
	group.disableFocusGlow = true
	group.name.attachTextTo = "Health"
end

for unit, db in next, P.unitframe.units do
	db.strataAndLevel = CopyTable(UF_StrataAndLevel)

	if db.buffs then
		db.auras = CopyTable(UF_Auras)
		db.auras.strataAndLevel = CopyTable(UF_StrataAndLevel)
		db.auras.sourceText = CopyTable(db.buffs.sourceText)
	end

	if db.power and not db.power.strataAndLevel then
		db.power.strataAndLevel = CopyTable(UF_StrataAndLevel)
	end

	if not db.buffIndicator and (unit == "player" or unit == "target" or unit == "focus" or unit == "boss") then
		db.buffIndicator = { enable = false, size = 8, fontSize = 10 }
	end

	if db.petsGroup then
		db.petsGroup.buffIndicator = { enable = false, size = 8, fontSize = 10, petSpecific = false }
		UF_SubGroup(db.petsGroup)
	end

	if db.targetsGroup then
		UF_SubGroup(db.targetsGroup)
	end

	for _, info in next, { db, db.petsGroup } do
		if info.buffIndicator then
			info.buffIndicator.profileSpecific = false
			info.buffIndicator.countFont = "PT Sans Narrow"
			info.buffIndicator.countFontOutline = "OUTLINE"
			info.buffIndicator.countFontSize = 12
		end
	end

	if unit == "pet" or unit == "raidpet" then
		db.buffIndicator.petSpecific = false
	end

	if unit == "player" or unit == "target" or unit == "focus" or unit == "pet" or unit == "boss" or unit == "party" or unit == "raid" or unit == "raid40" or unit == "raidpet" or unit == "tank" or unit == "assist" then
		db.debuffHighlight = { enable = true }
	end

	if db.threatStyle then
		db.threatPrimary = true
	end

	if unit == "target" or unit == "focus" then
		db.threatPlayer = false
	end

	if unit == "tank" or unit == "assist" then
		db.growthY = "UP"
		db.verticalSpacing = 7
		db.customTexts = {}
		db.health = {
			attachTextTo = "Health",
			position = "RIGHT",
			text_format = "",
			xOffset = -2,
			yOffset = 0
		}
	end

	if unit == "tank" or unit == "assist" or unit == "boss" or unit == "arena" then
		db.health.orientation = "HORIZONTAL"
	end

	if unit == "player" or unit == "target" then
		db.resurrectIcon = CopyTable(P.unitframe.units.party.resurrectIcon)
	elseif unit == "raid40" then
		db.roleIcon = CopyTable(P.unitframe.units.raid.roleIcon)
		db.roleIcon.enable = false
	end

	if db.castbar then
		db.castbar.mergeCrafts = true

		if db.castbar.displayTarget == nil then
			db.castbar.displayTarget = false
			db.castbar.displayTargetClass = true
		end
	end

	if db.health then
		db.health.reverseFill = false
		db.health.smoothbars = false
	end

	if db.power then
		db.power.reverseFill = false
		db.power.smoothbars = false
	end

	if db.portrait then
		db.portrait.keepSizeRatio = true
		db.portrait.xOffset = 0
		db.portrait.yOffset = 0
	end

	if not db.healPrediction then
		db.healPrediction = { enable = unit == "focustarget" or unit == "pettarget" }
	end

	db.healPrediction.anchorPoint = "BOTTOM"
	db.healPrediction.height = -1

	if db.petsGroup then
		db.petsGroup.healPrediction = CopyTable(db.healPrediction)
		db.petsGroup.healPrediction.enable = false
		db.petsGroup.raidicon = CopyTable(db.targetsGroup.raidicon)
	end

	if unit == "target" or unit == "boss" or unit == "arena" or unit == "tank" or unit == "assist" then
		db.middleClickFocus = unit == "target"
	end

	if unit == "target" then
		db.raidRoleIcons = CopyTable(P.unitframe.units.player.raidRoleIcons)
	elseif unit == "pet" or unit == "pettarget" then
		db.raidicon = CopyTable(P.unitframe.units.target.raidicon)
	end

	if unit == "target" or unit == "focus" or unit == "party" or unit == "raid" or unit == "raid40" then
		db.CombatIcon = CopyTable(P.unitframe.units.player.CombatIcon)
		db.CombatIcon.enable = unit == "target" or unit == "focus"
	end

	if db.raidRoleIcons then
		db.raidRoleIcons.combatHide = false
		db.raidRoleIcons.xOffset = 0
		db.raidRoleIcons.yOffset = 4
		db.raidRoleIcons.scale = 1
	end

	if db.fader then
		db.fader.instanceDifficulties = {
			none = false,
			dungeonNormal = false,
			dungeonHeroic = false,
			raidNormal = false,
			raidHeroic = false
		}
	end
end

P.unitframe.units.target.auras.enable = true
P.unitframe.units.target.auras.anchorPoint = "RIGHT"
P.unitframe.units.target.auras.filter = "HARMFUL"
P.unitframe.units.target.auras.perrow = 4
P.unitframe.units.target.auras.priority = "Blacklist,CCDebuffs"
P.unitframe.units.target.auras.sizeOverride = 48
P.unitframe.units.target.auras.xOffset = 2

P.unitframe.units.player.RestIcon.hideAtMaxLevel = false
P.unitframe.units.player.power.EnergyManaRegen = false
P.unitframe.units.player.classbar.smoothbars = false

do -- cooldown stuff
	P.actionbar.cooldown = CopyTable(P.cooldown)
	P.actionbar.cooldown.expiringColor = { r = 1, g = 0.2, b = 0.2 }
	P.actionbar.cooldown.secondsColor = { r = 1, g = 1, b = 1 }
	P.actionbar.cooldown.hoursColor = { r = 1, g = 1, b = 1 }
	P.actionbar.cooldown.daysColor = { r = 1, g = 1, b = 1 }

	P.actionbar.cooldown.targetAuraColor = { r = 1, g = 0.6, b = 0.1 }
	P.actionbar.cooldown.expiringAuraColor = { r = 1, g = 0.4, b = 0.1 }

	P.actionbar.cooldown.targetAuraIndicator = { r = 0.6, g = 0.6, b = 0.6 }
	P.actionbar.cooldown.expiringAuraIndicator = { r = 0.6, g = 0.6, b = 0.6 }

	P.auras.cooldown = CopyTable(P.actionbar.cooldown)
	P.bags.cooldown = CopyTable(P.actionbar.cooldown)
	P.nameplates.cooldown = CopyTable(P.actionbar.cooldown)
	P.unitframe.cooldown = CopyTable(P.actionbar.cooldown)

	P.WeakAuras = {} -- native cooldown support with our module
	P.WeakAuras.cooldown = CopyTable(P.actionbar.cooldown)
	P.WeakAuras.cooldown.override = false

	-- color override
	P.auras.cooldown.override = false
	P.bags.cooldown.override = false
	P.actionbar.cooldown.override = true
	P.nameplates.cooldown.override = true
	P.unitframe.cooldown.override = true

	-- auras doesn't have a reverse option
	P.actionbar.cooldown.reverse = false
	P.nameplates.cooldown.reverse = false
	P.unitframe.cooldown.reverse = false
	P.bags.cooldown.reverse = false

	-- cooldown animation (nameplates have this in the aura settings)
	P.actionbar.cooldown.reverseCooldown = false
	P.unitframe.cooldown.reverseCooldown = true
	P.bags.cooldown.reverseCooldown = false

	-- flash when a cooldown finishes
	for _, db in next, { P.cooldown, P.actionbar.cooldown, P.bags.cooldown } do
		db.hideBling = false
		db.altBling = false
	end

	-- these are kept inside of the global table, as they have no table of their own
	local aurabars, totemtracker = CopyTable(P.auras.cooldown), CopyTable(P.auras.cooldown)
	P.cooldown.auraindicator = { reverseCooldown = true }
	P.cooldown.aurabars = aurabars
	P.cooldown.aurabars.override = true
	P.cooldown.totemtracker = totemtracker
	P.cooldown.totemtracker.reverse = false
	P.cooldown.totemtracker.reverseCooldown = true

	-- auras don't have override font settings
	P.auras.cooldown.fonts = nil
	P.cooldown.aurabars.fonts = nil

	-- we gonna need this on by default :3
	P.cooldown.enable = true
end

--Mover positions that are set inside the installation process. ALL is used still to prevent people from getting pissed off
--This allows movers positions to be reset to whatever profile is being used
E.LayoutMoverPositions = {
	ALL = {
		AlertFrameMover = 'TOP,ElvUIParent,TOP,0,-20',
		ArenaHeaderMover = 'BOTTOMRIGHT,ElvUIParent,RIGHT,-106,-166',
		BelowMinimapContainerMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-4,-274',
		BNETMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-4,-274',
		BossHeaderMover = 'BOTTOMRIGHT,ElvUIParent,RIGHT,-106,-166',
		BuffsMover = 'TOPRIGHT,ElvUI_MinimapHolder,TOPLEFT,-7,0',
		DebuffsMover = 'BOTTOMRIGHT,ElvUI_MinimapHolder,BOTTOMLEFT,-7,0',
		DurabilityFrameMover = 'TOPLEFT,ElvUIParent,TOPLEFT,141,-4',
		ElvAB_1 = 'BOTTOM,ElvUIParent,BOTTOM,-1,191',
		ElvAB_2 = 'BOTTOM,ElvUIParent,BOTTOM,0,4',
		ElvAB_3 = 'BOTTOM,ElvUIParent,BOTTOM,-1,139',
		ElvAB_4 = 'RIGHT,ElvUIParent,RIGHT,-4,0',
		ElvAB_6 = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,264',
		ElvUF_AssistMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-250',
		ElvUF_FocusCastbarMover = 'TOPLEFT,ElvUF_Focus,BOTTOMLEFT,0,-1',
		ElvUF_FocusMover = 'BOTTOM,ElvUIParent,BOTTOM,342,60',
		ElvUF_PartyMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,269',
		ElvUF_PetCastbarMover = 'TOPLEFT,ElvUF_Pet,BOTTOMLEFT,0,-1',
		ElvUF_PetMover = 'BOTTOM,ElvUIParent,BOTTOM,-342,101',
		ElvUF_PlayerCastbarMover = 'BOTTOM,ElvUIParent,BOTTOM,-1,95',
		ElvUF_PlayerMover = 'BOTTOM,ElvUIParent,BOTTOM,-342,139',
		ElvUF_Raid40Mover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,269',
		ElvUF_RaidMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,269',
		ElvUF_TankMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-180',
		ElvUF_TargetCastbarMover = 'BOTTOM,ElvUIParent,BOTTOM,-1,243',
		ElvUF_TargetMover = 'BOTTOM,ElvUIParent,BOTTOM,342,139',
		ElvUF_TargetTargetMover = 'BOTTOM,ElvUIParent,BOTTOM,342,101',
		ElvUIBagMover = 'BOTTOMRIGHT,RightChatPanel,BOTTOMRIGHT,0,26',
		ElvUIBankMover = 'BOTTOMLEFT,LeftChatPanel,BOTTOMLEFT,0,26',
		ExperienceBarMover = 'BOTTOM,ElvUIParent,BOTTOM,0,44',
		GMMover = 'TOPLEFT,ElvUIParent,TOPLEFT,251,-5',
		LeftChatMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,4',
		LootFrameMover = 'TOPLEFT,ElvUIParent,TOPLEFT,419,-187',
		LossControlMover = 'BOTTOM,ElvUIParent,BOTTOM,-1,507',
		MinimapMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-3,-3',
		MirrorTimer1Mover = 'TOP,ElvUIParent,TOP,-1,-96',
		ObjectiveFrameMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-163,-325',
		PetAB = 'RIGHT,ElvUIParent,RIGHT,-4,0',
		PetExperienceBarMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-2,-251',
		QueueStatusMover = 'BOTTOMRIGHT,ElvUI_MinimapHolder,BOTTOMRIGHT,-5,25',
		ReputationBarMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-2,-243',
		RightChatMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,4',
		ShiftAB = 'BOTTOM,ElvUIParent,BOTTOM,0,58',
		SocialMenuMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-187',
		ThreatBarMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,4',
		TooltipMover = 'BOTTOMRIGHT,RightChatToggleButton,BOTTOMRIGHT,0,0',
		TotemTrackerMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,491,4',
		VehicleLeaveButton = 'BOTTOM,ElvUIParent,BOTTOM,0,301',
		VehicleSeatMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-4',
	},
	dpsCaster = {
		ElvUF_PlayerCastbarMover = "BOTTOM,ElvUIParent,BOTTOM,0,243",
		ElvUF_TargetCastbarMover = "BOTTOM,ElvUIParent,BOTTOM,0,97",
	},
	healer = {
		ElvUF_PlayerCastbarMover = "BOTTOM,ElvUIParent,BOTTOM,0,243",
		ElvUF_TargetCastbarMover = "BOTTOM,ElvUIParent,BOTTOM,0,97",
		ElvUF_RaidMover = "BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,202,373",
		LootFrameMover = "TOPLEFT,ElvUIParent,TOPLEFT,250,-104"
	},
	anniversary = {
		AlertFrameMover = 'TOP,ElvUIParent,TOP,0,-95',
		ArenaHeaderMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-365,-252',
		BNETMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,279',
		BagsMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,17',
		BossHeaderMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-365,-252',
		BuffsMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-4,-4',
		ClassBarMover = 'BOTTOM,ElvUIParent,BOTTOM,0,80',
		DebuffsMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-4',
		DTPanelCoordsMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-76,49',
		DigSiteProgressBarMover = 'BOTTOM,ElvUIParent,BOTTOM,0,315',
		DurabilityFrameMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-167,-215',
		ElvAB_1 = 'BOTTOM,ElvUIParent,BOTTOM,0,44',
		ElvAB_2 = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-522,49',
		ElvAB_3 = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,433,47',
		ElvAB_4 = 'TOPLEFT,ElvUIParent,TOPLEFT,564,-334',
		ElvAB_5 = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-4,-294',
		ElvAB_6 = 'BOTTOM,ElvUIParent,BOTTOM,-271,431',
		ElvUF_AssistMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-260',
		ElvUF_FocusCastbarMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-572,357',
		ElvUF_FocusMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-572,369',
		ElvUF_FocusTargetMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-513,277',
		ElvUF_PartyMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,279',
		ElvUF_PetCastbarMover = 'BOTTOM,ElvUIParent,BOTTOM,-187,113',
		ElvUF_PetMover = 'BOTTOM,ElvUIParent,BOTTOM,-187,123',
		ElvUF_PlayerCastbarMover = 'BOTTOM,ElvUIParent,BOTTOM,-136,176',
		ElvUF_PlayerMover = 'BOTTOM,ElvUIParent,BOTTOM,-136,187',
		ElvUF_RaidMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,279',
		ElvUF_Raid40Mover = 'TOPLEFT,ElvUIParent,TOPLEFT,192,-295',
		ElvUF_RaidpetMover = 'TOPLEFT,ElvUIParent,BOTTOMLEFT,0,808',
		ElvUF_TankMover = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-186',
		ElvUF_TargetCastbarMover = 'BOTTOM,ElvUIParent,BOTTOM,136,176',
		ElvUF_TargetMover = 'BOTTOM,ElvUIParent,BOTTOM,136,187',
		ElvUF_TargetTargetMover = 'BOTTOM,ElvUIParent,BOTTOM,187,123',
		ElvUIBagMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,49',
		ElvUIBankMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,47',
		ExperienceBarMover = 'TOP,ElvUIParent,TOP,0,-4',
		GMMover = 'TOP,ElvUIParent,TOP,-303,-4',
		PetExperienceBarMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,4',
		LeftChatMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,47',
		LocationMover = 'TOP,ElvUIParent,TOP,0,-7',
		LootFrameMover = 'TOPLEFT,ElvUIParent,TOPLEFT,487,-312',
		LossControlMover = 'BOTTOM,ElvUIParent,BOTTOM,0,382',
		MicroBarAnchor = 'TOP,ElvUIParent,TOP,1,-19',
		MicrobarMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,18',
		MinimapClusterMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,254',
		MinimapMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,49',
		MirrorTimer1Mover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-310,-229',
		MirrorTimer2Mover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-310,-247',
		MirrorTimer3Mover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-310,-265',
		NotificationMover = 'TOP,ElvUIParent,TOP,0,-96',
		ObjectiveFrameMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-79,-293',
		PetAB = 'BOTTOM,ElvUIParent,BOTTOM,0,17',
		PvPMover = 'TOP,ElvUIParent,TOP,0,-28',
		QueueStatusMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-201,49',
		RaidBuffReminderMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,353,16',
		RaidMarkerBarAnchor = 'BOTTOM,ElvUIParent,BOTTOM,0,57',
		ReputationBarMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,4',
		RequestStopButton = 'TOP,ElvUIParent,TOP,0,-161',
		RightChatMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-233,26',
		ShiftAB = 'BOTTOM,ElvUIParent,BOTTOM,0,17',
		SquareMinimapBar = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-2,-185',
		SquareMinimapButtonBarMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-4,-280',
		TargetPortraitMover = 'BOTTOM,ElvUIParent,BOTTOM,365,163',
		TargetPowerBarMover = 'BOTTOM,ElvUIParent,BOTTOM,231,215',
		ThreatBarMover = 'BOTTOM,ElvUIParent,BOTTOM,0,4',
		TooltipMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,255',
		TotemBarMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,560,31',
		TotemTrackerMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,534,4',
		UIErrorsFrameMover = 'TOP,ElvUIParent,TOP,0,-195',
		VehicleLeaveButton = 'BOTTOM,ElvUIParent,BOTTOM,0,145',
		VehicleSeatMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-587,23',
		ZoneAbility = 'BOTTOM,ElvUIParent,BOTTOM,-323,139',
	}
}