local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

--Lua functions
local _G = _G
local find, gsub = string.find, string.gsub
--WoW API / Variables

S:AddCallback("Skin_Gossip", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.gossip then return end

	-- Gossip
	GossipFramePortrait:Kill()
	GossipFrameGreetingPanel:StripTextures()

	GossipFrame:CreateBackdrop("Transparent")
	GossipFrame.backdrop:Point("TOPLEFT", 11, -12)
	GossipFrame.backdrop:Point("BOTTOMRIGHT", -32, 0)

	S:SetUIPanelWindowInfo(GossipFrame, "width")
	S:SetBackdropHitRect(GossipFrame)

	S:HandleCloseButton(GossipFrameCloseButton, GossipFrame.backdrop)

	S:HandleTrimScrollBar(GossipGreetingScrollFrameScrollBar)
	S:HandleButton(GossipFrameGreetingGoodbyeButton)

	for i = 1, NUMGOSSIPBUTTONS do
		local button = _G["GossipTitleButton"..i]
		S:HandleButtonHighlight(button)
	end

	GossipFrameNpcNameText:ClearAllPoints()
	GossipFrameNpcNameText:Point("TOP", GossipFrame, "TOP", -6, -15)

	GossipGreetingScrollFrame:Size(304, 402)
	GossipGreetingScrollFrame:Point("TOPLEFT", GossipFrame, "TOPLEFT", 19, -73)

	GossipGreetingScrollFrameScrollBar:Point("TOPLEFT", GossipGreetingScrollFrame, "TOPRIGHT", 3, -19)
	GossipGreetingScrollFrameScrollBar:Point("BOTTOMLEFT", GossipGreetingScrollFrame, "BOTTOMRIGHT", 3, 19)

	GossipFrameGreetingGoodbyeButton:Point("BOTTOMRIGHT", -40, 8)

	if not E.private.skins.parchmentRemoverEnable then
		S:HandleParchment(GossipFrameGreetingPanel, GossipGreetingScrollFrame)
	end

	hooksecurefunc("GossipFrameUpdate", function()
		local lightText = S:UseLightText()
		S:SetParchmentText(GossipGreetingText, QuestFont)

		for i = 1, GossipFrame.buttonIndex do
			local button = _G["GossipTitleButton"..i]

			if button.highlightGradient then -- GossipResize changes the height to fit the text
				button.highlightGradient:Height(button:GetHeight() * 0.95)
			end

			S:SetParchmentText(button:GetFontString(), QuestFont)

			if lightText and button:GetText() and find(button:GetText(), "|cff000000") then
				button:SetText(gsub(button:GetText(), "|cff000000", "|cffFFFF00"))
			end
		end
	end)

	-- ItemText
	ItemTextScrollFrame:StripTextures()
	ItemTextFrame:StripTextures(true)
	ItemTextFrame:CreateBackdrop("Transparent")
	ItemTextFrame.backdrop:Point("TOPLEFT", 11, -12)
	ItemTextFrame.backdrop:Point("BOTTOMRIGHT", -32, 76)

	S:SetUIPanelWindowInfo(ItemTextFrame, "width")
	S:SetBackdropHitRect(ItemTextFrame)

	local settingColor
	hooksecurefunc(ItemTextPageText, "SetTextColor", function(self)
		if settingColor then return end

		local material = ItemTextGetMaterial()
		settingColor = true
		self:SetTextColor(S:GetParchmentTextColor(material))
		settingColor = nil

		if S:UseLightText(material) then -- the font of the books has no shadow of its own
			self:SetShadowColor(0, 0, 0, 1)
			self:SetShadowOffset(1, -1)
		else
			self:SetShadowColor(0, 0, 0, 0)
		end

		S:UpdateParchment(ItemTextFrame, material)
	end)

	S:HandleCloseButton(ItemTextCloseButton, ItemTextFrame.backdrop)

	S:HandleNextPrevButton(ItemTextPrevPageButton)
	S:HandleNextPrevButton(ItemTextNextPageButton)

	S:HandleTrimScrollBar(ItemTextScrollFrameScrollBar)

	ItemTextTitleText:Point("CENTER", -15, 230)

	ItemTextCurrentPage:Point("TOP", -15, -52)

	ItemTextPrevPageButton:Point("CENTER", ItemTextFrame, "TOPLEFT", 100, -58)
	ItemTextNextPageButton:Point("CENTER", ItemTextFrame, "TOPRIGHT", -130, -58)

	ItemTextPrevPageButton:GetRegions():Point("LEFT", ItemTextPrevPageButton, "RIGHT", 3, 0)
	ItemTextNextPageButton:GetRegions():Point("RIGHT", ItemTextNextPageButton, "LEFT", -3, 0)

	ItemTextScrollFrame:Width(283)
	ItemTextScrollFrame:Point("TOPRIGHT", -61, -73)

	if not E.private.skins.parchmentRemoverEnable then
		S:HandleParchment(ItemTextFrame, ItemTextScrollFrame)
	end

	ItemTextScrollFrameScrollBar:Point("TOPLEFT", ItemTextScrollFrame, "TOPRIGHT", 3, -19)
	ItemTextScrollFrameScrollBar:Point("BOTTOMLEFT", ItemTextScrollFrame, "BOTTOMRIGHT", 3, 19)
end)