local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local LSM = E.Libs.LSM

local unpack = unpack
local ceil, huge = math.ceil, math.huge
local find, format, split = string.find, string.format, string.split
local sort, wipe = table.sort, wipe
local utf8sub = string.utf8sub

local CreateFrame = CreateFrame
local IsShiftKeyDown = IsShiftKeyDown
local IsAltKeyDown = IsAltKeyDown
local IsControlKeyDown = IsControlKeyDown
local UnitCanAttack = UnitCanAttack
local UnitIsFriend = UnitIsFriend
local UnitIsUnit = UnitIsUnit
local UnitClass = UnitClass
local UnitName = UnitName
local UnitPlayerControlled = UnitPlayerControlled

local UNKNOWN = UNKNOWN
local PRIEST_COLOR = RAID_CLASS_COLORS.PRIEST

UF.SideAnchor = { TOP = true, BOTTOM = true, LEFT = true, RIGHT = true }
UF.GrowthPoints = { UP = "BOTTOM", DOWN = "TOP", RIGHT = "LEFT", LEFT = "RIGHT" }
UF.MatchGrowthY = { TOP = "UP", BOTTOM = "DOWN" }
UF.MatchGrowthX = { LEFT = "LEFT", RIGHT = "RIGHT" }

function UF:Construct_Auras(frame)
	local auras = CreateFrame("Frame", frame:GetName().."Auras", frame)
	auras.spacing = E.Spacing
	auras.stacks = {}
	auras.PreUpdate = self.PreUpdateAura
	auras.PreSetPosition = (not frame:GetScript("OnUpdate")) and self.SortAuras or nil
	auras.PostCreateIcon = self.Construct_AuraIcon
	auras.PostUpdateIcon = self.PostUpdateAura
	auras.CustomFilter = self.AuraFilter
	auras.type = "auras"

	auras:OffsetFrameLevel(nil, frame.RaisedElementParent)
	auras:SetSize(1, 1)

	return auras
end

function UF:Construct_Buffs(frame)
	local buffs = CreateFrame("Frame", frame:GetName().."Buffs", frame)
	buffs.spacing = E.Spacing
	buffs.stacks = {}
	buffs.PreUpdate = self.PreUpdateAura
	buffs.PreSetPosition = (not frame:GetScript("OnUpdate")) and self.SortAuras or nil
	buffs.PostCreateIcon = self.Construct_AuraIcon
	buffs.PostUpdateIcon = self.PostUpdateAura
	buffs.CustomFilter = self.AuraFilter
	buffs.type = "buffs"

	buffs:OffsetFrameLevel(nil, frame.RaisedElementParent)
	buffs:SetSize(1, 1)

	return buffs
end

function UF:Construct_Debuffs(frame)
	local debuffs = CreateFrame("Frame", frame:GetName().."Debuffs", frame)
	debuffs.spacing = E.Spacing
	debuffs.stacks = {}
	debuffs.PreUpdate = self.PreUpdateAura
	debuffs.PreSetPosition = (not frame:GetScript("OnUpdate")) and self.SortAuras or nil
	debuffs.PostCreateIcon = self.Construct_AuraIcon
	debuffs.PostUpdateIcon = self.PostUpdateAura
	debuffs.CustomFilter = self.AuraFilter
	debuffs.type = "debuffs"

	debuffs:OffsetFrameLevel(nil, frame.RaisedElementParent)
	debuffs:SetSize(1, 1)

	return debuffs
end

function UF.Aura_OnClick(btn)
	local keyDown = IsShiftKeyDown() and "SHIFT" or IsAltKeyDown() and "ALT" or IsControlKeyDown() and "CTRL"
	if not keyDown then return end

	local listName = UF.db.modifiers[keyDown]
	local spellName, spellID = btn.name, btn.spellID
	local filter = listName ~= "NONE" and E.global.unitframe.aurafilters[listName] -- the filter could be deleted
	if spellName and spellID and filter then
		if not filter.spells[spellID] then
			E:Print(format(L["The spell '%s' has been added to the '%s' unitframe aura filter."], spellName, listName))
			filter.spells[spellID] = {enable = true, priority = 0}
		else
			filter.spells[spellID].enable = true
		end

		UF:Update_AllFrames()
	end
