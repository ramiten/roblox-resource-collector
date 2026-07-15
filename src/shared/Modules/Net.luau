local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Global = require(script.Parent.Global)
local world = require(script.Parent.world)

local IS_SERVER = RunService:IsServer()

local Net = {}

local function getRemotesFolder(): Folder
	if IS_SERVER then
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		if folder == nil then
			folder = Instance.new("Folder")
			folder.Name = "Remotes"
			folder.Parent = ReplicatedStorage
		end
		return folder
	end

	return ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

local function getOrCreateRemote(name: string, className: string): Instance
	local folder = getRemotesFolder()

	if IS_SERVER then
		local remote = folder:FindFirstChild(name)
		if remote == nil then
			remote = Instance.new(className)
			remote.Name = name
			remote.Parent = folder
		end
		return remote
	end

	return folder:WaitForChild(name)
end

function Net.getStatsUpdateRemote(): RemoteEvent
	return getOrCreateRemote("StatsUpdate", "RemoteEvent") :: RemoteEvent
end

function Net.getRequestStatsRemote(): RemoteEvent
	return getOrCreateRemote("RequestStats", "RemoteEvent") :: RemoteEvent
end

local function getPlayerForEntity(entity: number): Player?
	local userId = world:get(entity, Global.Components.UserId)
	if type(userId) ~= "number" then
		return nil
	end

	return Players:GetPlayerByUserId(userId)
end

function Net.replicate(entity: number, component: string | number)
	if not IS_SERVER then
		return
	end

	if component == Global.Components.PlayerEconomy then
		local player = getPlayerForEntity(entity)
		local economy = world:get(entity, Global.Components.PlayerEconomy)
		if player and economy then
			local maxLevel = Config.MAX_LEVEL or 999
			Net.getStatsUpdateRemote():FireClient(player, {
				Coins = economy.Coins,
				Level = economy.Level,
				Multiplier = Global.getMultiplier(economy.Level),
				NextUpgradeCost = Global.getUpgradeCost(economy.Level),
				IsMaxLevel = economy.Level >= maxLevel,
			})
		end
	end
end

return Net
