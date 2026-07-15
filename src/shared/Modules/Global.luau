local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

return Global
