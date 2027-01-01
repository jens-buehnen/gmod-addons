CreateConVar("sv_manual_pickup_weapons", 1, FCVAR_ARCHIVE)
CreateConVar("sv_manual_pickup_ammo", 1, FCVAR_ARCHIVE)

local autoPickupItems = {
	["item_healthkit"] = true,
	["item_healthvial"] = true,
	["item_battery"] = true,
	["item_suit"] = true,
}

local autoPickupAmmo = {
	["item_ammo_357"] = "weapon_357",
	["item_ammo_357_large"] = "weapon_357",
	["item_ammo_ar2"] = "weapon_ar2",
	["item_ammo_ar2_large"] = "weapon_ar2",
	["item_ammo_ar2_altfire"] = "weapon_ar2",
	["item_ammo_crossbow"] = "weapon_crossbow",
	["item_rpg_round"] = "weapon_rpg",
	["item_ammo_pistol"] = "weapon_pistol",
	["item_ammo_pistol_large"] = "weapon_pistol",
	["item_box_buckshot"] = "weapon_shotgun",
	["item_ammo_smg1"] = "weapon_smg1",
	["item_ammo_smg1_large"] = "weapon_smg1",
	["item_ammo_smg1_grenade"] = "weapon_smg1",
}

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
