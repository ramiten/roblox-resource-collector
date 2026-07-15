local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local DataStore = {}
local store = DataStoreService:GetDataStore(Config.DATA_STORE_NAME)

local function retry(operationName: string, callback: () -> any): (boolean, any)
	local lastError: any = nil

	for attempt = 1, Config.DATA_STORE_RETRIES do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end

		lastError = result
		warn(string.format("[DataStore] %s failed (%d/%d): %s", operationName, attempt, Config.DATA_STORE_RETRIES, result))
		if attempt < Config.DATA_STORE_RETRIES then
			task.wait(Config.DATA_STORE_RETRY_DELAY * attempt)
		end
	end

	return false, lastError
end

function DataStore.load(userId: number): (boolean, any)
	return retry("GetAsync", function()
		return store:GetAsync("player_" .. userId)
	end)
end

function DataStore.save(userId: number, data: { Coins: number, Level: number }): boolean
	local ok = retry("UpdateAsync", function()
		return store:UpdateAsync("player_" .. userId, function()
			return data
		end)
	end)
	return ok
end

return DataStore
