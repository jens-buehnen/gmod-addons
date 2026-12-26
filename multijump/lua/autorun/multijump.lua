CreateConVar("sv_multijump_count", 2, FCVAR_ARCHIVE)
CreateConVar("sv_multijump_force_mult", 1, FCVAR_ARCHIVE)
game.AddParticles("particles/rocketjumptrail.pcf")
PrecacheParticleSystem("doublejump_smoke")
local JumpLevel = 0

hook.Add("SetupMove", "MultiJump", function(ply, mv)
	if ply:OnGround() then
		JumpLevel = 0
		return false
	end
	if ply:GetMoveType() == 8 or ply:GetMoveType() == 9 then
		JumpLevel = 0
		return false
	end
	if ply:IsEFlagSet(1048576) then
		JumpLevel = 0
		return false
	end
	if ply:WaterLevel() > 1 then
		JumpLevel = 0
		return false
	end
	if not mv:KeyPressed(IN_JUMP) then
		return false
	end
	if JumpLevel >= GetConVarNumber("sv_multijump_count") then
		return false
	end

	JumpLevel = JumpLevel + 1

	vel = Vector(
		mv:GetAngles():Forward() * math.Clamp(mv:GetForwardSpeed(), -mv:GetMaxSpeed(), mv:GetMaxSpeed())
			+ mv:GetAngles():Right() * math.Clamp(mv:GetSideSpeed(), -mv:GetMaxSpeed(), mv:GetMaxSpeed())
	)

	vel.z = ply:GetJumpPower() * GetConVarNumber("sv_multijump_force_mult")

	mv:SetVelocity(vel)
	ply:DoCustomAnimEvent(PLAYERANIMEVENT_JUMP, -1)
	for i = 1, 4 do
		ParticleEffect("doublejump_smoke", ply:GetPos() + Vector(0, 0, 10), ply:GetAngles(), ply)
	end
end)
