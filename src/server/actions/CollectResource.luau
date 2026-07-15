local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Global = require(ReplicatedStorage.Modules.Global)
local Net = require(ReplicatedStorage.Modules.Net)
local world = require(ReplicatedStorage.Modules.world)

local PlayerEntitiesLoader = require(script.Parent.Parent.Systems.PlayerEntitiesLoader)

local CollectResource = {}

export type Result = {
	ok: boolean,
	reason: string?,
	reward: number?,
}

function CollectResource.run(resourceEntity: number, player: Player): Result
	local resourceState = world:get(resourceEntity, Global.Components.ResourceState)
	if resourceState == nil or resourceState.Collected then
		return { ok = false, reason = "ResourceUnavailable" }
	end

	local instance = world:get(resourceEntity, Global.Components.ResourceInstanceRef)
	if typeof(instance) ~= "Instance" or not instance:IsA("BasePart") or not instance.Parent then
		return { ok = false, reason = "ResourceUnavailable" }
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return { ok = false, reason = "CharacterUnavailable" }
	end

	if (root.Position - instance.Position).Magnitude > Config.RESOURCE_COLLECT_DISTANCE then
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

	resourceState.Collected = true

	local reward = resourceState.BaseReward * Config.getMultiplier(economy.Level)
	economy.Coins = math.min(Config.MAX_COINS, economy.Coins + reward)

	local persistence = world:get(playerEntity, Global.Components.PlayerPersistence)
	if persistence then
		persistence.Dirty = true
		persistence.SaveRevision += 1
		PlayerEntitiesLoader.requestSave(player)
	end

	Net.replicate(playerEntity, Global.Components.PlayerEconomy)

	local prompt = instance:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = false
		prompt:Destroy()
	end

	local clickDetector = instance:FindFirstChildOfClass("ClickDetector")
	if clickDetector then
		clickDetector:Destroy()
	end

	instance.Transparency = 1
	world:delete(resourceEntity)

	task.delay(0.1, function()
		if instance.Parent then
			instance:Destroy()
		end
	end)

	return { ok = true, reward = reward }
end

return CollectResource
