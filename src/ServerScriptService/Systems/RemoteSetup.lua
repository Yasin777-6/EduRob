local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteNames = require(ReplicatedStorage.Shared.Constants.RemoteNames)

local RemoteSetup = {}

local function ensureFolder(name)
	local existingFolder = ReplicatedStorage:FindFirstChild(name)

	if existingFolder then
		return existingFolder
	end

	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = ReplicatedStorage

	return folder
end

local function ensureRemote(parent, className, name)
	local remote = parent:FindFirstChild(name)

	if remote then
		return remote
	end

	remote = Instance.new(className)
	remote.Name = name
	remote.Parent = parent

	return remote
end

function RemoteSetup.initialize()
	local remotesFolder = ensureFolder("Remotes")

	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.RequestLessonState)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.SubmitLessonAnswer)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.TeleportToLesson)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.TeleportToHub)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.RequestArenaState)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.StartArenaChallenge)
	ensureRemote(remotesFolder, "RemoteFunction", RemoteNames.SubmitArenaChallenge)
	ensureRemote(remotesFolder, "RemoteEvent", RemoteNames.ResetLesson)
	ensureRemote(remotesFolder, "RemoteEvent", RemoteNames.OpenLessonEditor)
	ensureRemote(remotesFolder, "RemoteEvent", RemoteNames.LessonStateUpdated)
end

return RemoteSetup
