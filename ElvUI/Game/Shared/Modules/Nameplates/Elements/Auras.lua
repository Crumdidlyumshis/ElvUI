local E, L, V, P, G = unpack(ElvUI)
local NP = E:GetModule('NamePlates')
local UF = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM
local LAI = E.Libs.LAI

--Lua functions
local ipairs, select, unpack, pairs = ipairs, select, unpack, pairs
local band = bit.band
local tinsert = table.insert
local ceil, floor, min = math.ceil, math.floor, math.min
local split, sub, lower = string.split, string.sub, string.lower
local utf8sub = string.utf8sub
local wipe = wipe
--WoW API / Variables
local CreateFrame = CreateFrame
local GetSpellInfo = GetSpellInfo
local GetPlayerInfoByGUID = GetPlayerInfoByGUID
local GetTime = GetTime
local RAID_CLASS_COLORS = RAID_CLASS_COLORS

local CREATED, VISIBLE, HIDDEN = 2, 1, 0

local RaidIconBit = {
	['STAR'] = 0x00100000,
	['CIRCLE'] = 0x00200000,
	['DIAMOND'] = 0x00400000,
	['TRIANGLE'] = 0x00800000,
	['MOON'] = 0x01000000,
	['SQUARE'] = 0x02000000,
	['CROSS'] = 0x04000000,
	['SKULL'] = 0x08000000
}

local ByRaidIcon = {}

function NP:LibAuraInfo_AURA_APPLIED(event, destGUID)
	self:UpdateElement_AurasByGUID(destGUID, event)
end

function NP:LibAuraInfo_AURA_REMOVED(event, destGUID)
	self:UpdateElement_AurasByGUID(destGUID, event)
end

function NP:LibAuraInfo_AURA_REFRESH(event, destGUID)
	self:LibAuraInfo_AURA_APPLIED(event, destGUID)
end

function NP:LibAuraInfo_AURA_APPLIED_DOSE(event, destGUID)
	self:LibAuraInfo_AURA_APPLIED(event, destGUID)
end

function NP:LibAuraInfo_AURA_CLEAR(event, destGUID)
	self:UpdateElement_AurasByGUID(destGUID, event)
end

function NP:LibAuraInfo_UNIT_AURA(event, destGUID)
	self:UpdateElement_AurasByGUID(destGUID, event)
end

function NP:UpdateTime(elapsed)
	self.timeLeft = self.timeLeft - elapsed
	self:SetValue(self.timeLeft)

	if self.nextUpdate > 0 then
		self.nextUpdate = self.nextUpdate - elapsed
		return
	end

	if self.timeLeft < 0 then
		self:SetScript('OnUpdate', nil)
		self:Hide()
		return
	end

	if E:Cooldown_HideNumbers(self) then
		self.text:SetText('')
		self.nextUpdate = 1
		return
	end

	local value, id, nextUpdate, remainder = E:GetTimeInfo(self.timeLeft, self.threshold, self.hhmmThreshold, self.mmssThreshold)
	self.nextUpdate = nextUpdate

	local style = E.TimeFormats[id]
	if style then
		local which = (self.textColors and 2 or 1) + (id < 3 and self.roundTime and 2 or 0)
		if self.textColors then
			self.text:SetFormattedText(style[which], value, self.textColors[id], remainder)
		else
			self.text:SetFormattedText(style[which], value, remainder)
		end
	end

	local color = self.timeColors[id]
	if color then
		self.text:SetTextColor(color.r, color.g, color.b)
	end
end

function NP:Update_AuraSource(auras, button, caster)
	local db = auras.db and auras.db.sourceText
	if not db or not db.enable or auras.forceShow or not caster or sub(caster, 5, 5) ~= '0' then
		button.source:SetText('')
		return
	end

	local _, class, _, _, _, name = GetPlayerInfoByGUID(caster)
	name = name or LAI:GetGUIDInfo(caster) or (caster == E.myguid and E.myname) or ''
	name = split('-', name)

	local color = db.class and E:ClassColor(class) or E:ClassColor('PRIEST')
	button.source:SetTextColor(color.r, color.g, color.b)
	button.source:SetText(db.length > 0 and utf8sub(name, 1, db.length) or name)
