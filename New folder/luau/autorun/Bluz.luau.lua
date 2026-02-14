local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local killEvent = ReplicatedStorage:WaitForChild("KillRequest")
killEvent.OnServerEvent:Connect(function(sender, targetName)
	local target = Players:FindFirstChild(targetName)
	if not target or not target.Character then return end
	local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	humanoid.Health = 0
end)
--Replicated storage: 
Name: KillRequest--
--StarterCharacterScripts
LocalScript--
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local killEvent = ReplicatedStorage:WaitForChild("KillRequest")
local character, humanoid, hrp
local function getCharacter()
	character = player.Character or player.CharacterAdded:Wait()
	humanoid = character:WaitForChild("Humanoid")
	hrp = character:WaitForChild("HumanoidRootPart")
end
getCharacter()
player.CharacterAdded:Connect(getCharacter)
-- SETTINGS
local TEST_WALKSPEED = 18
local ESP_COLOR = Color3.fromRGB(0,255,0)
local MAX_AIR_JUMPS = 1000
-- STATES
local cheats = {
	SpeedUP = false,
	ESP = false,
	InfHealth = false,
	AirJump = false,
	Noclip = false,
	Teleport = false,
}
local highlight
local jumpCount = 0
-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")
local stick = Instance.new("TextButton")
stick.Size = UDim2.new(0,120,0,30)
stick.Position = UDim2.new(0,0,0.5,-15)
stick.Text = "Bluz Cheats ▶"
stick.Parent = screenGui
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0,180,0,260)
panel.Position = UDim2.new(0,120,0.5,-130)
panel.Visible = false
panel.Parent = screenGui
local function createToggle(name,y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0,150,0,30)
	b.Position = UDim2.new(0,15,0,y)
	b.Text = name..": OFF"
	b.Parent = panel
	b.MouseButton1Click:Connect(function()
		cheats[name] = not cheats[name]
		b.Text = name..": "..(cheats[name] and "ON" or "OFF")
	end)
end
createToggle("SpeedUP",10)
createToggle("ESP",50)
createToggle("InfHealth",90)
createToggle("AirJump",130)
createToggle("Noclip",170)
createToggle("Teleport",210)
stick.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	stick.Text = panel.Visible and "Bluz Cheats ▼" or "Bluz Cheats ▶"
end)
-- FUNCTIONS
local function applySpeed()
	humanoid.WalkSpeed = cheats.SpeedUP and TEST_WALKSPEED or 16
end
local espHighlights = {}
local function removeAllESP()
	for _, h in pairs(espHighlights) do
		if h then h:Destroy() end
	end
	espHighlights = {}
end
local function addESPToPlayer(plr)
	if plr == player then return end
	local function onCharacter(char)
		if not cheats.ESP then return end
		if espHighlights[plr] then return end
		local hl = Instance.new("Highlight")
		hl.Adornee = char
		hl.FillColor = ESP_COLOR
		hl.OutlineColor = ESP_COLOR
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = char
		espHighlights[plr] = hl
	end
	-- Existing character
	if plr.Character then
		onCharacter(plr.Character)
	end
	-- Future respawns
	plr.CharacterAdded:Connect(onCharacter)
end
local function applyESP()
	if not cheats.ESP then
		removeAllESP()
		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		addESPToPlayer(plr)
	end
end
-- Detect new players joining
Players.PlayerAdded:Connect(function(plr)
	if cheats.ESP then
		addESPToPlayer(plr)
	end
end)
local function applyInfHealth()
	if cheats.InfHealth then
		humanoid.Health = humanoid.MaxHealth
	end
end
local function applyNoclip()
	if not cheats.Noclip then return end
	for _,p in ipairs(character:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
end
-- AIR JUMP
humanoid.StateChanged:Connect(function(_,state)
	if state == Enum.HumanoidStateType.Landed then
		jumpCount = 0
	end
end)
UIS.JumpRequest:Connect(function()
	if cheats.AirJump and humanoid.FloorMaterial == Enum.Material.Air and jumpCount < MAX_AIR_JUMPS then
		jumpCount += 1
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)
-- CTRL + RIGHT CLICK TELEPORT
UIS.InputBegan:Connect(function(input,processed)
	if processed or not cheats.Teleport then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		local mouse = player:GetMouse()
		if mouse and mouse.Hit then
			hrp.CFrame = mouse.Hit + Vector3.new(0,3,0)
		end
	end
end)
-- LOOP
RunService.RenderStepped:Connect(function()
	applySpeed()
	applyESP()
	applyInfHealth()
	applyNoclip()
end)

