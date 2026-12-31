local E, L, V, P, G = unpack(ElvUI)

local pairs = pairs
local IsFalling = IsFalling
local CreateFrame = CreateFrame
local GetUnitSpeed = GetUnitSpeed
local GetRealZoneText = GetRealZoneText
local GetMinimapZoneText = GetMinimapZoneText
local GetCurrentMapAreaID = GetCurrentMapAreaID
local GetCurrentMapDungeonLevel = GetCurrentMapDungeonLevel
local GetMapInfo = GetMapInfo
local GetMapZones = GetMapZones
local GetZoneText = GetZoneText


local MapInfo = {}
E.MapInfo = MapInfo

function E:MapInfo_Update()
	local mapID = GetCurrentMapAreaID()

	local mapInfo = mapID and GetMapZones(mapID)
	MapInfo.name = (mapInfo and mapInfo.name) or GetZoneText() or GetMapInfo() or nil
	MapInfo.mapType = (mapInfo and mapInfo.mapType) or nil
	MapInfo.parentMapID = (mapInfo and mapInfo.parentMapID) or nil

	MapInfo.mapID = mapID or nil
	MapInfo.zoneText = (mapID and E:GetZoneText(mapID)) or nil
	MapInfo.subZoneText = GetMinimapZoneText() or nil
	MapInfo.realZoneText = GetRealZoneText() or nil

	E:MapInfo_CoordsUpdate()
end

local coordsWatcher = CreateFrame('Frame')
function E:MapInfo_CoordsStart()
	MapInfo.coordsWatching = true
	MapInfo.coordsFalling = nil

	coordsWatcher:SetScript('OnUpdate', E.MapInfo_OnUpdate)

	if MapInfo.coordsStopTimer then
		E:CancelTimer(MapInfo.coordsStopTimer)
		MapInfo.coordsStopTimer = nil
	end
end

function E:MapInfo_CoordsStopWatching()
	MapInfo.coordsWatching = nil
	MapInfo.coordsStopTimer = nil
	coordsWatcher:SetScript('OnUpdate', nil)
end

function E:MapInfo_CoordsStop(event)
	if event == 'CRITERIA_UPDATE' then
		if not MapInfo.coordsFalling then return end -- stop if we weren't falling
		if (GetUnitSpeed('player') or 0) > 0 then return end -- we are still moving!
		MapInfo.coordsFalling = nil -- we were falling!
	elseif (GetUnitSpeed('player') or 0) == 0 and IsFalling() then
		MapInfo.coordsFalling = true
		return
	end

	if not MapInfo.coordsStopTimer then
		MapInfo.coordsStopTimer = E:ScheduleTimer('MapInfo_CoordsStopWatching', 0.5)
	end
end

function E:MapInfo_CoordsUpdate()
	if MapInfo.mapID then
		MapInfo.x, MapInfo.y = E:GetPlayerMapPos()
	else
		MapInfo.x, MapInfo.y = nil, nil
	end

	if MapInfo.x and MapInfo.y then
		MapInfo.xText = E:Round(100 * MapInfo.x, 2)
		MapInfo.yText = E:Round(100 * MapInfo.y, 2)
	else
		MapInfo.xText, MapInfo.yText = nil, nil
	end
end

function E:MapInfo_OnUpdate(elapsed)
	if GetUnitSpeed('player') == 0 then return end
	self.lastUpdate = (self.lastUpdate or 0) + elapsed
	if self.lastUpdate > 0.1 then
		E:MapInfo_CoordsUpdate()
		self.lastUpdate = 0
	end
end

local x, y = 0, 0
function E:GetPlayerMapPos()
	x, y = GetPlayerMapPosition('player')
	if not x then return end

	return x, y
end

