local weapons = {}
local clip = {}
local lastWeapon = nil
local activeWeapon = nil
CreateConVar("sv_keep_weapons", 1, FCVAR_ARCHIVE)

hook.Add("DoPlayerDeath", "Death", function(ply)
	for _, wep in ipairs(ply:GetWeapons()) do
		table.insert(weapons, wep:GetClass())
		if wep:Clip1() ~= -1 then
			clip[wep:GetClass()] = wep:Clip1()
		end
	end
	if not table.IsEmpty(weapons) then
		if ply:GetPreviousWeapon():IsValid() then
			lastWeapon = ply:GetPreviousWeapon():GetClass()
		else
			lastWeapon = nil
		end
		if ply:GetActiveWeapon():IsValid() then
			activeWeapon = ply:GetActiveWeapon():GetClass()
		else
			activeWeapon = nil
		end
	end
end)

hook.Add("PlayerLoadout", "Spawn", function(ply)
	if not cvars.Bool("sv_keep_weapons", true) then
		return true
	end

	for _, wep in ipairs(weapons) do
		ply:Give(wep, true)
		if ply:GetWeapon(wep):Clip1() ~= -1 then
			ply:GetWeapon(wep):SetClip1(clip[wep])
		end
	end

	if lastWeapon ~= nil then
		ply:SelectWeapon(lastWeapon)
	end
	if activeWeapon ~= nil then
		ply:SelectWeapon(activeWeapon)
	end

	weapons = {}
	clip = {}
	return false
end)
