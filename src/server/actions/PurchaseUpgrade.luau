local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Global = require(ReplicatedStorage.Modules.Global)
local Net = require(ReplicatedStorage.Modules.Net)
local world = require(ReplicatedStorage.Modules.world)

local PlayerEntitiesLoader = require(script.Parent.Parent.Systems.PlayerEntitiesLoader)

local PurchaseUpgrade = {}

export type Result = {
	ok: boolean,
	reason: string?,
	cost: number?,
}

function PurchaseUpgrade.run(stationEntity: number, player: Player): Result
	local stationState = world:get(stationEntity, Global.Components.UpgradeStationState)
	local stationPart = stationState and stationState.Instance
	if typeof(stationPart) ~= "Instance" or not stationPart:IsA("BasePart") or not stationPart.Parent then
		return { ok = false, reason = "StationUnavailable" }
	end

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return { ok = false, reason = "CharacterUnavailable" }
	end

	if (root.Position - stationPart.Position).Magnitude > Config.UPGRADE_INTERACT_DISTANCE then
		return { ok = false, reason = "TooFarAway" }
	end

	local playerEntity = Global.PlayerEntityRegistry.get(player.UserId)
	if playerEntity == nil then
		return { ok = false, reason = "PlayerUnavailable" }
	end

	local economy = world:get(playerEntity, Global.Components.PlayerEconomy)
	if economy == nil then
		return { ok = false, reason = "PlayerUnavailable" }
	end

	if economy.Level >= Config.MAX_LEVEL then
		return { ok = false, reason = "MaxLevel" }
	end

	local cost = Config.getUpgradeCost(economy.Level)
	if economy.Coins < cost then
		return { ok = false, reason = "NotEnoughCoins", cost = cost }
	end

	economy.Coins -= cost
	economy.Level += 1

	local persistence = world:get(playerEntity, Global.Components.PlayerPersistence)
	if persistence then
		persistence.Dirty = true
		persistence.SaveRevision += 1
		PlayerEntitiesLoader.requestSave(player)
	end

	Net.replicate(playerEntity, Global.Components.PlayerEconomy)
	return { ok = true, cost = cost }
end

return PurchaseUpgrade
