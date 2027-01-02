--[[
	Nameplate Filter

	Add the nameplates name that you do NOT want to see.
]]
local E, L, V, P, G = unpack(ElvUI)

G.nameplates.filters = {
	ElvUI_Boss = {
		triggers = {
			level = true,
			curlevel = -1,
			priority = 2
		},
		actions = {
			usePortrait = true,
			scale = 1.15
		}
	},
	ElvUI_Target = {
		triggers = {
			isTarget = true
		},
		actions = {
			scale = 1.2
		}
	},
	ElvUI_NonTarget = {
		triggers = {
			notTarget = true,
			requireTarget = true,
			nameplateType = {
				enable = true,
				friendlyPlayer = true,
				friendlyNPC = true,
				enemyPlayer = true,
				enemyNPC = true
			}
		},
		actions = {
			alpha = 50
		}
	},
	ElvUI_Below20 = {
		triggers = {
			healthThreshold = true,
			underHealthThreshold = 0.2,
			nameplateType = {
				enable = true,
				enemyNPC = true,
				friendlyNPC = true
			}
		},
		actions = {
			tags = {
				name = '[healthcolor][name][ || >perhp<%]'
			}
		}
	},
	ElvUI_Below20_Players = {
		triggers = {
			healthThreshold = true,
			underHealthThreshold = 0.2,
			nameplateType = {
				enable = true,
				enemyPlayer = true,
				friendlyPlayer = true
			}
		},
		actions = {
			tags = {
				name = '[spec:icon< ][healthcolor][name][ || >perhp<%]'
			}
		}
	},
	ElvUI_Totem = {
		triggers = {
			totems = {
				enable = true
			}
		},
		actions = {
			iconOnly = true
		}
	},
}

