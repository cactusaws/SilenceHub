local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local savedPosition = nil
local speedBoostActive = false
local originalWalkSpeed = 16
local originalJumpPower = 50
local antiRagdollActive = false
local espActive = false
local secretEspActive = false
local touchFlingActive = false
local espBoxes = {}
local secretConnections = {}
local friendsList = {}
local friendEspColor = Color3.fromRGB(0, 255, 0)
local enemyEspColor = Color3.fromRGB(255, 0, 0)
local selectedPlayer = nil
local touchFlingConnection = nil
local noclipLoop = nil
local antiRagdollLoop = nil
local espUpdateLoop = nil
local secretEspLoop = nil

local Window = Rayfield:CreateWindow({
    Name = "Silence Hub",
    LoadingTitle = "Silence Hub",
    LoadingSubtitle = "by Silence",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "SilenceHub",
        FileName = "Configuration"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false,
})

local MainTab = Window:CreateTab("Main", 4483362458)

local NoClipToggle = MainTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Flag = "NoClipToggle",
    Callback = function(Value)
        if Value then
            noclipLoop = RunService.Stepped:Connect(function()
                if LocalPlayer.Character then
                    for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        else
            if noclipLoop then
                noclipLoop:Disconnect()
            end
        end
    end,
})

local SpeedBoostToggle = MainTab:CreateToggle({
    Name = "Speed Boost (5x)",
    CurrentValue = false,
    Flag = "SpeedBoostToggle",
    Callback = function(Value)
        speedBoostActive = Value
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            if Value then
                originalWalkSpeed = LocalPlayer.Character.Humanoid.WalkSpeed
                originalJumpPower = LocalPlayer.Character.Humanoid.JumpPower
                LocalPlayer.Character.Humanoid.WalkSpeed = originalWalkSpeed * 5
                LocalPlayer.Character.Humanoid.JumpPower = originalJumpPower * 5
            else
                LocalPlayer.Character.Humanoid.WalkSpeed = originalWalkSpeed
                LocalPlayer.Character.Humanoid.JumpPower = originalJumpPower
            end
        end
    end,
})

local TpUpButton = MainTab:CreateButton({
    Name = "TP Up 100 studs (Smooth)",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local humanoidRootPart = LocalPlayer.Character.HumanoidRootPart
            local targetCFrame = humanoidRootPart.CFrame + Vector3.new(0, 100, 0)
            
            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tween = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = targetCFrame})
            tween:Play()
        end
    end,
})

local TpDownButton = MainTab:CreateButton({
    Name = "TP Down 20 studs (Smooth)",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local humanoidRootPart = LocalPlayer.Character.HumanoidRootPart
            local targetCFrame = humanoidRootPart.CFrame - Vector3.new(0, 20, 0)
            
            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tween = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = targetCFrame})
            tween:Play()
        end
    end,
})

local SavePosButton = MainTab:CreateButton({
    Name = "Save Position",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            savedPosition = LocalPlayer.Character.HumanoidRootPart.CFrame
            Rayfield:Notify({
                Title = "Position Saved",
                Content = "Current position has been saved successfully.",
                Duration = 3,
                Image = 4483362458,
            })
        end
    end,
})

local TpToPosButton = MainTab:CreateButton({
    Name = "TP to Saved Position (Smooth)",
    Callback = function()
        if savedPosition and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local humanoidRootPart = LocalPlayer.Character.HumanoidRootPart
            
            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tween = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = savedPosition})
            tween:Play()
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "No position saved or character not found.",
                Duration = 3,
                Image = 4483362458,
            })
        end
    end,
})

local TpBackButton = MainTab:CreateButton({
    Name = "TP to Position and Back (Smooth)",
    Callback = function()
        if savedPosition and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local humanoidRootPart = LocalPlayer.Character.HumanoidRootPart
            local originalPosition = humanoidRootPart.CFrame
            
            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tweenTo = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = savedPosition})
            tweenTo:Play()
            
            wait(1)
            
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local tweenBack = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = originalPosition})
                tweenBack:Play()
            end
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "No position saved or character not found.",
                Duration = 3,
                Image = 4483362458,
            })
        end
    end,
})

local AntiRagdollToggle = MainTab:CreateToggle({
    Name = "Anti Ragdoll",
    CurrentValue = false,
    Flag = "AntiRagdollToggle",
    Callback = function(Value)
        antiRagdollActive = Value
        if Value and LocalPlayer.Character then
            antiRagdollLoop = RunService.Heartbeat:Connect(function()
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
                    LocalPlayer.Character.HumanoidRootPart.RotVelocity = Vector3.new(0, 0, 0)
                end
            end)
        else
            if antiRagdollLoop then
                antiRagdollLoop:Disconnect()
            end
        end
    end,
})

local TouchFlingToggle = MainTab:CreateToggle({
    Name = "Touch Fling (7813278 km/h)",
    CurrentValue = false,
    Flag = "TouchFlingToggle",
    Callback = function(Value)
        touchFlingActive = Value
        if Value then
            enableTouchFling()
        else
            if touchFlingConnection then
                touchFlingConnection:Disconnect()
            end
        end
    end,
})

