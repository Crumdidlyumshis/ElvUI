local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')
local LCG = E.Libs.CustomGlow
local B = E:GetModule('Bags')

local _G = _G
local next, unpack, select = next, unpack, select

local hooksecurefunc = hooksecurefunc
local GetItemInfo = GetItemInfo
local GetLootRollItemInfo = GetLootRollItemInfo
local GetLootSlotInfo = GetLootSlotInfo
local GetLootSlotLink = GetLootSlotLink
local IsFishingLoot = IsFishingLoot
local UnitIsDead = UnitIsDead
local UnitIsFriend = UnitIsFriend
local UnitName = UnitName

local ITEMS = ITEMS
local LOOT = LOOT

function S:LootFrame()
	if E.private.general.loot then return end
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.loot then return end

	local LootFrame = _G.LootFrame
	S:HandleFrame(LootFrame, true)
	LootFrame:Height(LootFrame:GetHeight() - 30)
	_G.LootFramePortraitOverlay:SetParent(E.HiddenFrame)

	for _, region in next, { LootFrame:GetRegions() } do
		if region:IsObjectType('FontString') and region:GetText() == ITEMS then
			LootFrame.Title = region
		end
	end

	LootFrame.Title:ClearAllPoints()
	LootFrame.Title:Point('TOPLEFT', LootFrame, 'TOPLEFT', 4, -4)
	LootFrame.Title:SetJustifyH('LEFT')

	for i = 1, _G.LOOTFRAME_NUMBUTTONS do
		local button = _G['LootButton'..i]
		_G['LootButton'..i..'NameFrame']:Hide()

		S:HandleItemButton(button, true)

		button:NudgePoint(nil, 30, nil, nil, true)
	end

	hooksecurefunc('LootFrame_UpdateButton', function(index)
		local numLootItems = LootFrame.numLootItems
		--Logic to determine how many items to show per page
		local numLootToShow = _G.LOOTFRAME_NUMBUTTONS
		if numLootItems > _G.LOOTFRAME_NUMBUTTONS then
			numLootToShow = numLootToShow - 1 -- Make space for the page buttons
		end

		local button = _G['LootButton'..index]
		local slot = (numLootToShow * (LootFrame.page - 1)) + index
		if button and button:IsShown() then
			local texture, _, _, quality = GetLootSlotInfo(slot)
			if texture then
				if quality and quality > 1 then
					button.backdrop:SetBackdropBorderColor(E:GetItemQualityColor(quality))
				else
					button.backdrop:SetBackdropBorderColor(unpack(E.media.bordercolor))
				end

				local itemLink = GetLootSlotLink(slot)
				if itemLink and B:GetItemQuestInfo(itemLink, select(6, GetItemInfo(itemLink))) then
					LCG.ShowOverlayGlow(button)
				else
					LCG.HideOverlayGlow(button)
				end
			end
		end
	end)

	LootFrame:HookScript('OnShow', function(frame)
		if IsFishingLoot() then
			frame.Title:SetText(L["Fishy Loot"])
		elseif not UnitIsFriend('player', 'target') and UnitIsDead('target') then
			frame.Title:SetText(UnitName('target'))
		else
			frame.Title:SetText(LOOT)
		end
	end)

	S:HandleNextPrevButton(_G.LootFrameDownButton)
	S:HandleNextPrevButton(_G.LootFrameUpButton)
end

-- only when the loot rolls of ElvUI are turned off
function S:GroupLootFrame()
	if E.private.general.lootRoll then return end
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.loot then return end

	for i = 1, _G.NUM_GROUP_LOOT_FRAMES do
		local frame = _G['GroupLootFrame'..i]
		local name = frame:GetName()
		local iconFrame = _G[name..'IconFrame']
		local status = _G[name..'Timer']

		frame:StripTextures()
		frame:EnableMouse(true)

		iconFrame:SetTemplate()
		iconFrame:StyleButton()
		_G[name..'IconFrameIcon']:SetInside()
		_G[name..'IconFrameIcon']:SetTexCoords()

		status:StripTextures()
		status:CreateBackdrop()
		status:SetStatusBarTexture(E.media.normTex)
		E:RegisterStatusBar(status)

		S:HandleCloseButton(_G[name..'PassButton'], frame)

		frame:HookScript('OnShow', function(roll) -- sets the backdrop again each time
			local _, itemName, _, quality = GetLootRollItemInfo(roll.rollID)
			if not itemName then return end

			_G[name..'Corner']:SetTexture()
			_G[name..'Decoration']:Hide()

			local r, g, b = E:GetItemQualityColor(quality)
			roll:SetTemplate('Transparent')
			iconFrame:SetBackdropBorderColor(r, g, b)
			status:SetStatusBarColor(r, g, b)
		end)
	end
end

S:AddCallback('LootFrame')
S:AddCallback('GroupLootFrame')