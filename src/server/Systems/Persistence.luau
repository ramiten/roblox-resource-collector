local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerEntitiesLoader = require(script.Parent.PlayerEntitiesLoader)

local module: {
	connection: RBXScriptConnection?,
	init: () -> any,
	deinit: () -> (),
	initServer: () -> (),
	saveAll: (isShutdown: boolean) -> (),
	updateServer: () -> ()
} = {} :: any

local lastAutoSave = os.clock()

function module.init()
	if RunService:IsServer() then
		module.initServer()
	end
	return module
end

function module.deinit()
	local connection = module.connection
	if connection then
		module.connection = nil
		connection:Disconnect()
	end
end

function module.initServer()
	module.connection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastAutoSave >= Config.AUTO_SAVE_INTERVAL then
			lastAutoSave = now
			module.updateServer()
		end
	end)

	game:BindToClose(function()
		module.saveAll(true)
	end)
end

function module.saveAll(isShutdown: boolean)
	local players = Players:GetPlayers()
	
	if isShutdown then
		for _, player in players do
			PlayerEntitiesLoader.savePlayer(player)
		end
	else
		local workerCount = math.min(4, #players)
		if workerCount == 0 then return end
		
		local nextPlayerIndex = 1
		local function worker()
			while true do
				local index = nextPlayerIndex
				nextPlayerIndex += 1
				local player = players[index]
				if not player then break end
				PlayerEntitiesLoader.savePlayer(player)
			end
		end

		for _ = 1, workerCount do
			task.spawn(worker)
		end
	end
end

function module.updateServer()
	module.saveAll(false)
end

return module.init()
