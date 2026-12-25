SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
if CLIENT then
	killicon.Add("weapon_ar2_proto", "ez/effects/killicons/weapon_ar2_proto", color_white)
	language.Add("weapon_ar2_proto", "AR2 Proto")
	surface.CreateFont(
		"SelectIcons_ar2",
		{ font = "HalfLife2", size = ScreenScale(45), weight = 500, antialias = true, additive = true }
	)
end
-- list.Add("NPCUsableWeapons", { class = "weapon_ar2_proto", title = "AR2 Proto", category = "Half-Life 2" })
SWEP.IconLetter = "l"
SWEP.Base = "weapon_base"
SWEP.Author = "Breadman"
SWEP.PrintName = "AR2 Proto"
SWEP.Category = "Half-Life 2"
SWEP.Spawnable = true
SWEP.ViewModelFOV = GetConVarNumber("viewmodel_fov")
SWEP.ViewModel = "models/weapons/c_irifle_proto.mdl"
SWEP.WorldModel = "models/weapons/w_irifle_proto.mdl"
SWEP.Weight = 5
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.UseHands = true
SWEP.HoldType = "ar2"
SWEP.Primary.Sound = Sound("Weapon_AR2_Proto.Single")
SWEP.Primary.ClipSize = 90
SWEP.Primary.DefaultClip = 180
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "ar2_proto"
SWEP.Primary.Damage = 8
SWEP.Primary.Cone = 0.04
SWEP.Primary.Force = 10
SWEP.Primary.Delay = 0.1
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "ar2_proto_alt"
SWEP.Secondary.Delay = 1
SWEP.ReloadTime = 0
SWEP.ViewPunch = 0

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)

	if self:Clip1() <= 0 then
		self:EmitSound("Weapon_AR2.Empty")
		self:SetNextPrimaryFire(CurTime() + 0.2)
		return false
	end

	self:TakePrimaryAmmo(1)
	self:EmitSound(self.Primary.Sound)

	local bullet = {}
	bullet.Num = 2
	bullet.Src = self.Owner:GetShootPos()
	bullet.Dir = self.Owner:GetAimVector()
	bullet.Spread = Vector(self.Primary.Cone, self.Primary.Cone, 0)
	bullet.Tracer = 1
	bullet.TracerName = "AR2tracer"
	bullet.HullSize = 2
	bullet.Callback = function(attacker, trace, dmginfo) end

	bullet.Force = self.Primary.Force
	bullet.Damage = self.Primary.Damage
	self:GetOwner():FireBullets(bullet)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:GetOwner():MuzzleFlash()
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	self.ViewPunch = self.ViewPunch + 0.033
	if self:GetOwner():IsPlayer() then
		self:GetOwner():SetViewPunchAngles(
			Angle(
				math.Rand(-self.ViewPunch, self.ViewPunch),
				math.Rand(-self.ViewPunch, self.ViewPunch),
				math.Rand(-self.ViewPunch, self.ViewPunch)
			)
		)
	end
end

