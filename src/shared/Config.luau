local Config = {}

Config.MAX_RESOURCES = 20
Config.RESOURCE_SPAWN_MIN_SECONDS = 3
Config.RESOURCE_SPAWN_MAX_SECONDS = 5
Config.RESOURCE_SPAWN_RADIUS = 80
Config.RESOURCE_COLLECT_DISTANCE = 12

Config.RESOURCE_BASE_REWARD = 1

Config.UPGRADE_BASE_PRICE = 10
Config.UPGRADE_PRICE_GROWTH = 1.5
Config.UPGRADE_INTERACT_DISTANCE = 12

Config.STARTING_COINS = 0
Config.STARTING_LEVEL = 1
Config.MAX_LEVEL = 100
Config.MAX_COINS = 1_000_000_000

Config.DATA_STORE_NAME = "MiniResourceCollector_v1"
Config.DATA_VERSION = 1
Config.DATA_STORE_RETRIES = 3
Config.DATA_STORE_RETRY_DELAY = 1
Config.AUTO_SAVE_INTERVAL = 60
Config.SAVE_DEBOUNCE_SECONDS = 5
Config.SHUTDOWN_SAVE_TIMEOUT = 8
Config.STATS_REQUEST_COOLDOWN = 0.25

function Config.getMultiplier(level: number): number
	return math.max(1, math.floor(level))
end

function Config.getUpgradeCost(level: number): number
	if level >= Config.MAX_LEVEL then
		return 0
	end
	return math.floor(Config.UPGRADE_BASE_PRICE * Config.UPGRADE_PRICE_GROWTH ^ (level - 1))
end

return Config