end

function UF:Construct_AuraIcon(button)
	local offset = UF.thinBorders and E.mult or E.Border
	button:SetTemplate(nil, nil, nil, UF.thinBorders, true)

	button.cd.noOCC = true
	button.cd.noCooldownCount = true
	button.cd:SetReverse(true)
	button.cd:SetInside(button, offset, offset)

	button.icon:SetInside(button, offset, offset)
	button.icon:SetDrawLayer("ARTWORK")

	button.count:ClearAllPoints()
	button.count:Point("BOTTOMRIGHT", 1, 1)
	button.count:SetJustifyH("RIGHT")

	button.text = button.count:GetParent():CreateFontString(nil, "OVERLAY", "NumberFontNormal") -- source text

	button.overlay:SetTexture()
	button.stealable:SetTexture()

	button:RegisterForClicks("RightButtonUp")
	button:SetScript("OnClick", UF.Aura_OnClick)

	button.cd.CooldownOverride = "unitframe"
	E:RegisterCooldown(button.cd)

	local auras = button:GetParent()
	local frame = auras:GetParent()
	button.db = frame.db and frame.db[auras.type]

	UF:UpdateAuraSettings(auras, button)
end

function UF:UpdateAuraSettings(auras, button)
	local db = button.db
	if db then
		local point = db.countPosition or "BOTTOMRIGHT"
		button.count:SetJustifyH(find(point, "RIGHT") and "RIGHT" or "LEFT")
		button.count:FontTemplate(LSM:Fetch("font", db.countFont), db.countFontSize, db.countFontOutline)
		button.count:ClearAllPoints()
		button.count:Point(point, db.countXOffset, db.countYOffset)

		if button.text then
			point = db.sourceText.position or "TOP"
			button.text:SetJustifyH(find(point, "RIGHT") and "RIGHT" or "LEFT")
			button.text:FontTemplate(LSM:Fetch("font", db.sourceText.font), db.sourceText.fontSize, db.sourceText.fontOutline)
			button.text:ClearAllPoints()
			button.text:Point(point, db.sourceText.xOffset, db.sourceText.yOffset)
		end
	end

	local width = (auras and auras.size) or 30
	local height = (auras and auras.height) or width
	if button.icon then
		button.icon:SetTexCoord(E:CropRatio(width, height))
	end

	button:Size(width, height)

	button.needsUpdateCooldownPosition = true
end

function UF:EnableDisable_Auras(frame)
	if frame.db.debuffs.enable or frame.db.buffs.enable or frame.db.auras.enable then
		if not frame:IsElementEnabled("Auras") then
			frame:EnableElement("Auras")
		end
	else
		if frame:IsElementEnabled("Auras") then
			frame:DisableElement("Auras")
		end
	end
end

local function ReverseUpdate(frame)
	UF:Configure_Auras(frame, "Debuffs")
	UF:Configure_Auras(frame, "Buffs")
end

function UF:UpdateAuraCooldownPosition(button)
	button.cd.timer.text:ClearAllPoints()
	local point = (button.db and button.db.durationPosition) or "CENTER"
	if point == "CENTER" then
		button.cd.timer.text:Point(point, 1, 0)
	else
		local bottom, right = find(point, "BOTTOM"), find(point, "RIGHT")
		button.cd.timer.text:Point(point, right and -1 or 1, bottom and 1 or -1)
	end

	button.needsUpdateCooldownPosition = nil
end

function UF:Configure_AllAuras(frame)
	if frame.Auras then frame.Auras:ClearAllPoints() end
	if frame.Buffs then frame.Buffs:ClearAllPoints() end
	if frame.Debuffs then frame.Debuffs:ClearAllPoints() end

	UF:Configure_Auras(frame, 'Auras')
	UF:Configure_Auras(frame, 'Buffs')
	UF:Configure_Auras(frame, 'Debuffs')
end