function SWEP:SecondaryAttack()
	if self:Ammo2() < 1 then
		self:EmitSound("Weapon_AR2.Empty")
		self:SetNextSecondaryFire(CurTime() + 0.2)
		return false
	end

	self:SetNextPrimaryFire(CurTime() + self.Secondary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
	self:EmitSound("weapons/ez2/proto_ar2/charging.wav")

	timer.Create("AR2_Proto_Carging_Timer", 0.5, 1, function()
		if not IsValid(self:GetOwner()) then
			return
		end

		self:TakeSecondaryAmmo(1)
		self:GetOwner():ViewPunch(Angle(math.Rand(-5, 5), math.Rand(-2.5, 2.5), 0))

		if SERVER then
			local cballspawner = ents.Create("point_combine_ball_launcher")
			cballspawner:SetAngles(self:GetOwner():EyeAngles())
			cballspawner:SetPos(self:GetOwner():GetShootPos() + self:GetOwner():GetAimVector() * 10)
			cballspawner:SetKeyValue("minspeed", 3500)
			cballspawner:SetKeyValue("maxspeed", 3500)
			cballspawner:SetKeyValue("ballradius", "15")
			cballspawner:SetKeyValue("ballcount", "3")
			cballspawner:SetKeyValue("maxballbounces", "2")
			cballspawner:SetKeyValue("launchconenoise", 3)
			cballspawner:Spawn()
			cballspawner:Activate()
			cballspawner:Fire("LaunchBall")
			cballspawner:Fire("LaunchBall")
			cballspawner:Fire("LaunchBall")
			cballspawner:Fire("kill", "", 0)

			timer.Simple(0.015, function()
				for _, balls in pairs(ents.FindInSphere(self:GetOwner():GetShootPos(), 60)) do
					if string.find(balls:GetClass(), "prop_combine_ball") then
						balls:SetOwner(self:GetOwner())
						balls:GetPhysicsObject():AddGameFlag(FVPHYSICS_WAS_THROWN)
						balls:SetPhysicsAttacker(self:GetOwner(), 1)

						timer.Simple(1, function()
							if balls:IsValid() then
								sound.Play(
									"weapons/physcannon/energy_sing_explosion2.wav",
									balls:GetPos(),
									120,
									100,
									0.6
								)
							end
						end)

						balls:Fire("explode", "", 1)
					end
				end
				self.Owner:EmitSound("Weapon_AR2_Proto.AltFire_Single", 80)
				self.Owner:EmitSound("weapons/physcannon/energy_sing_flyby" .. math.random(1, 2) .. ".wav")
			end)
		end

		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end)

	self:SendWeaponAnim(ACT_VM_FIDGET)
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Reload()
	if self.ReloadTime >= CurTime() then
		return false
	end
	self:DefaultReload(ACT_VM_RELOAD)
	self.ReloadTime = CurTime() + self:GetOwner():GetViewModel():SequenceDuration() - 0.2
end

function SWEP:Holster()
	timer.Stop("AR2_Proto_Carging_Timer")
	self:StopSound("weapons/ez2/proto_ar2/charging.wav")
	self.ReloadTime = CurTime()
	return true
end

function SWEP:Think()
	self.ViewModelFOV = GetConVarNumber("viewmodel_fov")
	if not self:GetOwner():KeyDown(IN_ATTACK) then
		self.ViewPunch = 0
	end
	if
		self:Clip1() <= 0
		and self:GetOwner():GetAmmoCount(self.Primary.Ammo) > 0
		and self.ReloadTime + 1 <= CurTime()
	then
		self:Reload()
	end
end

function SWEP:DoImpactEffect(tr)
	if tr.HitSky then
		return false
	end

	EffectData():SetOrigin(tr.HitPos)
	EffectData():SetNormal(tr.HitNormal)
	util.Effect("AR2Impact", EffectData())
end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	draw.SimpleText(
		self.IconLetter,
		"SelectIcons_ar2",
		x + wide / 2,
		y + tall * 0.10,
		Color(255, 200, 0, 255),
		TEXT_ALIGN_CENTER
	)
	draw.SimpleText(
		self.IconLetter,
		"SelectIcons_ar2",
		x + wide / 2 + math.Rand(-4, 4),
		y + tall * 0.10 + math.Rand(-14, 14),
		Color(255, 200, 0, math.Rand(10, 120)),
		TEXT_ALIGN_CENTER
	)

	self:PrintWeaponInfo(x + wide + 20, y + tall * 0.95, alpha)
end

function SWEP:GetCapabilities()
	return bit.bor(
		CAP_WEAPON_RANGE_ATTACK1,
		CAP_INNATE_RANGE_ATTACK1,
		CAP_WEAPON_RANGE_ATTACK2,
		CAP_INNATE_RANGE_ATTACK2
	)
end

function SWEP:GetNPCBurstSettings()
	return 6, 6, 0.1
end

function SWEP:GetNPCRestTimes()
	return 0.33, 0.33
end

function SWEP:GetNPCBulletSpread()
	return 3
end
