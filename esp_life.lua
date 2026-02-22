--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

--// PLAYER
local LocalPlayer = Players.LocalPlayer

--// CONFIG
local ESP_ENABLED = true
local CRITICAL_HEALTH = 0.3
local FADE_DISTANCE = 300
local HIGHLIGHT_FILL_TRANSPARENCY = 0.65
local HIGHLIGHT_OUTLINE_TRANSPARENCY = 0.2

local COLORS = {
	GREEN = Color3.fromRGB(0,255,0),
	YELLOW = Color3.fromRGB(255,255,0),
	ORANGE = Color3.fromRGB(255,140,0),
	RED = Color3.fromRGB(255,0,0)
}

--// UI
local gui = Instance.new("ScreenGui")
gui.Name = "KillerVisionUI"
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,200,0,60)
frame.Position = UDim2.new(0.02,0,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local button = Instance.new("TextButton", frame)
button.Size = UDim2.new(0.9,0,0.6,0)
button.Position = UDim2.new(0.05,0,0.2,0)
button.Text = "ESP: ON"
button.BackgroundColor3 = Color3.fromRGB(40,40,40)
button.TextColor3 = Color3.new(1,1,1)
button.BorderSizePixel = 0
button.Font = Enum.Font.GothamBold
button.TextSize = 16

Instance.new("UICorner", button).CornerRadius = UDim.new(0,8)

button.MouseButton1Click:Connect(function()
	ESP_ENABLED = not ESP_ENABLED
	button.Text = ESP_ENABLED and "ESP: ON" or "ESP: OFF"
end)

--// FUNCTIONS
local function getHealthColor(percent)
	if percent > 0.6 then
		return COLORS.GREEN
	elseif percent > 0.3 then
		return COLORS.YELLOW
	else
		return COLORS.ORANGE
	end
end

local function setupCharacter(player, character)
	if player == LocalPlayer then return end

	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")

	-- Highlight
	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = HIGHLIGHT_FILL_TRANSPARENCY
	highlight.OutlineTransparency = HIGHLIGHT_OUTLINE_TRANSPARENCY
	highlight.Parent = character

	-- Billboard
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0,100,0,40)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0,3,0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = math.huge
	billboard.Parent = root

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.TextScaled = false
	text.TextSize = 18
	text.Font = Enum.Font.GothamBold
	text.Parent = billboard

	local blinkTime = 0

	RunService.RenderStepped:Connect(function(delta)
		if not ESP_ENABLED then
			highlight.Enabled = false
			billboard.Enabled = false
			return
		end

		if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end

		local percent = humanoid.Health / humanoid.MaxHealth
		local distance = (LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude
		local fadeFactor = math.clamp(distance / FADE_DISTANCE, 0, 1)

		local color = getHealthColor(percent)
		local isKillerViewing = false

		if LocalPlayer.Team and player.Team then
			
			-- Survivor viendo Killer
			if LocalPlayer.Team.Name == "Survivors" 
			and player.Team.Name == "Killers" then
				
				color = COLORS.RED
			end

			-- Killer viendo Survivor
