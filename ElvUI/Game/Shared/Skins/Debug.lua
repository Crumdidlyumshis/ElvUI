local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')
local TT = E:GetModule('Tooltip')

local _G = _G
local next = next

S:AddCallbackForAddon('Blizzard_DebugTools', 'Skin_Blizzard_DebugTools', function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.debug then return end

	_G.ScriptErrorsFrame:SetParent(E.UIParent)
	_G.ScriptErrorsFrame:StripTextures()
	_G.ScriptErrorsFrame:SetTemplate('Transparent')

	S:HandleTrimScrollBar(_G.ScriptErrorsFrameScrollFrameScrollBar)
	S:HandleCloseButton(_G.ScriptErrorsFrameClose, _G.ScriptErrorsFrame)

	_G.ScriptErrorsFrameScrollFrameText:FontTemplate(nil, 13)
	_G.ScriptErrorsFrameScrollFrameText:Width(461)

	_G.ScriptErrorsFrameScrollFrame:CreateBackdrop('Default')
	_G.ScriptErrorsFrameScrollFrame.backdrop:Point('BOTTOMRIGHT', 1, -2)
	_G.ScriptErrorsFrameScrollFrame:OffsetFrameLevel(2)
	_G.ScriptErrorsFrameScrollFrame:Width(461)
	_G.ScriptErrorsFrameScrollFrame:Point('TOPLEFT', 9, -30)

	_G.ScriptErrorsFrameScrollFrameScrollBar:Point('TOPLEFT', _G.ScriptErrorsFrameScrollFrame, 'TOPRIGHT', 4, -18)
	_G.ScriptErrorsFrameScrollFrameScrollBar:Point('BOTTOMLEFT', _G.ScriptErrorsFrameScrollFrame, 'BOTTOMRIGHT', 4, 17)

	_G.EventTraceFrame:StripTextures()
	_G.EventTraceFrame:SetTemplate('Transparent')
	S:HandleSliderFrame(_G.EventTraceFrameScroll)

	for _, child in next, { _G.ScriptErrorsFrame:GetChildren() } do
		if child:IsObjectType('Button') and not child:GetName() then
			S:HandleButton(child)
		end
	end

	-- Tooltips
	if E.private.skins.blizzard.tooltip then
		TT:SecureHookScript(_G.FrameStackTooltip, 'OnShow', 'SetStyle')
		TT:SecureHookScript(_G.EventTraceTooltip, 'OnShow', 'SetStyle')
	end

	S:HandleCloseButton(_G.EventTraceFrameCloseButton, _G.EventTraceFrame)
end)
