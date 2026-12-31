local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule('WorldMap')

local _G = _G
local find = string.find

local next = next
local CreateFrame = CreateFrame
local GetCVarBool = GetCVarBool
local GetCursorPosition = GetCursorPosition
local GetPlayerMapPosition = GetPlayerMapPosition
local GetUnitSpeed = GetUnitSpeed
local InCombatLockdown = InCombatLockdown

local MOUSE_LABEL = MOUSE_LABEL
local PLAYER = PLAYER
local WORLDMAP_SETTINGS = WORLDMAP_SETTINGS

local INVERTED_POINTS = {
	['TOPLEFT'] = 'BOTTOMLEFT',
	['TOPRIGHT'] = 'BOTTOMRIGHT',
	['BOTTOMLEFT'] = 'TOPLEFT',
	['BOTTOMRIGHT'] = 'TOPRIGHT',
	['TOP'] = 'BOTTOM',
	['BOTTOM'] = 'TOP'
}

local function BlobFrameHide()
	M.blobWasVisible = nil
end

local function BlobFrameShow()
	M.blobWasVisible = true
end

function M:PLAYER_REGEN_ENABLED()
	_G.WorldMapBlobFrame.SetFrameLevel = nil
	_G.WorldMapBlobFrame.SetScale = nil
	_G.WorldMapBlobFrame.Hide = nil
	_G.WorldMapBlobFrame.Show = nil

	_G.WorldMapBlobFrame:SetParent(WorldMapFrame)
	_G.WorldMapBlobFrame:ClearAllPoints()
	_G.WorldMapBlobFrame:SetPoint('TOPLEFT', _G.WorldMapDetailFrame)
	_G.WorldMapBlobFrame:SetScale(M.blobNewScale or WORLDMAP_SETTINGS.size)
	_G.WorldMapBlobFrame:OffsetFrameLevel(1, _G.WorldMapDetailFrame)
	_G.WorldMapBlobFrame:OffsetFrameLevel(1, _G.WorldMapDetailFrame)	-- called twice to set frame level above the default limit (256)

	if M.blobWasVisible then
		_G.WorldMapBlobFrame:Show()
	end

	if WORLDMAP_SETTINGS.selectedQuest then
		_G.WorldMapBlobFrame:DrawQuestBlob(WORLDMAP_SETTINGS.selectedQuest.questId, false)
	end

	if M.blobWasVisible then
		_G.WorldMapBlobFrame_CalculateHitTranslations()

		if WORLDMAP_SETTINGS.selectedQuest and not WORLDMAP_SETTINGS.selectedQuest.completed then
			_G.WorldMapBlobFrame:DrawQuestBlob(WORLDMAP_SETTINGS.selectedQuest.questId, true)
		end
	end
end

function M:PLAYER_REGEN_DISABLED()
	M.blobWasVisible = _G.WorldMapFrame:IsShown() and _G.WorldMapBlobFrame:IsShown()

	_G.WorldMapBlobFrame:SetParent(nil)
	_G.WorldMapBlobFrame:ClearAllPoints()
	_G.WorldMapBlobFrame:SetPoint('TOP', UIParent, 'BOTTOM')
	_G.WorldMapBlobFrame:Hide()
	_G.WorldMapBlobFrame.Hide = BlobFrameHide
	_G.WorldMapBlobFrame.Show = BlobFrameShow
	_G.WorldMapBlobFrame.SetFrameLevel = E.noop
	_G.WorldMapBlobFrame.SetScale = E.noop

	M.blobNewScale = nil
end

function M:UpdateCoords(elapsed)
	M.coordTimer = (M.coordTimer or 0) + elapsed
	if M.coordTimer < 0.03333 then return end
	M.coordTimer = 0

	local x, y = GetPlayerMapPosition('player')

	local playerCoords = M.coordsHolder.playerCoords
	local mouseCoords = M.coordsHolder.mouseCoords

	if playerCoords.x ~= x or playerCoords.y ~= y then
		if x ~= 0 or y ~= 0 then
			playerCoords.x = x
			playerCoords.y = y
			playerCoords:SetFormattedText('%s:   %.2f, %.2f', PLAYER, x * 100, y * 100)
		else
			playerCoords.x = nil
			playerCoords.y = nil
			playerCoords:SetFormattedText('%s:   %s', PLAYER, 'N/A')
		end
	end

	if _G.WorldMapDetailFrame:IsMouseOver() then
		local curX, curY = GetCursorPosition()

		if mouseCoords.x ~= curX or mouseCoords.y ~= curY then
			local scale = _G.WorldMapDetailFrame:GetEffectiveScale()
			local width, height = _G.WorldMapDetailFrame:GetSize()
			local centerX, centerY = _G.WorldMapDetailFrame:GetCenter()
			local adjustedX = (curX / scale - (centerX - (width * 0.5))) / width
			local adjustedY = (centerY + (height * 0.5) - curY / scale) / height

			if adjustedX >= 0 and adjustedY >= 0 and adjustedX <= 1 and adjustedY <= 1 then
				mouseCoords.x = curX
				mouseCoords.y = curY
				mouseCoords:SetFormattedText('%s:  %.2f, %.2f', MOUSE_LABEL, adjustedX * 100, adjustedY * 100)
			else
				mouseCoords.x = nil
				mouseCoords.y = nil
				mouseCoords:SetText('')
			end
		end
	elseif mouseCoords.x then
		mouseCoords.x = nil
		mouseCoords.y = nil
		mouseCoords:SetText('')
	end
