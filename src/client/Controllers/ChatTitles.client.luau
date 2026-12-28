local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then return end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitleConfig = require(Shared:WaitForChild("TitleConfig"))
local TitleStyle = require(Shared:WaitForChild("TitleStyle"))

local hexesByTitle = {}
local function titleHex(title: string, style: string?)
	local hex = hexesByTitle[title]
	if hex then return hex end
	local def = TitleStyle.ById[title] or style and TitleStyle.Defs[style] or TitleStyle.Defs.Common
	local v

	if def.static then
		v = def.static[2] or def.static[1]
	elseif def.flow then
		local v2, v3 = def.flow[1], -1
		for _, v4 in ipairs(def.flow) do
			local _, saturation, value = v4:ToHSV()
			if v3 < saturation * value then
				v2 = v4
				v3 = saturation * value
			end
		end
		v = v2
	elseif def.rainbow then
		v = Color3.fromHSV(0.83, 0.5, 1)
	else
		v = Color3.new(1, 1, 1)
	end
	local hex2 = v:ToHex()
	hexesByTitle[title] = hex2
	return hex2
end

local function esc(text: string): string
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
end

function TextChatService.OnBubbleAdded(player): Instance?
	local textSource = player.TextSource
	local player2 = textSource and Players:GetPlayerByUserId(textSource.UserId)
	if not player2 or player2:GetAttribute("Pass_VIP") ~= true then return nil end
	local bubbleChatMessageProperties = Instance.new("BubbleChatMessageProperties")
	bubbleChatMessageProperties.BackgroundColor3, bubbleChatMessageProperties.BackgroundTransparency, bubbleChatMessageProperties.TextColor3 = Color3.fromRGB(0, 0, 0), 0.1, Color3.fromRGB(255, 214, 90)
	return bubbleChatMessageProperties
end

TextChatService.OnIncomingMessage = function(data)
	local v
	local textSource = data.TextSource
	if not textSource then return v end
	local player = Players:GetPlayerByUserId(textSource.UserId)
	local title = player and player:GetAttribute("Title")

	if player and player:GetAttribute("Pass_VIP") == true and title ~= "VIP" then
		v = Instance.new("TextChatMessageProperties")
		v.PrefixText = ('<font color="#%s"><b>[VIP]</b></font> %s'):format("FFC43A", data.PrefixText)
	end

	if player and player:GetAttribute("Pass_VIP") == true then
		v = v or Instance.new("TextChatMessageProperties")
		v.Text = ('<font color="#%s">%s</font>'):format("FFD65A", data.Text)
	end
	if type(title) ~= "string" or title == "" then return v end
	local success, result = pcall(TitleConfig.Title, title)
	if not success or type(result) ~= "table" or type(result.Text) ~= "string" then return v end
	local v2 = v or Instance.new("TextChatMessageProperties")
	local prefixText = if v2.PrefixText ~= "" then v2.PrefixText else data.PrefixText
	v2.PrefixText = ('<font color="#%s">[%s]</font> %s'):format(
		titleHex(title, result.Style),
		esc(result.Text),
		prefixText
	)
	return v2
end