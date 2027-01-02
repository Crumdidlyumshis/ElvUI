local _, ns = ...
local oUF = oUF or ns.oUF
assert(oUF, 'oUF_AuraBars was unable to locate oUF install.')

local VISIBLE = 1
local HIDDEN = 0

local mod = mod
local max, min = math.max, math.min
local tinsert = table.insert

local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local GetSpellInfo = GetSpellInfo
local GetTime = GetTime
local UnitAura = UnitAura
local UnitIsFriend = UnitIsFriend

local YEAR, DAY, HOUR, MINUTE = 31557600, 86400, 3600, 60
local function FormatTime(sec)
	if sec < MINUTE then
		return '%.1fs', sec
	elseif sec < HOUR then
		local mins = mod(sec, HOUR) / MINUTE
		local secs = mod(sec, MINUTE)
		return '%dm %ds', mins, secs
	elseif sec < DAY then
		local hrs = mod(sec, DAY) / HOUR
		local mins = mod(sec, HOUR) / MINUTE
		return '%dh %dm', hrs, mins
	else
		local days = mod(sec, YEAR) / DAY
		local hrs = mod(sec, DAY) / HOUR
		return '%dd %dh', days, hrs
	end
end

local function UpdateTooltip(self)
	if self.__owner.forceShow then return end

	GameTooltip:SetUnitAura(self.unit, self.index, self.filter)
end

local function OnEnter(self)
	if not self:IsVisible() then return end

	GameTooltip:SetOwner(self, self.__owner.tooltipAnchor, self.__owner.tooltipAnchorX, self.__owner.tooltipAnchorY)
	self:UpdateTooltip()
end

local function OnLeave()
	GameTooltip:Hide()
end

local function SetBarValue(bar, value, start)
	if start and bar.SetValue_ then -- don't smooth from the last aura
		bar:SetValue_(value)
	end

	bar:SetValue(value)
end

local function UpdateValue(bar, start)
	local element = bar.__owner
	local remain = max(0, bar.expiration - GetTime())
	local scaleTime = element.scaleTime and element.scaleTime > 0 and element.scaleTime

	SetBarValue(bar, min(1, remain / (scaleTime or bar.duration)), start)

	if element.sparkEnabled and (not scaleTime or remain < scaleTime) then
		bar.spark:Show()
	else
		bar.spark:Hide()
	end

	if element.CustomTime then
		element.CustomTime(bar, remain)
	else
		bar.timeText:SetFormattedText(FormatTime(remain))
	end
end

local function OnUpdate(bar, elapsed)
	bar.elapsed = (bar.elapsed or 0) + elapsed

	if bar.elapsed > 0.01 then
		UpdateValue(bar)

		bar.elapsed = 0
	end
end

local function CreateAuraBar(element, index)
	local bar = CreateFrame('StatusBar', element:GetName()..'StatusBar'..index, element)
	bar:SetStatusBarTexture([[Interface\TargetingFrame\UI-StatusBar]])
	bar:SetMinMaxValues(0, 1)
	bar:SetScript('OnEnter', OnEnter)
	bar:SetScript('OnLeave', OnLeave)
	bar:EnableMouse(false)

	local spark = bar:CreateTexture(nil, 'OVERLAY')
	spark:SetTexture([[Interface\CastingBar\UI-CastingBar-Spark]])
	spark:SetWidth(12)
	spark:SetBlendMode('ADD')
	spark:SetPoint('CENTER', bar:GetStatusBarTexture(), 'RIGHT')

	local icon = bar:CreateTexture(nil, 'ARTWORK')
	icon:SetPoint('RIGHT', bar, 'LEFT', -element.barSpacing, 0)
	icon:SetSize(element.height, element.height)

	local nameText = bar:CreateFontString(nil, 'OVERLAY', 'NumberFontNormal')
	nameText:SetPoint('LEFT', bar, 'LEFT', 2, 0)

	local timeText = bar:CreateFontString(nil, 'OVERLAY', 'NumberFontNormal')
	timeText:SetPoint('RIGHT', bar, 'RIGHT', -2, 0)

	bar.icon = icon
	bar.spark = spark
	bar.nameText = nameText
	bar.timeText = timeText
	bar.__owner = element
	bar.UpdateTooltip = UpdateTooltip

	if(element.PostCreateBar) then element:PostCreateBar(bar) end

	return bar
end

local function CustomFilter(element, unit, bar, name)
	if (element.onlyShowPlayer and bar.isPlayer) or (not element.onlyShowPlayer and name) then
		return true
	end
end

local function UpdateBar(element, bar)
	if bar.count > 1 then
		bar.nameText:SetFormattedText('[%d] %s', bar.count, bar.spell)
	else
		bar.nameText:SetText(bar.spell)
	end

	local r, g, b = .2, .6, 1
	local debuffType = bar.debuffType
	if bar.filter == 'HARMFUL' then
		if not debuffType or debuffType == '' then
			debuffType = 'none'
		end

		local color = DebuffTypeColor[debuffType] or DebuffTypeColor.none
		r, g, b = color.r, color.g, color.b
	end

	bar.icon:SetTexture(bar.texture)
	bar.icon:SetSize(element.height, element.height)
	bar:SetStatusBarColor(r, g, b)
	bar:SetSize(element.width, element.height)
	bar:EnableMouse(not element.disableMouse)
	bar:SetID(bar.index)
	bar:Show()

	if element.PostUpdateBar then
		element:PostUpdateBar(bar.unit, bar, bar.index, bar.position, bar.duration, bar.expiration, debuffType, bar.isStealable)
	end
end