end

local unstableAffliction = GetSpellInfo(30108)
local vampiricTouch = GetSpellInfo(34914)
function NP:PostUpdateAura(auras, button)
	local colors, debuffColors, r, g, b = NP.db.colors, E.db.general.debuffColors
	local unitType = auras:GetParent().UnitType
	local enemyNPC = (unitType == 'ENEMY_NPC' or unitType == 'ENEMY_PLAYER') and not button.isPlayer

	if enemyNPC then
		if colors.auraByType then
			r, g, b = debuffColors.EnemyNPC.r, debuffColors.EnemyNPC.g, debuffColors.EnemyNPC.b
		end
	elseif colors.auraByDispels and button.name and (button.name == unstableAffliction or button.name == vampiricTouch) and E.myclass ~= 'WARLOCK' then
		r, g, b = debuffColors.BadDispel.r, debuffColors.BadDispel.g, debuffColors.BadDispel.b
	elseif colors.auraByType then
		local color = (button.dtype and DebuffTypeColor[button.dtype]) or DebuffTypeColor.none
		r, g, b = color.r * 0.6, color.g * 0.6, color.b * 0.6
	end

	if not r then
		r, g, b = unpack(E.media.bordercolor)
	end

	NP:StyleFrameColor(button, r, g, b)
	button.icon:SetDesaturated(enemyNPC and auras.db.desaturate and true or false)
end

function NP:SetAura(frame, guid, index, filter, isDebuff, visible)
	local isAura, name, texture, count, debuffType, duration, expiration, caster, spellID, _ = LAI:GUIDAura(guid, index, filter)

	if frame.forceShow or frame.forceCreate then
		spellID = 47540
		name, _, texture = GetSpellInfo(spellID)
		if frame.forceShow then
			isAura, count, debuffType, duration, expiration = true, 5, 'Magic', 0, 0
		end
	end

	if isAura then
		local position = visible + 1
		local button = frame[position] or NP:Construct_AuraIcon(frame, position)

		button.caster = caster
		button.filter = filter
		button.isDebuff = isDebuff

		local filterCheck = not frame.forceCreate
		if not (frame.forceShow or frame.forceCreate) then
			filterCheck = NP:AuraFilter(guid, button, name, texture, count, debuffType, duration, expiration, caster, spellID)
		end

		if filterCheck then
			if button.icon then button.icon:SetTexture(texture) end
			if button.count then button.count:SetText(count > 1 and count) end

			if duration > 0 and expiration ~= 0 then
				local timeLeft = expiration - GetTime()
				if timeLeft > 0 then
					button.timeLeft = timeLeft
					button.nextUpdate = 0

					button:SetMinMaxValues(0, duration)
					button:SetValue(timeLeft)

					button:SetScript('OnUpdate', NP.UpdateTime)
--				else
--					return HIDDEN
				end
			else
				button.timeLeft = nil
				button.text:SetText('')
				button:SetScript('OnUpdate', nil)
				button:SetMinMaxValues(0, 1)
				button:SetValue(0)
			end

			button:SetID(index)
			button:Show()

			if isDebuff and not frame.forceShow then
				NP:PostUpdateAura(frame, button)
			elseif isDebuff then
				local color = (debuffType and DebuffTypeColor[debuffType]) or DebuffTypeColor.none
				self:StyleFrameColor(button, color.r * 0.6, color.g * 0.6, color.b * 0.6)
			elseif frame.type == 'auras' then -- the button could have been a debuff
				self:StyleFrameColor(button, unpack(E.media.bordercolor))
				button.icon:SetDesaturated(false)
			end

			NP:Update_AuraSource(frame, button, caster)

			return VISIBLE
		elseif frame.forceCreate then
			button:Hide()

			return CREATED
		else
			return HIDDEN
		end
	end
