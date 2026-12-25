if CLIENT then
	return false
end

CreateConVar("sv_maxhealth", 100, FCVAR_ARCHIVE)
CreateConVar("sv_health_regen_amount", 5, FCVAR_ARCHIVE)
CreateConVar("sv_health_regen_delay", 2.5, FCVAR_ARCHIVE)
CreateConVar("sv_maxarmor", 200, FCVAR_ARCHIVE)
CreateConVar("sv_armor_regen_amount", 5, FCVAR_ARCHIVE)
CreateConVar("sv_armor_regen_delay", 2.5, FCVAR_ARCHIVE)
CreateConVar("sv_max_citadel_charger_mult", 1.5, FCVAR_ARCHIVE)

local HealthRegenTimer = CurTime() + GetConVarNumber("sv_health_regen_delay")
local ArmorRegenTimer = CurTime() + GetConVarNumber("sv_armor_regen_delay")

hook.Add("Think", "Regen_Loop", function()
	RunConsoleCommand(
		"sk_suitcharger_citadel_maxarmor",
		GetConVarNumber("sv_maxarmor") * GetConVarNumber("sv_max_citadel_charger_mult")
	)

	for _, ply in player.Iterator() do
		if not ply:Alive() then
			HealthRegenTimer = CurTime() + GetConVarNumber("sv_health_regen_delay")
			ArmorRegenTimer = CurTime() + GetConVarNumber("sv_armor_regen_delay")
			return false
		end

		ply:SetMaxHealth(GetConVarNumber("sv_maxhealth"))
		ply:SetMaxArmor(GetConVarNumber("sv_maxarmor"))

		if ply:Health() >= ply:GetMaxHealth() then
			HealthRegenTimer = CurTime() + GetConVarNumber("sv_health_regen_delay")
		end

		if HealthRegenTimer <= CurTime() then
			HealthRegenTimer = CurTime() + GetConVarNumber("sv_health_regen_delay")
			if ply:GetMaxHealth() >= ply:Health() then
				ply:SetHealth(
					math.Clamp(ply:Health() + GetConVarNumber("sv_health_regen_amount"), 0, ply:GetMaxHealth())
				)
			end
		end

		if ply:Armor() >= ply:GetMaxArmor() or ply:IsSuitEquipped() == false then
			ArmorRegenTimer = CurTime() + GetConVarNumber("sv_armor_regen_delay")
			return
		end

		if ArmorRegenTimer <= CurTime() then
			ArmorRegenTimer = CurTime() + GetConVarNumber("sv_armor_regen_delay")
			if ply:GetMaxArmor() >= ply:Armor() then
				ply:SetArmor(math.Clamp(ply:Armor() + GetConVarNumber("sv_armor_regen_amount"), 0, ply:GetMaxArmor()))
			end
		end
	end
end)
