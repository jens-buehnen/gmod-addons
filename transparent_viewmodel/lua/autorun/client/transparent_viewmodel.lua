local drawingViewModel = false
CreateConVar("viewmodel_opacity", 0.67, FCVAR_ARCHIVE)

hook.Add("PreDrawViewModel", "TransparentViewModel", function(vm)
	if drawingViewModel then
		return false
	end

	for _, mat in ipairs(vm:GetMaterials()) do
		if Material(mat):GetInt("$flags") == 256 then
			Material(mat):SetInt("$flags", 0)
		end
	end

	drawingViewModel = true

	render.OverrideColorWriteEnable(true, false)
	vm:DrawModel()
	render.OverrideColorWriteEnable(false, false)

	drawingViewModel = false

	render.SetBlend(GetConVarNumber("viewmodel_opacity"))
end)