end

function M:PositionCoords()
	if not M.coordsHolder then return end

	local db = E.global.general.WorldMapCoordinates
	local position = db.position

	local x = find(position, 'RIGHT') and -5 or 5
	local y = find(position, 'TOP') and -5 or 5

	M.coordsHolder.playerCoords:ClearAllPoints()
	M.coordsHolder.playerCoords:Point(position, _G.WorldMapDetailFrame, position, x + db.xOffset, y + db.yOffset)

	M.coordsHolder.mouseCoords:ClearAllPoints()
	M.coordsHolder.mouseCoords:Point(position, M.coordsHolder.playerCoords, INVERTED_POINTS[position], 0, y)
end

function M:UpdateMapScale()
	if E:IsAddOnEnabled('Mapster') then return end -- has its own scale

	_G.WorldMapFrame:SetScale(WORLDMAP_SETTINGS.size == _G.WORLDMAP_WINDOWED_SIZE and 1 or E.global.general.smallerWorldMapScale)
	_G.WorldMapBlobFrame.xRatio = nil -- force hit recalculations
end

function M:ToggleMapFramerate()
	if WORLDMAP_SETTINGS.size == _G.WORLDMAP_FULLMAP_SIZE or WORLDMAP_SETTINGS.size == _G.WORLDMAP_QUESTLIST_SIZE then
		_G.WorldMapFrame:SetAttribute('UIPanelLayout-area', 'center')
		_G.WorldMapFrame:SetAttribute('UIPanelLayout-allowOtherPanels', true)
	end

	M:UpdateMapScale()
end

function M:CheckMovement()
	if not _G.WorldMapFrame:IsShown() then return end

	local fadeOut = GetUnitSpeed('player') ~= 0 and not _G.WorldMapPositioningGuide:IsMouseOver()
	local endAlpha = fadeOut and E.global.general.mapAlphaWhenMoving or 1
	if M.fadeAlpha == endAlpha then return end -- already there or on its way
	M.fadeAlpha = endAlpha

	if fadeOut then
		E:UIFrameFadeOut(_G.WorldMapFrame, E.global.general.fadeMapDuration, _G.WorldMapFrame:GetAlpha(), E.global.general.mapAlphaWhenMoving)
		_G.WorldMapBlobFrame:SetFillAlpha(128 * E.global.general.mapAlphaWhenMoving)
		_G.WorldMapBlobFrame:SetBorderAlpha(192 * E.global.general.mapAlphaWhenMoving)
	else
		E:UIFrameFadeIn(_G.WorldMapFrame, E.global.general.fadeMapDuration, _G.WorldMapFrame:GetAlpha(), 1)
		_G.WorldMapBlobFrame:SetFillAlpha(128)
		_G.WorldMapBlobFrame:SetBorderAlpha(192)
	end
end

function M:UpdateMapAlpha()
	if (not E.global.general.fadeMapWhenMoving or E.global.general.mapAlphaWhenMoving >= 1) and M.MovingTimer then
		M:CancelTimer(M.MovingTimer)
		M.MovingTimer = nil
		M.fadeAlpha = nil

		E:UIFrameFadeRemoveFrame(_G.WorldMapFrame)
		_G.WorldMapFrame:SetAlpha(1)
		_G.WorldMapBlobFrame:SetFillAlpha(128)
		_G.WorldMapBlobFrame:SetBorderAlpha(192)
	elseif E.global.general.fadeMapWhenMoving and E.global.general.mapAlphaWhenMoving < 1 and not M.MovingTimer then
		M.MovingTimer = M:ScheduleRepeatingTimer('CheckMovement', 0.2)
	end
end

do	-- Blizzard drops the pictures of the map when it hides and loads all of them again when it shows, resizing does both.
	-- The client keeps a picture loaded for as long as something uses it, so use them too until the map is closed for a while.
	local HOLD_TIME = 30
	local holder = CreateFrame('Frame')
	holder:Hide()

	local textures, borders = {}, {}
	local function HoldTexture(list, index, texture)
		local path = texture and texture:GetTexture()
		if not path then return end

		local held = list[index]
		if not held then
			held = holder:CreateTexture()
			list[index] = held
		end

		if held.path ~= path then
			held.path = path
			held:SetTexture(path)
		end
	end

	function M:HoldMapTextures()
		if not _G.WorldMapFrame:IsShown() then return end

		local tiles = _G.NUM_WORLDMAP_DETAIL_TILES
		for i = 1, tiles do
			HoldTexture(textures, i, _G['WorldMapDetailTile'..i])
		end

		for i = 1, _G.NUM_WORLDMAP_OVERLAYS do
			local overlay = _G['WorldMapOverlay'..i]
			HoldTexture(textures, tiles + i, overlay and overlay:IsShown() and overlay)
		end
	end

	function M:HoldMapBorders() -- only the big map loads these
		for i = 1, _G.NUM_WORLDMAP_DETAIL_TILES + _G.NUM_WORLDMAP_PATCH_TILES do
			HoldTexture(borders, i, _G['WorldMapFrameTexture'..i])
		end
	end

	function M:ReleaseMapTextures()
		M.ReleaseTimer = nil

		for _, held in next, textures do
			held.path = nil
			held:SetTexture(nil)
		end
	end

	function M:MapTextures_OnShow()
		if M.ReleaseTimer then
			M:CancelTimer(M.ReleaseTimer)
			M.ReleaseTimer = nil
		end
	end

	function M:MapTextures_OnHide()
		M:MapTextures_OnShow()
		M.ReleaseTimer = M:ScheduleTimer('ReleaseMapTextures', HOLD_TIME)
	end