local function AuraUpdate(element, unit, index, offset, filter, isDebuff, visible)
	local name, rank, texture, count, debuffType, duration, expiration, source, isStealable, shouldConsolidate, spellID = UnitAura(unit, index, filter)

	if element.forceShow then
		spellID = 47540
		name, rank, texture = GetSpellInfo(spellID)
		count, debuffType, duration, expiration, source, isStealable, shouldConsolidate = 5, 'Magic', 0, 0, 'player', nil, nil
	end

	if not name then return end

	local position = visible + offset + 1
	local bar = element[position]
	if not bar then
		bar = (element.CreateBar or CreateAuraBar) (element, position)
		tinsert(element, bar)
		element.createdBars = element.createdBars + 1
	end

	bar.unit = unit
	bar.count = count or 0
	bar.index = index
	bar.filter = filter
	bar.texture = texture
	bar.isDebuff = isDebuff
	bar.debuffType = debuffType
	bar.isStealable = isStealable
	bar.isPlayer = source == 'player' or source == 'vehicle'
	bar.position = position
	bar.duration = duration
	bar.expiration = expiration
	bar.spellID = spellID
	bar.spell = name
	bar.noTime = (duration == 0 or expiration == 0)

	if not element.forceShow and not (element.CustomFilter or CustomFilter) (element, unit, bar, name, rank, texture,
		count, debuffType, duration, expiration, source, isStealable, shouldConsolidate, spellID) then
		return HIDDEN
	end

	UpdateBar(element, bar)

	if bar.noTime then
		bar:SetScript('OnUpdate', nil)
		SetBarValue(bar, 1, true)
		bar.timeText:SetText('')
		bar.spark:Hide()
	else
		UpdateValue(bar, true)

		bar:SetScript('OnUpdate', OnUpdate)
	end

	return VISIBLE
end

local function SetPosition(element, from, to)
	local height = element.height
	local spacing = element.spacing
	local anchor = element.initialAnchor
	local growth = element.growth == 'DOWN' and -1 or 1
	local x, y = element.xOffset or element.barSpacing, element.yOffset or 0

	for i = from, to do
		local bar = element[i]
		if not bar then break end

		bar:ClearAllPoints()
		bar:SetPoint(anchor, element, anchor, x, growth * (y + ((i - 1) * (height + spacing))))
	end
end

local function FilterBars(element, unit, filter, limit, isDebuff, offset, dontHide)
	if(not offset) then offset = 0 end
	local index = 1
	local visible = 0
	local hidden = 0

	while(visible < limit) do
		local result = AuraUpdate(element, unit, index, offset, filter, isDebuff, visible)
		if(not result) then
			break
		elseif(result == VISIBLE) then
			visible = visible + 1
		elseif(result == HIDDEN) then
			hidden = hidden + 1
		end

		index = index + 1
	end

	if(not dontHide) then
		for i = visible + offset + 1, #element do
			element[i]:SetScript('OnUpdate', nil)
			element[i]:Hide()
		end
	end

	return visible, hidden
end

local function UpdateAuras(self, event, unit)
	if(self.unit ~= unit) then return end

	local element = self.AuraBars
	if(not element) then return end

	if(element.PreUpdate) then element:PreUpdate(unit) end

	local filter = UnitIsFriend('player', unit) and (element.friendlyAuraType or 'HELPFUL') or element.enemyAuraType or 'HARMFUL'
	element.visibleAuras = FilterBars(element, unit, filter, element.maxBars, filter == 'HARMFUL', 0)

	local fromRange, toRange
	if(element.PreSetPosition) then
		fromRange, toRange = element:PreSetPosition(element.maxBars)
	end

	if(fromRange or element.createdBars > element.anchoredBars) then
		(element.SetPosition or SetPosition) (element, fromRange or element.anchoredBars + 1, toRange or element.createdBars)
		element.anchoredBars = element.createdBars
	end

	if(element.PostUpdate) then element:PostUpdate(unit) end
end

local function Update(self, event, unit)
	if(self.unit ~= unit) then return end

	UpdateAuras(self, event, unit)

	-- Assume no event means someone wants to re-anchor things. This is usually
	-- done by UpdateAllElements and :ForceUpdate.
	if(event == 'ForceUpdate' or not event) then
		local element = self.AuraBars
		if(element) then
			(element.SetPosition or SetPosition) (element, 1, element.createdBars)
		end
	end
end

local function ForceUpdate(element)
	return Update(element.__owner, 'ForceUpdate', element.__owner.unit)
end

local function Enable(self)
	local element = self.AuraBars

	if(element) then
		self:RegisterEvent('UNIT_AURA', UpdateAuras)

		element.__owner = self
		element.ForceUpdate = ForceUpdate

		element.anchoredBars = 0
		element.createdBars = element.createdBars or 0
		element.width = element.width or 240
		element.height = element.height or 12
		element.spacing = element.spacing or 2
		element.initialAnchor = element.initialAnchor or 'BOTTOMLEFT'
		element.growth = element.growth or 'UP'
		element.maxBars = element.maxBars or 32
		element.barSpacing = element.barSpacing or 2
		element.tooltipAnchor = element.tooltipAnchor or 'ANCHOR_BOTTOMRIGHT'
		element.tooltipAnchorX = element.tooltipAnchorX or 0
		element.tooltipAnchorY = element.tooltipAnchorY or 0

		element:Show()

		return true
	end
end

local function Disable(self)
	local element = self.AuraBars

	if(element) then
		self:UnregisterEvent('UNIT_AURA', UpdateAuras)

		element:Hide()
	end
end

oUF:AddElement('AuraBars', Update, Enable, Disable)