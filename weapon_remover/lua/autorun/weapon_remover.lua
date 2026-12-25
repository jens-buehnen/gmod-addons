hook.Add("AddToolMenuTabs", "weapon_remover", function()
	spawnmenu.AddToolCategory("Utilities", "Weapon_Remover", "Weapon Remover")
end)
hook.Add("PopulateToolMenu", "Weapon_Remover", function()
	spawnmenu.AddToolMenuOption(
		"Utilities",
		"Weapon_Remover",
		"Remove Weapons",
		"Remove Weapons",
		"",
		"",
		function(panel)
			panel:Button("Remove Current Weapon", "remove_current_weapon")
			panel:Button("Remove All Weapons", "remove_all_weapons")
		end
	)
end)

concommand.Add("remove_current_weapon", function(ply)
	if not ply:GetActiveWeapon():IsValid() then
		return false
	end
	ply:StripWeapon(ply:GetActiveWeapon():GetClass())
end)
concommand.Add("remove_all_weapons", function(ply)
	if not ply:GetActiveWeapon():IsValid() then
		return false
	end
	ply:StripWeapons()
end)