function enableTouchFling()
    if touchFlingConnection then
        touchFlingConnection:Disconnect()
    end
    
    touchFlingConnection = RunService.Heartbeat:Connect(function()
        if not touchFlingActive or not LocalPlayer.Character then return end
        
        local character = LocalPlayer.Character
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then return end
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                if targetHRP and (humanoidRootPart.Position - targetHRP.Position).Magnitude < 10 then
                    flingPlayer(player)
                end
            end
        end
    end)
end

function flingPlayer(player)
    if not player.Character then return end
    
    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    spawn(function()
        local flingPower = 7813278 * 277.78
        local rotationSpeed = 100
        
        for i = 1, 30 do
            if not touchFlingActive then break end
            
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local myRoot = LocalPlayer.Character.HumanoidRootPart
                
                myRoot.CFrame = myRoot.CFrame * CFrame.Angles(0, math.rad(rotationSpeed), 0)
                
                humanoidRootPart.Velocity = Vector3.new(0, flingPower, 0)
                humanoidRootPart.RotVelocity = Vector3.new(flingPower/10, flingPower/10, flingPower/10)
            end
            
            wait(0.03)
        end
    end)
end

local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local EspToggle = VisualsTab:CreateToggle({
    Name = "ESP",
    CurrentValue = false,
    Flag = "EspToggle",
    Callback = function(Value)
        espActive = Value
        if Value then
            createEsp()
        else
            removeEsp()
        end
    end,
})

local FriendsSection = VisualsTab:CreateSection("Friends List")

local function updatePlayerDropdown()
    local playerNames = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerNames, player.Name)
        end
    end
    return playerNames
end

local playerDropdown = VisualsTab:CreateDropdown({
    Name = "Select Player",
    Options = updatePlayerDropdown(),
    CurrentOption = "",
    Flag = "PlayerDropdown",
    Callback = function(Option)
        selectedPlayer = Option
    end,
})

local AddFriendButton = VisualsTab:CreateButton({
    Name = "Add to Friends",
    Callback = function()
        if selectedPlayer then
            local player = Players:FindFirstChild(selectedPlayer)
            if player then
                local alreadyFriend = false
                for _, friend in ipairs(friendsList) do
                    if friend == player then
                        alreadyFriend = true
                        break
                    end
                end
                
                if not alreadyFriend then
                    table.insert(friendsList, player)
                    Rayfield:Notify({
                        Title = "Friend Added",
                        Content = selectedPlayer .. " has been added to your friends list.",
                        Duration = 3,
                        Image = 4483362458,
                    })
                    
                    if espActive then
                        removeEsp()
                        createEsp()
                    end
                end
            end
        end
    end,
})

local RemoveFriendButton = VisualsTab:CreateButton({
    Name = "Remove from Friends",
    Callback = function()
        if selectedPlayer then
            for i, player in ipairs(friendsList) do
                if player.Name == selectedPlayer then
                    table.remove(friendsList, i)
                    Rayfield:Notify({
                        Title = "Friend Removed",
                        Content = selectedPlayer .. " has been removed from your friends list.",
                        Duration = 3,
                        Image = 4483362458,
                    })
                    
                    if espActive then
                        removeEsp()
                        createEsp()
                    end
                    break
                end
            end
        end
    end,
})

Players.PlayerAdded:Connect(function()
    playerDropdown:Refresh(updatePlayerDropdown(), true)
end)

Players.PlayerRemoving:Connect(function()
    playerDropdown:Refresh(updatePlayerDropdown(), true)
end)

local SecretEspToggle = VisualsTab:CreateToggle({
    Name = "Gold Text ESP",
    CurrentValue = false,
    Flag = "SecretEspToggle",
    Callback = function(Value)
        secretEspActive = Value
        if Value then
            createGoldTextESP()
        else
            removeGoldTextESP()
        end
    end,
})

function createGoldTextESP()
    secretEspLoop = RunService.Heartbeat:Connect(function()
        if not secretEspActive then return end
        
        for _, connection in pairs(secretConnections) do
            if connection then
                connection:Disconnect()
            end
        end
        secretConnections = {}
        
        for _, obj in pairs(Workspace:GetDescendants()) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and obj.Text then
                local text = string.lower(obj.Text)
                if string.find(text, "gold") or string.find(text, "karkerkar") or string.find(text, "kurkur") or string.find(text, "275k") or string.find(text, "100m") then
                    local line = Drawing.new("Line")
                    line.Thickness = 3
                    line.Color = Color3.fromRGB(255, 215, 0)
                    
                    local textDisplay = Drawing.new("Text")
                    textDisplay.Text = "GOLD TEXT: " .. obj.Text
                    textDisplay.Size = 20
                    textDisplay.Color = Color3.fromRGB(255, 215, 0)
                    textDisplay.Outline = true
                    textDisplay.OutlineColor = Color3.fromRGB(0, 0, 0)
                    textDisplay.Visible = true
                    
                    local connection
                    connection = RunService.Heartbeat:Connect(function()
                        if not secretEspActive then
                            line:Remove()
                            textDisplay:Remove()
                            connection:Disconnect()
                            return
                        end
                        
                        local position = obj.AbsolutePosition or obj.Position
                        local screenPos, visible = Workspace.CurrentCamera:WorldToViewportPoint(position)
                        
                        if visible then
                            line.Visible = true
                            line.From = Vector2.new(Mouse.X, Mouse.Y)
                            line.To = Vector2.new(screenPos.X, screenPos.Y)
                            
                            textDisplay.Visible = true
                            textDisplay.Position = Vector2.new(screenPos.X, screenPos.Y - 30)
                        else
                            line.Visible = false
                            textDisplay.Visible = false
                        end
                    end)
                    
                    table.insert(secretConnections, connection)
                end
            end
        end
    end)
