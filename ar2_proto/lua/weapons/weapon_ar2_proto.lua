if CLIENT then
	SWEP.DrawWeaponInfoBox = false
	SWEP.BounceWeaponIcon = false
	killicon.Add("weapon_ar2_proto", "ez/effects/killicons/weapon_ar2_proto", color_white)
	language.Add("weapon_ar2_proto", "AR2 Proto")
	surface.CreateFont(
		"SelectIcons_ar2",
		{ font = "HalfLife2", size = ScreenScale(45), weight = 500, antialias = true, additive = true }
	)
	SWEP.IconLetter = "l"
end

game.AddAmmoType({
	name = "AR2_PROTO",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = sk_plr_dmg_ar2,
	npcdmg = sk_npc_dmg_ar2,
	force = 720,
	maxcarry = 180,
	minsplash = 4,
	maxsplash = 8,
})

game.AddAmmoType({
	name = "AR2_PROTO_ALT",
	dmgtype = DMG_DISSOLVE,
	tracer = TRACER_NONE,
	plydmg = 0,
	npcdmg = 0,
	force = 0,
	maxcarry = 5,
	minsplash = 4,
	maxsplash = 8,
})

list.Add("NPCUsableWeapons", { class = "weapon_ar2_proto", title = "AR2 Proto", category = "Half-Life 2" })
SWEP.Author = "Breadman"
SWEP.PrintName = "AR2 Proto"
SWEP.Category = "Half-Life 2"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.ViewModelFOV = 60
SWEP.ViewModel = "models/weapons/c_irifle_proto.mdl"
SWEP.WorldModel = "models/weapons/w_irifle_proto.mdl"
SWEP.Weight = 5
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.UseHands = true
SWEP.Base = "weapon_base"
SWEP.HoldType = "ar2"
SWEP.Primary.Sound = Sound("Weapon_AR2_Proto.Single")
SWEP.Primary.ClipSize = 90
SWEP.Primary.DefaultClip = 180
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "ar2_proto"
SWEP.Primary.Damage = 8
SWEP.Primary.NumShots = 3
SWEP.Primary.Cone = 0.04
SWEP.Primary.Force = 10
SWEP.Primary.Delay = 0.1
SWEP.Secondary.ScopeZoom = 5
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "ar2_proto_alt"
SWEP.Secondary.Delay = 1.5

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetWeaponHoldType(self.HoldType)

	if SERVER then
		self:SetNPCMinBurst(3)
		self:SetNPCMaxBurst(30)
		self:SetNPCFireRate(0.01)
	end

	self.viewpunches = 0
	self.Idle = 0
	self.IdleTimer = CurTime() + 1
	self.ReloadTime = 0
end

function SWEP:Deploy()
	if self.Owner.firstdraw ~= true then
		local vm = self.Owner:GetViewModel()
		vm:SendViewModelMatchingSequence(vm:LookupSequence("firstdraw"))
		self.Owner.firstdraw = true

		self:SetNextPrimaryFire(CurTime() + 4)
	else
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration())
		self:SendWeaponAnim(ACT_VM_DRAW)
	end

	self.Idle = 0
	self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	self.viewpunches = 0

	self:SetNextSecondaryFire(CurTime() + self:SequenceDuration())
	self:NextThink(CurTime() + self:SequenceDuration())

	return true
end

function SWEP:Reload()
	self:DefaultReload(ACT_VM_RELOAD)
	self.ReloadTime = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end

function SWEP:PrimaryAttack()
	if not IsFirstTimePredicted() then
		return
	end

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
	self.Owner:FireBullets(bullet)

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:MuzzleFlash()
	self.Owner:SetAnimation(PLAYER_ATTACK1)

	if self.Owner:IsPlayer() then
		self.viewpunches = self.viewpunches + 0.025
		local r = self.viewpunches
		self.Owner:ViewPunch(Angle(math.Rand(-r, r), math.Rand(-r, r), math.Rand(-r, r)))

		self.Idle = 0
		self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	end