local attachTypes = { AURAS = "auras", BUFFS = "buffs", DEBUFFS = "debuffs" }
function UF:HasAuraConflict(db, auraType) -- would it end up attached to itself?
	local attached = auraType
	for _ = 1, 3 do
		attached = attachTypes[db[attached].attachTo]

		if not attached then
			return false
		elseif attached == auraType then
			return true
		end
	end
end

function UF:GetAuraHeight(auras, rows)
	local spacing = (auras.db and auras.db.spacing) or 0
	return (auras.height or auras.size) * rows + spacing * (rows - 1)
end

function UF:Configure_Auras(frame, auraType)
	if not frame.VARIABLES_SET then return end

	local db = frame.db
	local auras = frame[auraType]
	auraType = string.lower(auraType)
	auras.db = db[auraType]

	local rows = auras.db.numrows
	auras.forceShow = frame.forceShowAuras
	auras.num = auras.db.perrow * rows

	if auraType == "auras" then -- only use this for custom
		local filter = auras.db.enable and auras.db.filter or ""
		auras.numTotal = auras.num
		auras.numBuffs = find(filter, "HELPFUL") and auras.num or 0
		auras.numDebuffs = find(filter, "HARMFUL") and auras.num or 0
	end

	auras.height = not auras.db.keepSizeRatio and auras.db.height
	auras.disableMouse = auras.db.clickThrough
	auras.spacing = E.Spacing + auras.db.spacing
	auras.tooltipAnchor = auras.db.tooltipAnchorType
	auras.tooltipAnchorX = auras.db.tooltipAnchorX
	auras.tooltipAnchorY = auras.db.tooltipAnchorY

	if auras.db.sizeOverride and auras.db.sizeOverride > 0 then
		auras:Width(auras.db.perrow * auras.db.sizeOverride + ((auras.db.perrow - 1) * auras.db.spacing))
	else
		local totalWidth = frame.UNIT_WIDTH - frame.SPACING*2
		if frame.USE_POWERBAR_OFFSET then
			if not (auras.db.attachTo == "POWER" and frame.ORIENTATION == "MIDDLE") then
				local powerOffset = ((frame.ORIENTATION == "MIDDLE" and 2 or 1) * frame.POWERBAR_OFFSET)
				totalWidth = totalWidth - powerOffset
			end
		end
		auras:Width(totalWidth)
	end

	auras.size = auras.db.sizeOverride ~= 0 and auras.db.sizeOverride or ((((auras:GetWidth() - (auras.spacing*(auras.num/rows - 1))) / auras.num)) * rows)

	local index = 1
	while auras[index] do
		local button = auras[index]
		if button then
			button.db = auras.db
			UF:UpdateAuraSettings(auras, button)
		end

		index = index + 1
	end

	local attachTo = self:GetAuraAnchorFrame(frame, auras.db.attachTo, UF:HasAuraConflict(db, auraType))
	local x, y = E:GetXYOffset(auras.db.anchorPoint, frame.SPACING) --Use frame.SPACING override since it may be different from E.Spacing due to forced thin borders

	if auras.db.attachTo == "FRAME" then
		y = 0
	elseif auras.db.attachTo == "HEALTH" or auras.db.attachTo == "POWER" then
		local newX = E:GetXYOffset(auras.db.anchorPoint, -frame.BORDER)
		local _, newY = E:GetXYOffset(auras.db.anchorPoint, (frame.BORDER + frame.SPACING))
		x = newX
		y = newY
	else
		x = 0
	end

	if (auraType == "buffs" and frame.Debuffs.attachTo and frame.Debuffs.attachTo == frame.Buffs and auras.db.attachTo == "DEBUFFS") then
		--Update Debuffs first, as we would otherwise get conflicting anchor points
		--This is usually only an issue on profile change
		ReverseUpdate(frame)
		return
	end

	--AUTO follows the anchor point
	local anchorPoint, growthX, growthY = auras.db.anchorPoint, auras.db.growthX, auras.db.growthY
	auras["growth-y"] = UF.MatchGrowthY[anchorPoint] or (growthY ~= "AUTO" and growthY) or (find(anchorPoint, "TOP") and "UP" or "DOWN")
	auras["growth-x"] = UF.MatchGrowthX[anchorPoint] or (growthX ~= "AUTO" and growthX) or (find(anchorPoint, "LEFT") and "RIGHT" or "LEFT")
	auras.initialAnchor = (UF.SideAnchor[anchorPoint] or anchorPoint == "CENTER") and E.InversePoints[anchorPoint] or (UF.GrowthPoints[auras["growth-y"]]..UF.GrowthPoints[auras["growth-x"]])

	auras:ClearAllPoints()
	auras:Point(auras.initialAnchor, attachTo, anchorPoint, x + auras.db.xOffset, y + auras.db.yOffset)
	auras:Height(UF:GetAuraHeight(auras, rows))

	local strataAndLevel = auras.db.strataAndLevel
	auras:SetFrameStrata(strataAndLevel.useCustomStrata and strataAndLevel.frameStrata or frame:GetFrameStrata())
	if strataAndLevel.useCustomLevel then
		auras:SetFrameLevel(strataAndLevel.frameLevel)
	else
		auras:OffsetFrameLevel(nil, frame.RaisedElementParent)
	end

	--These are needed for SmartAuraPosition
	auras.attachTo = attachTo
	auras.point = auras.initialAnchor
	auras.anchorPoint = auras.db.anchorPoint
	auras.xOffset = x + auras.db.xOffset
	auras.yOffset = y + auras.db.yOffset

	if auras.db.enable then
		auras:Show()
	else
		auras:Hide()
	end

	local position = db.smartAuraPosition
	if position == "BUFFS_ON_DEBUFFS" then
		if db.debuffs.attachTo == "BUFFS" then
			E:Print(format(L["This setting caused a conflicting anchor point, where '%s' would be attached to itself. Please check your anchor points. Setting '%s' to be attached to '%s'."], L["Buffs"], L["Debuffs"], L["Frame"]))
			db.debuffs.attachTo = "FRAME"
			frame.Debuffs.attachTo = frame
		end
		db.buffs.attachTo = "DEBUFFS"
		frame.Buffs.attachTo = frame.Debuffs
		frame.Buffs.PostUpdate = nil
		frame.Debuffs.PostUpdate = UF.UpdateBuffsHeaderPosition
	elseif position == "DEBUFFS_ON_BUFFS" then
		if db.buffs.attachTo == "DEBUFFS" then
			E:Print(format(L["This setting caused a conflicting anchor point, where '%s' would be attached to itself. Please check your anchor points. Setting '%s' to be attached to '%s'."], L["Debuffs"], L["Buffs"], L["Frame"]))
			db.buffs.attachTo = "FRAME"
			frame.Buffs.attachTo = frame
		end
		db.debuffs.attachTo = "BUFFS"
		frame.Debuffs.attachTo = frame.Buffs
		frame.Buffs.PostUpdate = UF.UpdateDebuffsHeaderPosition
		frame.Debuffs.PostUpdate = nil
	elseif position == "FLUID_BUFFS_ON_DEBUFFS" then
		if db.debuffs.attachTo == "BUFFS" then
			E:Print(format(L["This setting caused a conflicting anchor point, where '%s' would be attached to itself. Please check your anchor points. Setting '%s' to be attached to '%s'."], L["Buffs"], L["Debuffs"], L["Frame"]))
			db.debuffs.attachTo = "FRAME"
			frame.Debuffs.attachTo = frame
		end
		db.buffs.attachTo = "DEBUFFS"
		frame.Buffs.attachTo = frame.Debuffs
		frame.Buffs.PostUpdate = UF.UpdateBuffsHeight
		frame.Debuffs.PostUpdate = UF.UpdateBuffsPositionAndDebuffHeight
	elseif position == "FLUID_DEBUFFS_ON_BUFFS" then
		if db.buffs.attachTo == "DEBUFFS" then
			E:Print(format(L["This setting caused a conflicting anchor point, where '%s' would be attached to itself. Please check your anchor points. Setting '%s' to be attached to '%s'."], L["Debuffs"], L["Buffs"], L["Frame"]))
			db.buffs.attachTo = "FRAME"
			frame.Buffs.attachTo = frame
		end
		db.debuffs.attachTo = "BUFFS"
		frame.Debuffs.attachTo = frame.Buffs
		frame.Buffs.PostUpdate = UF.UpdateDebuffsPositionAndBuffHeight
		frame.Debuffs.PostUpdate = UF.UpdateDebuffsHeight
	else
		frame.Buffs.PostUpdate = nil
		frame.Debuffs.PostUpdate = nil
	end
