local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local UpgradeStation = require(ReplicatedStorage.Shared.Components.UpgradeStation)
local Global = require(ReplicatedStorage.Modules.Global)
local world = require(ReplicatedStorage.Modules.world)

local PurchaseUpgrade = require(script.Parent.Parent.actions.PurchaseUpgrade)

local module: {
	init: () -> any,
	initServer: () -> (),
	spawnStation: () -> ()
} = {} :: any

function module.init()
	if RunService:IsServer() then
		module.initServer()
	end
	return module
end

function module.initServer()
	module.spawnStation()
end

function module.spawnStation()
	local station = Instance.new("Part")
	station.Name = "UpgradeStation"
	station.Anchored = true
	station.Material = Enum.Material.Metal
	station.Color = Color3.fromRGB(255, 180, 45)
	station.Size = Vector3.new(10, 5, 10)
	station.Position = Vector3.new(0, 2.5, -18)
	station.Parent = Workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(220, 80)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = station

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Text = "Upgrade Station\nSpend Coins → +Multiplier"
	label.Parent = billboard

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Upgrade multiplier"
	prompt.ObjectText = "Upgrade Station"
	prompt.MaxActivationDistance = Config.UPGRADE_INTERACT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = station

	local entity = world:entity()
	world:add(entity, Global.Components.UpgradeStationTag)
	world:set(entity, Global.Components.UpgradeStationState, UpgradeStation.new(station))

	prompt.Triggered:Connect(function(player)
		PurchaseUpgrade.run(entity, player)
	end)
end

return module.init()
