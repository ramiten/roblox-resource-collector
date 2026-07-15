local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local Global = {}

Global.Components = {
	PlayerTag = "PlayerTag",
	UserId = "UserId",
	PlayerInstanceRef = "PlayerInstanceRef",
	PlayerEconomy = "PlayerEconomy",
	PlayerPersistence = "PlayerPersistence",
	PlayerEconomyLoaded = "PlayerEconomyLoaded",

	ResourceTag = "ResourceTag",
	ResourceState = "ResourceState",
	ResourceInstanceRef = "ResourceInstanceRef",

	UpgradeStationTag = "UpgradeStationTag",
	UpgradeStationState = "UpgradeStationState",
}

local registry = {}

Global.PlayerEntityRegistry = {}

function Global.PlayerEntityRegistry.get(userId: number): number?
	return registry[userId]
end

function Global.PlayerEntityRegistry.set(userId: number, entity: number)
	registry[userId] = entity
end

function Global.PlayerEntityRegistry.remove(userId: number)
	registry[userId] = nil
end

function Global.getMultiplier(level: number): number
	return Config.getMultiplier(level)
end

function Global.getUpgradeCost(level: number): number
	return Config.getUpgradeCost(level)
end

return Global
