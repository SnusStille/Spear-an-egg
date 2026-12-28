local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local success, result = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AwakeningConfig", 10))
end)

local function esc(value): string
	return (tostring(value or "")
		:gsub("&", "&amp;")
		:gsub("<", "&lt;")
		:gsub(">", "&gt;")
		:gsub('"', "&quot;")
		:gsub("'", "&apos;"))
end
local function hex(color: Color3): string
	return "#" .. color:ToHex()
end
local function col(color: Color3, p: string, flag: boolean?): string
	local text = ('<font color="%s">%s</font>'):format(hex(color), p)
	return if flag then "<b>" .. text .. "</b>" else text
end

local function sweep(text: string, list): string
	local list2 = {}
	local len = #text
	for i = 1, len do
		local char = text:sub(i, i)
		local v = if len > 1 then (i - 1) / (len - 1) else 0
		local product = v * (#list - 1)
		local clamped = math.clamp(math.floor(product) + 1, 1, #list)
		local index = math.min(clamped + 1, #list)
		table.insert(list2, col(list[clamped]:Lerp(list[index], product - (clamped - 1)), esc(char), false))
	end
	return table.concat(list2)
end

local fromRGB = Color3.fromRGB
local children = fromRGB(255, 255, 255)
local children2 = fromRGB(222, 226, 236)

local byRarity = {
	Secret = {
		tag = fromRGB(236, 238, 244),
		name = fromRGB(214, 220, 232),
		sweep = { fromRGB(255, 255, 255), fromRGB(150, 160, 185), fromRGB(255, 255, 255) },
	},
	Divine = {
		tag = fromRGB(255, 214, 72),
		name = fromRGB(255, 228, 120),
		sweep = { fromRGB(255, 245, 150), fromRGB(255, 190, 20), fromRGB(255, 120, 0), fromRGB(255, 215, 60) },
	},
	Cosmic = {
		tag = fromRGB(130, 232, 255),
		name = fromRGB(196, 246, 255),
		sweep = { fromRGB(80, 230, 255), fromRGB(150, 110, 255), fromRGB(255, 90, 210), fromRGB(80, 230, 255) },
	},
}
local function sizeColor(size: string)
	local stage = success and result.Stages and result.Stages[size]
	return if stage and typeof(stage.Color) == "Color3" then stage.Color else fromRGB(255, 214, 90)
end
local function visualText(visual: string, p: string)
	if visual == "Rainbow" then
		return "<b>" .. sweep(p, {
			fromRGB(255, 60, 60),
			fromRGB(255, 160, 20),
			fromRGB(255, 235, 40),
			fromRGB(60, 230, 90),
			fromRGB(50, 160, 255),
			fromRGB(190, 90, 255),
		}) .. "</b>"
	elseif visual == "Rainbow_OLD" then
		return sweep(p, {
			fromRGB(255, 90, 90),
			fromRGB(255, 190, 60),
			fromRGB(250, 240, 80),
			fromRGB(100, 240, 120),
			fromRGB(90, 180, 255),
			fromRGB(200, 120, 255),
		})
	elseif visual == "Astral" then
		return "<b>" .. sweep(p, {
			fromRGB(80, 230, 255),
			fromRGB(170, 110, 255),
			fromRGB(255, 90, 210),
			fromRGB(130, 90, 255),
		}) .. "</b>"
	elseif visual == "Astral_OLD" then
		return sweep(p, {
			fromRGB(130, 232, 255),
			fromRGB(200, 150, 255),
			fromRGB(255, 130, 220),
			fromRGB(160, 120, 255),
		})
	end

	local byVisual = {
		Golden = { fromRGB(255, 240, 120), fromRGB(255, 196, 0), fromRGB(255, 140, 0), fromRGB(255, 210, 40) },
		Chrome = { fromRGB(255, 255, 255), fromRGB(170, 205, 255), fromRGB(110, 150, 220), fromRGB(225, 240, 255) },
		Void = { fromRGB(215, 140, 255), fromRGB(150, 60, 255), fromRGB(100, 30, 210), fromRGB(190, 110, 255) },
	}
	local list = byVisual[visual]
	if list then return "<b>" .. sweep(p, list) .. "</b>" end
	return col(fromRGB(255, 214, 90), esc(p), true)
end

local function article(text: string)
	return text:sub(1, 1):match("[AEIOUaeiou]") and "an" or "a"
end

local function hatchLine(data)
	local entry = byRarity[data.Rarity]
	if not entry or type(data.Creature) ~= "string" then return nil end
	local list = {}
	local creature = data.Creature
	if type(data.Size) == "string" then
		table.insert(list, col(sizeColor(data.Size), esc(data.Size), true))
		creature = data.Size
	end
	if type(data.Visual) == "string" then
		local v = if type(data.VisualName) == "string" then data.VisualName else data.Visual
		table.insert(list, visualText(data.Visual, v))
		if creature == data.Creature then creature = v end
	end
	table.insert(list, col(entry.name, esc(data.Creature), true))
	local rarity = string.upper(tostring(data.Rarity))
	local text = "<b>"
		.. sweep(if data.Rarity == "Divine" then "✦ [" .. rarity .. "] ✦" else "[" .. rarity .. "]", entry.sweep)
		.. "</b>"
	list[#list] = "<b>" .. sweep(data.Creature, entry.sweep) .. "</b>"
	local text2 = ("%s %s %s %s!"):format(
		text,
		col(children, esc(data.Player), true),
		col(children2, "hatched " .. article(creature), false),
		table.concat(list, " ")
	)

	local oneIn = tonumber(data.OneIn)
	if oneIn and oneIn >= 1 and oneIn < math.huge then
		local text3
		if oneIn < 1000000000000000 then
			text3 = tostring(math.floor(oneIn + 0.5)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		end
		local text4 = if text3 then "1 in " .. text3 else nil
		if not text4 then
			local success, result = pcall(function()
				return require(ReplicatedStorage.Shared.NumberFormat)
			end)
			text4 = if success then "1 in " .. result.Abbreviate(oneIn) else nil
		end
		if text4 then
			text2 ..= " " .. col(fromRGB(255, 225, 110), "(" .. text4 .. ")", true)
		end
	end
	return text2
end

local function spinLine(data): string?
	if type(data.Item) ~= "string" then return nil end
	return ("%s %s %s %s %s!"):format(
		col(fromRGB(255, 150, 40), "[LUCKY SPIN]", true),
		col(children, esc(data.Player), true),
		col(fromRGB(255, 226, 170), "won the", false),
		col(fromRGB(255, 196, 40), "LIMITED", true),
		col(fromRGB(255, 216, 96), esc(data.Item), true)
	)
end

local function odds(oneIn)
	if type(oneIn) ~= "number" or oneIn ~= oneIn or oneIn < 1 or oneIn == math.huge then
		return nil
	end
	if oneIn < 10 then return "1 in " .. string.format("%.1f", oneIn):gsub("%.0$", "") end
	if oneIn >= 1000000000000000 then
		local success, result = pcall(function()
			return require(ReplicatedStorage.Shared.NumberFormat)
		end)
		if success then return "1 in " .. result.Abbreviate(oneIn) end
	end
	local text = tostring(math.floor(oneIn + 0.5)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "1 in " .. text
end
local children3 = {
	Mythic = fromRGB(255, 120, 200),
	Secret = fromRGB(214, 220, 232),
	Divine = fromRGB(255, 228, 120),
	Cosmic = fromRGB(196, 246, 255),
}
local function huntLine(data)
	if type(data.Creature) ~= "string" or type(data.Size) ~= "string" or type(data.Visual) ~= "string" then
		return nil
	end
	local v = if type(data.VisualName) == "string" then data.VisualName else data.Visual
	local text = col(sizeColor(data.Size), esc(data.Size), true) .. " " .. visualText(data.Visual, v)
	local children4 = children3[data.Rarity] or children

	local value = odds(data.OneIn)
	local text2 = if value then " " .. col(fromRGB(255, 225, 110), "(" .. esc(value) .. ")", true) else ""
	local text3
	if type(data.Rarity) == "string" then
		text3 = " " .. col(children4, "[" .. esc(string.upper(data.Rarity)) .. "]", true)
	else
		text3 = ""
	end
	return col(fromRGB(255, 196, 60), "[EGG HUNT]", true) .. " " .. col(children, esc(data.Player), true) .. " "
		.. col(children2, "hatched " .. article(data.Size), false) .. " " .. text .. " "
		.. col(children4, esc(data.Creature), true) .. text3 .. "!" .. text2
end

local children4 = fromRGB(255, 34, 34)
local function arrivalLines(data)
	if type(data.Text) ~= "string" or type(data.Player) ~= "string" then return nil end
	return { col(children4, esc(data.Text), true), col(children4, esc(data.Player) .. " has joined the server!", true) }
end
local idSet = {}
local rbxSystem
local function getChannel()
	if rbxSystem and rbxSystem.Parent then return rbxSystem end
	local textChannels = TextChatService:FindFirstChild("TextChannels")
		or TextChatService:WaitForChild("TextChannels", 10)
	local textChannelsRbxSystem = textChannels
		and (textChannels:FindFirstChild("RBXSystem") or textChannels:WaitForChild("RBXSystem", 10))
	if textChannelsRbxSystem and textChannelsRbxSystem:IsA("TextChannel") then
		rbxSystem = textChannelsRbxSystem
	else
		rbxSystem = nil
	end
	return rbxSystem
end

local function show(data)
	if type(data) ~= "table" or type(data.Id) ~= "string" or idSet[data.Id] then return end
	idSet[data.Id] = true
	if data.Kind == "Arrival" then
		local list = arrivalLines(data)
		local channel = getChannel()
		if list and channel then
			for _, item in ipairs(list) do
				pcall(function() channel:DisplaySystemMessage(item, "RareAnnounce") end)
			end
		end
		return
	end
	local v = if data.Kind == "Hatch" then hatchLine(data)
		elseif data.Kind == "LuckySpin" then spinLine(data)
		elseif data.Kind == "EggHunt" then huntLine(data)
		else nil
	if not v then return end
	local channel = getChannel()
	if channel then pcall(function() channel:DisplaySystemMessage(v, "RareAnnounce") end) end
end

local ChatAnnounce = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChatAnnounce", 60)
if ChatAnnounce and ChatAnnounce:IsA("RemoteEvent") then
	ChatAnnounce.OnClientEvent:Connect(show)
end