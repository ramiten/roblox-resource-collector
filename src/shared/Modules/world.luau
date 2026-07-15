export type Entity = number
export type Component = string | number

export type Query = {
	with: (self: Query, ...Component) -> Query,
	without: (self: Query, ...Component) -> Query,
	iter: (self: Query) -> () -> (Entity, ...any),
}

export type World = {
	entity: (self: World) -> Entity,
	delete: (self: World, entity: Entity) -> (),
	add: (self: World, entity: Entity, component: Component) -> (),
	set: (self: World, entity: Entity, component: Component, value: any) -> (),
	get: (self: World, entity: Entity, component: Component) -> any,
	remove: (self: World, entity: Entity, component: Component) -> (),
	query: (self: World, ...Component) -> Query,
}

local World = {}
World.__index = World

local QueryImpl = {}
QueryImpl.__index = QueryImpl

function QueryImpl.new(world: World, required: { Component }, withTags: { Component }, withoutTags: { Component })
	return setmetatable({
		world = world,
		required = required,
		withTags = withTags,
		withoutTags = withoutTags,
		index = nil,
	}, QueryImpl)
end

function QueryImpl:with(...: Component): Query
	local tags = table.clone(self.withTags)
	for _, tag in { ... } do
		table.insert(tags, tag)
	end
	return QueryImpl.new(self.world, self.required, tags, self.withoutTags)
end

function QueryImpl:without(...: Component): Query
	local tags = table.clone(self.withoutTags)
	for _, tag in { ... } do
		table.insert(tags, tag)
	end
	return QueryImpl.new(self.world, self.required, self.withTags, tags)
end

local function entityHasComponent(world: any, entity: Entity, component: Component): boolean
	local store = world._stores[component]
	return store ~= nil and store[entity] ~= nil
end

function QueryImpl:iter(): () -> (Entity?, ...any)
	local world = self.world :: any

	return function(): (Entity?, ...any)
		while true do
			local entity = next(world._alive, self.index)
			self.index = entity
			if entity == nil then
				return nil
			end

			local matchesFilters = true

			for _, tag in self.withTags do
				if not entityHasComponent(world, entity, tag) then
					matchesFilters = false
					break
				end
			end

			if not matchesFilters then
				continue
			end

			for _, tag in self.withoutTags do
				if entityHasComponent(world, entity, tag) then
					matchesFilters = false
					break
				end
			end

			if not matchesFilters then
				continue
			end

			local values: {any}? = {}
			for _, component in self.required do
				local store = world._stores[component]
				local value = if store then store[entity] else nil
				if value == nil then
					values = nil
					break
				end
				table.insert(values :: {any}, value)
			end

			if values ~= nil then
				return entity, table.unpack(values :: {any})
			end
		end
	end
end

QueryImpl.__iter = function(self: Query)
	return (self :: any):iter()
end

function World.new(): World
	return setmetatable({
		_nextEntityId = 1,
		_alive = {} :: { [Entity]: boolean },
		_stores = {} :: { [Component]: { [Entity]: any } },
	}, World) :: any
end

function World:entity(): Entity
	local id = self._nextEntityId
	self._nextEntityId += 1
	self._alive[id] = true
	return id
end

function World:delete(entity: Entity)
	if not self._alive[entity] then
		return
	end

	self._alive[entity] = nil
	for _, store in self._stores do
		store[entity] = nil
	end
end

function World:add(entity: Entity, component: Component)
	self:set(entity, component, true)
end

function World:set(entity: Entity, component: Component, value: any)
	assert(self._alive[entity], "Cannot set a component on a deleted entity")

	local store = self._stores[component]
	if store == nil then
		store = {}
		self._stores[component] = store
	end
	store[entity] = value
end

function World:get(entity: Entity, component: Component): any
	local store = self._stores[component]
	return if store then store[entity] else nil
end

function World:remove(entity: Entity, component: Component)
	local store = self._stores[component]
	if store then
		store[entity] = nil
	end
end

function World:query(...: Component): Query
	return QueryImpl.new(self, { ... }, {}, {})
end

return World.new()
