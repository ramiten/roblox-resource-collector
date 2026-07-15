local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerEconomy = require(ReplicatedStorage.Shared.Components.PlayerEconomy)
local PlayerPersistence = require(ReplicatedStorage.Shared.Components.PlayerPersistence)
local Global = require(ReplicatedStorage.Modules.Global)
local Net = require(ReplicatedStorage.Modules.Net)
local world = require(ReplicatedStorage.Modules.world)

local DataStore = require(script.Parent.Parent.services.DataStoreManager)

local module: {
	statsRequestAt: { [number]: number },
	pendingSaveUserIds: { [number]: boolean },
	cleanup: RBXScriptConnection?,
	init: () -> any,
	deinit: () -> (),
	initServer: () -> (),
	loadPlayer: (player: Player) -> (),
	bootstrapPlayerEntity: (entity: number, player: Player) -> (),
	requestSave: (player: Player) -> (),
	savePlayer: (player: Player) -> boolean,
	removePlayer: (player: Player) -> (),
	updateServer: () -> ()
} = {} :: any

module.statsRequestAt = {}
module.pendingSaveUserIds = {}

local function readInteger(value: unknown, fallback: number, minimum: number, maximum: number): number
	if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
		return fallback
	end
	return math.clamp(math.floor(value), minimum, maximum)
end

function module.init()
	if RunService:IsServer() then
		module.initServer()
	end
	return module
end

function module.deinit()
	local cleanup = module.cleanup
	if cleanup then
		module.cleanup = nil
		cleanup:Disconnect()
	end
end

function module.initServer()
	module.cleanup = Players.PlayerAdded:Connect(function(player)
		module.loadPlayer(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		module.removePlayer(player)
	end)

	for _, player in Players:GetPlayers() do
		module.loadPlayer(player)
	end

	Net.getRequestStatsRemote().OnServerEvent:Connect(function(player)
		local now = os.clock()
		local lastRequest = module.statsRequestAt[player.UserId]
		if lastRequest and now - lastRequest < Config.STATS_REQUEST_COOLDOWN then
			return
		end
		module.statsRequestAt[player.UserId] = now

		local entity = Global.PlayerEntityRegistry.get(player.UserId)
		if entity then
			Net.replicate(entity, Global.Components.PlayerEconomy)
		end
	end)
end

function module.loadPlayer(player: Player)
	if Global.PlayerEntityRegistry.get(player.UserId) ~= nil then
		return
	end

	local entity = world:entity()

	world:add(entity, Global.Components.PlayerTag)
	world:set(entity, Global.Components.UserId, player.UserId)
	world:set(entity, Global.Components.PlayerInstanceRef, player)

	Global.PlayerEntityRegistry.set(player.UserId, entity)
	module.bootstrapPlayerEntity(entity, player)
end

function module.bootstrapPlayerEntity(entity: number, player: Player)
	if world:get(entity, Global.Components.PlayerEconomyLoaded) then
		return
	end

	local ok, saved = DataStore.load(player.UserId)
	if player.Parent ~= Players or Global.PlayerEntityRegistry.get(player.UserId) ~= entity then
		return
	end

	local savedVersion = if type(saved) == "table" then saved.Version else nil
	local isCompatibleVersion = savedVersion == nil
		or (type(savedVersion) == "number" and savedVersion <= Config.DATA_VERSION)
	local isValidPayload = saved == nil or type(saved) == "table"
	local canSave = ok and isValidPayload and isCompatibleVersion
	local data = if type(saved) == "table" then saved else {}

	if not canSave then
		warn(string.format("[PlayerEntitiesLoader] %s is playing in an unsaved session", player.Name))
	end

	world:add(entity, Global.Components.PlayerEconomyLoaded)

	world:set(entity, Global.Components.PlayerEconomy, PlayerEconomy.new(
		readInteger(data.Coins, Config.STARTING_COINS, 0, Config.MAX_COINS),
		readInteger(data.Level, Config.STARTING_LEVEL, Config.STARTING_LEVEL, Config.MAX_LEVEL)
	))

	world:set(entity, Global.Components.PlayerPersistence, PlayerPersistence.new(canSave))

	Net.replicate(entity, Global.Components.PlayerEconomy)
end

function module.requestSave(player: Player)
	if module.pendingSaveUserIds[player.UserId] then
		return
	end

	module.pendingSaveUserIds[player.UserId] = true
	task.delay(Config.SAVE_DEBOUNCE_SECONDS, function()
		module.pendingSaveUserIds[player.UserId] = nil
		if player.Parent == Players then
			module.savePlayer(player)
		end
	end)
end

function module.savePlayer(player: Player): boolean
	local entity = Global.PlayerEntityRegistry.get(player.UserId)
	if entity == nil then
		return true
	end

	local persistence = world:get(entity, Global.Components.PlayerPersistence)
	local economy = world:get(entity, Global.Components.PlayerEconomy)
	if persistence == nil or economy == nil then
		return true
	end

	if not persistence.CanSave or persistence.SaveInProgress or not persistence.Dirty then
		return true
	end

	persistence.SaveInProgress = true
	local savedSuccessfully = true

	local snapshot = {
		Version = Config.DATA_VERSION,
		Coins = economy.Coins,
		Level = economy.Level,
	}
	
	local ok = DataStore.save(player.UserId, snapshot)
	if ok then
		persistence.Dirty = false
	else
		savedSuccessfully = false
	end

	persistence.SaveInProgress = false
	return savedSuccessfully
end

function module.removePlayer(player: Player)
	module.savePlayer(player)

	local entity = Global.PlayerEntityRegistry.get(player.UserId)
	if entity then
		world:delete(entity)
	end

	Global.PlayerEntityRegistry.remove(player.UserId)
	module.statsRequestAt[player.UserId] = nil
	module.pendingSaveUserIds[player.UserId] = nil
end

function module.updateServer()
end

return module.init()
