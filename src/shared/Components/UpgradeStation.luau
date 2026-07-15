export type UpgradeStation = {
	Instance: BasePart,
}

local UpgradeStation = {}

function UpgradeStation.new(instance: BasePart): UpgradeStation
	return {
		Instance = instance,
	}
end

return UpgradeStation