end

local function SortAurasByTime(a, b)
	if a and b and a:GetParent().db then
		if a:IsShown() and b:IsShown() then
			local sortDirection = a:GetParent().db.sortDirection
			local aTime = (a.noTime and huge) or a.expiration or -1
			local bTime = (b.noTime and huge) or b.expiration or -1
			if (aTime and bTime) then
				if sortDirection == "DESCENDING" then
					return aTime < bTime
				else
					return aTime > bTime
				end
			end
		elseif a:IsShown() then
			return true
		end
	end
end

local function SortAurasByName(a, b)
	if a and b and a:GetParent().db then
		if a:IsShown() and b:IsShown() then
			local sortDirection = a:GetParent().db.sortDirection
			local aName = a.spell or ""
			local bName = b.spell or ""
			if aName and bName then
				if sortDirection == "DESCENDING" then
					return aName < bName
				else
					return aName > bName
				end
			end
		elseif a:IsShown() then
			return true
		end
	end
end

local function SortAurasByDuration(a, b)
	if a and b and a:GetParent().db then
		if a:IsShown() and b:IsShown() then
			local sortDirection = a:GetParent().db.sortDirection
			local aTime = (a.noTime and huge) or a.duration or -1
			local bTime = (b.noTime and huge) or b.duration or -1
			if aTime and bTime then
				if sortDirection == "DESCENDING" then
					return aTime < bTime
				else
					return aTime > bTime
				end
			end
		elseif a:IsShown() then
			return true
		end
	end