end

function NP:Update_AurasPosition(frame, db)
	local width, height = db.size, (db.keepSizeRatio and db.size) or db.height

	for i = frame.anchoredIcons + 1, #frame do
		local button = frame[i]
		if not button then break end

		button:SetSize(width, height)
		button.icon:SetTexCoord(E:CropRatio(width, height))

		button.count:FontTemplate(LSM:Fetch('font', db.countFont), db.countFontSize, db.countFontOutline)
		button.count:ClearAllPoints()
		button.count:SetPoint(db.countPosition, db.countXOffset, db.countYOffset)

		button.text:FontTemplate(LSM:Fetch('font', db.durationFont), db.durationFontSize, db.durationFontOutline)
		button.text:ClearAllPoints()
		button.text:SetPoint(db.durationPosition, db.durationXOffset, db.durationYOffset)

		local source = db.sourceText
		button.source:FontTemplate(LSM:Fetch('font', source.font), source.fontSize, source.fontOutline)
		button.source:ClearAllPoints()
		button.source:SetPoint(source.position, source.xOffset, source.yOffset)

		button:SetOrientation(db.cooldownOrientation)

		button.bg:ClearAllPoints()
		if db.cooldownOrientation == 'VERTICAL' then
			button.bg:SetPoint('TOPLEFT', button)
			button.bg:SetPoint('BOTTOMRIGHT', button:GetStatusBarTexture(), 'TOPRIGHT')
		else
			button.bg:SetPoint('TOPRIGHT', button)
			button.bg:SetPoint('BOTTOMLEFT', button:GetStatusBarTexture(), 'BOTTOMRIGHT')
		end

		if db.reverseCooldown then
			button:SetStatusBarColor(0, 0, 0, 0.5)
			button.bg:SetTexture(0, 0, 0, 0)
		else
			button:SetStatusBarColor(0, 0, 0, 0)
			button.bg:SetTexture(0, 0, 0, 0.5)
		end
	end
end

-- same places as `UF:SetPosition` on retail
function NP:SetAuraPosition(auras, db, visible)
	local anchor = E.InversePoints[db.anchorPoint]
	local growthX = (UF.MatchGrowthX[db.anchorPoint] or db.growthX) == 'LEFT' and -1 or 1
	local growthY = (UF.MatchGrowthY[db.anchorPoint] or db.growthY) == 'DOWN' and -1 or 1
	local width, height = db.size + db.spacing, ((db.keepSizeRatio and db.size) or db.height) + db.spacing

	local center = anchor == 'TOP' or anchor == 'BOTTOM'
	local point = (center or anchor == 'LEFT' or anchor == 'RIGHT') and ((growthY == 1 and 'BOTTOM' or 'TOP')..(growthX == 1 and 'LEFT' or 'RIGHT')) or anchor

	for i = 1, visible do
		local button = auras[i]
		local col, row = (i - 1) % db.numAuras, floor((i - 1) / db.numAuras)
		local offset = center and (min(visible - (row * db.numAuras), db.numAuras) * width) / 2 or 0 -- each row is centered

		button:ClearAllPoints()
		button:SetPoint(point, auras, center and anchor or point, ((col * width) - offset) * growthX, row * height * growthY)
	end

	if visible == 0 and auras.smartFluid then
		auras:SetHeight(0.00001)
	else
		auras:SetHeight((ceil((visible > 0 and visible or 1) / db.numAuras) * height) - db.spacing)
	end
end

