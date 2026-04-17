local Selection = game:GetService("Selection")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LabBuilder = require(script.Parent.LabBuilder)

local StudioWorldBuilder = {}

local function assertStudioEditMode()
	if not RunService:IsStudio() then
		error("StudioWorldBuilder can only run in Roblox Studio.", 2)
	end

	if RunService:IsRunning() then
		error("Stop play mode before generating a saved world.", 2)
	end
end

function StudioWorldBuilder.buildSavedWorld()
	assertStudioEditMode()
	LabBuilder.build()

	local selection = {}
	local hub = Workspace:FindFirstChild("LuaLabHub")
	local lessons = Workspace:FindFirstChild("LuaLabLessons")

	if hub then
		table.insert(selection, hub)
	end

	if lessons then
		table.insert(selection, lessons)
	end

	if #selection > 0 then
		Selection:Set(selection)
	end

	return {
		success = true,
		message = "Lua Lab world generated in Workspace. Save the place to keep it editable.",
	}
end

function StudioWorldBuilder.clearSavedWorld()
	assertStudioEditMode()
	LabBuilder.clearGeneratedWorld()

	return {
		success = true,
		message = "Lua Lab generated folders removed from Workspace.",
	}
end

return StudioWorldBuilder