end

local function SortAurasByCaster(a, b)
	if a and b and a:GetParent().db then
		if a:IsShown() and b:IsShown() then
			local sortDirection = a:GetParent().db.sortDirection
			local aPlayer = a.isPlayer or false
			local bPlayer = b.isPlayer or false
			if sortDirection == "DESCENDING" then
				return (aPlayer and not bPlayer)
			else
				return (not aPlayer and bPlayer)
			end
		elseif a:IsShown() then
			return true
		end
	end
end

function UF:SortAuras()
	if not self.db then return end

	--Sorting by Index is Default
	if self.db.sortMethod == "TIME_REMAINING" then
		sort(self, SortAurasByTime)
	elseif self.db.sortMethod == "NAME" then
		sort(self, SortAurasByName)
	elseif self.db.sortMethod == "DURATION" then
		sort(self, SortAurasByDuration)
	elseif self.db.sortMethod == "PLAYER" then
		sort(self, SortAurasByCaster)
	end

	--Look into possibly applying filter priorities for auras here.

	return 1, #self --from/to range needed for the :SetPosition call in oUF aura element. Without this aura icon position gets all whacky when not sorted by index
end

function UF:PreUpdateAura()
	wipe(self.stacks)
end

local unstableAffliction = GetSpellInfo(30108)
local vampiricTouch = GetSpellInfo(34914)
function UF:PostUpdateAura(unit, button)
	local colors, debuffColors, r, g, b = E.db.unitframe.colors, E.db.general.debuffColors

	if button.isDebuff then
		if not button.isFriend and not button.isPlayer then --[[and (not E.isDebuffWhiteList[name])]]
			if colors.auraByType then
				r, g, b = debuffColors.EnemyNPC.r, debuffColors.EnemyNPC.g, debuffColors.EnemyNPC.b
			end

			button.icon:SetDesaturated((not self.db or self.db.desaturate) and (unit and not find(unit, "arena%d")) and true or false)
		else
			if colors.auraByDispels and button.name and (button.name == unstableAffliction or button.name == vampiricTouch) and E.myclass ~= "WARLOCK" then
				r, g, b = debuffColors.BadDispel.r, debuffColors.BadDispel.g, debuffColors.BadDispel.b
			elseif colors.auraByType then
				local color = (button.dtype and DebuffTypeColor[button.dtype]) or DebuffTypeColor.none
				r, g, b = color.r * 0.6, color.g * 0.6, color.b * 0.6
			end

			button.icon:SetDesaturated(false)
		end
	elseif colors.auraByDispels and button.isStealable and not button.isFriend then
		r, g, b = debuffColors.Stealable.r, debuffColors.Stealable.g, debuffColors.Stealable.b
	end

	if not r then
		r, g, b = unpack(E.media.unitframeBorderColor)
	end

	button:SetBackdropBorderColor(r, g, b)

	if button.text then
		local db = button.db and button.db.sourceText
		if db and db.enable and button.owner then
			local text = UnitName(button.owner) or UNKNOWN
			local _, class = UnitClass(button.owner)
			local color = db.class and E:ClassColor(class) or PRIEST_COLOR
			button.text:SetTextColor(color.r, color.g, color.b)
			button.text:SetText(db.length > 0 and utf8sub(text, 1, db.length) or text)
		else
			button.text:SetText("")
		end
	end

	if button.needsUpdateCooldownPosition and (button.cd and button.cd.timer and button.cd.timer.text) then
		UF:UpdateAuraCooldownPosition(button)
	end
