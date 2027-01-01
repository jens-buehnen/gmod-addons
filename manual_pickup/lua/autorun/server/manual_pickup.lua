CreateConVar("sv_manual_pickup_weapons", 1, FCVAR_ARCHIVE)
CreateConVar("sv_manual_pickup_ammo", 1, FCVAR_ARCHIVE)
include("manual_pickup_lists.lua")

hook.Add("PlayerCanPickupWeapon", "manual_pickup", function(ply, wep)
	if not GetConVarNumber("sv_manual_pickup_weapons") == 1 then
		return true
	end
	if
		GetConVarNumber("gmod_maxammo") > 0
		and ply:GetAmmoCount(wep:GetPrimaryAmmoType()) >= GetConVarNumber("gmod_maxammo")
	then
		return false
	end
	if not IsValid(wep:GetPhysicsObject()) then
		return true
	end
	if ply:HasWeapon(wep:GetClass()) then
		return true
	end
	if ply:GetUseEntity() == wep and ply:KeyPressed(IN_USE) then
		return true
	end
	if wep:GetPos() == ply:GetPos() then
		return true
	end
	return false
end)

hook.Add("PlayerCanPickupItem", "manual_pickup", function(ply, item)
	if not GetConVarNumber("sv_manual_pickup_ammo") == 1 then
		return true
	end
	if autoPickupItems[item:GetClass()] then
		return true
	end
	if not IsValid(item:GetPhysicsObject()) then
		return true
	end
	if autoPickupAmmo[item:GetClass()] == nil then
		return true
	end
	if ply:GetUseEntity() == item and ply:KeyPressed(IN_USE) then
		return true
	end
	for _, wep in ipairs(ply:GetWeapons()) do
		if wep:GetClass() == autoPickupAmmo[item:GetClass()] then
			return true
		end
	end
	if item:GetPos() == ply:GetPos() then
		return true
	end
	return false
end)
