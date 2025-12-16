local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua", true))()

local Window = Luna:CreateWindow({
	Name = "KID HUB",
	Subtitle = nil,
	LogoID = "82795327169782",
	LoadingEnabled = true,
	LoadingTitle = "THANKS FOR USE",
	LoadingSubtitle = "by Nebula Softworks",

	ConfigSettings = {
		RootFolder = nil,
		ConfigFolder = "Big Hub"
	},

	KeySystem = false,
	KeySettings = {
		Title = "IS NOT KEYLESS LOL",
		Subtitle = "KEY ",
		Note = "Best Key System Ever!",
		SaveInRoot = false,
		SaveKey = false,
		Key = {"Roplox7005XD"},
		SecondAction = {
			Enabled = true,
			Type = "Link",
			Parameter = ""
		}
	}
})

-- ================= TAB COMBAT =================
local Tab = Window:CreateTab({
	Name = "Tab Example",
	Icon = "view_in_ar",
	ImageSource = "Material",
	ShowTitle = true
})

getgenv().ObservationToggle = false
getgenv().AttackToggle = false
getgenv().MetalBatToggle = false
getgenv().MetalBatRunning = false
getgenv().YutaM1Toggle = false

-- Observation
Tab:CreateButton({
	Name = "Observation Toggle",
	Callback = function()
		getgenv().ObservationToggle = not getgenv().ObservationToggle
		if getgenv().ObservationToggle then
			task.spawn(function()
				while getgenv().ObservationToggle do
					game.ReplicatedStorage.Remotes.Serverside:FireServer(
						"Server","Misc","Observation",1
					)
					task.wait(1)
				end
			end)
		end
	end
})

-- Attack
Tab:CreateButton({
	Name = "Attack Toggle",
	Description = "กดเพื่อ เปิด/ปิด การโจมตี",
	Callback = function()
		getgenv().AttackToggle = not getgenv().AttackToggle

		task.spawn(function()
			while getgenv().AttackToggle do
				game.ReplicatedStorage.Remotes.Serverside:FireServer(
					"Server","Combat","M1s","Combat",1
				)
				task.wait(0.1)
			end
		end)
	end
})

-- Metal Bat
Tab:CreateButton({
	Name = "Metal Bat Auto",
	Callback = function()
		getgenv().MetalBatToggle = not getgenv().MetalBatToggle
		if getgenv().MetalBatToggle and not getgenv().MetalBatRunning then
			getgenv().MetalBatRunning = true
			task.spawn(function()
				local player = game.Players.LocalPlayer
				while getgenv().MetalBatToggle do
					local char = player.Character
					local tool = char and char:FindFirstChildOfClass("Tool")
					if tool and tool.Name == "Metal Bat" then
						game.ReplicatedStorage.Remotes.Serverside:FireServer(
							"Server","Sword","Swing","Metal Bat"
						)
						game.ReplicatedStorage.Remotes.Serverside:FireServer(
							"Server","Sword","M1s","Metal Bat",3
						)
					end
					task.wait(0.1)
				end
				getgenv().MetalBatRunning = false
			end)
		end
	end
})

-- Yuta
Tab:CreateButton({
	Name = "Yuta M1 Toggle",
	Callback = function()
		getgenv().YutaM1Toggle = not getgenv().YutaM1Toggle
		task.spawn(function()
			while getgenv().YutaM1Toggle do
				game.ReplicatedStorage.Remotes.Serverside:FireServer(
					"Server","Sword","M1s","Yuta's Katana",1
				)
				task.wait(0.15)
			end
		end)
	end
})

-- ================= FLY =================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

getgenv().FlyOnBandit = false
getgenv().FlyDistance = 10

local align, att0, att1

-- ===== หา Bandit Leader =====
local function findBanditLeader()
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("Model") and v.Name == "Bandit Leader" then
			if v:FindFirstChild("HumanoidRootPart") then
				return v
			end
		end
	end
end