end

function UF:AuraStacks(auras, button, name, icon, count, caster)
	local matching = caster and UnitPlayerControlled(caster) and format("%s:%s", caster, name) or name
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

function UF:AuraFilter(unit, button, name, _, icon, count, debuffType, duration, expiration, caster, isStealable, _, spellID)
	if not name then return end -- checking for an aura that is not there, pass nil to break while loop

	local parent = self:GetParent()
	local db = parent.db and parent.db[self.type]
	if not db then return true end

	local isPlayer = (caster == "player" or caster == "vehicle")
	local isFriend = unit and UnitIsFriend("player", unit) and not UnitCanAttack("player", unit)

	button.isPlayer = isPlayer
	button.isFriend = isFriend
	button.isStealable = isStealable
	button.dtype = debuffType
	button.duration = duration
	button.expiration = expiration
	button.name = name
	button.spellID = spellID
	button.owner = caster --what uses this?
	button.spell = name --what uses this? (SortAurasByName?)
	button.priority = 0

	local noDuration = (not duration or duration == 0)
	local allowDuration = noDuration or (duration and (duration > 0) and (db.maxDuration == 0 or duration <= db.maxDuration) and (db.minDuration == 0 or duration >= db.minDuration))
	local filterCheck, spellPriority

	if db.priority ~= "" then
		local isUnit = unit and caster and UnitIsUnit(unit, caster)
		local isDebuff = self.type == "debuffs" or ((self.type == "aurabar" or self.type == "auras") and button.isDebuff)
		local canDispell = (not isDebuff and isStealable) or (isDebuff and debuffType and E:IsDispellableByMe(debuffType))
		filterCheck, spellPriority = UF:CheckFilter(name, caster, spellID, isFriend, isPlayer, isUnit, allowDuration, noDuration, canDispell, split(",", db.priority))
		if spellPriority then button.priority = spellPriority end
	else
		filterCheck = allowDuration and true -- Allow all auras to be shown when the filter list is empty, while obeying duration sliders
	end

	if filterCheck and db.stackAuras and self.stacks and UF:AuraStacks(self, button, name, icon, count, caster) then
		return false -- stacking so dont allow it
	end

	return filterCheck
end

function UF:UpdateBuffsHeaderPosition()
	local parent = self:GetParent()
	local buffs = parent.Buffs
	local debuffs = parent.Debuffs
	local numDebuffs = self.visibleDebuffs

	if numDebuffs == 0 then
		buffs:ClearAllPoints()
		buffs:Point(debuffs.point, debuffs.attachTo, debuffs.anchorPoint, debuffs.xOffset, debuffs.yOffset)
	else
		buffs:ClearAllPoints()
		buffs:Point(buffs.point, buffs.attachTo, buffs.anchorPoint, buffs.xOffset, buffs.yOffset)
	end
