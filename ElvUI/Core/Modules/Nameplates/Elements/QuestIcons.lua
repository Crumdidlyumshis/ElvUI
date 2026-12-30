local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')
local LSM = E.Libs.LSM

local CreateFrame = CreateFrame
local IsInInstance = IsInInstance

-- the quest log only names the units which have to be killed
function NP:Update_QuestIcons(frame)
	local element, db = frame.QuestIcons, NP.db.units[frame.UnitType].questIcon
	local count = db and db.enable and frame ~= NP.TestFrame and not IsInInstance() and NP.QuestUnits[frame.UnitName]
	if not count then
		element:Hide()
		return
	end

	element:Size(db.size)
	element:ClearAllPoints()
	element:Point(E.InversePoints[db.position], frame, db.position, db.xOffset, db.yOffset)

	element.Skull:SetAlpha(db.hideIcon and 0 or 1)

	element.Text:FontTemplate(LSM:Fetch('font', db.font), db.fontSize, db.fontOutline)
	element.Text:ClearAllPoints()
	element.Text:Point('CENTER', element, db.textPosition, db.textXOffset, db.textYOffset)
	element.Text:SetText(count > 1 and count or '')

	element:Show()
end

local watcher = CreateFrame('Frame')
watcher:SetScript('OnEvent', function()
	NP:CacheQuestUnits()
	NP:ForEachVisiblePlate('Update_QuestIcons')
end)

function NP:ToggleQuestIcons()
	if NP.db.units.ENEMY_NPC.questIcon.enable or NP.db.units.FRIENDLY_NPC.questIcon.enable then
		watcher:RegisterEvent('QUEST_LOG_UPDATE')
		NP:CacheQuestUnits()
	else
		watcher:UnregisterEvent('QUEST_LOG_UPDATE')
	end
end

function NP:Construct_QuestIcons(frame)
	local element = CreateFrame('Frame', '$parentQuestIcons', frame)
	element:Size(20)
	element:Hide()

	element.Skull = element:CreateTexture(nil, 'BORDER')
	element.Skull:SetTexture(E.Media.Textures.SkullIcon)
	element.Skull:SetAllPoints()

	element.Text = element:CreateFontString(nil, 'OVERLAY')
	element.Text:FontTemplate()
	element.Text:SetJustifyH('CENTER')

	return element
end