end

function removeGoldTextESP()
    if secretEspLoop then
        secretEspLoop:Disconnect()
    end
    
    for _, connection in pairs(secretConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    secretConnections = {}
end

function createEsp()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            createEspForPlayer(player)
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        if espActive then
            task.wait(1)
            createEspForPlayer(player)
        end
    end)
    
    espUpdateLoop = RunService.Heartbeat:Connect(function()
        if not espActive then return end
        
        for player, espData in pairs(espBoxes) do
            if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and
               espData.box and espData.nameTag and espData.nameTag:FindFirstChild("NameLabel") and
               espData.nameTag:FindFirstChild("DistanceLabel") then
               
                if espData.box.Adornee ~= player.Character.HumanoidRootPart then
                    espData.box.Adornee = player.Character.HumanoidRootPart
                end
                
                if espData.nameTag.Adornee ~= player.Character.Head then
                    espData.nameTag.Adornee = player.Character.Head
                end
                
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head") then
                    local distance = (player.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
                    espData.nameTag.DistanceLabel.Text = tostring(math.floor(distance)) .. " studs"
                end
                
                local isFriend = false
                for _, friend in ipairs(friendsList) do
                    if friend == player then
                        isFriend = true
                        break
                    end
                end
                
                if isFriend then
                    espData.box.Color3 = friendEspColor
                    espData.nameTag.NameLabel.TextColor3 = friendEspColor
                else
                    espData.box.Color3 = enemyEspColor
                    espData.nameTag.NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            end
        end
    end)
end

function createEspForPlayer(player)
    if not player.Character then
        player.CharacterAdded:Wait()
    end
    
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") or not character:FindFirstChild("Head") then
        return
    end
    
    if espBoxes[player] then
        if espBoxes[player].box then
            espBoxes[player].box:Destroy()
        end
        if espBoxes[player].nameTag then
            espBoxes[player].nameTag:Destroy()
        end
    end
    
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "ESPBox"
    box.Adornee = character.HumanoidRootPart
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Size = Vector3.new(4, 6, 4)
    box.Transparency = 0.5
    
    local isFriend = false
    for _, friend in ipairs(friendsList) do
        if friend == player then
            isFriend = true
            break
        end
    end
    
    if isFriend then
        box.Color3 = friendEspColor
    else
        box.Color3 = enemyEspColor
    end
    
    box.Parent = character.HumanoidRootPart
    
    local nameTag = Instance.new("BillboardGui")
    nameTag.Name = "ESPName"
    nameTag.Adornee = character.Head
    nameTag.Size = UDim2.new(0, 200, 0, 50)
    nameTag.StudsOffset = Vector3.new(0, 3.5, 0)
    nameTag.AlwaysOnTop = true
    nameTag.Parent = character.Head
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.Parent = nameTag
    
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Name = "DistanceLabel"
    distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distanceLabel.TextScaled = true
    distanceLabel.Font = Enum.Font.SourceSans
    distanceLabel.Parent = nameTag
    
    if isFriend then
        nameLabel.TextColor3 = friendEspColor
    else
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    
    espBoxes[player] = {box = box, nameTag = nameTag}
end

function removeEsp()
    if espUpdateLoop then
        espUpdateLoop:Disconnect()
    end
    
    for player, espParts in pairs(espBoxes) do
        if espParts.box then
            espParts.box:Destroy()
        end
        if espParts.nameTag then
            espParts.nameTag:Destroy()
        end
    end
    espBoxes = {}
end

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(1)
    if speedBoostActive and character:FindFirstChild("Humanoid") then
        character.Humanoid.WalkSpeed = originalWalkSpeed * 5
        character.Humanoid.JumpPower = originalJumpPower * 5
    end
end)

local SettingsTab = Window:CreateTab("Settings", 4483362458)

SettingsTab:CreateSection("Credits")

SettingsTab:CreateLabel("Silence Hub v1.0")
SettingsTab:CreateLabel("Made by Silence")

SettingsTab:CreateButton({
    Name = "Destroy UI",
    Callback = function()
        Rayfield:Destroy()
    end,
})

Rayfield:LoadConfiguration()
