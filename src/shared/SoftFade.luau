local RunService = game:GetService("RunService")

local byClassName = {
	TextLabel = { "TextTransparency", "TextStrokeTransparency", "BackgroundTransparency" },
	TextButton = { "TextTransparency", "TextStrokeTransparency", "BackgroundTransparency" },
	TextBox = { "TextTransparency", "TextStrokeTransparency", "BackgroundTransparency" },
	ImageLabel = { "ImageTransparency", "BackgroundTransparency" },
	ImageButton = { "ImageTransparency", "BackgroundTransparency" },
	Frame = { "BackgroundTransparency" },
	CanvasGroup = { "BackgroundTransparency" },
	ScrollingFrame = { "BackgroundTransparency", "ScrollBarImageTransparency" },
	UIStroke = { "Transparency" },
}

local SoftFade = {}
SoftFade.__index = SoftFade
local count = 0

local function ease(progress: number)
	progress = math.clamp(progress, 0, 1)
	return progress * progress * progress * (progress * (progress * 6 - 15) + 10)
end

function SoftFade.new(root)
	count += 1
	return setmetatable({
		root = root, alpha = 1, from = 1, target = 1, t0 = 0, dur = 0,
		entries = {},
		bindName = "SoftFade_" .. count,
		bound = false,
	}, SoftFade)
end

function SoftFade:_track(instance)
	local list = byClassName[instance.ClassName]
	if not list or self.entries[instance] then return end
	local entries = {}
	for _, item in ipairs(list) do
		local success, result = pcall(function() return instance[item] end)
		if success and type(result) == "number" then
			entries[item] = { base = result, last = result }
		end
	end
	self.entries[instance] = entries
end

function SoftFade:_apply(p: number)
	for bases, entry in pairs(self.entries) do
		if bases.Parent == nil then
			self.entries[bases] = nil
		else
			for k, v in pairs(entry) do
				local base = bases[k]
				if math.abs(base - v.last) > 0.0001 then v.base = base end
				local last = if p >= 1 then v.base else 1 - (1 - v.base) * p
				if math.abs(base - last) > 0.00001 then bases[k] = last end
				v.last = last
			end
		end
	end
end

function SoftFade:_bind()
	if self.bound then return end
	self.bound = true
	self.entries = {}
	self:_track(self.root)
	for _, descendant in ipairs(self.root:GetDescendants()) do
		self:_track(descendant)
	end
	self.addConn = self.root.DescendantAdded:Connect(function(descendant) self:_track(descendant) end)
	RunService:BindToRenderStep(self.bindName, Enum.RenderPriority.Last.Value + 5, function()
		local v = if self.dur > 0 then ease((os.clock() - self.t0) / self.dur) else 1
		self.alpha = self.from + (self.target - self.from) * v
		self:_apply(self.alpha)
		if v >= 1 and self.target >= 1 then self:_unbind() end
	end)
end

function SoftFade:_unbind()
	if not self.bound then return end
	self.bound = false
	pcall(function() RunService:UnbindFromRenderStep(self.bindName) end)
	if self.addConn then
		self.addConn:Disconnect()
		self.addConn = nil
	end
	self.entries = {}
	self.alpha = 1
end

function SoftFade:To(target: number, p: number)
	target = math.clamp(target, 0, 1)
	if not self.bound and target >= 1 then return end
	self:_bind()
	local alpha = self.alpha
	local now = os.clock()
	local dur = math.max(0, p)
	self.from = alpha
	self.target = target
	self.t0 = now
	self.dur = dur
end

function SoftFade:Set(value: number)
	value = math.clamp(value, 0, 1)
	if not self.bound and value >= 1 then return end
	self:_bind()
	local now = os.clock()
	self.alpha = value
	self.from = value
	self.target = value
	self.t0 = now
	self.dur = 0
	self:_apply(value)
	if value >= 1 then self:_unbind() end
end
function SoftFade:Alpha()
	return self.alpha
end

return SoftFade