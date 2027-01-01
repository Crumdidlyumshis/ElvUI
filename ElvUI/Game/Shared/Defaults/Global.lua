local E, L, V, P, G = unpack(ElvUI)

--Global Settings
G.general = {
	UIScale = 0.64,
	locale = E:GetLocale(),
	eyefinity = false,
	ultrawide = false,
	smallerWorldMap = true,
	allowDistributor = false,
	smallerWorldMapScale = 0.9,
	fadeMapWhenMoving = true,
	mapAlphaWhenMoving = 0.2,
	fadeMapDuration = 0.2,
	WorldMapCoordinates = {
		enable = true,
		position = 'BOTTOMLEFT',
		xOffset = 0,
		yOffset = 0
	},
	AceGUI = {
		width = 1024,
		height = 768
	},
	disableTutorialButtons = true
}

G.chat = {
	classColorMentionExcludedNames = {}
}

G.bags = {
	ignoredItems = {}
}

G.datatexts = {
	customPanels = {},
	customCurrencies = {},
	settings = {
		Agility = { Label = '', NoLabel = false },
		Armor = { Label = '', NoLabel = false },
		['Attack Power'] = { Label = '', NoLabel = false },
		Avoidance = { Label = '', NoLabel = false, decimalLength = 1 },
		Bags = { textFormat = 'USED_TOTAL', Label = '', NoLabel = false },
		CallToArms = { Label = '', NoLabel = false },
		Combat = { TimeFull = true, NoLabel = false },
		CombatIndicator = { OutOfCombat = '', InCombat = '', OutOfCombatColor = {r = 0, g = 0.8, b = 0}, InCombatColor = {r = 0.8, g = 0, b = 0} },
		Currencies = { goldFormat = 'BLIZZARD', goldCoins = true, displayedCurrency = 'BACKPACK', displayStyle = 'ICON', tooltipData = {}, idEnable = {}, headers = true, maxCurrency = false },
		Crit = { Label = '', NoLabel = false, decimalLength = 1 },
		Durability = { Label = '', NoLabel = false, percThreshold = 30, goldFormat = 'BLIZZARD', goldCoins = true },
		DualSpecialization = { NoLabel = false },
		ElvUI = { Label = '' },
		['Equipment Sets'] = { Label = '', NoLabel = false, NoIcon = false },
		Experience = { textFormat = 'CUR' },
		Friends = {
			Label = '', NoLabel = false,
			--status
			hideAFK = false,
			hideDND = false,
		},
		Gold = { goldFormat = 'BLIZZARD', goldCoins = true },
		Guild = { Label = '', NoLabel = false },
		Haste = { Label = '', NoLabel = false, decimalLength = 1 },
		Hit = { Label = '', NoLabel = false, decimalLength = 1 },
		Intellect = { Label = '', NoLabel = false},
		['Item Level'] = { onlyEquipped = false, rarityColor = true },
		Location = { showZone = true, showSubZone = true, showContinent = false, color = 'REACTION', customColor = {r = 1, g = 1, b = 1} },
		Mastery = { Label = '', NoLabel = false, decimalLength = 1 },
		MovementSpeed = { Label = '', NoLabel = false, decimalLength = 1 },
		Reputation = { textFormat = 'CUR' },
		['Talent Specialization'] = { iconSize = 16, iconOnly = false },
		SpellPower = { school = 0 },
		['Spell Crit Chance'] = { school = 0 },
		Speed = { Label = '', NoLabel = false, decimalLength = 1 },
		Stamina = { Label = '', NoLabel = false },
		Strength = { Label = '', NoLabel = false },
		System = { NoLabel = false, ShowOthers = true, latency = 'WORLD', separator = '|', showTooltip = true },
		Time = { time24 = _G.GetCVar('portal') ~= 'en', localTime = true, flashInvite = true, savedInstances = true },
		Versatility = { Label = '', NoLabel = false, decimalLength = 1 },
		Dodge = { decimalLength = 1 },
		Parry = { decimalLength = 1 },
		Block = { decimalLength = 1 },
		['Mana Regen'] = { Label = '', NoLabel = false, decimalLength = 1 },
		HealPower = { Label = '', NoLabel = false },
		['Spell Hit'] = { Label = '', NoLabel = false, decimalLength = 0 }
	},
	newPanelInfo = {
		growth = 'HORIZONTAL',
		width = 300,
		height = 22,
		frameStrata = 'LOW',
		numPoints = 3,
		frameLevel = 1,
		backdrop = true,
		panelTransparency = false,
		mouseover = false,
		border = true,
		textJustify = 'CENTER',
		visibility = '[vehicleui] hide;show',
		tooltipAnchor = 'ANCHOR_TOPLEFT',
		tooltipXOffset = -17,
		tooltipYOffset = 4,
		fonts = {
			enable = false,
			font = 'PT Sans Narrow',
			fontSize = 12,
			fontOutline = 'OUTLINE',
		}
	},
}

