local SNDLVL_GUNFIRE = 140

sound.Add({
	name = "Weapon_AR2_Proto.Single",
	channel = CHAN_WEAPON,
	volume = 0.8,
	level = SNDLVL_GUNFIRE,
	pitch = { 85, 95 },
	sound = "weapons/ez2/proto_ar2/fire.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.Reload_Push",
	channel = CHAN_ITEM,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_reload_push.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.Reload_Slideback",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_slideback.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.Reload_Sliderelease",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_sliderelease.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.Reload_Magdraw",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_magdraw.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.Reload_Magin",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_magin.wav",
})

sound.Add({
	name = "Weapon_AR2_Proto.AltFire_Single",
	channel = CHAN_WEAPON,
	volume = 0.55,
	level = SNDLVL_GUNFIRE,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/irifle_fire.wav",
})

sound.Add({
	name = "Weapon_AR2.Inspect2",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_inspect2.wav",
})

sound.Add({
	name = "Weapon_AR2.FirstDraw",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_firstdraw.wav",
})

sound.Add({
	name = "Weapon_AR2.Movement1",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_movement1.wav",
})

sound.Add({
	name = "Weapon_AR2.Movement2",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_movement2.wav",
})

sound.Add({
	name = "Weapon_AR2.Movement3",
	channel = CHAN_AUTO,
	volume = 0.9,
	level = SNDLVL_NORM,
	pitch = 100,
	sound = "weapons/ez2/proto_ar2/ar2_movement3.wav",
})

sound.Add({
	name = "EZ2Player.Clothrecall",
	channel = CHAN_STATIC,
	volume = 0.85,
	level = SNDLVL_NORM,
	pitch = { 90, 105 },
	sound = "weapons/ez2/player/cloth/cloth_recall.wav",
})

sound.Add({
	name = "EZ2Player.Clothsend",
	channel = CHAN_STATIC,
	volume = 0.85,
	level = SNDLVL_NORM,
	pitch = { 90, 105 },
	sound = "weapons/ez2/player/cloth/cloth_send.wav",
})

sound.Add({
	name = "EZ2Player.Clothmovement1",
	channel = CHAN_STATIC,
	volume = 0.85,
	level = SNDLVL_NORM,
	pitch = { 90, 105 },
	sound = "weapons/ez2/player/cloth/cloth1.wav",
})

sound.Add({
	name = "EZ2Player.Clothmovement3",
	channel = CHAN_STATIC,
	volume = 0.85,
	level = SNDLVL_NORM,
	pitch = { 90, 105 },
	sound = "weapons/ez2/player/cloth/cloth3.wav",
})

sound.Add({
	name = "EZ2Player.Clothmovement8",
	channel = CHAN_STATIC,
	volume = 0.85,
	level = SNDLVL_NORM,
	pitch = { 90, 105 },
	sound = "weapons/ez2/player/cloth/cloth8.wav",
})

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

if CLIENT then
	return 0
end

local AmmoTimer = CurTime() + 0.5
local ClipTimer = CurTime() + 5
local BallTimer = CurTime() + 10

hook.Add("Think", "Ar2_Proto_Loop", function()
	for _, ply in player.Iterator() do
		if not ply:HasWeapon("weapon_ar2_proto") then
			AmmoTimer = CurTime() + 0.5
			ClipTimer = CurTime() + 5
			BallTimer = CurTime() + 10
			return 0
		end

		if ply:GetAmmoCount("ar2_proto") >= game.GetAmmoMax(game.GetAmmoID("ar2_proto")) then
			AmmoTimer = CurTime() + 0.5
		end

		if AmmoTimer <= CurTime() then
			AmmoTimer = CurTime() + 0.5
			ply:GiveAmmo(1, "ar2_proto", true)
		end

		if
			ply:GetAmmoCount("ar2_proto") >= game.GetAmmoMax(game.GetAmmoID("ar2_proto"))
			and ply:GetWeapon("weapon_ar2_proto"):GetMaxClip1() - ply:GetWeapon("weapon_ar2_proto"):Clip1() <= 0
		then
			ClipTimer = CurTime() + 5
		end

		if ClipTimer <= CurTime() then
			ClipTimer = CurTime() + 5
			if ply:GetWeapon("weapon_ar2_proto").ReloadTime <= CurTime() then
				ply:GetWeapon("weapon_ar2_proto"):SetClip1(
					math.Clamp(
						ply:GetWeapon("weapon_ar2_proto"):Clip1() + 5,
						0,
						ply:GetWeapon("weapon_ar2_proto"):GetMaxClip1()
					)
				)
			end
		end

		if ply:GetAmmoCount("ar2_proto_alt") >= game.GetAmmoMax(game.GetAmmoID("ar2_proto_alt")) then
			BallTimer = CurTime() + 10
		end

		if BallTimer <= CurTime() then
			BallTimer = CurTime() + 10
			ply:GiveAmmo(1, "ar2_proto_alt", true)
		end
	end
end)