end

function SWEP:SecondaryAttack()
	if not IsFirstTimePredicted() then
		return
	end

	if self:Ammo2() < 1 then
		self:EmitSound("Weapon_AR2.Empty")
		self:SetNextSecondaryFire(CurTime() + 0.2)
		return false
	end

	self:SetNextPrimaryFire(CurTime() + self.Secondary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
	self:EmitSound("weapons/ez2/proto_ar2/charging.wav")

	timer.Simple(0.5, function()
		if not IsValid(self) then
			return
		end
		if not IsValid(self.Owner) then
			return
		end
		if not IsValid(self.Owner:GetActiveWeapon()) then
			return
		end
		if self.Owner:GetActiveWeapon() ~= self then
			return
		end

		self.Owner:ViewPunch(Angle(math.Rand(-5, -15), math.Rand(-2.5, 2.5), 0))

		self:StopSound("weapons/ez2/proto_ar2/charging.wav")
		self:TakeSecondaryAmmo(1)

		if SERVER then
			local cballspawner = ents.Create("point_combine_ball_launcher")
			cballspawner:SetAngles(self.Owner:EyeAngles())
			cballspawner:SetPos(self.Owner:GetShootPos() + self.Owner:GetAimVector() * 10)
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

			timer.Simple(0.01, function()
				if IsValid(self) and IsValid(self.Owner) then
					for k, v in pairs(ents.FindInSphere(self.Owner:GetShootPos(), 60)) do
						if
							IsValid(v)
							and string.find(v:GetClass(), "prop_combine_ball")
							and not IsValid(v:SetOwner())
							and SERVER
						then
							v:SetOwner(self.Owner)
							v:GetPhysicsObject():AddGameFlag(FVPHYSICS_WAS_THROWN)
							v:SetPhysicsAttacker(self.Owner, 1)

							timer.Simple(1, function()
								if not IsValid(v) then
									return
								end
								sound.Play("weapons/physcannon/energy_sing_explosion2.wav", v:GetPos(), 120, 100, 0.6)
							end)

							v:Fire("explode", "", 1)
						end
					end
				end
			end)

			self.Owner:EmitSound("Weapon_AR2_Proto.AltFire_Single", 80)
			self.Owner:EmitSound("weapons/physcannon/energy_sing_flyby" .. math.random(1, 2) .. ".wav")
		end

		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		self.Owner:MuzzleFlash()
		self.Owner:SetAnimation(PLAYER_ATTACK1)
	end)

	self:SendWeaponAnim(ACT_VM_FIDGET)

	if self.Owner:IsPlayer() then
		self.Idle = 0
		self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration() + 0.8
	end
end

function SWEP:Holster(wep)
	self:StopSound("weapons/ez2/proto_ar2/charging.wav")
	self.ReloadTime = CurTime()

	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self.Owner:SetFOV(0, 0.25)
		end
	end
	return true
end

function SWEP:OnDrop()
	self:Holster()
end

function SWEP:OnRemove()
	self:Holster()
end

function SWEP:DoImpactEffect(tr)
	if tr.HitSky then
		return
	end

	local effect = EffectData()
	effect:SetOrigin(tr.HitPos)
	effect:SetNormal(tr.HitNormal)
	util.Effect("AR2Impact", effect)
end

function SWEP:Think()
	if IsValid(self.Owner) and self.Owner:IsPlayer() and not self.Owner:KeyDown(IN_ATTACK) then
		self.viewpunches = 0
	end

	if self.Idle == 0 and self.IdleTimer <= CurTime() then
		if SERVER then
			self.Timer = CurTime() + 1
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
		self.Idle = 1
	end

	if self:Clip1() <= 0 and self.Owner:GetAmmoCount(self.Primary.Ammo) > 0 and self.ReloadTime + 0.2 < CurTime() then
		self:Reload()
	end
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
