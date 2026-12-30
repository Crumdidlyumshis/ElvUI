local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule('Minimap')

-- Addons place their buttons for the default minimap size, so they end up inside of ours.
-- Keep the direction the addon wants but move the button to the outside edge of the minimap.

local _G = _G
local abs, max, min = abs, max, min
local atan2, cos, sin, sqrt = math.atan2, math.cos, math.sin, math.sqrt
local next, select, unpack = next, select, unpack
local sort, strfind, strlower = sort, strfind, strlower
local tinsert, wipe = tinsert, wipe
local hooksecurefunc = hooksecurefunc

local IsAddOnLoaded = IsAddOnLoaded
local UIParent = UIParent

local Minimap = _G.Minimap

local SPACING = 1
local MAX_DISTANCE = 100 -- buttons further away from the edge were moved there on purpose

local buttons = {} -- [button] = the last point set by its addon
local sides = { LEFT = {}, RIGHT = {}, TOP = {}, BOTTOM = {}, ROUND = {} }
local settingPoint

local ignore = {
	MiniMapRecordingButton = true,
	MinimapToggleButton = true,
	MiniMapTrackingButton = true,
	MiniMapVoiceChatFrameButton = true,
	MiniMapWorldMapButton = true,
	MinimapZoneTextButton = true,
}

local function IsAddonButton(button)
	local name = button:GetName()
	if not name or ignore[name] then return end

	name = strlower(name)

	return strfind(name, '^libdbicon') or strfind(name, 'mini?map.*button') or strfind(name, 'mmbutton')
end

local function SortButtons(a, b)
	if a.position == b.position then
		return a.name < b.name
	end

	return a.position < b.position
end

local function SetPoint(button, ...)
	settingPoint = true
	button:ClearAllPoints()
	button:SetPoint(...)
	settingPoint = nil
end

-- ElvUI_Enhanced has its own bar for these buttons
function M:IsButtonGrabberActive()
	local enhanced = E.private.enhanced
	return (enhanced and enhanced.minimapButtonGrabber and IsAddOnLoaded('ElvUI_Enhanced')) and true or false
end

-- everything here is in screen pixels, because buttons can have their own scale
local function PlaceButton(button, data, x, y)
	local scale = button:GetEffectiveScale()
	SetPoint(button, 'CENTER', Minimap, 'CENTER', x / scale, y / scale)
	data.moved = true
end

local function SpreadButtons(list, limit) -- keep them from overlapping
	sort(list, SortButtons)

	local previous
	for _, data in next, list do
		if previous then
			data.position = max(data.position, previous.position + (previous.size + data.size) * 0.5 + SPACING)
		end
		previous = data
	end

	if not limit then return end

	previous = nil
	for i = #list, 1, -1 do
		local data = list[i]
		data.position = min(data.position, previous and (previous.position - (previous.size + data.size) * 0.5 - SPACING) or (limit - data.size * 0.5))
		previous = data
	end
end

function M:UpdateAddonButtons()
	if not M.Initialized or not next(buttons) or M:IsButtonGrabberActive() then return end

	if not M.db.icons.addons.enable then
		for button, data in next, buttons do
			if data.moved then
				data.moved = nil
				SetPoint(button, unpack(data, 1, data.num))
			end
		end

		return
	end

	local mapX, mapY = Minimap:GetCenter()
	if not mapX then return end

	local mapScale, screenScale = Minimap:GetEffectiveScale(), UIParent:GetEffectiveScale()
	local screenWidth, screenHeight = UIParent:GetWidth() * screenScale, UIParent:GetHeight() * screenScale
	local half = Minimap:GetWidth() * mapScale * 0.5
	mapX, mapY = mapX * mapScale, mapY * mapScale

	local panel = _G.MinimapPanel
	local panelHeight = panel and panel:IsShown() and panel:GetHeight() * panel:GetEffectiveScale() or 0

	for _, list in next, sides do
		wipe(list)
	end

	for button, data in next, buttons do
		local parent = button:GetParent()
		if button:IsShown() and (parent == Minimap or parent == _G.MinimapBackdrop) then
			SetPoint(button, unpack(data, 1, data.num)) -- where the addon wants it

			local scale = button:GetEffectiveScale()
			local x, y = button:GetCenter()
			if x then
				x, y = x * scale - mapX, y * scale - mapY
			end

			if x and (x ~= 0 or y ~= 0) and sqrt(x * x + y * y) <= half + MAX_DISTANCE * mapScale then
				local size = button:GetWidth() * scale
				local distance = half + size + SPACING

				local noLeft, noRight = mapX - distance < 0, mapX + distance > screenWidth
				local noTop, noBottom = mapY + distance > screenHeight, mapY - distance - panelHeight < 0

				data.name, data.size, data.button = button:GetName(), size, button

				if M.db.circle then
					if (x > 0 and noRight and not noLeft) or (x < 0 and noLeft and not noRight) then x = -x end
					if (y > 0 and noTop and not noBottom) or (y < 0 and noBottom and not noTop) then y = -y end

					data.position = atan2(y, x) * (distance - size * 0.5)
					tinsert(sides.ROUND, data)
				else
					local side
					if abs(x) > abs(y) then
						side, data.position = x < 0 and 'LEFT' or 'RIGHT', half * y / abs(x)
					else
						side, data.position = y < 0 and 'BOTTOM' or 'TOP', half * x / abs(y)
					end

					-- no room on the screen, so use the bottom or the top
					if (side == 'LEFT' and noLeft) or (side == 'RIGHT' and noRight) then
						side, data.position = noBottom and 'TOP' or 'BOTTOM', side == 'LEFT' and -half or half
					elseif side == 'TOP' and noTop then
						side = 'BOTTOM'
					elseif side == 'BOTTOM' and noBottom then
						side = 'TOP'
					end

					data.position = max(data.position, size * 0.5 - half)
					tinsert(sides[side], data)
				end
			end
		end
	end

	for side, list in next, sides do
		if side == 'ROUND' then
			SpreadButtons(list)
		else
			SpreadButtons(list, half)
		end

		for _, data in next, list do
			local distance, position = half + data.size * 0.5 + SPACING, data.position
			if side == 'ROUND' then
				local angle = position / distance
				PlaceButton(data.button, data, cos(angle) * distance, sin(angle) * distance)
			elseif side == 'LEFT' then
				PlaceButton(data.button, data, -distance, position)
			elseif side == 'RIGHT' then
				PlaceButton(data.button, data, distance, position)
			elseif side == 'TOP' then
				PlaceButton(data.button, data, position, distance)
			else
				PlaceButton(data.button, data, position, -distance - panelHeight)
			end
		end
	end
end

local function SavePoint(button, ...)
	local data = buttons[button]
	wipe(data)

	data.num = select('#', ...)
	for i = 1, data.num do
		data[i] = select(i, ...)
	end
end

local function OnSetPoint(button, ...)
	if settingPoint then return end

	SavePoint(button, ...)
	M:UpdateAddonButtons()
end

local function OnToggle()
	M:UpdateAddonButtons()
end

function M:AddAddonButton(button)
	if buttons[button] or not IsAddonButton(button) or not button:GetPoint() then return end

	buttons[button] = {}
	SavePoint(button, button:GetPoint())
	hooksecurefunc(button, 'SetPoint', OnSetPoint)

	button:HookScript('OnShow', OnToggle)
	button:HookScript('OnHide', OnToggle)
end
