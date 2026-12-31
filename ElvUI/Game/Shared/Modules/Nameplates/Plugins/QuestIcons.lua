local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')
local LSM = E.Libs.LSM

local wipe, next, floor, strmatch = wipe, next, floor, strmatch

local CreateFrame = CreateFrame
local GetNumQuestLeaderBoards = GetNumQuestLeaderBoards
local GetNumQuestLogEntries = GetNumQuestLogEntries
local GetQuestDifficultyColor = GetQuestDifficultyColor
local GetQuestLogLeaderBoard = GetQuestLogLeaderBoard
local GetQuestLogTitle = GetQuestLogTitle
local IsInInstance = IsInInstance

local activeQuests = {} --[questTitle] = quest data
NP.QuestIcons = {
	activeQuests = activeQuests
}

do -- used by the quest tags
	local questLog = CreateFrame('Frame')
	questLog.changed = true
	questLog:RegisterEvent('QUEST_LOG_UPDATE')
	questLog:SetScript('OnEvent', function(self)
		self.changed = true
	end)

	local function GetQuestObjectives(index)
		local list = {}
		for i = 1, GetNumQuestLeaderBoards(index) do
			local text, _, finished = GetQuestLogLeaderBoard(i, index)
			if text and not finished then
				local have, need = strmatch(text, '(%d+)%s*/%s*(%d+)')
				local diff = need and floor(need - have) or 0
				if diff > 0 then
					list[text] = { value = diff }
				end
			end
		end

		return next(list) and list
	end

	function NP:GetActiveQuests()
		if questLog.changed then
			questLog.changed = nil

			wipe(activeQuests)

			for index = 1, (GetNumQuestLogEntries()) do
				local title, level, _, _, isHeader = GetQuestLogTitle(index)
				local objectives = title and not isHeader and GetQuestObjectives(index)
				if objectives then
					activeQuests[title] = { title = title, color = GetQuestDifficultyColor(level), objectives = objectives }
				end
			end
		end

		return activeQuests
	end
end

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
