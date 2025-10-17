--[[
                                                                                                                                                                    
                                                                                                                                                                    
                                  TTTTTTTTTTTTTTTTTTTTTTT     OOOOOOOOO     LLLLLLLLLLL             IIIIIIIIIIKKKKKKKKK    KKKKKKK                                  
                                  T:::::::::::::::::::::T   OO:::::::::OO   L:::::::::L             I::::::::IK:::::::K    K:::::K                                  
                                  T:::::::::::::::::::::T OO:::::::::::::OO L:::::::::L             I::::::::IK:::::::K    K:::::K                                  
                                  T:::::TT:::::::TT:::::TO:::::::OOO:::::::OLL:::::::LL             II::::::IIK:::::::K   K::::::K                                  
                                  TTTTTT  T:::::T  TTTTTTO::::::O   O::::::O  L:::::L                 I::::I  KK::::::K  K:::::KKK                                  
                                          T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K:::::K K:::::K                                     
                                          T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K::::::K:::::K                                      
 ---------------  ---------------         T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K:::::::::::K      ---------------  --------------- 
 -:::::::::::::-  -:::::::::::::-         T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K:::::::::::K      -:::::::::::::-  -:::::::::::::- 
 ---------------  ---------------         T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K::::::K:::::K     ---------------  --------------- 
                                          T:::::T        O:::::O     O:::::O  L:::::L                 I::::I    K:::::K K:::::K                                     
                                          T:::::T        O::::::O   O::::::O  L:::::L         LLLLLL  I::::I  KK::::::K  K:::::KKK                                  
                                        TT:::::::TT      O:::::::OOO:::::::OLL:::::::LLLLLLLLL:::::LII::::::IIK:::::::K   K::::::K                                  
                                        T:::::::::T       OO:::::::::::::OO L::::::::::::::::::::::LI::::::::IK:::::::K    K:::::K                                  
                                        T:::::::::T         OO:::::::::OO   L::::::::::::::::::::::LI::::::::IK:::::::K    K:::::K                                  
                                        TTTTTTTTTTT           OOOOOOOOO     LLLLLLLLLLLLLLLLLLLLLLLLIIIIIIIIIIKKKKKKKKK    KKKKKKK                                  
                                                                                                                                                                    
                                                                                                                                                                    
                                                                                                                                                                                                                                                                                               
]]
local Players = game:GetService("Players")
local workspace = game:GetService("Workspace")
local coreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local SEARCH_PATH = {"Arena","island5","Slapples"}
local TELEPORT_OFFSET = Vector3.new(0, 0.1, 0)
local TELEPORT_DURATION = 0.1
local WAIT_BETWEEN = 0.05

local gui = Instance.new("ScreenGui")
gui.Name = "SlappleFarmGUI"
gui.ResetOnSpawn = false
gui.Parent = coreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 320, 0, 160)
frame.Position = UDim2.new(0.5, -160, 0.5, -80)
frame.BackgroundColor3 = Color3.fromRGB(28,28,28)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel", frame)
title.Text = "🍏 Slapple AutoFarm"
title.Size = UDim2.new(1, -40, 0, 28)
title.Position = UDim2.new(0, 10, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 6)
closeBtn.Text = "✖"
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextColor3 = Color3.fromRGB(255,120,120)

local startBtn = Instance.new("TextButton", frame)
startBtn.Size = UDim2.new(0.7, 0, 0, 36)
startBtn.Position = UDim2.new(0.15, 0, 0.35, 0)
startBtn.Text = "Start AutoFarm"
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 15
startBtn.TextColor3 = Color3.fromRGB(255,255,255)
startBtn.BackgroundColor3 = Color3.fromRGB(60,160,60)
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0,8)

local counterLabel = Instance.new("TextLabel", frame)
counterLabel.Size = UDim2.new(1, -20, 0, 26)
counterLabel.Position = UDim2.new(0, 10, 0.7, 0)
counterLabel.Text = "✅ Собрано: 0"
counterLabel.BackgroundTransparency = 1
counterLabel.Font = Enum.Font.GothamBold
counterLabel.TextSize = 15
counterLabel.TextColor3 = Color3.fromRGB(190,250,190)
counterLabel.TextXAlignment = Enum.TextXAlignment.Left

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local farming = false
local collected = 0
local processedNotifiers = {}
local char, hrp

local function updateCharacterRef()
    char = player.Character
    if char then
        hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    else
        hrp = nil
    end
end

updateCharacterRef()
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    updateCharacterRef()
end)

local function findSlapplesRoot()
    local cur = workspace
    for _, name in ipairs(SEARCH_PATH) do
        cur = cur:FindFirstChild(name)
        if not cur then return nil end
    end
    return cur
end

local function extractNumberFromText(text)
    local numstr = string.match(text or "", "%d+")
    return numstr and tonumber(numstr) or nil
end

local function processNotifier(billboard)
    if not billboard or processedNotifiers[billboard] then return end
    local label = billboard:FindFirstChildWhichIsA("TextLabel", true)
    if not label then return end
    local n = extractNumberFromText(label.Text)
    if not n or n <= 0 then return end
    processedNotifiers[billboard] = true
    collected += n
    counterLabel.Text = "✅ Собрано: " .. collected
end

local function findNotifierInSlapple(slapple)
    for _, d in ipairs(slapple:GetDescendants()) do
        if d:IsA("BillboardGui") and d.Name == "SlapNotifier" and not processedNotifiers[d] then
            return d
        end
    end
    return nil
end

local function isCollectable(slapple, glove)
    if not glove or not glove:IsA("BasePart") then return false end
    if glove.Transparency >= 1 then return false end
    if not glove.CanTouch and not glove.CanCollide then return false end
    return true
end

local function attemptTeleportShort(slapple, glove)
    if not hrp or not isCollectable(slapple, glove) then return false end
    local startPos = hrp.CFrame

    pcall(function()
        hrp.CFrame = CFrame.new(glove.Position + Vector3.new(0,0.1,0))
    end)
    task.wait(0.1)

    for i = 1, 5 do
        local notifier = findNotifierInSlapple(slapple)
        if notifier then
            processNotifier(notifier)
        end
        task.wait(0.05)
    end

    pcall(function()
        hrp.CFrame = startPos
    end)
    return true
end

local function autoFarmLoop()
    local root = findSlapplesRoot()
    if not root then return end
    while farming do
        updateCharacterRef()
        if not hrp then task.wait(0.5) continue end
        for _, slapple in ipairs(root:GetChildren()) do
            if not farming then break end
            local glove = slapple:FindFirstChild("Glove") or slapple:FindFirstChildWhichIsA("BasePart")
            if glove and isCollectable(slapple, glove) then
                attemptTeleportShort(slapple, glove)
            end
            task.wait(WAIT_BETWEEN)
        end
    end
end

startBtn.MouseButton1Click:Connect(function()
    farming = not farming
    if farming then
        processedNotifiers = {}
        collected = 0
        counterLabel.Text = "✅ Собрано: 0"
        startBtn.Text = "Stop AutoFarm"
        startBtn.BackgroundColor3 = Color3.fromRGB(200,60,60)
        task.spawn(autoFarmLoop)
    else
        startBtn.Text = "Start AutoFarm"
        startBtn.BackgroundColor3 = Color3.fromRGB(60,160,60)
    end
end)