function NP:UpdateElement_AuraIcons(frame, guid, filter, limit, isDebuff)
	local index, visible, hidden, created = 1, 0, 0, 0

	wipe(frame.stacks)

	while visible < limit do
		local result = NP:SetAura(frame, guid, index, filter, isDebuff, visible)
		if not result then
			if frame.type ~= 'auras' or isDebuff then break end
			filter, isDebuff, index = 'HARMFUL', true, 0 -- it has both, buffs are first
		elseif result == HIDDEN then
			hidden = hidden + 1
		elseif result == VISIBLE then
			visible = visible + 1
		elseif result == CREATED then
			visible = visible + 1
			created = created + 1
		end
		index = index + 1
	end

	visible = visible - created

	for i = visible + 1, #frame do
		frame[i].timeLeft = nil
		frame[i]:SetScript('OnUpdate', nil)
		frame[i]:Hide()
	end
	return visible
end

function NP:UpdateElement_AuraFrames(frame, guid)
	for _, which in ipairs({'Auras', 'Buffs', 'Debuffs'}) do
		local auras = frame[which]
		local db = NP.db.units[frame.UnitType][auras.type]
		if db.enable then
			local isDebuff = which == 'Debuffs'
			local visible = NP:UpdateElement_AuraIcons(auras, guid, auras.filter or (isDebuff and 'HARMFUL' or 'HELPFUL'), db.numAuras * db.numRows, isDebuff)
			auras.visibleAuras = visible

			if #auras > auras.anchoredIcons then
				NP:Update_AurasPosition(auras, db)

				auras.anchoredIcons = #auras
			end

			UF.SortAuras(auras)
			NP:SetAuraPosition(auras, db, visible)
		end
	end

	NP:UpdateAuraSmartPosition(frame)
end

function NP:UpdateElement_Auras(frame)
	local guid = frame.guid
	if not guid then
		if RAID_CLASS_COLORS[frame.UnitClass] then
			guid = self:GetGUIDByName(frame.UnitName, frame.UnitType)
		elseif frame.RaidIcon:IsShown() then
			guid = ByRaidIcon[frame.RaidIconType]
		end

		if guid then
			frame.guid = guid
		elseif not frame.Auras.forceShow and not frame.Buffs.forceShow and not frame.Debuffs.forceShow then
			return
		end
	end

	local healthShown = frame.Health:IsShown()
	if healthShown then
		NP:UpdateElement_AuraFrames(frame, guid)
	end

	self:StyleFilterUpdate(frame, 'UNIT_AURA')

	if not healthShown and frame.Health:IsShown() then -- a filter showed it again
		NP:UpdateElement_AuraFrames(frame, guid)
	end
end

function NP:UpdateElement_AurasByGUID(guid, event)
	local destName, destFlags = LAI:GetGUIDInfo(guid)

	if destName then
		destName = split('-', destName)
	end

	local raidIcon
	if destFlags then
		for iconName, bitmask in pairs(RaidIconBit) do
			if band(destFlags, bitmask) > 0 then
				ByRaidIcon[iconName] = guid
				raidIcon = iconName
				break
			end
		end
	end

	local frame = self:SearchForFrame(guid, raidIcon)
	if frame then
		if frame.UnitType ~= 'ENEMY_NPC' and not self.GUIDList[guid] then
			self.GUIDList[guid] = {name = destName, unitType = frame.UnitType}
		end

		self:UpdateElement_Auras(frame)
	end
end

