export type PlayerEconomy = {
	Coins: number,
	Level: number,
}

local PlayerEconomy = {}

function PlayerEconomy.new(coins: number, level: number): PlayerEconomy
	return {
		Coins = coins,
		Level = level,
	}
end

return PlayerEconomy
