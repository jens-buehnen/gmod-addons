if CLIENT then
	return 0
end

CreateConVar("sv_manual_pickup", 1, FCVAR_ARCHIVE)

hook.Add("PlayerCanPickupWeapon", "manual_pickup", function(ply, wep)
	if not GetConVarNumber("sv_manual_pickup") == 1 then
		return true
	end
	if CurTime() - wep:GetCreationTime() <= (1 / 66.7) then
		return true
	end
	if ply:HasWeapon(wep:GetClass()) then
		return true
	end
	if ply:GetUseEntity() == wep and ply:KeyPressed(IN_USE) then
		return true
	end
	return false
end)