function NP:Construct_AuraIcon(parent, index)
	local db = NP.db.units[parent:GetParent().UnitType][parent.type]

	local button = CreateFrame('StatusBar', '$parentButton'..index, parent)
	NP:StyleFrame(button, true)

	button:SetStatusBarTexture(E.media.blankTex)
	button:SetStatusBarColor(0, 0, 0, 0)
	button:SetOrientation('VERTICAL')

	button.bg = button:CreateTexture()
	button.bg:SetTexture(0, 0, 0, 0.5)

	button.bg:SetPoint('TOPLEFT', button)
	button.bg:SetPoint('BOTTOMRIGHT', button:GetStatusBarTexture(), 'TOPRIGHT')

	button.icon = button:CreateTexture(nil, 'BORDER')
	button.icon:SetTexCoords()
	button.icon:SetAllPoints()

	button.count = button:CreateFontString(nil, 'OVERLAY')
	button.count:SetJustifyH('RIGHT')
	button.count:FontTemplate(LSM:Fetch('font', db.countFont), db.countFontSize, db.countFontOutline)

	button.text = button:CreateFontString(nil, 'OVERLAY')
	button.source = button:CreateFontString(nil, 'OVERLAY')
	button.source:FontTemplate(LSM:Fetch('font', db.sourceText.font), db.sourceText.fontSize, db.sourceText.fontOutline)

	-- support cooldown override
	if not button.isRegisteredCooldown then
		button.CooldownOverride = 'nameplates'
		button.isRegisteredCooldown = true
		button.forceEnabled = true

		if not E.RegisteredCooldowns.nameplates then E.RegisteredCooldowns.nameplates = {} end
		tinsert(E.RegisteredCooldowns.nameplates, button)
	end

	button.text:FontTemplate(LSM:Fetch('font', db.durationFont), db.durationFontSize, db.durationFontOutline)

	NP:Update_CooldownOptions(button)

	tinsert(parent, button)

	return button
end

function NP:Update_CooldownOptions(button)
	E:Cooldown_Options(button, self.db.cooldown, button)
end

local SmartPosition = {
	BUFFS_ON_DEBUFFS = { from = 'Buffs', to = 'Debuffs' },
	DEBUFFS_ON_BUFFS = { from = 'Debuffs', to = 'Buffs' },
	FLUID_BUFFS_ON_DEBUFFS = { from = 'Buffs', to = 'Debuffs', fluid = true },
	FLUID_DEBUFFS_ON_BUFFS = { from = 'Debuffs', to = 'Buffs', fluid = true }
}

local AttachTypes = { AURAS = 'Auras', BUFFS = 'Buffs', DEBUFFS = 'Debuffs' }

function NP:GetAuraAnchorFrame(frame, auraType)
	local unitDB = NP.db.units[frame.UnitType]
	local attachTo = unitDB[lower(auraType)].attachTo
	local target = AttachTypes[attachTo]

	local smart = SmartPosition[unitDB.smartAuraPosition]
	if smart then
		if smart.from == auraType then
			return frame[smart.to]
		elseif smart.to == auraType and target then
			return frame
		end
	end

	if target and target ~= auraType then
		local nextType = auraType ~= 'Debuffs' and target -- they can't be attached to each other
		for _ = 1, 2 do
			nextType = nextType and AttachTypes[unitDB[lower(nextType)].attachTo]
			if nextType == auraType then return frame end
		end

		return frame[target]
	elseif attachTo == 'HEALTH' then
		return frame.Health
	elseif attachTo == 'POWER' then
		return frame.Power
	end

	return frame
end

function NP:UpdateAuraSmartPosition(frame)
	local smart = SmartPosition[NP.db.units[frame.UnitType].smartAuraPosition]
	if not (smart and smart.fluid) then return end

	local element, other = frame[smart.from], frame[smart.to]
	local empty = (other.visibleAuras or 0) == 0
	local db = empty and other.db or element.db

	element:ClearAllPoints()
	element:SetPoint(E.InversePoints[db.anchorPoint], empty and NP:GetAuraAnchorFrame(frame, smart.to) or other, db.anchorPoint, db.xOffset, db.yOffset)
end

function NP:Configure_Auras(frame, auraType)
	local auras = frame[auraType]
	local db = self.db.units[frame.UnitType][auras.type]
	local smart = SmartPosition[self.db.units[frame.UnitType].smartAuraPosition]

	auras.db = db -- for SortAuras
	auras.smartFluid = smart and smart.fluid
	auras.visibleAuras = nil

	auras:SetWidth(db.numAuras * db.size + ((db.numAuras - 1) * db.spacing))
	auras:SetHeight((db.keepSizeRatio and db.size) or db.height)

	if auraType == 'Auras' then -- they can still be attached to each other
		frame.Buffs:ClearAllPoints()
		frame.Debuffs:ClearAllPoints()
	end

	auras:ClearAllPoints()
	auras:SetPoint(E.InversePoints[db.anchorPoint], self:GetAuraAnchorFrame(frame, auraType), db.anchorPoint, db.xOffset, db.yOffset)
