export type PlayerPersistence = {
	CanSave: boolean,
	Dirty: boolean,
	SaveInProgress: boolean,
	SaveRevision: number,
}

local PlayerPersistence = {}

function PlayerPersistence.new(canSave: boolean): PlayerPersistence
	return {
		CanSave = canSave,
		Dirty = false,
		SaveInProgress = false,
		SaveRevision = 0,
	}
end

return PlayerPersistence
