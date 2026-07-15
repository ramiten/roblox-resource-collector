export type ResourceState = {
	Collected: boolean,
	BaseReward: number,
}

local ResourceState = {}

function ResourceState.new(baseReward: number): ResourceState
	return {
		Collected = false,
		BaseReward = baseReward,
	}
end

return ResourceState