E.StyleFilterDefaults = {
	triggers = {
		priority = 1,
		isTarget = false,
		notTarget = false,
		requireTarget = false,
		noTarget = false,
		targetMe = false,
		notTargetMe = false,
		isFocus = false,
		notFocus = false,
		level = false,
		negativeMatch = false,
		items = {},
		slots = {},
		known = {
			notKnown = false,
			spells = {}
		},
		class = {}, -- this can stay empty we only will accept values that exist
		casting = {
			isCasting = false,
			isChanneling = false,
			notCasting = false,
			notChanneling = false,
			interruptible = false,
			notSpell = false,
			spells = {}
		},
		role = {
			tank = false,
			healer = false,
			damager = false
		},
		unitRole = {
			tank = false,
			healer = false,
			damager = false
		},
		faction = {
			Alliance = false,
			Horde = false,
			Neutral = false
		},
		classification = {
			worldboss = false,
			rareelite = false,
			elite = false,
			rare = false,
			normal = false,
			trivial = false
		},
		raidTarget = {
			star = false,
			circle = false,
			diamond = false,
			triangle = false,
			moon = false,
			square = false,
			cross = false,
			skull = false
		},
		threat = {
			enable = false,
			good = false,
			goodTransition = false,
			badTransition = false,
			bad = false,
			offTank = false,
			offTankGoodTransition = false,
			offTankBadTransition = false
		},
		curlevel = 0,
		maxlevel = 0,
		minlevel = 0,
		amountAbove = 0,
		amountBelow = 0,
		healthThreshold = false,
		healthUsePlayer = false,
		underHealthThreshold = 0,
		overHealthThreshold = 0,
		powerThreshold = false,
		powerUsePlayer = true, -- filters from before this was an option use the player
		underPowerThreshold = 0,
		overPowerThreshold = 0,
		names = {},
		creatureType = {
			enable = false,
			Aberration = false,
			Beast = false,
			Critter = false,
			Demon = false,
			Dragonkin = false,
			Elemental = false,
			['Gas Cloud'] = false,
			Giant = false,
			Humanoid = false,
			Mechanical = false,
			['Not specified'] = false,
			Totem = false,
			Undead = false,
			['Wild Pet'] = false,
			['Non-combat Pet'] = false
		},
		nameplateType = {
			enable = false,
			friendlyPlayer = false,
			friendlyNPC = false,
			enemyPlayer = false,
			enemyNPC = false
		},
		reactionType = {
			enabled = false,
			reputation = false,
			hated = false,
			hostile = false,
			unfriendly = false,
			neutral = false,
			friendly = false,
			honored = false,
			revered = false,
			exalted = false
		},
		instanceType = {
			none = false,
			sanctuary = false,
			party = false,
			raid = false,
			arena = false,
			pvp = false
		},
		location = {
			zoneNamesEnabled = false,
			zoneNames = {},
			subZoneNamesEnabled = false,
			subZoneNames = {}
		},
		keyMod = {
			enable = false,
			Modifier = false,
			Shift = false,
			Alt = false,
			Control = false,
			LeftShift = false,
			LeftAlt = false,
			LeftControl = false,
			RightShift = false,
			RightAlt = false,
			RightControl = false
		},
		instanceDifficulty = {
			dungeon = {
				normal = false,
				heroic = false
			},
			raid = {
				normal = false,
				heroic = false
			}
		},
		cooldowns = {
			names = {},
			mustHaveAll = false
		},
		buffs = {
			mustHaveAll = false,
			missing = false,
			names = {},
			minTimeLeft = 0,
			maxTimeLeft = 0,
			hasStealable = false,
			hasNoStealable = false,
			onMe = false,
			onPet = false,
			fromMe = false,
			fromPet = false
		},
		debuffs = {
			mustHaveAll = false,
			missing = false,
			names = {},
			minTimeLeft = 0,
			maxTimeLeft = 0,
			hasDispellable = false,
			hasNoDispellable = false,
			onMe = false,
			onPet = false,
			fromMe = false,
			fromPet = false
		},
		totems = {
			enable = false,
			a1 = true, a2 = true, a3 = true, a4 = true, a5 = true,
			e1 = true, e2 = true, e3 = true, e4 = true, e5 = true, e6 = true,
			f1 = true, f2 = true, f3 = true, f4 = true, f5 = true, f6 = true,
			w1 = true, w2 = true, w3 = true, w4 = true, w5 = true,
			o1 = true
		},
		uniqueUnits = {
			enable = false,
			u1 = true, u2 = true
		},
		inCombat = false,
		outOfCombat = false,
		inVehicle = false,
		outOfVehicle = false,
		isResting = false,
		notResting = false,
		inParty = false,
		notInParty = false,
		inRaid = false,
		notInRaid = false,
		inMyGuild = false,
		notMyGuild = false,
		isTapDenied = false,
		isNotTapDenied = false,
		isTrivial = false,
		notTrivial = false,
		isPet = false,
		isNotPet = false,
		isOthersPet = false,
		notOthersPet = false,
		isPlayerControlled = false,
		isNotPlayerControlled = false,
		isPossessed = false,
		notPossessed = false,
		isCharmed = false,
		notCharmed = false,
		isConnected = false,
		notConnected = false,
		isPvP = false,
		isNotPvP = false,
		playerCanAttack = false,
		playerCanNotAttack = false,
		hasTitleNPC = false,
		noTitleNPC = false,
		isQuest = false,
		notQuest = false,
		inCombatUnit = false,
		outOfCombatUnit = false,
		inVehicleUnit = false,
		outOfVehicleUnit = false
	},
	actions = {
		color = {
			health = false,
			healthClass = false,
			power = false,
			powerClass = false,
			border = false,
			borderClass = false,
			name = false,
			castbar = false,
			healthColor = {r = 1, g = 1, b = 1, a = 1},
			powerColor = {r = 1, g = 1, b = 1, a = 1},
			borderColor = {r = 1, g = 1, b = 1, a = 1},
			nameColor = {r = 1, g = 1, b = 1, a = 1},
			castbarColor = {r = 1, g = 1, b = 1, a = 1}
		},
		texture = {
			enable = false,
			texture = 'ElvUI Norm'
		},
		flash = {
			enable = false,
			class = false,
			color = {r = 1, g = 1, b = 1, a = 1},
			speed = 4
		},
		glow = {
			enable = false,
			useColor = true, -- not a real option
			frameLevel = 5, -- not a real option
			color = {0.09, 0.52, 0.82, 0.9}, -- lib uses old index table
			style = 'Pixel Glow',
			speed = 0.3,
			lines = 8,
			size = 1
		},
		tags = {
			name = '',
			level = '',
			title = '',
			health = '',
			power = ''
		},
		sound = {
			enable = false,
			overlap = false,
			soundFile = ''
		},
		hide = false,
		nameOnly = false,
		usePortrait = false,
		icon = false,
		iconOnly = false,
		scale = 1.0,
		alpha = -1
	}
}

G.nameplates.specialFilters = {
	Mount = true,
	Personal = true,
	NonPersonal = true,
	Dispellable = true,
	NotDispellable = true,
	blockMount = true,
	blockNonPersonal = true,
	blockNoDuration = true,
	blockDispellable = true,
	blockNotDispellable = true
}