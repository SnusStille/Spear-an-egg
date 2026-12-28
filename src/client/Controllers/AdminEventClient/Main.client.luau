local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Director = require(script.Parent:WaitForChild("Director"))

local function read()
	local adminEvent = ReplicatedStorage:GetAttribute("AdminEvent")
	local v
	if type(adminEvent) == "string" and adminEvent ~= "" then
		local success, result = pcall(function() return HttpService:JSONDecode(adminEvent) end)
		if success and type(result) == "table" then v = result end
	end
	local success, result = pcall(Director.OnState, v)
	if not success then warn("[AdminEvent]", result) end
end

ReplicatedStorage:GetAttributeChangedSignal("AdminEvent"):Connect(read)
read()