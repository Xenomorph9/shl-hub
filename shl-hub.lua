-- SIREN HEAD: LEGACY hub — god / ammo / rapid fire / stamina / vip
-- GUI: scriptnow UI (RightShift = minimize/show). Toggles are client-side.
local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local LocalPlayer = Players.LocalPlayer
local BASE_SPEED = StarterPlayer.CharacterWalkSpeed or 16
local SPRINT_MULT = 1.75
local MAX_HP = 100

local function humanoid()
	local c = LocalPlayer.Character
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function rootPart()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getToolSources()
	local out = {}
	local c = LocalPlayer.Character
	if c then
		for _, t in ipairs(c:GetChildren()) do
			if t:IsA("Tool") then table.insert(out, t) end
		end
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then table.insert(out, t) end
		end
	end
	return out
end

local Window = SN:CreateWindow({
	Title = "SHL Hub",
	Subtitle = "god • ammo • fire • stamina • vip",
	ToggleKey = Enum.KeyCode.RightShift,
	Size = UDim2.fromOffset(470, 360),
	Theme = "Midnight",
	OnClose = function()
		local h = humanoid()
		if h then
			h.MaxHealth = MAX_HP
			h.WalkSpeed = BASE_SPEED
		end
	end,
})
local Tab = Window:CreateTab({ Name = "Main", Icon = "shield" })
Tab:CreateParagraph({ Title = "Notes", Content = "RightShift minimizes/restores the window. All features are client-side; the server keeps final say on damage and shot rate." })

-- GOD MODE
Tab:CreateToggle({
	Name = "God mode",
	Default = false,
	Flag = "GodMode",
	Callback = function(on, active)
		while active() do
			local h = humanoid()
			if h then
				h.MaxHealth = 9e9
				h.Health = 9e9
				LocalPlayer:SetAttribute("spawn_grace_until", os.time() + 86400)
			end
			task.wait(0.1)
		end
		if not on then
			local h = humanoid()
			if h then
				h.MaxHealth = MAX_HP
				h.Health = math.min(h.Health, MAX_HP)
			end
		end
	end,
})

-- UNLIMITED AMMO
Tab:CreateToggle({
	Name = "Unlimited ammo",
	Default = false,
	Flag = "InfAmmo",
	Callback = function(on, active)
		while active() do
			for _, tool in ipairs(getToolSources()) do
				local mag = tool:FindFirstChild("mag")
				local size = tool:FindFirstChild("mag_size")
				if mag and size and mag.Value < size.Value then
					mag.Value = size.Value
				end
			end
			task.wait(0.1)
		end
	end,
})

-- RAPID FIRE
local savedDelays = {}
local function applyRapidFire()
	local hrp = rootPart()
	if hrp and not hrp:FindFirstChild("firerate_buff") then
		local fx = ReplicatedStorage:FindFirstChild("fx")
		local src = fx and fx:FindFirstChild("firerate_buff")
		if src then
			local clone = src:Clone()
			clone.Name = "firerate_buff"
			clone.Enabled = false
			clone.Parent = hrp
		end
	end
	for _, tool in ipairs(getToolSources()) do
		local d = tool:FindFirstChild("delay")
		if d and d:IsA("NumberValue") and savedDelays[tool] == nil then
			savedDelays[tool] = d.Value
			d.Value = 0.05
		end
	end
end

Tab:CreateToggle({
	Name = "Rapid fire",
	Default = false,
	Flag = "RapidFire",
	Callback = function(on, active)
		if on then
			applyRapidFire()
		end
		while active() do
			applyRapidFire()
			task.wait(0.5)
		end
		if not on then
			for tool, v in pairs(savedDelays) do
				if tool and tool.Parent and tool:FindFirstChild("delay") then
					tool.delay.Value = v
				end
			end
			table.clear(savedDelays)
			local hrp = rootPart()
			local buff = hrp and hrp:FindFirstChild("firerate_buff")
			if buff then buff:Destroy() end
		end
	end,
})

-- UNLIMITED STAMINA
Tab:CreateToggle({
	Name = "Unlimited stamina",
	Default = false,
	Flag = "InfStamina",
	Callback = function(on, active)
		while active() do
			local h = humanoid()
			if h and h.Health > 0 and h.WalkSpeed > 0.01 and h.WalkSpeed < BASE_SPEED * SPRINT_MULT then
				h.WalkSpeed = BASE_SPEED * SPRINT_MULT
			end
			task.wait(0.05)
		end
		if not on then
			local h = humanoid()
			if h then h.WalkSpeed = BASE_SPEED end
		end
	end,
})

-- VIP BYPASS
Tab:CreateToggle({
	Name = "VIP bypass (tag)",
	Default = false,
	Flag = "VipBypass",
	Callback = function(on, active)
		if on then
			LocalPlayer:SetAttribute("vip", true)
		end
		while active() do
			if LocalPlayer:GetAttribute("vip") ~= true then
				LocalPlayer:SetAttribute("vip", true)
			end
			task.wait(1)
		end
		if not on then
			LocalPlayer:SetAttribute("vip", nil)
		end
	end,
})
Tab:CreateLabel("VIP: client-side tag + local perks only. Server-gated shop items stay locked.")

Window:SelectTab(Tab)
_G.SHLHub = SN -- exposed for executor console: SN.Flags.GodMode:Set(true) etc.