-- ===== เปิดการบิน =====
local function enableFly()
	if align then return end

	local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	local hrp = character:WaitForChild("HumanoidRootPart")

	-- ✅ แก้ Bandut -> bandit
	local bandit = findBanditLeader()
	if not bandit then
		warn("ไม่พบ Bandit Leader")
		return
	end

	local targetHRP = bandit.HumanoidRootPart

	att0 = Instance.new("Attachment", hrp)
	att1 = Instance.new("Attachment", targetHRP)
	att1.Position = Vector3.new(0, getgenv().FlyDistance, 0)

	align = Instance.new("AlignPosition")
	align.Attachment0 = att0
	align.Attachment1 = att1
	align.RigidityEnabled = true
	align.MaxForce = 200000
	align.Parent = hrp
end

-- ===== ปิดการบิน =====
local function disableFly()
	if align then align:Destroy() align = nil end
	if att0 then att0:Destroy() att0 = nil end
	if att1 then att1:Destroy() att1 = nil end
end

-- ================= TAB FLY =================
local FlyTab = Window:CreateTab({
	Name = "Fly on any mob",
	Icon = "view_in_ar",
	ImageSource = "Material",
	ShowTitle = true
})

FlyTab:CreateButton({
	Name = "Fly on Bandit Leader",
	Description = "บินไปอยู่บนหัว Bandit Leader",
	Callback = function()
		getgenv().FlyOnBandit = not getgenv().FlyOnBandit
		if getgenv().FlyOnBandit then
			enableFly()
		else
			disableFly()
		end
	end
})

FlyTab:CreateSlider({
	Name = "Fly Distance",
	Range = {0,200},
	Increment = 5,
	CurrentValue = 10,
	Callback = function(v)
		getgenv().FlyDistance = v
		if att1 then
			att1.Position = Vector3.new(0,v,0)
		end
	end
})

getgenv().FlyOnBandit = false
getgenv().FlyDistance = 5

local align, att0, att1
local flyLoopRunning = false

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local function findBandit()
    local main = workspace:FindFirstChild("Main")
    if not main then return nil end

    local characterFolder = main:FindFirstChild("Character")
    if not characterFolder then return nil end

    local village = characterFolder:FindFirstChild("Windmill Village")
    if not village then return nil end

    local bandit = village:FindFirstChild("Bandit")
    if bandit and bandit:IsA("Model") and bandit:FindFirstChild("HumanoidRootPart") then
        return bandit
    end

    return nil
end

local function enableNoClip()
    RunService.Stepped:Connect(function()
        if getgenv().FlyOnBandit and LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end)
end

local function startFlyLoop()
    if flyLoopRunning then return end
    flyLoopRunning = true

    task.spawn(function()
        enableNoClip()

        while getgenv().FlyOnBandit do
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = character:WaitForChild("HumanoidRootPart")

            local bandit = findBandit()
            if bandit then
                if not align then
                    att0 = Instance.new("Attachment", hrp)
                    att1 = Instance.new("Attachment", bandit.HumanoidRootPart)
                    att1.Position = Vector3.new(0, getgenv().FlyDistance, 0)

                    align = Instance.new("AlignPosition")
                    align.Attachment0 = att0
                    align.Attachment1 = att1
                    align.RigidityEnabled = true
                    align.MaxForce = math.huge
                    align.Responsiveness = 200
                    align.Parent = hrp
                end
            else
                -- ยังไม่เจอ Bandit → รันต่อไป
                task.wait(0.5)
            end

            task.wait(0.1)
        end

        -- ปิดระบบ
        if align then align:Destroy() align = nil end
        if att0 then att0:Destroy() att0 = nil end
        if att1 then att1:Destroy() att1 = nil end

        flyLoopRunning = false
    end)
end

Tab:CreateButton({
    Name = "Fly on Bandit",
    Description = "บินไปอยู่บนหัว Bandit (วนหาจนเจอ)",
    Callback = function()
        getgenv().FlyOnBandit = not getgenv().FlyOnBandit

        if getgenv().FlyOnBandit then
            startFlyLoop()
            print("Fly Bandit : ON")
        else
            print("Fly Bandit : OFF")
        end
    end
})

Tab:CreateSlider({
    Name = "Fly Distance",
    Range = {0, 200},
    Increment = 5,
    CurrentValue = 5,
    Callback = function(Value)
        getgenv().FlyDistance = Value
        if att1 then
            att1.Position = Vector3.new(0, Value, 0)
        end
    end
}, "FlyBanditDistance")