G.nameplates = {}

G.unitframe = {
	aurafilters = {},
	aurawatch = {},
	raidDebuffIndicator = {
		instanceFilter = 'RaidDebuffs',
		otherFilter = 'CCDebuffs'
	},
	newCustomText = {
		text_format = '',
		size = 10,
		font = 'Homespun',
		fontOutline = 'MONOCHROMEOUTLINE',
		xOffset = 0,
		yOffset = 0,
		justifyH = 'CENTER',
		attachTextTo = 'Health'
	},
	rangeCheck = {
		FRIENDLY = {
			DEATHKNIGHT = {
				['47541'] = 'Death Coil' -- (40 yards)
			},
			DRUID = {
				['5185'] = 'Healing Touch' -- (40 yards)
			},
			HUNTER = {},
			MAGE = {
				['475'] = 'Remove Curse' -- (40 yards)
			},
			PALADIN = {
				['635'] = 'Holy Light' -- (40 yards)
			},
			PRIEST = {
				['2050'] = 'Lesser Heal' -- (40 yards)
			},
			ROGUE = {
				['57934'] = 'Tricks of the Trade' -- (20 yards)
			},
			SHAMAN = {
				['331'] = 'Healing Wave' -- (40 yards)
			},
			WARLOCK = {
				['5697'] = 'Unending Breath' -- (30 yards)
			},
			WARRIOR = {
				['3411'] = 'Intervene' -- (25 yards)
			}
		},
		ENEMY = {
			DEATHKNIGHT = {
				['49576'] = 'Death Grip' -- (30 yards)
			},
			DRUID = {
				['33786'] = 'Cyclone', -- (20 yards)
				['5176'] = 'Wrath' -- (30 yards)
			},
			HUNTER = {
				['75'] = 'Auto Shot' -- (35 yards)
			},
			MAGE = {
				['2136'] = 'Fire Blast', -- (20 yards)
				['12826'] = 'Polymorph', -- (30 yards)
				['133'] = 'Fireball', -- (35 yards)
				['44614'] = 'Frostfire Bolt' -- (40 yards)
			},
			PALADIN = {
				['20271'] = 'Judgement', -- (10 yards)
				['879'] = 'Exorcism' -- (30 yards)
			},
			PRIEST = {
				['585'] = 'Smite', -- (30 yards)
				['589'] = 'Shadow Word: Pain' -- (30 yards)
			},
			ROGUE = {
				['2094'] = 'Blind', -- (10 yards)
				['26679'] = 'Deadly Throw' -- (30 yards)
			},
			SHAMAN = {
				['51514'] = 'Hex', -- (20 yards)
				['8042'] = 'Earth Shock', -- (25 yards)
				['403'] = 'Lightning Bolt' -- (30 yards)
			},
			WARLOCK = {
				['5782'] = 'Fear', -- (20 yards)
				['686'] = 'Shadow Bolt' -- (30 yards)
			},
			WARRIOR = {
				['5246'] = 'Intimidating Shout', -- (8 yards)
				['100'] = 'Charge', -- (25 yards)
				['355'] = 'Taunt' -- (30 yards)
			}
		},
		RESURRECT = {
			DEATHKNIGHT = {
				['61999'] = 'Raise Ally' -- (30 yards)
			},
			DRUID = {
				['50769'] = 'Revive', -- (30 yards)
				['20484'] = 'Rebirth' -- (30 yards)
			},
			HUNTER = {},
			MAGE = {},
			PALADIN = {
				['7328'] = 'Redemption' -- (30 yards)
			},
			PRIEST = {
				['2006'] = 'Resurrection' -- (40 yards)
			},
			ROGUE = {},
			SHAMAN = {
				['2008'] = 'Ancestral Spirit' -- (30 yards)
			},
			WARLOCK = {},
			WARRIOR = {}
		},
		PET = {
			DEATHKNIGHT = {},
			DRUID = {},
			HUNTER = {
				['136'] = 'Mend Pet' -- (45 yards)
			},
			MAGE = {},
			PALADIN = {},
			PRIEST = {},
			ROGUE = {},
			SHAMAN = {},
			WARLOCK = {
				['755'] = 'Health Funnel' -- (45 yards)
			},
			WARRIOR = {}
		}
	}
}

G.profileCopy = {
	selected = 'Default'
}