export type PlayerPersistence = {
	CanSave: boolean,
	Dirty: boolean,
	SaveInProgress: boolean,
}

local PlayerPersistence = {}

function PlayerPersistence.new(canSave: boolean): PlayerPersistence
	return {
		CanSave = canSave,
		Dirty = false,
		SaveInProgress = false,
	}
end

return PlayerPersistence
