local Maid = {}
Maid.__index = Maid
function Maid.new()
	return setmetatable({ items = {} }, Maid)
end
function Maid:Add(item)
	table.insert(self.items, item)
	return item
end
function Maid:Clean()
	local items = self.items
	self.items = {}
	for i = #items, 1, -1 do
		local item = items[i]
		pcall(function()
			local typeName = typeof(item)
			if typeName == "Instance" then
				item:Destroy()
			elseif typeName == "RBXScriptConnection" then
				item:Disconnect()
			elseif typeName == "function" then
				item()
			elseif type(item) == "table" and item.Destroy then
				item:Destroy()
			end
		end)
	end
end
return Maid