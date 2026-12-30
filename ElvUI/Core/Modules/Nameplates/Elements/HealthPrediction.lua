local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')
local LSM = E.Libs.LSM
local HealComm = LibStub('LibHealComm-4.0')

local ipairs, pairs = ipairs, pairs
local min, select = min, select
local CreateFrame = CreateFrame

local events = {
	'HealComm_HealStarted',
	'HealComm_HealUpdated',
	'HealComm_HealDelayed',
	'HealComm_HealStopped',
	'HealComm_ModifierChanged',
	'HealComm_GUIDDisappeared'
}

local function UpdateBar(bar, previous, width, amount, maxHealth)
	if amount <= 0 then
		bar:Hide()
		return previous
	end

	bar:ClearAllPoints()
	bar:SetPoint('TOPLEFT', previous, 'TOPRIGHT')
	bar:SetPoint('BOTTOMLEFT', previous, 'BOTTOMRIGHT')
	bar:SetWidth(width)
	bar:SetMinMaxValues(0, maxHealth)
	bar:SetValue(amount)
	bar:Show()

	return bar:GetStatusBarTexture()
end

-- only nameplates with a known guid can have incoming heals
function NP:Update_HealthPrediction(frame)
	local element, health = frame.HealthPrediction, frame.Health
	local my, all = 0, 0

	local _, maxHealth = frame.oldHealthBar:GetMinMaxValues()
	if frame.guid and maxHealth > 0 and health:IsShown() and NP.db.units[frame.UnitType].health.healPrediction then
		local missing = maxHealth - frame.oldHealthBar:GetValue()
		all = min(HealComm:GetHealAmount(frame.guid, HealComm.ALL_HEALS) or 0, missing)
		my = min(HealComm:GetHealAmount(frame.guid, HealComm.ALL_HEALS, nil, E.myguid) or 0, all)
	end

	local width = health:GetWidth()
	local previous = UpdateBar(element.healingPlayer, health:GetStatusBarTexture(), width, my, maxHealth)
	UpdateBar(element.healingOther, previous, width, all - my, maxHealth)
end

local function UpdateGUIDs(...)
	for frame in pairs(NP.VisiblePlates) do
		for i = 1, select('#', ...) do
			if frame.guid and frame.guid == select(i, ...) then
				NP:Update_HealthPrediction(frame)
				break
			end
		end
	end
end

local function HealUpdated(_, _, _, _, _, ...) UpdateGUIDs(...) end
local function HealModified(_, guid) UpdateGUIDs(guid) end

function NP:ToggleHealthPrediction()
	local enabled
	for _, unit in ipairs({'FRIENDLY_PLAYER', 'ENEMY_PLAYER', 'FRIENDLY_NPC', 'ENEMY_NPC'}) do
		enabled = enabled or NP.db.units[unit].health.healPrediction
	end

	for i, event in ipairs(events) do
		if enabled then
			HealComm.RegisterCallback('ElvUI_NamePlates', event, i <= 4 and HealUpdated or HealModified)
		else
			HealComm.UnregisterCallback('ElvUI_NamePlates', event)
		end
	end
end

function NP:Configure_HealthPrediction(frame)
	local element, colors = frame.HealthPrediction, NP.db.colors.healPrediction
	local texture = LSM:Fetch('statusbar', NP.db.statusbar)

	element.healingPlayer:SetStatusBarTexture(texture)
	element.healingPlayer:SetStatusBarColor(colors.personal.r, colors.personal.g, colors.personal.b, colors.personal.a)
	element.healingOther:SetStatusBarTexture(texture)
	element.healingOther:SetStatusBarColor(colors.others.r, colors.others.g, colors.others.b, colors.others.a)
end

function NP:Construct_HealthPrediction(frame)
	local element = {}
	for _, name in ipairs({'healingPlayer', 'healingOther'}) do
		local bar = CreateFrame('StatusBar', nil, frame.Health)
		bar:SetStatusBarTexture(LSM:Fetch('statusbar', NP.db.statusbar))
		bar:SetFrameLevel(frame.Health:GetFrameLevel())
		bar:Hide()

		element[name] = bar
	end

	return element
end