end

function UF:UpdateDebuffsHeaderPosition()
	local parent = self:GetParent()
	local debuffs = parent.Debuffs
	local buffs = parent.Buffs
	local numBuffs = self.visibleBuffs

	if numBuffs == 0 then
		debuffs:ClearAllPoints()
		debuffs:Point(buffs.point, buffs.attachTo, buffs.anchorPoint, buffs.xOffset, buffs.yOffset)
	else
		debuffs:ClearAllPoints()
		debuffs:Point(debuffs.point, debuffs.attachTo, debuffs.anchorPoint, debuffs.xOffset, debuffs.yOffset)
	end
end

function UF:UpdateBuffsPositionAndDebuffHeight()
	local parent = self:GetParent()
	local db = parent.db
	local buffs = parent.Buffs
	local debuffs = parent.Debuffs
	local numDebuffs = self.visibleDebuffs

	if numDebuffs == 0 then
		buffs:ClearAllPoints()
		buffs:Point(debuffs.point, debuffs.attachTo, debuffs.anchorPoint, debuffs.xOffset, debuffs.yOffset)
	else
		buffs:ClearAllPoints()
		buffs:Point(buffs.point, buffs.attachTo, buffs.anchorPoint, buffs.xOffset, buffs.yOffset)
	end

	if numDebuffs > 0 then
		local numRows = ceil(numDebuffs/db.debuffs.perrow)
		debuffs:Height(UF:GetAuraHeight(debuffs, numRows > db.debuffs.numrows and db.debuffs.numrows or numRows))
	else
		debuffs:Height(debuffs.height or debuffs.size)
	end
end

function UF:UpdateDebuffsPositionAndBuffHeight()
	local parent = self:GetParent()
	local db = parent.db
	local debuffs = parent.Debuffs
	local buffs = parent.Buffs
	local numBuffs = self.visibleBuffs

	if numBuffs == 0 then
		debuffs:ClearAllPoints()
		debuffs:Point(buffs.point, buffs.attachTo, buffs.anchorPoint, buffs.xOffset, buffs.yOffset)
	else
		debuffs:ClearAllPoints()
		debuffs:Point(debuffs.point, debuffs.attachTo, debuffs.anchorPoint, debuffs.xOffset, debuffs.yOffset)
	end

	if numBuffs > 0 then
		local numRows = ceil(numBuffs/db.buffs.perrow)
		buffs:Height(UF:GetAuraHeight(buffs, numRows > db.buffs.numrows and db.buffs.numrows or numRows))
	else
		buffs:Height(buffs.height or buffs.size)
	end
end

function UF:UpdateBuffsHeight()
	local parent = self:GetParent()
	local db = parent.db
	local buffs = parent.Buffs
	local numBuffs = self.visibleBuffs

	if numBuffs > 0 then
		local numRows = ceil(numBuffs/db.buffs.perrow)
		buffs:Height(UF:GetAuraHeight(buffs, numRows > db.buffs.numrows and db.buffs.numrows or numRows))
	else
		buffs:Height(buffs.height or buffs.size)
		-- Any way to get rid of the last row as well?
		-- Using buffs:Height(0) makes frames anchored to this one disappear
	end
end

function UF:UpdateDebuffsHeight()
	local parent = self:GetParent()
	local db = parent.db
	local debuffs = parent.Debuffs
	local numDebuffs = self.visibleDebuffs

	if numDebuffs > 0 then
		local numRows = ceil(numDebuffs/db.debuffs.perrow)
		debuffs:Height(UF:GetAuraHeight(debuffs, numRows > db.debuffs.numrows and db.debuffs.numrows or numRows))
	else
		debuffs:Height(debuffs.height or debuffs.size)
		-- Any way to get rid of the last row as well?
		-- Using debuffs:Height(0) makes frames anchored to this one disappear
	end
end