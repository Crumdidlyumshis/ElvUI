local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local format = format
local strjoin = strjoin
local pairs = pairs

local GetNumEquipmentSets = GetNumEquipmentSets
local GetEquipmentSetInfo = GetEquipmentSetInfo
local GetEquipmentSetItemIDs = GetEquipmentSetItemIDs
local GetInventoryItemID = GetInventoryItemID
local UseEquipmentSet = UseEquipmentSet

local EQUIPMENT_SET_EMPTY_SLOT = EQUIPMENT_SET_EMPTY_SLOT
local EQUIPMENT_SET_IGNORED_SLOT = EQUIPMENT_SET_IGNORED_SLOT

local eqSets = {}
local displayString, db = ''

local function IsSetEquipped(name)
	local items = GetEquipmentSetItemIDs(name)
	if not items then return false end

	for slot, itemID in pairs(items) do
		if itemID ~= EQUIPMENT_SET_IGNORED_SLOT and (GetInventoryItemID('player', slot) or EQUIPMENT_SET_EMPTY_SLOT) ~= itemID then
			return false
		end
	end

	return true
end

local function OnEnter()
	DT.tooltip:ClearLines()

	DT.tooltip:AddLine(L["Equipment Sets"])
	DT.tooltip:AddLine(' ')

	for _, set in pairs(eqSets) do
		DT.tooltip:AddLine(set.text, set.isEquipped and .2 or 1, set.isEquipped and 1 or .2, .2)
	end

	DT.tooltip:Show()
end

local function OnClick(self)
	E:SetEasyMenuAnchor(E.EasyMenu, self)
	_G.EasyMenu(eqSets, E.EasyMenu, nil, nil, nil, 'MENU')
end

local function OnEvent(self)
	local activeIndex
	local numSets = GetNumEquipmentSets()
	for i = 1, numSets do
		local set = eqSets[i]
		if not set then
			set = {
				checked = function(list) return list.isEquipped end,
				func = function(_, arg1) UseEquipmentSet(arg1) end
			}

			eqSets[i] = set
		end

		local name, iconFileID = GetEquipmentSetInfo(i)
		local isEquipped = IsSetEquipped(name)
		if isEquipped then
			activeIndex = i
		end

		set.name = name
		set.arg1 = name
		set.iconFileID = iconFileID
		set.isEquipped = isEquipped
		set.text = format('|T%s:20:20:0:0:64:64:4:60:4:60|t  %s', iconFileID, name)
	end

	for i = numSets + 1, #eqSets do
		eqSets[i] = nil
	end

	local set = eqSets[activeIndex]
	if not set then
		self.text:SetText(L["No Set Equipped"])
	elseif db.NoLabel then
		self.text:SetFormattedText(displayString, '', set.name, not db.NoIcon and set.iconFileID or '')
	else
		self.text:SetFormattedText(displayString, db.Label ~= '' and db.Label or L["Set:"], set.name, not db.NoIcon and set.iconFileID or '')
	end
end

local function ApplySettings(self, hex)
	if not db then
		db = E.global.datatexts.settings[self.name]
	end

	displayString = strjoin('', db.NoLabel and '%s' or '%s ', hex, '%s|r', not db.NoIcon and ' |T%s:16:16:0:0:64:64:4:60:4:60|t' or '')
end

DT:RegisterDatatext('Equipment Sets', nil, { 'EQUIPMENT_SETS_CHANGED', 'PLAYER_EQUIPMENT_CHANGED', 'EQUIPMENT_SWAP_FINISHED' }, OnEvent, nil, OnClick, OnEnter, nil, L["Equipment Sets"], nil, ApplySettings)
