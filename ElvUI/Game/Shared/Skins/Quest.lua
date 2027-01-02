local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

--Lua functions
local _G = _G
local select = select
local unpack = unpack
local find, gsub = string.find, string.gsub
--WoW API / Variables
local GetItemInfo = GetItemInfo
local GetMoney = GetMoney
local GetNumQuestLeaderBoards = GetNumQuestLeaderBoards
local GetQuestBackgroundMaterial = GetQuestBackgroundMaterial
local GetQuestItemLink = GetQuestItemLink
local GetQuestLogItemLink = GetQuestLogItemLink
local GetQuestLogLeaderBoard = GetQuestLogLeaderBoard
local GetQuestLogRequiredMoney = GetQuestLogRequiredMoney
local hooksecurefunc = hooksecurefunc
local GetQuestMoneyToGet = GetQuestMoneyToGet

local MAX_NUM_ITEMS = MAX_NUM_ITEMS
local MAX_REPUTATIONS = MAX_REPUTATIONS

S:AddCallback("Skin_Quest", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.quest then return end

	QuestLogFrame:StripTextures()
	QuestLogFrame:CreateBackdrop("Transparent")
	QuestLogFrame.backdrop:Point("TOPLEFT", 11, -12)
	QuestLogFrame.backdrop:Point("BOTTOMRIGHT", -1, 11)

	S:SetUIPanelWindowInfo(QuestLogFrame, "width")
	S:SetBackdropHitRect(QuestLogFrame)

	S:HandleCloseButton(QuestLogFrameCloseButton, QuestLogFrame.backdrop)

	QuestLogCount:StripTextures()
	QuestLogCount:CreateBackdrop("Transparent")
	QuestLogCount.backdrop:Point("TOPLEFT", -1, 0)
	QuestLogCount.backdrop:Point("BOTTOMRIGHT", 1, -4)

	QuestLogFrameShowMapButton:StripTextures()
	S:HandleButton(QuestLogFrameShowMapButton)

	QuestLogScrollFrame:CreateBackdrop("Transparent")
	QuestLogScrollFrame.backdrop:Point("TOPLEFT", 0, 2)
	QuestLogScrollFrame.backdrop:Point("BOTTOMRIGHT", 0, -2)

	QuestLogDetailScrollFrame:StripTextures()
	QuestLogDetailScrollFrame:CreateBackdrop("Transparent")
	QuestLogDetailScrollFrame.backdrop:Point("TOPLEFT", 0, 1)
	QuestLogDetailScrollFrame.backdrop:Point("BOTTOMRIGHT", 0, -2)

	EmptyQuestLogFrame:StripTextures()

	S:HandleButton(QuestLogFrameAbandonButton)
	S:HandleButton(QuestLogFramePushQuestButton)
	S:HandleButton(QuestLogFrameTrackButton)
	S:HandleButton(QuestLogFrameCancelButton)

	QuestLogSkillHighlight:SetTexture(E.Media.Textures.Highlight)
	QuestLogSkillHighlight:SetAlpha(0.35)

	S:HandleTrimScrollBar(QuestLogScrollFrameScrollBar)
	S:HandleTrimScrollBar(QuestLogDetailScrollFrameScrollBar)
	S:HandleTrimScrollBar(QuestDetailScrollFrameScrollBar)
	S:HandleTrimScrollBar(QuestProgressScrollFrameScrollBar)
	S:HandleTrimScrollBar(QuestRewardScrollFrameScrollBar)

	QuestLogCount:ClearAllPoints()
	QuestLogCount:Point("BOTTOMLEFT", QuestLogScrollFrame, "TOPLEFT", 1, 13)
	QuestLogCount.SetPoint = E.noop

	QuestLogFrameShowMapButton.text:ClearAllPoints()
	QuestLogFrameShowMapButton.text:SetPoint("CENTER")
	QuestLogFrameShowMapButton:Size(QuestLogFrameShowMapButton.text:GetWidth() + 32, 32)

	QuestLogScrollFrame:Point("TOPLEFT", 19, -62)

	QuestLogScrollFrameScrollBar:Point("TOPLEFT", QuestLogScrollFrame, "TOPRIGHT", 3, -17)
	QuestLogScrollFrameScrollBar:Point("BOTTOMLEFT", QuestLogScrollFrame, "BOTTOMRIGHT", 3, 17)

	QuestLogDetailScrollFrame:Width(304)
	QuestLogDetailScrollFrame.Hide = E.noop
	QuestLogDetailScrollFrame:Show()

	QuestLogFrameTrackButton:Height(22)
	QuestLogFrameAbandonButton:Height(22)
	QuestLogFramePushQuestButton:Height(22)

	QuestLogFrameTrackButton:Point("RIGHT", -1, 2)
	QuestLogFrameAbandonButton:Point("LEFT", 1, 2)

	QuestLogFramePushQuestButton:Point("LEFT", QuestLogFrameAbandonButton, "RIGHT", 3, 0)
	QuestLogFramePushQuestButton:Point("RIGHT", QuestLogFrameTrackButton, "LEFT", -3, 0)

	QuestLogFrameCancelButton:Point("BOTTOMRIGHT", -9, 19)

	QuestLogFrame:HookScript("OnShow", function()
		QuestLogDetailScrollFrame.backdrop:Show()

		QuestLogFrameShowMapButton:Point("TOPRIGHT", -30, -23)

		QuestLogDetailScrollFrame:Height(336)
		QuestLogDetailScrollFrame:Point("TOPRIGHT", -30, -61)

		QuestLogDetailScrollFrameScrollBar:Point("TOPLEFT", QuestLogDetailScrollFrame, "TOPRIGHT", 3, -18)
		QuestLogDetailScrollFrameScrollBar:Point("BOTTOMLEFT", QuestLogDetailScrollFrame, "BOTTOMRIGHT", 3, 17)

		QuestLogControlPanel:SetPoint("BOTTOMLEFT", 18, 15)
	end)

	for _, questLogTitle in ipairs(QuestLogScrollFrame.buttons) do
		S:HandleCollapseExpandButton(questLogTitle, "+")
	end

	-- QuestLog Detail Frame
	QuestLogDetailFrame:StripTextures()
	QuestLogDetailFrame:Height(513)
	QuestLogDetailFrame:CreateBackdrop("Transparent")
	QuestLogDetailFrame.backdrop:Point("TOPLEFT", 11, -12)
	QuestLogDetailFrame.backdrop:Point("BOTTOMRIGHT", 2, 1)

	S:SetUIPanelWindowInfo(QuestLogDetailFrame, "height", nil, nil, true)
	S:SetUIPanelWindowInfo(QuestLogDetailFrame, "width")
	S:SetBackdropHitRect(QuestLogDetailFrame)

	S:HandleCloseButton(QuestLogDetailFrameCloseButton, QuestLogDetailFrame.backdrop)

	QuestLogDetailTitleText:Point("TOP", QuestLogDetailFrame, "TOP", 0, -18)

	QuestLogDetailFrame:HookScript("OnShow", function()
		QuestLogDetailScrollFrame.backdrop:Hide()

		QuestLogDetailScrollFrame:Height(402)
		QuestLogDetailScrollFrame:Point("TOPLEFT", 19, -73)

		QuestLogDetailScrollFrameScrollBar:Point("TOPLEFT", QuestLogDetailScrollFrame, "TOPRIGHT", 3, -19)
		QuestLogDetailScrollFrameScrollBar:Point("BOTTOMLEFT", QuestLogDetailScrollFrame, "BOTTOMRIGHT", 3, 19)

		QuestLogFrameShowMapButton:Point("TOPRIGHT", -27, -34)
	end)

	-- Quest Frame
	QuestFrame:StripTextures(true)
	QuestFrame:CreateBackdrop("Transparent")
	QuestFrame.backdrop:Point("TOPLEFT", 11, -12)
	QuestFrame.backdrop:Point("BOTTOMRIGHT", -32, 0)

	S:SetUIPanelWindowInfo(QuestFrame, "width")
	S:SetBackdropHitRect(QuestFrame)

	S:HandleCloseButton(QuestFrameCloseButton, QuestFrame.backdrop)

	QuestFrameDetailPanel:StripTextures(true)
	QuestDetailScrollFrame:StripTextures(true)
	QuestDetailScrollChildFrame:StripTextures(true)
	QuestRewardScrollFrame:StripTextures(true)
	QuestRewardScrollChildFrame:StripTextures(true)
	QuestFrameProgressPanel:StripTextures(true)
	QuestFrameRewardPanel:StripTextures(true)

	S:HandleButton(QuestFrameAcceptButton)
	S:HandleButton(QuestFrameCompleteButton)
	S:HandleButton(QuestFrameCompleteQuestButton)
	S:HandleButton(QuestFrameDeclineButton)
	S:HandleButton(QuestFrameGoodbyeButton)
	S:HandleButton(QuestFrameCancelButton)

	QuestFrameNpcNameText:ClearAllPoints()
	QuestFrameNpcNameText:Point("TOP", QuestFrame, "TOP", -6, -15)

	QuestDetailScrollFrame:Size(304, 402)
	QuestRewardScrollFrame:Size(304, 402)
	QuestProgressScrollFrame:Size(304, 402)

	QuestDetailScrollFrame:Point("TOPLEFT", QuestFrame, "TOPLEFT", 19, -73)
	QuestRewardScrollFrame:Point("TOPLEFT", QuestFrame, "TOPLEFT", 19, -73)
	QuestProgressScrollFrame:Point("TOPLEFT", QuestFrame, "TOPLEFT", 19, -73)

	QuestDetailScrollFrameScrollBar:Point("TOPLEFT", QuestDetailScrollFrame, "TOPRIGHT", 3, -19)
	QuestDetailScrollFrameScrollBar:Point("BOTTOMLEFT", QuestDetailScrollFrame, "BOTTOMRIGHT", 3, 19)

	QuestRewardScrollFrameScrollBar:Point("TOPLEFT", QuestRewardScrollFrame, "TOPRIGHT", 3, -19)
	QuestRewardScrollFrameScrollBar:Point("BOTTOMLEFT", QuestRewardScrollFrame, "BOTTOMRIGHT", 3, 19)

	QuestProgressScrollFrameScrollBar:Point("TOPLEFT", QuestProgressScrollFrame, "TOPRIGHT", 3, -19)
	QuestProgressScrollFrameScrollBar:Point("BOTTOMLEFT", QuestProgressScrollFrame, "BOTTOMRIGHT", 3, 19)

	QuestFrameAcceptButton:Point("BOTTOMLEFT", 19, 8)
	QuestFrameCompleteButton:Point("BOTTOMLEFT", 19, 8)
	QuestFrameCompleteQuestButton:Point("BOTTOMLEFT", 19, 8)
	QuestFrameDeclineButton:Point("BOTTOMRIGHT", -40, 8)
	QuestFrameGoodbyeButton:Point("BOTTOMRIGHT", -40, 8)
	QuestFrameCancelButton:Point("BOTTOMRIGHT", -40, 8)

	-- Quest Greeting Frame
	QuestFrameGreetingPanel:StripTextures(true)
	QuestGreetingFrameHorizontalBreak:Kill()

	S:HandleButton(QuestFrameGreetingGoodbyeButton, true)
	S:HandleTrimScrollBar(QuestGreetingScrollFrameScrollBar)

	QuestGreetingScrollFrame:Size(304, 402)
	QuestGreetingScrollFrame:Point("TOPLEFT", QuestFrame, "TOPLEFT", 19, -73)

	QuestGreetingScrollFrameScrollBar:Point("TOPLEFT", QuestGreetingScrollFrame, "TOPRIGHT", 3, -19)
	QuestGreetingScrollFrameScrollBar:Point("BOTTOMLEFT", QuestGreetingScrollFrame, "BOTTOMRIGHT", 3, 19)

	QuestFrameGreetingGoodbyeButton:Point("BOTTOMRIGHT", -40, 8)

	-- the page behind the text
	if not E.private.skins.parchmentRemoverEnable then
		S:HandleParchment(QuestFrameDetailPanel, QuestDetailScrollFrame)
		S:HandleParchment(QuestFrameRewardPanel, QuestRewardScrollFrame)
		S:HandleParchment(QuestFrameProgressPanel, QuestProgressScrollFrame)
		S:HandleParchment(QuestFrameGreetingPanel, QuestGreetingScrollFrame)
		S:HandleParchment(QuestLogDetailScrollFrame, QuestLogDetailScrollFrame)

		hooksecurefunc("QuestFrame_SetMaterial", function(frame, material)
			S:UpdateParchment(frame, material)
		end)
	end

	hooksecurefunc("QuestFrame_SetTitleTextColor", function(fontString, material)
		S:SetParchmentText(fontString, QuestTitleFont, material, true)
	end)

	hooksecurefunc("QuestFrame_SetTextColor", function(fontString, material)
		S:SetParchmentText(fontString, QuestFont, material)
	end)

	QuestFrameGreetingPanel:HookScript("OnShow", function()
		local material = GetQuestBackgroundMaterial()
		local lightText = S:UseLightText(material)

		for i = 1, MAX_NUM_QUESTS do
			local button = _G["QuestTitleButton"..i]

			if button:GetFontString() then
				S:SetParchmentFont(button:GetFontString(), QuestFont, material)

				local text = lightText and button:GetText()
				if text and find(text, "|cff000000") then
					button:SetText(gsub(text, "|cff000000", "|cffFFFF00"))
				end
			end
		end
	end)

	-- Quest Progress + Reward
	QuestInfoItemHighlight:StripTextures()

	local items = {
		["QuestInfoItem"] = MAX_NUM_ITEMS,
		["QuestProgressItem"] = MAX_REQUIRED_ITEMS
	}
	for frame, numItems in pairs(items) do
		for i = 1, numItems do
			local item = _G[frame..i]
			local icon = _G[frame..i.."IconTexture"]
			local count = _G[frame..i.."Count"]

			item:StripTextures()
			item:SetTemplate("Default")
			item:StyleButton()
			item:Size(143, 40)
			item:OffsetFrameLevel(2)

			icon:Size(E.PixelMode and 38 or 32)
			icon:SetDrawLayer("OVERLAY")
			icon:Point("TOPLEFT", E.PixelMode and 1 or 4, -(E.PixelMode and 1 or 4))
			S:HandleIcon(icon, item.backdrop)

			count:SetParent(item)
			count:SetDrawLayer("OVERLAY")
		end
	end

	local function questQualityColors(frame, text, link)
		local quality = link and select(3, GetItemInfo(link))

		if quality and quality > 1 then
			local r, g, b = E:GetItemQualityColor(quality)

			frame:SetBackdropBorderColor(r, g, b)

			text:SetTextColor(r, g, b)
		else
			frame:SetBackdropBorderColor(unpack(E.media.bordercolor))

			text:SetTextColor(1, 1, 1)
		end
	end

	hooksecurefunc("QuestFrameProgressItems_Update", function()
		local material = GetQuestBackgroundMaterial()
		S:SetParchmentText(QuestProgressRequiredItemsText, QuestTitleFont, material, true)
		S:SetParchmentFont(QuestProgressRequiredMoneyText, QuestFontNormalSmall, material)

		local moneyToGet = GetQuestMoneyToGet()
		if moneyToGet > 0 and S:UseLightText(material) then
			if moneyToGet > GetMoney() then
				QuestProgressRequiredMoneyText:SetTextColor(0.6, 0.6, 0.6)
			else
				QuestProgressRequiredMoneyText:SetTextColor(1, 0.80, 0.10)
			end
		end

		local item, name, link

		for i = 1, MAX_REQUIRED_ITEMS do
			item = _G["QuestProgressItem"..i]
			name = _G["QuestProgressItem"..i.."Name"]
			link = item.type and GetQuestItemLink(item.type, item:GetID())

			questQualityColors(item, name, link)
		end
	end)

	hooksecurefunc("QuestInfoItem_OnClick", function(frame)
		if frame.type == "choice" then
			frame:SetBackdropBorderColor(1, 0.80, 0.10)
			_G[frame:GetName()..'Name']:SetTextColor(1, 0.80, 0.10)

			for i = 1, MAX_NUM_ITEMS do
				local item = _G["QuestInfoItem"..i]

				if item ~= frame then
					local name = _G["QuestInfoItem"..i.."Name"]
					local link = item.type and (_G.QuestInfoFrame.questLog and GetQuestLogItemLink or GetQuestItemLink)(item.type, item:GetID())

					questQualityColors(item, name, link)
				end
			end
		end
	end)

	local function requiredMoneyText()
		S:SetParchmentFont(QuestInfoRequiredMoneyText, QuestFontNormalSmall, QuestInfoFrame.material)

		local requiredMoney = GetQuestLogRequiredMoney()
		if requiredMoney > 0 and S:UseLightText(QuestInfoFrame.material) then
			if requiredMoney > GetMoney() then
				QuestInfoRequiredMoneyText:SetTextColor(0.6, 0.6, 0.6)
			else
				QuestInfoRequiredMoneyText:SetTextColor(1, 0.80, 0.10)
			end
		end
	end

	local function questObjectiveText()
		local material = QuestInfoFrame.material
		local lightText = S:UseLightText(material)

		local numObjectives = GetNumQuestLeaderBoards()
		local _, objType, finished, objective
		local numVisibleObjectives = 0

		for i = 1, numObjectives do
			_, objType, finished = GetQuestLogLeaderBoard(i)

			if objType ~= "spell" then
				numVisibleObjectives = numVisibleObjectives + 1
				objective = _G["QuestInfoObjective"..numVisibleObjectives]
				S:SetParchmentFont(objective, QuestFontNormalSmall, material)

				if lightText then
					if finished then
						objective:SetTextColor(1, 0.80, 0.10)
					else
						objective:SetTextColor(0.6, 0.6, 0.6)
					end
				end
			end
		end
	end

	hooksecurefunc("QuestInfo_Display", function()
		local material = QuestInfoFrame.material
		S:SetParchmentText(QuestInfoTitleHeader, QuestTitleFont, material, true)
		S:SetParchmentText(QuestInfoDescriptionHeader, QuestTitleFont, material, true)
		S:SetParchmentText(QuestInfoObjectivesHeader, QuestTitleFont, material, true)
		S:SetParchmentText(QuestInfoRewardsHeader, QuestTitleFont, material, true)

		S:SetParchmentText(QuestInfoDescriptionText, QuestFont, material)
		S:SetParchmentText(QuestInfoObjectivesText, QuestFont, material)
		S:SetParchmentText(QuestInfoGroupSize, QuestFont, material)
		S:SetParchmentText(QuestInfoRewardText, QuestFont, material)
		S:SetParchmentText(QuestInfoItemChooseText, QuestFont, material)
		S:SetParchmentText(QuestInfoItemReceiveText, QuestFont, material)
		S:SetParchmentText(QuestInfoSpellLearnText, QuestFont, material)
		S:SetParchmentText(QuestInfoHonorFrameReceiveText, QuestFont, material)
		S:SetParchmentText(QuestInfoArenaPointsFrameReceiveText, QuestFont, material)
		S:SetParchmentText(QuestInfoTalentFrameReceiveText, QuestFont, material)
		S:SetParchmentText(QuestInfoXPFrameReceiveText, QuestFont, material)
		S:SetParchmentText(QuestInfoReputationText, QuestFont, material)

		S:SetParchmentText(QuestInfoTimerText, QuestFontNormalSmall, material)
		S:SetParchmentText(QuestInfoAnchor, QuestFont, material)

		for i = 1, MAX_REPUTATIONS do
			S:SetParchmentText(_G["QuestInfoReputation"..i.."Faction"], QuestFontNormalSmall, material)
		end

		requiredMoneyText()
		questObjectiveText()

		local item, name, link

		for i = 1, MAX_NUM_ITEMS do
			item = _G["QuestInfoItem"..i]
			name = _G["QuestInfoItem"..i.."Name"]
			link = item.type and (QuestInfoFrame.questLog and GetQuestLogItemLink or GetQuestItemLink)(item.type, item:GetID())

			questQualityColors(item, name, link)
		end
	end)

	hooksecurefunc("QuestInfo_ShowRewards", function()
		local item, name, link

		for i = 1, MAX_NUM_ITEMS do
			item = _G["QuestInfoItem"..i]
			name = _G["QuestInfoItem"..i.."Name"]
			link = item.type and (QuestInfoFrame.questLog and GetQuestLogItemLink or GetQuestItemLink)(item.type, item:GetID())

			questQualityColors(item, name, link)
		end
	end)

	hooksecurefunc("QuestInfo_ShowRequiredMoney", requiredMoneyText)
end)