local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')

function NP:Update_ThreatIndicator(frame)
	local db, status = NP.db.threat, frame.ThreatStatus
	if db.enable and db.indicator and frame.UnitType == 'ENEMY_NPC' and status and status > 0 then
		local color = frame.colors.threat[status]
		frame.ThreatIndicator:SetVertexColor(color.r or color[1], color.g or color[2], color.b or color[3])
		frame.ThreatIndicator:Show()
	else
		frame.ThreatIndicator:Hide()
	end
end

function NP:Construct_ThreatIndicator(frame)
	local texture = frame:CreateTexture(nil, 'OVERLAY')
	texture:SetTexture([[Interface\RAIDFRAME\UI-RaidFrame-Threat]])
	texture:Size(16)
	texture:Point('CENTER', frame, 'TOPRIGHT')
	texture:Hide()

	return texture
end