end

function M:DisableMapMouse()
	if InCombatLockdown() and _G.WorldMapFrame:IsProtected() then return end

	_G.WorldMapFrame:EnableMouse(false)
end

function M:HandleMapMouse()
	if E:IsAddOnEnabled('Mapster') then return end -- needs the mouse to drag the map

	M:DisableMapMouse()
	hooksecurefunc('WorldMap_ToggleSizeUp', M.DisableMapMouse) -- blizzard enables it again
end

function M:Initialize()
	M.Initialized = true

	if not E.private.general.worldMap then return end

	M:UpdateMapAlpha()

	hooksecurefunc('WorldMapFrame_UpdateMap', M.HoldMapTextures)
	hooksecurefunc('WorldMap_LoadTextures', M.HoldMapBorders)
	_G.WorldMapFrame:HookScript('OnShow', M.MapTextures_OnShow)
	_G.WorldMapFrame:HookScript('OnHide', M.MapTextures_OnHide)

	if E.global.general.WorldMapCoordinates.enable then
		local coordsHolder = CreateFrame('Frame', 'ElvUI_CoordsHolder', _G.WorldMapFrame)
		coordsHolder:SetFrameLevel(_G.WORLDMAP_POI_FRAMELEVEL + 100)
		coordsHolder:SetFrameStrata(_G.WorldMapDetailFrame:GetFrameStrata())

		coordsHolder.playerCoords = coordsHolder:CreateFontString(nil, 'OVERLAY')
		coordsHolder.playerCoords:SetTextColor(1, 1, 0)
		coordsHolder.playerCoords:SetFontObject(NumberFontNormal)
		coordsHolder.playerCoords:SetPoint('BOTTOMLEFT', _G.WorldMapDetailFrame, 'BOTTOMLEFT', 5, 5)
		coordsHolder.playerCoords:SetFormattedText('%s:   0, 0', PLAYER)

		coordsHolder.mouseCoords = coordsHolder:CreateFontString(nil, 'OVERLAY')
		coordsHolder.mouseCoords:SetTextColor(1, 1, 0)
		coordsHolder.mouseCoords:SetFontObject(NumberFontNormal)
		coordsHolder.mouseCoords:SetPoint('BOTTOMLEFT', coordsHolder.playerCoords, 'TOPLEFT', 0, 5)

		coordsHolder:SetScript('OnUpdate', M.UpdateCoords)

		M.coordsHolder = coordsHolder
		M:PositionCoords()
	end

	if E.global.general.smallerWorldMap or (E.private.skins.blizzard.enable and E.private.skins.blizzard.worldmap) then
		M:RegisterEvent('PLAYER_REGEN_ENABLED')
		M:RegisterEvent('PLAYER_REGEN_DISABLED')
	end

	M:HandleMapMouse()

	if E.global.general.smallerWorldMap then
		_G.BlackoutWorld:SetTexture(nil)

		_G.WorldMapFrame:SetParent(E.UIParent)
		_G.WorldMapFrame.SetParent = E.noop

		_G.WorldMapFrame:EnableKeyboard(false)
		_G.WorldMapFrame.EnableKeyboard = E.noop

		_G.WorldMapFrame:HookScript('OnShow', M.UpdateMapScale) -- blizzard resets the scale of the big map here

		if not GetCVarBool('miniWorldMap') then
			ShowUIPanel(_G.WorldMapFrame)
			M:ToggleMapFramerate()
			HideUIPanel(_G.WorldMapFrame)
		end

		M:SecureHook('ToggleMapFramerate')

		hooksecurefunc(_G.WorldMapDetailFrame, 'SetScale', function(_, scale)
			M.blobNewScale = scale
		end)

		_G.DropDownList1:HookScript('OnShow', function(self)
			if self:GetScale() ~= E.uiscale then
				self:SetScale(E.uiscale)
			end
		end)

		M:RawHook('WorldMapQuestPOI_OnLeave', function()
			_G.WorldMapPOIFrame.allowBlobTooltip = true
			_G.WorldMapTooltip:Hide()
		end, true)
	end
end

E:RegisterModule(M:GetName())