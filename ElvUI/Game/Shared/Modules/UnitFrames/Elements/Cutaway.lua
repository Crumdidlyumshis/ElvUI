local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM

--Lua functions
--WoW API / Variables

function UF:Construct_Cutaway(frame)
	local cutaway = {}
	local frameName = frame:GetName()

	if frame.Power then
		local powerTexture = frame.Power:GetStatusBarTexture()
		local cutawayPower = frame.Power.ClipFrame:CreateTexture(frameName..'CutawayPower')
		cutawayPower:SetPoint('TOPLEFT', powerTexture, 'TOPRIGHT')
		cutawayPower:SetPoint('BOTTOMLEFT', powerTexture, 'BOTTOMRIGHT')
		cutawayPower:SetTexture(E.media.blankTex)
		cutaway.Power = cutawayPower
	end

	local healthTexture = frame.Health:GetStatusBarTexture()
	local cutawayHealth = frame.Health.ClipFrame:CreateTexture(frameName..'CutawayHealth')
	cutawayHealth:SetPoint('TOPLEFT', healthTexture, 'TOPRIGHT')
	cutawayHealth:SetPoint('BOTTOMLEFT', healthTexture, 'BOTTOMRIGHT')
	cutawayHealth:SetTexture(E.media.blankTex)
	cutaway.Health = cutawayHealth

	return cutaway
end

local cutawayPoints = {
	[-4] = {'TOPLEFT', 'BOTTOMLEFT'},
	[-3] = {'TOPRIGHT', 'BOTTOMRIGHT'},
	[-2] = {'BOTTOMRIGHT', 'BOTTOMLEFT'},
	[-1] = {'TOPRIGHT', 'TOPLEFT'},
	[1] = {'TOPLEFT', 'TOPRIGHT'},
	[2] = {'BOTTOMLEFT', 'BOTTOMRIGHT'},
	[3] = {'BOTTOMLEFT', 'TOPLEFT'},
	[4] = {'BOTTOMRIGHT', 'TOPRIGHT'}
}

local DEFAULT_INDEX, VERT_INDEX = 1, 3
function UF:GetPoints_Cutaway(db)
	local vertical = db and db.orientation == 'VERTICAL'
	local reversed = db and db.reverseFill

	local index = (vertical and VERT_INDEX) or DEFAULT_INDEX
	local p1 = (reversed and -index) or index
	local p2 = p1 + ((reversed and -1) or 1)

	return cutawayPoints[p1], cutawayPoints[p2]
end

function UF:Configure_Cutaway(frame)
	local db = frame.db and frame.db.cutaway
	local healthDB, powerDB = db and db.health, db and db.power
	local healthEnabled = healthDB and healthDB.enabled
	local powerEnabled = powerDB and powerDB.enabled
	if healthEnabled or powerEnabled then
		if not frame:IsElementEnabled('Cutaway') then
			frame:EnableElement('Cutaway')
		end

		frame.Cutaway:UpdateConfigurationValues(db)
		local health = frame.Cutaway.Health
		if health and healthEnabled then
			health:SetTexture(healthDB.forceBlankTexture and E.media.blankTex or LSM:Fetch('statusbar', UF.db.statusbar))

			local point1, point2 = UF:GetPoints_Cutaway(frame.db.health)
			local barTexture = UF:GetFillTexture(frame.Health)

			health:ClearAllPoints()
			health:SetPoint(point1[1], barTexture, point1[2])
			health:SetPoint(point2[1], barTexture, point2[2])

			frame.Health:PostUpdateColor(frame.unit)
		end

		local power = frame.Cutaway.Power
		local powerUsable = powerEnabled and frame.USE_POWERBAR
		if power and powerUsable then
			power:SetTexture(powerDB.forceBlankTexture and E.media.blankTex or LSM:Fetch('statusbar', UF.db.statusbar))

			local point1, point2 = UF:GetPoints_Cutaway(frame.db.power)
			local barTexture = UF:GetFillTexture(frame.Power)

			power:ClearAllPoints()
			power:SetPoint(point1[1], barTexture, point1[2])
			power:SetPoint(point2[1], barTexture, point2[2])

			frame.Power:PostUpdateColor()
		end
	elseif frame:IsElementEnabled('Cutaway') then
		frame:DisableElement('Cutaway')
	end
end