do -- width and height of each map in yards, by floor; from WorldMapArea.dbc and DungeonMap.dbc
	local mapSizes = {
		Ahnkahet = { [0] = {972.9, 647.9}, [1] = {972.4, 648.3} },
		Alterac = { [0] = {2800, 1866.7} },
		AlteracValley = { [0] = {4237.5, 2825} },
		Arathi = { [0] = {3600, 2400} },
		ArathiBasin = { [0] = {1756.2, 1170.8} },
		Ashenvale = { [0] = {5766.7, 3843.7} },
		Aszhara = { [0] = {5070.8, 3381.2} },
		Azeroth = { [0] = {40741.2, 27149.7} },
		AzjolNerub = { [0] = {1072.9, 714.6}, [1] = {753, 502}, [2] = {293, 195.3}, [3] = {367.5, 245} },
		AzuremystIsle = { [0] = {4070.8, 2714.6} },
		Badlands = { [0] = {2487.5, 1658.3} },
		Barrens = { [0] = {10133.3, 6756.2} },
		BladesEdgeMountains = { [0] = {5425, 3616.7} },
		BlastedLands = { [0] = {3350, 2233.3} },
		BloodmystIsle = { [0] = {3262.5, 2175} },
		BoreanTundra = { [0] = {5764.6, 3843.7} },
		BurningSteppes = { [0] = {2929.2, 1952.1} },
		CoTStratholme = { [0] = {1825, 1216.7}, [1] = {1125.3, 750.2} },
		CrystalsongForest = { [0] = {2722.9, 1814.6} },
		Dalaran = { [1] = {830, 553.3}, [2] = {563.2, 375.5} },
		Darkshore = { [0] = {6550, 4366.7} },
		Darnassis = { [0] = {1058.3, 705.7} },
		DeadwindPass = { [0] = {2500, 1666.7} },
		Desolace = { [0] = {4495.8, 2997.9} },
		Dragonblight = { [0] = {5608.3, 3739.6} },
		DrakTharonKeep = { [0] = {627.1, 418.8}, [1] = {619.9, 413.3}, [2] = {619.9, 413.3} },
		DunMorogh = { [0] = {4925, 3283.3} },
		Durotar = { [0] = {5287.5, 3525} },
		Duskwood = { [0] = {2700, 1800} },
		Dustwallow = { [0] = {5250, 3500} },
		EasternPlaguelands = { [0] = {4031.2, 2687.5} },
		Elwynn = { [0] = {3470.8, 2314.6} },
		EversongWoods = { [0] = {4925, 3283.3} },
		Expansion01 = { [0] = {17464.1, 11642.7} },
		Felwood = { [0] = {5750, 3833.3} },
		Feralas = { [0] = {6950, 4633.3} },
		Ghostlands = { [0] = {3300, 2200} },
		GrizzlyHills = { [0] = {5250, 3500} },
		Gundrak = { [0] = {1143.7, 762.5}, [1] = {905, 603.4} },
		HallsofLightning = { [0] = {3400, 2266.7}, [1] = {566.2, 377.5}, [2] = {708.2, 472.2} },
		HallsofReflection = { [0] = {13000, 8666.7}, [1] = {879, 586} },
		Hellfire = { [0] = {5164.6, 3443.7} },
		Hilsbrad = { [0] = {3200, 2133.3} },
		Hinterlands = { [0] = {3850, 2566.7} },
		HowlingFjord = { [0] = {6045.8, 4031.2} },
		HrothgarsLanding = { [0] = {3677.1, 2452.1} },
		IcecrownCitadel = { [0] = {12200, 8133.3}, [1] = {1355.5, 903.6}, [2] = {1067, 711.3}, [3] = {195.5, 130.3}, [4] = {773.7, 515.8}, [5] = {1148.7, 765.8}, [6] = {373.7, 249.1}, [7] = {293.3, 195.5}, [8] = {247.9, 165.3} },
		IcecrownGlacier = { [0] = {6270.8, 4181.2} },
		Ironforge = { [0] = {790.6, 527.6} },
		IsleofConquest = { [0] = {2650, 1766.7} },
		Kalimdor = { [0] = {36799.8, 24533.2} },
		LakeWintergrasp = { [0] = {2975, 1983.3} },
		LochModan = { [0] = {2758.3, 1839.6} },
		Moonglade = { [0] = {2308.3, 1539.6} },
		Mulgore = { [0] = {5137.5, 3425} },
		Nagrand = { [0] = {5525, 3683.3} },
		Naxxramas = { [0] = {1856.2, 1237.5}, [1] = {1093.8, 729.2}, [2] = {1093.8, 729.2}, [3] = {1200, 800}, [4] = {1200.3, 800.2}, [5] = {2069.8, 1379.9}, [6] = {655.9, 437.3} },
		Netherstorm = { [0] = {5575, 3716.7} },
		NetherstormArena = { [0] = {2270.8, 1514.6} },
		Nexus80 = { [0] = {2600, 1733.3}, [1] = {514.7, 343.1}, [2] = {664.7, 443.1}, [3] = {514.7, 343.1}, [4] = {294.7, 196.5} },
		Northrend = { [0] = {17751.4, 11834.3} },
		Ogrimmar = { [0] = {1402.6, 935.4} },
		PitofSaron = { [0] = {1533.3, 1022.9} },
		Redridge = { [0] = {2170.8, 1447.9} },
		ScarletEnclave = { [0] = {3162.5, 2108.3} },
		SearingGorge = { [0] = {2231.2, 1487.5} },
		ShadowmoonValley = { [0] = {5500, 3666.7} },
		ShattrathCity = { [0] = {1306.2, 870.8} },
		SholazarBasin = { [0] = {4356.2, 2904.2} },
		Silithus = { [0] = {3483.3, 2322.9} },
		SilvermoonCity = { [0] = {1211.5, 806.8} },
		Silverpine = { [0] = {4200, 2800} },
		StonetalonMountains = { [0] = {4883.3, 3256.2} },
		Stormwind = { [0] = {1737.5, 1158.3} },
		StrandoftheAncients = { [0] = {1743.7, 1162.5} },
		Stranglethorn = { [0] = {6381.2, 4254.2} },
		Sunwell = { [0] = {3327.1, 2218.7} },
		SwampOfSorrows = { [0] = {2293.8, 1529.2} },
		Tanaris = { [0] = {6900, 4600} },
		Teldrassil = { [0] = {5091.7, 3393.8} },
		TerokkarForest = { [0] = {5400, 3600} },
		TheArgentColiseum = { [0] = {2600, 1733.3}, [1] = {370, 246.7}, [2] = {740, 493.3} },
		TheExodar = { [0] = {1056.8, 704.7} },
		TheEyeofEternity = { [0] = {3400, 2266.7}, [1] = {430.1, 286.7} },
		TheForgeofSouls = { [0] = {11400, 7600}, [1] = {1448.1, 965.4} },
		TheNexus = { [1] = {1101.3, 734.2} },
		TheObsidianSanctum = { [0] = {1162.5, 775} },
		TheRubySanctum = { [0] = {752.1, 502.1} },
		TheStormPeaks = { [0] = {7112.5, 4741.7} },
		ThousandNeedles = { [0] = {4400, 2933.3} },
		ThunderBluff = { [0] = {1043.7, 695.8} },
		Tirisfal = { [0] = {4518.7, 3012.5} },
		Ulduar = { [0] = {3287.5, 2191.7}, [1] = {669.5, 446.3}, [2] = {1328.5, 885.6}, [3] = {910.5, 607}, [4] = {1569.5, 1046.3}, [5] = {619.5, 413} },
		Ulduar77 = { [0] = {3400, 2266.7}, [1] = {920.2, 613.5} },
		Undercity = { [0] = {959.4, 640.1} },
		UngoroCrater = { [0] = {3700, 2466.7} },
		UtgardeKeep = { [1] = {734.6, 489.7}, [2] = {481.1, 320.7}, [3] = {736.6, 491.1} },
		UtgardePinnacle = { [0] = {6550, 4366.7}, [1] = {548.9, 366}, [2] = {756.2, 504.1} },
		VaultofArchavon = { [0] = {2600, 1733.3}, [1] = {1398.3, 932.2} },
		VioletHold = { [0] = {383.3, 256.2}, [1] = {256.2, 170.8} },
		WarsongGulch = { [0] = {1145.8, 764.6} },
		WesternPlaguelands = { [0] = {4300, 2866.7} },
		Westfall = { [0] = {3500, 2333.3} },
		Wetlands = { [0] = {4135.4, 2756.2} },
		Winterspring = { [0] = {7100, 4733.3} },
		Zangarmarsh = { [0] = {5027.1, 3352.1} },
		ZulDrak = { [0] = {4993.8, 3329.2} },
	}

	function E:GetMapSize()
		local map = mapSizes[GetMapInfo()]
		local size = map and map[GetCurrentMapDungeonLevel()]
		if size then
			return size[1], size[2]
		end
	end
