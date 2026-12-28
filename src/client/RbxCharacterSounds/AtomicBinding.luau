local function parsePath(text)
	local parts = string.split(text, "/")
	for i = #parts, 1, -1 do
		if parts[i] == "" then
			table.remove(parts, i)
		end
	end
	return parts
end

local function isManifestResolved(items, manifestSizeTarget): boolean
	local count = 0
	for _ in pairs(items) do
		count += 1
	end

	assert(count <= manifestSizeTarget, count)
	return count == manifestSizeTarget
end

local function unbindNodeDescend(state, byAlias)
	if state.instance == nil then
		return
	end

	state.instance = nil

	local connections = state.connections
	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	if byAlias and state.alias then
		byAlias[state.alias] = nil
	end

	local children = state.children
	if children then
		for _, child in pairs(children) do
			unbindNodeDescend(child, byAlias)
		end
	end
end

local AtomicBinding = {}
AtomicBinding.__index = AtomicBinding

function AtomicBinding.new(items, boundFn)
	local dtorMap = {}
	local connections = {}
	local rootInstToRootNode = {}
	local rootInstToManifest = {}

	local parsedManifest = {}
	local manifestSizeTarget = 1

	for k, item in pairs(items) do
		parsedManifest[k] = parsePath(item)
		manifestSizeTarget += 1
	end

	return setmetatable({
		_boundFn = boundFn,
		_parsedManifest = parsedManifest,
		_manifestSizeTarget = manifestSizeTarget,
		_dtorMap = dtorMap,
		_connections = connections,
		_rootInstToRootNode = rootInstToRootNode,
		_rootInstToManifest = rootInstToManifest,
	}, AtomicBinding)
end

function AtomicBinding:_startBoundFn(key, items)
	local boundFn = self._boundFn
	local dtorMap = self._dtorMap

	local dtor = dtorMap[key]
	if dtor then
		dtor()
		dtorMap[key] = nil
	end

	local boundFn2 = boundFn(items)
	if boundFn2 then
		dtorMap[key] = boundFn2
	end
end

function AtomicBinding:_stopBoundFn(key)
	local dtorMap = self._dtorMap

	local dtor = dtorMap[key]
	if dtor then
		dtor()
		dtorMap[key] = nil
	end
end

function AtomicBinding:bindRoot(instance)
	debug.profilebegin("AtomicBinding:BindRoot")

	local parsedManifest = self._parsedManifest
	local rootInstToRootNode = self._rootInstToRootNode
	local rootInstToManifest = self._rootInstToManifest
	local manifestSizeTarget = self._manifestSizeTarget

	assert(rootInstToManifest[instance] == nil)

	local items = {}
	rootInstToManifest[instance] = items

	debug.profilebegin("BuildTree")

	local data = {}
	data.alias = "root"
	data.instance = instance
	if next(parsedManifest) then
		data.children = {}
		data.connections = {}
	end

	rootInstToRootNode[instance] = data

	for alias, list in pairs(parsedManifest) do
		local v = data

		for i, item in ipairs(list) do
			local flag = i == #list
			local child = v.children[item] or {}

			if flag then
				if child.alias ~= nil then
					error("Multiple aliases assigned to one instance")
				end

				child.alias = alias
			else
				child.children = child.children or {}
				child.connections = child.connections or {}
			end

			v.children[item] = child
			v = child
		end
	end

	debug.profileend()

	local function processNode(data)
		local instance2 = assert(data.instance)

		local children = data.children
		local alias = data.alias
		local flag = not children

		if alias then
			items[alias] = instance2
		end

		if not flag then
			local function processAddChild(child)
				local name = child.Name
				local child2 = children[name]
				if not child2 or child2.instance ~= nil then
					return
				end

				child2.instance = child
				processNode(child2)
			end

			local function processDeleteChild(child)
				local name = child.Name
				local child2 = children[name]

				if not child2 then
					return
				end

				if child2.instance ~= child then
					return
				end

				self:_stopBoundFn(instance)
				unbindNodeDescend(child2, items)

				assert(child2.instance == nil)

				local child3 = instance2:FindFirstChild(name)
				if child3 then
					processAddChild(child3)
				end
			end

			for _, child in ipairs(instance2:GetChildren()) do
				processAddChild(child)
			end

			table.insert(data.connections, instance2.ChildAdded:Connect(processAddChild))
			table.insert(data.connections, instance2.ChildRemoved:Connect(processDeleteChild))
		end

		if flag and isManifestResolved(items, manifestSizeTarget) then
			self:_startBoundFn(instance, items)
		end
	end

	debug.profilebegin("ResolveTree")
	processNode(data)
	debug.profileend()

	debug.profileend()
end

function AtomicBinding:unbindRoot(key)
	local rootInstToRootNode = self._rootInstToRootNode
	local rootInstToManifest = self._rootInstToManifest

	self:_stopBoundFn(key)

	local state = rootInstToRootNode[key]
	if state then
		local result = assert(rootInstToManifest[key])
		unbindNodeDescend(state, result)
		rootInstToRootNode[key] = nil
	end

	rootInstToManifest[key] = nil
end

function AtomicBinding:destroy()
	debug.profilebegin("AtomicBinding:destroy")

	for _, dtor in pairs(self._dtorMap) do
		dtor:destroy()
	end
	table.clear(self._dtorMap)

	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)

	local rootInstToManifest = self._rootInstToManifest
	for k, state in pairs(self._rootInstToRootNode) do
		local result = assert(rootInstToManifest[k])
		unbindNodeDescend(state, result)
	end
	table.clear(self._rootInstToManifest)
	table.clear(self._rootInstToRootNode)

	debug.profileend()
end

return AtomicBinding