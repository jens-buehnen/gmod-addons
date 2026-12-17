if SERVER then
	local HealthRegenTimer = CurTime() + 2.5
	local ArmorRegenTimer = CurTime() + 2.5

	CreateConVar("sv_maxarmor", 200, FCVAR_ARCHIVE)
	CreateConVar("sv_maxhealth", 100, FCVAR_ARCHIVE)
	CreateConVar("sv_max_citadel_charger_mult", 2, FCVAR_ARCHIVE)

	hook.Add("Think", "Regen_Loop", function()
		RunConsoleCommand(
			"sk_suitcharger_citadel_maxarmor",
			GetConVarNumber("sv_maxarmor") * GetConVarNumber("sv_max_citadel_charger_mult")
		)

		for _, ply in player.Iterator() do
			if not ply:Alive() then
				HealthRegenTimer = CurTime() + 2.5
				ArmorRegenTimer = CurTime() + 2.5
				return 0
			end

			ply:SetMaxArmor(GetConVarNumber("sv_maxarmor"))
			ply:SetMaxHealth(GetConVarNumber("sv_maxhealth"))

			if ply:Health() >= ply:GetMaxHealth() then
				HealthRegenTimer = CurTime() + 2.5
			end

			if HealthRegenTimer <= CurTime() then
				HealthRegenTimer = CurTime() + 2.5
				if ply:GetMaxHealth() >= ply:Health() then
					ply:SetHealth(math.Clamp(ply:Health() + 5, 0, ply:GetMaxHealth()))
				end
			end

			if ply:Armor() >= ply:GetMaxArmor() then
				ArmorRegenTimer = CurTime() + 2.5
			end

			if ArmorRegenTimer <= CurTime() then
				ArmorRegenTimer = CurTime() + 2.5
				if ply:GetMaxArmor() >= ply:Armor() then
					ply:SetArmor(math.Clamp(ply:Armor() + 5, 0, ply:GetMaxArmor()))
				end
			end
		end
	end)
end
