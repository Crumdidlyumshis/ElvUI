local E, L, V, P, G = unpack(ElvUI)
local D = E:GetModule('DebugTools')

local _G = _G
local hooksecurefunc = hooksecurefunc

local InCombatLockdown = InCombatLockdown
local CreateFrame = CreateFrame
local UIParent = UIParent

local IsAddOnLoaded, LoadAddOn = IsAddOnLoaded, LoadAddOn
local StaticPopup_Hide = StaticPopup_Hide
local GetCVarBool = GetCVarBool

local BUTTON_WIDTH = 75
local BUTTON_HEIGHT = 23
local BUTTON_SPACING = 2

D.HideFrame = CreateFrame('Frame')

function D:ClearHighlight()
	self:HighlightText(0, 0)
end

function D:ScriptErrors_ClearHighlight()
	D.ClearHighlight(_G.ScriptErrorsFrameScrollFrameText)
end

function D:OnClick_FirstButton()
	self.frame.index = 1
	_G.ScriptErrorsFrame_Update()
end

function D:OnClick_LastButton()
	self.frame.index = #self.frame.order
	_G.ScriptErrorsFrame_Update()
end

function D:ModifyErrorFrame()
	local frame = _G.ScriptErrorsFrame
	local scrollFrame = _G.ScriptErrorsFrameScrollFrame
	local text = _G.ScriptErrorsFrameScrollFrameText
	text.cursorOffset = 0
	text.cursorHeight = 0
	text:SetScript('OnEditFocusGained', nil)

	-- Sometimes the locals table does not have an entry for an index, which can cause an argument #6 error
	-- in Blizzard_DebugTools.lua:430 and then cause a C stack overflow, this will prevent that
	local ScriptErrorsFrame_Update = _G.ScriptErrorsFrame_Update
	_G.ScriptErrorsFrame_Update = function(...)
		local index = frame.index
		if not index or not frame.order[index] then
			index = #frame.order
		end

		if index > 0 then
			frame.locals[index] = frame.locals[index] or 'No locals to dump'
		end

		ScriptErrorsFrame_Update(...)
	end

	hooksecurefunc('ScriptErrorsFrame_Update', D.ScriptErrors_ClearHighlight)

	-- Unhighlight text when focus is hit
	text:HookScript('OnEscapePressed', D.ClearHighlight)
	frame:Size(500, 300)
	scrollFrame:Size(frame:GetWidth() - 45, frame:GetHeight() - 71)
	text:Width(scrollFrame:GetWidth())

	-- Add a first button
	local firstButton = CreateFrame('Button', nil, frame, 'UIPanelButtonTemplate')
	firstButton:Point('BOTTOM', -((BUTTON_WIDTH + BUTTON_WIDTH/2) + (BUTTON_SPACING * 4)), 8)
	firstButton:SetText('First')
	firstButton:Size(BUTTON_WIDTH, BUTTON_HEIGHT)
	firstButton:SetScript('OnClick', D.OnClick_FirstButton)
	firstButton.frame = frame
	frame.firstButton = firstButton

	frame.previous:ClearAllPoints()
	frame.previous:Point('BOTTOMLEFT', firstButton, 'BOTTOMRIGHT', BUTTON_SPACING, 0)
	frame.previous:Size(BUTTON_WIDTH, BUTTON_HEIGHT)

	frame.next:ClearAllPoints()
	frame.next:Point('BOTTOMLEFT', frame.previous, 'BOTTOMRIGHT', BUTTON_SPACING, 0)
	frame.next:Size(BUTTON_WIDTH, BUTTON_HEIGHT)

	-- Also add a Last button for errors
	local lastButton = CreateFrame('Button', nil, frame, 'UIPanelButtonTemplate')
	lastButton:Point('BOTTOMLEFT', frame.next, 'BOTTOMRIGHT', BUTTON_SPACING, 0)
	lastButton:Size(BUTTON_WIDTH, BUTTON_HEIGHT)
	lastButton:SetText('Last')
	lastButton:SetScript('OnClick', D.OnClick_LastButton)
	lastButton.frame = frame
	frame.lastButton = lastButton

	frame.close:ClearAllPoints()
	frame.close:Point('BOTTOMRIGHT', -8, 8)
	frame.close:Size(BUTTON_WIDTH, BUTTON_HEIGHT)

	frame.indexLabel:ClearAllPoints()
	frame.indexLabel:Point('BOTTOMLEFT', 0, 12)
end

function D:ScriptErrorsFrame_UpdateButtons()
	local frame = _G.ScriptErrorsFrame
	if not frame.firstButton then return end

	if frame.index == 0 or #frame.order == 1 then
		frame.lastButton:Disable()
		frame.firstButton:Disable()
	else
		frame.lastButton:Enable()
		frame.firstButton:Enable()
	end
end

function D:ScriptErrorsFrame_OnError(_, keepHidden)
	if keepHidden or D.MessagePrinted or not InCombatLockdown() or not GetCVarBool('scriptErrors') then return end

	E:Print(L["|cFFE30000Lua error recieved. You can view the error message when you exit combat."])

	D.MessagePrinted = true
end

function D:PLAYER_REGEN_ENABLED()
	_G.ScriptErrorsFrame:SetParent(UIParent)

	D.MessagePrinted = nil
end

function D:PLAYER_REGEN_DISABLED()
	_G.ScriptErrorsFrame:SetParent(D.HideFrame)
end

function D:StaticPopup_Show(name)
	if name == 'ADDON_ACTION_FORBIDDEN' then
		StaticPopup_Hide(name)
	end
end

function D:Initialize()
	D.Initialized = true
	D.HideFrame:Hide()

	if not IsAddOnLoaded('Blizzard_DebugTools') then
		LoadAddOn('Blizzard_DebugTools')
	end

	D:ModifyErrorFrame()
	D:SecureHook('ScriptErrorsFrame_UpdateButtons')
	D:SecureHook('ScriptErrorsFrame_OnError')
	D:SecureHook('StaticPopup_Show')

	D:RegisterEvent('PLAYER_REGEN_DISABLED')
	D:RegisterEvent('PLAYER_REGEN_ENABLED')
end

E:RegisterModule(D:GetName())