end

-- Code taken from LibTourist-3.0 and rewritten to fit our purpose
local localizedMapNames = {}
local ZoneIDToContinentName = {
	[104] = 'Outland',
	[107] = 'Outland',
}
local MapIdLookupTable = {
	[101] = 'Outland',
	[104] = 'Shadowmoon Valley',
	[107] = 'Nagrand',
}
local function LocalizeZoneNames()
	local mapInfo
	for mapID, englishName in pairs(MapIdLookupTable) do
		mapInfo = GetMapZones(mapID)
		-- Add combination of English and localized name to lookup table
		if mapInfo and mapInfo.name and not localizedMapNames[englishName] then
			localizedMapNames[englishName] = mapInfo.name
		end
	end
end
LocalizeZoneNames()

--Add ' (Outland)' to the end of zone name for Nagrand and Shadowmoon Valley, if mapID matches Outland continent.
--We can then use this function when we need to compare the players own zone against return values from stuff like GetFriendInfo and GetGuildRosterInfo,
--which adds the ' (Outland)' part unlike the GetRealZoneText() API.
function E:GetZoneText(mapID)
	if not (mapID and MapInfo.name) then return end

	local continent, zoneName = ZoneIDToContinentName[mapID]
	if continent and continent == 'Outland' then
		if MapInfo.name == localizedMapNames.Nagrand or MapInfo.name == 'Nagrand' then
			zoneName = localizedMapNames.Nagrand..' ('..localizedMapNames.Outland..')'
		elseif MapInfo.name == localizedMapNames['Shadowmoon Valley'] or MapInfo.name == 'Shadowmoon Valley' then
			zoneName = localizedMapNames['Shadowmoon Valley']..' ('..localizedMapNames.Outland..')'
		end
	end

	return zoneName or MapInfo.name
end

local function toggleCoordsStartStop()
	if GetUnitSpeed('player') > 0 then
		E:MapInfo_CoordsStart()
	else
		E:MapInfo_CoordsStop()
	end
end

E:ScheduleRepeatingTimer(toggleCoordsStartStop, 0.5)

E:RegisterEvent('CRITERIA_UPDATE', 'MapInfo_CoordsStop') -- when the player goes into an animation (landing)
E:RegisterEventForObject('PLAYER_LOGIN', E.MapInfo, E.MapInfo_Update)
E:RegisterEventForObject('ZONE_CHANGED_NEW_AREA', E.MapInfo, E.MapInfo_Update)
E:RegisterEventForObject('ZONE_CHANGED_INDOORS', E.MapInfo, E.MapInfo_Update)
E:RegisterEventForObject('ZONE_CHANGED', E.MapInfo, E.MapInfo_Update)