end

function NP:ConstructElement_Auras(frame, auraType)
	local auras = CreateFrame('Frame', '$parent'..auraType, frame)
	auras:Show()
	auras:SetSize(150, 27)
	auras:SetPoint('TOP', 0, 22)
	auras.anchoredIcons = 0
	auras.stacks = {}
	auras.type = string.lower(auraType)

	return auras
end

local canDispell -- set for each aura by AuraFilter
function NP:CheckFilter(name, spellID, isPlayer, allowDuration, noDuration, ...)
	if not ... then return true end
	if not allowDuration then return false end

	for i = 1, select('#', ...) do
		local data = UF:GetFilterData((select(i, ...)))
		if not data.friend and not data.enemy then
			local custom = E.global.unitframe.aurafilters[data.real]
			if custom then -- Custom Filters
				local list = custom.spells
				local spell = list and (list[spellID] or list[name])
				if spell and spell.enable then
					if not data.allow and not data.block then
						return custom.type ~= 'Blacklist'
					else
						return not data.block
					end
				end
			else -- Special Filters
				local filterName = data.name
				if (filterName == 'Personal' and isPlayer)
				or (filterName == 'NonPersonal' and not isPlayer)
				or (filterName == 'Mount' and E.MountIDs[spellID])
				or (filterName == 'Dispellable' and canDispell)
				or (filterName == 'NoDuration' and noDuration)
				or (filterName == 'NotDispellable' and not canDispell) then
					return not data.block
				end
			end
		end
	end
end

function NP:AuraStacks(auras, button, name, icon, count, caster)
	local matching = caster and sub(caster, 5, 5) == '0' and caster..name or name -- keep the auras of players apart
	local amount = (count and count > 0 and count) or 1
	local stack = auras.stacks[matching]
	if not stack then
		auras.stacks[matching] = button
		button.matches = amount
		button.texture = icon
	elseif stack.texture == icon then
		stack.matches = stack.matches + amount
		stack.count:SetText(stack.matches)

		return true -- its stacking
	end
end

function NP:AuraFilter(guid, button, name, texture, count, debuffType, duration, expiration, caster, spellID)
	local parent = button:GetParent()
	local parentType = parent.type
	local db = NP.db.units[parent:GetParent().UnitType][parentType]
	if not db then return true end

	local isPlayer = caster == E.myguid

	-- keep these same as in `UF:AuraFilter`
	button.isPlayer = isPlayer
	button.dtype = debuffType
	button.duration = duration
	button.expiration = expiration
	button.stackCount = count
	button.name = name
	button.spellID = spellID
	button.spell = name
	button.priority = 0
	button.noTime = not duration or duration == 0

	local priority = db.priority
	local noDuration = (not duration or duration == 0)
	local allowDuration = noDuration or (duration and (duration > 0) and (db.maxDuration == 0 or duration <= db.maxDuration) and (db.minDuration == 0 or duration >= db.minDuration))
	local filterCheck

	if priority ~= '' then
		if parentType == 'debuffs' then canDispell = debuffType and E:IsDispellableByMe(debuffType) else canDispell = E.myclass == 'MAGE' and debuffType == 'Magic' end
		filterCheck = NP:CheckFilter(name, spellID, isPlayer, allowDuration, noDuration, split(',', priority))
	else
		filterCheck = allowDuration and true -- Allow all auras to be shown when the filter list is empty, while obeying duration sliders
	end

	if filterCheck and db.stackAuras and NP:AuraStacks(parent, button, name, texture, count, caster) then
		return false -- stacking so dont allow it
	end

	return filterCheck
end