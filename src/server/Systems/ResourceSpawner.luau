local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local ResourceState = require(ReplicatedStorage.Shared.Components.ResourceState)
local Global = require(ReplicatedStorage.Modules.Global)
local world = require(ReplicatedStorage.Modules.world)

local CollectResource = require(script.Parent.Parent.actions.CollectResource)

local module: {
	init: () -> any,
	initServer: () -> (),
	spawnResource: () -> ()
} = {} :: any

local RESOURCE_COLORS = {
	Color3.fromRGB(255, 200, 50),
	Color3.fromRGB(80, 200, 255),
	Color3.fromRGB(180, 90, 255),
	Color3.fromRGB(90, 255, 140),
}

local resourcesFolder: Folder?

local function countResources(): number
	local total = 0
	for _ in world:query(Global.Components.ResourceState):with(Global.Components.ResourceTag) do
		total += 1
	end
	return total
end

local function getSpawnPosition(): Vector3
	local angle = math.random() * math.pi * 2
	local distance = math.random(12, Config.RESOURCE_SPAWN_RADIUS)
	return Vector3.new(math.cos(angle) * distance, 2, math.sin(angle) * distance)
end

local function createResourcePart(): BasePart
	local part = Instance.new("Part")
	part.Name = "Crystal"
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = RESOURCE_COLORS[math.random(1, #RESOURCE_COLORS)]
	part.Size = Vector3.new(2.5, 2.5, 2.5)
	part.Anchored = true
	part.CanCollide = false

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Collect"
	prompt.ObjectText = "Crystal"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = Config.RESOURCE_COLLECT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = part

	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = Config.RESOURCE_COLLECT_DISTANCE
	clickDetector.Parent = part

	return part
end

function module.init()
	if RunService:IsServer() then
		module.initServer()
	end
	return module
end

function module.initServer()
	local folder = Workspace:FindFirstChild("Resources")
	if not folder then
		local newFolder = Instance.new("Folder")
		newFolder.Name = "Resources"
		newFolder.Parent = Workspace
		folder = newFolder
	end
	resourcesFolder = folder :: Folder


	task.spawn(function()
		while true do
			module.spawnResource()
			task.wait(math.random(Config.RESOURCE_SPAWN_MIN_SECONDS, Config.RESOURCE_SPAWN_MAX_SECONDS))
		end
	end)
end

function module.spawnResource()
	if countResources() >= Config.MAX_RESOURCES then
		return
	end

	local part = createResourcePart()
	part.Position = getSpawnPosition()
	part.Parent = resourcesFolder

	local entity = world:entity()

	world:add(entity, Global.Components.ResourceTag)
	world:set(entity, Global.Components.ResourceState, ResourceState.new(Config.RESOURCE_BASE_REWARD))
	world:set(entity, Global.Components.ResourceInstanceRef, part)

	local function tryCollect(player: Player)
		CollectResource.run(entity, player)
	end

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		if character == nil then
			return
		end

		local player = Players:GetPlayerFromCharacter(character)
		if player then
			tryCollect(player)
		end
	end)

	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(tryCollect)
	end

	local clickDetector = part:FindFirstChildOfClass("ClickDetector")
	if clickDetector then
		clickDetector.MouseClick:Connect(tryCollect)
	end

	part.Destroying:Connect(function()
		if world:get(entity, Global.Components.ResourceState) ~= nil then
			world:delete(entity)
		end
	end)
end

return module.init()
