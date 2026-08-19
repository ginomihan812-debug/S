local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/ginomihan812-debug/S/refs/heads/main/main.lua"))()

WindUI:SetTheme("Red")

local Window = WindUI:CreateWindow({
    Title = "Don't look back",
    Icon = "skull",
    Author = "YL",
    Folder = "Folder",
    Size = UDim2.fromOffset(640, 540),
    Theme = "Dark",
    Acrylic = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.7,
    Background = "https://raw.githubusercontent.com/ginomihan812-debug/S/main/1786999557304.jpeg",
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function()
            WindUI:Notify({
                Title = "资料",
                Content = "感谢游玩",
                Duration = 2
            })
        end
    }
})

Window:Tag({
    Title = "Don't look back",
    Color = Color3.fromHex("#30ff6a")
})

Window:Tag({
    Title = "By YL",
    Color = Color3.fromHex("#315dff")
})

Window:CreateTopbarButton("theme-switcher", "moon", function()
    WindUI:SetTheme(WindUI:GetCurrentTheme() == "Red" and "Dark")
    WindUI:Notify({
        Title = "主题已更改",
        Content = "当前主题: " .. WindUI:GetCurrentTheme(),
        Duration = 2
    })
end, 990)

local MainSection = Window:Section({ Title = "Main", Opened = true })
local ESPTab = MainSection:Tab({ Title = "ESP", Icon = "eye", Desc = "透视功能" })
local MainTab = MainSection:Tab({ Title = "主要", Icon = "home", Desc = "主要功能" })

MainTab:Button({
    Title = "自动修复电箱",
    Callback = function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local Players = game:GetService("Players")
        local Workspace = game:GetService("Workspace")
        local LocalPlayer = Players.LocalPlayer
        local StarterGui = game:GetService("StarterGui")

        local fhRemotes = ReplicatedStorage:FindFirstChild("FH_Remotes")
        if not fhRemotes then
            print("未找到 FH_Remotes")
            return
        end

        local powerRepairStart = fhRemotes:FindFirstChild("PowerRepairStart")
        local powerRepairProgress = fhRemotes:FindFirstChild("PowerRepairProgress")
        local powerRepairEnd = fhRemotes:FindFirstChild("PowerRepairEnd")
        local powerRepairCancel = fhRemotes:FindFirstChild("PowerRepairCancel")
        local powerRepairResult = fhRemotes:FindFirstChild("PowerRepairSkillResult")
        local powerOutageState = fhRemotes:FindFirstChild("PowerOutageState")

        if not powerRepairStart or not powerRepairProgress or not powerRepairEnd or not powerRepairCancel or not powerRepairResult then
            print("缺少 PowerRepair 事件")
            return
        end

        local target = Workspace:FindFirstChild("CurrentMap")
        if target then target = target:FindFirstChild("RedwoodForest") end
        if target then target = target:FindFirstChild("PowerStation") end
        if target then target = target:FindFirstChild("PowerRoom") end
        if target then target = target:FindFirstChild("Powerbox") end

        if not target then
            print("未找到 Powerbox")
            return
        end

        local lever = target:FindFirstChild("lever")
        if not lever then
            print("未找到 lever")
            return
        end

        local prompt = lever:FindFirstChildWhichIsA("ProximityPrompt")
        if not prompt then
            print("未找到 ProximityPrompt")
            return
        end

        local autoRepairEnabled = false
        local repairLoop = nil
        local needRepair = false
        local originalCFrame = nil

        local function sendNotification(title, text)
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = title or "提示",
                    Text = text or "",
                    Duration = 4
                })
            end)
        end

        local function getHrp()
            local char = LocalPlayer.Character
            if not char then return nil end
            return char:FindFirstChild("HumanoidRootPart")
        end

        local function performRepair()
            local hrp = getHrp()
            if not hrp then return false end

            originalCFrame = hrp.CFrame
            print("记录原位置")

            hrp.CFrame = lever.CFrame * CFrame.new(0, 0, 2)
            task.wait(0.5)

            fireproximityprompt(prompt)
            task.wait(0.3)

            pcall(function()
                local VirtualInputManager = Instance.new("VirtualInputManager")
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.2)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
            task.wait(0.3)

            powerRepairStart:FireServer()
            print("修复已开始")
            sendNotification("修复开始", "正在修复 Powerbox...")

            local progress = 0
            while progress < 1 do
                progress = progress + 0.05
                powerRepairProgress:FireServer(progress)
                task.wait(0.1)
            end

            powerRepairEnd:FireServer()
            task.wait(0.3)

            powerRepairResult:FireServer(153, 0.34362274262568)
            print("修复已完成")
            needRepair = false
            sendNotification("修复完成", "Powerbox 已修复！")

            if originalCFrame then
                hrp.CFrame = originalCFrame
                print("已传送回原位置")
                originalCFrame = nil
            end

            return true
        end

        local function autoRepairLoop()
            while autoRepairEnabled do
                if needRepair then
                    print("检测到需要修复，开始修复...")
                    sendNotification("⚠️ 需要修复", "检测到 Powerbox 需要修复")
                    local success, err = pcall(performRepair)
                    if not success then
                        print("修复失败: " .. tostring(err))
                        sendNotification("修复失败", "请检查网络或重试")
                        local hrp = getHrp()
                        if hrp and originalCFrame then
                            hrp.CFrame = originalCFrame
                            originalCFrame = nil
                        end
                    end
                else
                    print("无需修复，等待中...")
                end
                task.wait(3)
            end
        end

        if powerOutageState then
            powerOutageState.OnClientEvent:Connect(function(data)
                if data == true then
                    needRepair = true
                    print("🔴 POWER BOX 需要修复！")
                    sendNotification("⚠️ 需要修复", "Powerbox 需要修复")
                else
                    needRepair = false
                    print("🟢 POWER BOX 已修复")
                end
            end)
        end

        local CoreGui = game:GetService("CoreGui")
        local gui = Instance.new("ScreenGui", CoreGui)
        gui.Name = "AutoRepair"

        local btn = Instance.new("TextButton", gui)
        btn.Size = UDim2.new(0, 180, 0, 45)
        btn.Position = UDim2.new(0.5, -90, 0.85, 0)
        btn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = "自动修复: 关"
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 16
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

        local statusLabel = Instance.new("TextLabel", gui)
        statusLabel.Size = UDim2.new(0, 180, 0, 20)
        statusLabel.Position = UDim2.new(0.5, -90, 0.8, 0)
        statusLabel.Text = "状态: 等待检测"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        statusLabel.BackgroundTransparency = 1
        statusLabel.Font = Enum.Font.Gotham
        statusLabel.TextSize = 12

        btn.MouseButton1Click:Connect(function()
            autoRepairEnabled = not autoRepairEnabled
            btn.Text = autoRepairEnabled and "自动修复: 开" or "自动修复: 关"
            btn.BackgroundColor3 = autoRepairEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 50, 50)

            if autoRepairEnabled then
                if repairLoop then task.cancel(repairLoop) end
                repairLoop = task.spawn(autoRepairLoop)
                statusLabel.Text = "状态: 运行中"
                print("自动修复已开启")
                sendNotification("自动修复", "已开启，等待检测修复需求")
            else
                if repairLoop then task.cancel(repairLoop); repairLoop = nil end
                powerRepairCancel:FireServer()
                statusLabel.Text = "状态: 已关闭"
                print("自动修复已关闭")
                sendNotification("自动修复", "已关闭")
            end
        end)

        print("自动修复脚本已加载（修复后传送回原位）")
        sendNotification("自动修复电箱", "脚本已加载！")
    end
})

MainTab:Button({
    Title = "自动挣脱",
    Callback = function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local Players = game:GetService("Players")
        local Workspace = game:GetService("Workspace")
        local LocalPlayer = Players.LocalPlayer
        local StarterGui = game:GetService("StarterGui")

        local fhRemotes = ReplicatedStorage:FindFirstChild("FH_Remotes")
        if not fhRemotes then
            print("未找到 FH_Remotes")
            return
        end

        local hidebehindSkillCheckStart = fhRemotes:FindFirstChild("HidebehindSkillCheckStart")
        local hidebehindSkillCheckEnd = fhRemotes:FindFirstChild("HidebehindSkillCheckEnd")
        local hidebehindSkillCheckResult = fhRemotes:FindFirstChild("HidebehindSkillCheckResult")
        local hidebehindStareStart = fhRemotes:FindFirstChild("HidebehindStareStart")
        local hidebehindStareClear = fhRemotes:FindFirstChild("HidebehindStareClear")
        local powerOutageState = fhRemotes:FindFirstChild("PowerOutageState")

        if not hidebehindSkillCheckResult then
            print("未找到 HidebehindSkillCheckResult")
            return
        end

        local autoStruggleEnabled = false
        local isStruggling = false
        local struggleTriggered = false

        local function sendNotification(title, text)
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = title or "提示",
                    Text = text or "",
                    Duration = 3
                })
            end)
        end

        local function performStruggle()
            if isStruggling then return end
            isStruggling = true
            struggleTriggered = false

            print("触发挣脱 Hidebehind...")
            sendNotification("挣脱开始", "正在挣脱 Hidebehind")

            if hidebehindStareStart then
                hidebehindStareStart:FireServer()
                task.wait(0.2)
            end

            if hidebehindSkillCheckStart then
                hidebehindSkillCheckStart:FireServer()
                task.wait(0.3)
            end

            local progress = 0
            while progress < 1 do
                progress = progress + 0.05
                if hidebehindSkillCheckResult then
                    hidebehindSkillCheckResult:FireServer(progress, math.random())
                end
                task.wait(0.1)
            end

            if hidebehindSkillCheckEnd then
                hidebehindSkillCheckEnd:FireServer()
                task.wait(0.2)
            end

            if hidebehindStareClear then
                hidebehindStareClear:FireServer()
            end

            print("挣脱完成！")
            sendNotification("挣脱完成", "已成功挣脱 Hidebehind")
            isStruggling = false
        end

        if hidebehindSkillCheckStart then
            hidebehindSkillCheckStart.OnClientEvent:Connect(function()
                if autoStruggleEnabled and not isStruggling then
                    struggleTriggered = true
                    print("检测到 Hidebehind 触发，开始挣脱...")
                    sendNotification("检测到 Hidebehind", "开始自动挣脱")
                    performStruggle()
                end
            end)
        end

        if hidebehindStareStart then
            hidebehindStareStart.OnClientEvent:Connect(function()
                if autoStruggleEnabled and not isStruggling then
                    struggleTriggered = true
                    print("检测到 Hidebehind Stare 触发，开始挣脱...")
                    sendNotification("检测到 Hidebehind", "开始自动挣脱")
                    performStruggle()
                end
            end)
        end

        local CoreGui = game:GetService("CoreGui")
        local gui = Instance.new("ScreenGui", CoreGui)
        gui.Name = "AutoStruggle"

        local btn = Instance.new("TextButton", gui)
        btn.Size = UDim2.new(0, 180, 0, 45)
        btn.Position = UDim2.new(0.5, -90, 0.85, 0)
        btn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = "自动挣脱: 关"
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 16
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

        local statusLabel = Instance.new("TextLabel", gui)
        statusLabel.Size = UDim2.new(0, 180, 0, 20)
        statusLabel.Position = UDim2.new(0.5, -90, 0.8, 0)
        statusLabel.Text = "状态: 已关闭"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        statusLabel.BackgroundTransparency = 1
        statusLabel.Font = Enum.Font.Gotham
        statusLabel.TextSize = 12

        btn.MouseButton1Click:Connect(function()
            autoStruggleEnabled = not autoStruggleEnabled
            btn.Text = autoStruggleEnabled and "自动挣脱: 开" or "自动挣脱: 关"
            btn.BackgroundColor3 = autoStruggleEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 50, 50)

            if autoStruggleEnabled then
                statusLabel.Text = "状态: 监听中"
                print("自动挣脱已开启（监听触发）")
                sendNotification("自动挣脱", "已开启，检测到 Hidebehind 时自动挣脱")
            else
                isStruggling = false
                struggleTriggered = false
                statusLabel.Text = "状态: 已关闭"
                print("自动挣脱已关闭")
                sendNotification("自动挣脱", "已关闭")
            end
        end)

        print("自动挣脱脚本已加载（监听触发时执行挣脱）")
    end
})

MainTab:Button({
    Title = "自动互动物品",
    Callback = function()
        local Workspace = game:GetService("Workspace")
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LocalPlayer = Players.LocalPlayer
        local StarterGui = game:GetService("StarterGui")

        local TeleportSystem = {
            interactables = {},
            currentTarget = nil,
            isTeleporting = false,
            autoInteract = true,
            teleportDistance = 3,
            isEnabled = false,
            autoLoopRunning = false,
            interactedItems = {},
            blacklist = {
                "Clicker",
                "Drawer_Side",
                "Drawer_middle",
                "lever",
                "door",
                "Base"
            }
        }

        function TeleportSystem:sendNotification(title, text)
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = title or "提示",
                    Text = text or "",
                    Duration = 3
                })
            end)
        end

        function TeleportSystem:isPlayer(model)
            if not model or not model:IsA("Model") then return false end
            if Players:GetPlayerFromCharacter(model) then return true end
            if model == LocalPlayer.Character then return true end
            return false
        end

        function TeleportSystem:isBlacklisted(obj)
            if not obj then return false end
            for _, name in pairs(self.blacklist) do
                if obj.Name == name then return true end
                if obj.Parent and obj.Parent.Name == name then return true end
            end
            return false
        end

        function TeleportSystem:hasInteractable(obj)
            if not obj then return false end
            for _, child in pairs(obj:GetDescendants()) do
                if child:IsA("ClickDetector") then return true end
                if child:IsA("ProximityPrompt") then return true end
                if child:IsA("TouchInterest") then return true end
            end
            return false
        end

        function TeleportSystem:scanInteractables()
            self.interactables = {}
            local currentMap = Workspace:FindFirstChild("CurrentMap")
            if not currentMap then return 0 end
            
            for _, obj in pairs(currentMap:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Part") or obj:IsA("MeshPart") then
                    if obj.Parent and not self:isPlayer(obj.Parent) then
                        if not self:isBlacklisted(obj) and self:hasInteractable(obj) then
                            if not self.interactedItems[obj] then
                                table.insert(self.interactables, obj)
                            end
                        end
                    end
                end
            end
            return #self.interactables
        end

        function TeleportSystem:findNearestInteractable()
            local character = LocalPlayer.Character
            if not character then return nil, math.huge end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return nil, math.huge end
            
            local nearest = nil
            local nearestDist = math.huge
            
            for _, obj in pairs(self.interactables) do
                if obj and obj.Parent then
                    local pos = obj.Position
                    if pos then
                        local dist = (hrp.Position - pos).Magnitude
                        if dist < nearestDist then
                            nearestDist = dist
                            nearest = obj
                        end
                    end
                end
            end
            
            return nearest, nearestDist
        end

        function TeleportSystem:teleportToInteractable(obj)
            if not obj or not obj.Parent then return false end
            if self.isTeleporting then return false end
            
            local character = LocalPlayer.Character
            if not character then return false end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return false end
            
            local pos = obj.Position
            if not pos then return false end
            
            self.isTeleporting = true
            self.currentTarget = obj
            
            local cframe = CFrame.new(pos + Vector3.new(0, 2, 3))
            hrp.CFrame = cframe
            
            task.wait(0.3)
            self.isTeleporting = false
            
            self:interactWith(obj)
            
            self.interactedItems[obj] = true
            self.currentTarget = nil
            
            return true
        end

        function TeleportSystem:interactWith(obj)
            if not obj or not obj.Parent then return end
            
            local character = LocalPlayer.Character
            if not character then return end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            for _, child in pairs(obj:GetDescendants()) do
                if child:IsA("ProximityPrompt") then
                    fireproximityprompt(child)
                    print("[自动互动] 触发了: " .. obj.Name)
                    self:sendNotification("自动互动", "触发了: " .. obj.Name)
                    return
                end
                if child:IsA("ClickDetector") then
                    fireclickdetector(child)
                    print("[自动互动] 点击了: " .. obj.Name)
                    self:sendNotification("自动互动", "点击了: " .. obj.Name)
                    return
                end
                if child:IsA("TouchInterest") then
                    local touchPart = child.Parent
                    if touchPart and touchPart:IsA("BasePart") then
                        local touchPos = touchPart.Position
                        if touchPos then
                            hrp.CFrame = CFrame.new(touchPos + Vector3.new(0, 2, 1))
                            task.wait(0.1)
                            print("[自动互动] 触摸了: " .. obj.Name)
                            self:sendNotification("自动互动", "触摸了: " .. obj.Name)
                        end
                    end
                    return
                end
            end
        end

        function TeleportSystem:autoInteractLoop()
            while self.autoLoopRunning do
                if self.isEnabled then
                    local nearest, dist = self:findNearestInteractable()
                    
                    if nearest then
                        self:teleportToInteractable(nearest)
                        task.wait(0.5)
                        
                        for i, obj in pairs(self.interactables) do
                            if obj == nearest then
                                table.remove(self.interactables, i)
                                break
                            end
                        end
                    else
                        print("[自动互动] 所有物品已互动，重新扫描...")
                        self:sendNotification("自动互动", "所有物品已互动，重新扫描中...")
                        self.interactedItems = {}
                        local count = self:scanInteractables()
                        print("[自动互动] 重新扫描完成，找到 " .. count .. " 个物品")
                        
                        if count == 0 then
                            print("[自动互动] 没有找到新物品")
                            self:sendNotification("自动互动", "没有找到新物品")
                        end
                    end
                end
                task.wait(0.5)
            end
        end

        function TeleportSystem:start()
            if self.autoLoopRunning then return end
            self.isEnabled = true
            self.autoLoopRunning = true
            self.interactedItems = {}
            self:scanInteractables()
            task.spawn(function()
                self:autoInteractLoop()
            end)
            print("[自动互动] 已启动")
            self:sendNotification("自动互动", "已启动，自动传送到所有物品并互动")
        end

        function TeleportSystem:stop()
            self.autoLoopRunning = false
            self.isEnabled = false
            print("[自动互动] 已停止")
            self:sendNotification("自动互动", "已停止")
        end

        function TeleportSystem:toggle()
            if self.autoLoopRunning then
                self:stop()
            else
                self:start()
            end
            return self.autoLoopRunning
        end

        local ts = TeleportSystem

        ts:scanInteractables()

        local CoreGui = game:GetService("CoreGui")
        local gui = Instance.new("ScreenGui", CoreGui)
        gui.Name = "AutoInteract"

        local btn = Instance.new("TextButton", gui)
        btn.Size = UDim2.new(0, 180, 0, 45)
        btn.Position = UDim2.new(0.5, -90, 0.85, 0)
        btn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = "自动互动: 关"
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 16
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

        local statusLabel = Instance.new("TextLabel", gui)
        statusLabel.Size = UDim2.new(0, 180, 0, 20)
        statusLabel.Position = UDim2.new(0.5, -90, 0.8, 0)
        statusLabel.Text = "状态: 已关闭"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        statusLabel.BackgroundTransparency = 1
        statusLabel.Font = Enum.Font.Gotham
        statusLabel.TextSize = 12

        btn.MouseButton1Click:Connect(function()
            local isOn = ts:toggle()
            btn.Text = isOn and "自动互动: 开" or "自动互动: 关"
            btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 50, 50)
            
            if isOn then
                statusLabel.Text = "状态: 运行中"
                print("自动互动已开启")
                ts:sendNotification("自动互动", "已开启，自动传送到所有物品并互动")
            else
                statusLabel.Text = "状态: 已关闭"
                print("自动互动已关闭")
                ts:sendNotification("自动互动", "已关闭")
            end
        end)

        print("[自动互动] 已加载")
        print("自动互动物品已开启，逐个传送到所有物品")
        ts:sendNotification("自动互动物品", "脚本已加载，点击按钮开启")
    end
})

MainTab:Button({
    Title = "第三人称",
    Callback = function()
        local player = game:GetService("Players").LocalPlayer
        local camera = workspace.CurrentCamera
        local RunService = game:GetService("RunService")

        player.CameraMaxZoomDistance = 9e9
        player.CameraMinZoomDistance = 0.5

        player.CameraMode = Enum.CameraMode.Classic

        RunService.RenderStepped:Connect(function()
            if player.CameraMode ~= Enum.CameraMode.Classic then
                player.CameraMode = Enum.CameraMode.Classic
            end
            if player.CameraMaxZoomDistance ~= 9e9 then
                player.CameraMaxZoomDistance = 9e9
            end
            if player.CameraMinZoomDistance ~= 0.5 then
                player.CameraMinZoomDistance = 0.5
            end
        end)

        print("✅ 自由第三人称已开启（想拉多近拉多近，想拉多远拉多远）")
    end
})

MainTab:Button({
    Title = "无限奔跑",
    Callback = function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local RunService = game:GetService("RunService")
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer

        local sprintRequest = ReplicatedStorage:FindFirstChild("FH_Remotes")
        if sprintRequest then
            sprintRequest = sprintRequest:FindFirstChild("SprintRequest")
        end

        if not sprintRequest then
            print("未找到 SprintRequest")
            return
        end

        local staminaSync = ReplicatedStorage:FindFirstChild("FH_Remotes")
        if staminaSync then
            staminaSync = staminaSync:FindFirstChild("StaminaSync")
        end

        local infiniteStamina = false

        sprintRequest.OnClientEvent:Connect(function(value)
            if value == true then
                infiniteStamina = true
                print("检测到奔跑，开启无限体力")
            end
        end)

        local oldFire = sprintRequest.FireServer
        sprintRequest.FireServer = function(self, ...)
            local args = {...}
            if args[1] == true then
                infiniteStamina = true
                print("检测到奔跑请求，开启无限体力")
            end
            return oldFire(self, ...)
        end

        local function keepSprint()
            if infiniteStamina then
                sprintRequest:FireServer(true)
                if staminaSync then
                    staminaSync:FireServer(100)
                end
            end
        end

        RunService.Heartbeat:Connect(keepSprint)

        print("已监听奔跑事件，一旦奔跑自动开启无限体力")
    end
})

ESPTab:Paragraph({
    Title = "🎯 ESP透视",
    Desc = "玩家/实体/废料透视",
    Image = "eye",
    ImageSize = 20
})

ESPTab:Divider()

ESPTab:Button({
    Title = "透视玩家",
    Callback = function()
        local Players = game:GetService("Players")
        local Workspace = game:GetService("Workspace")
        local RunService = game:GetService("RunService")
        local LocalPlayer = Players.LocalPlayer

        local hList = {}
        local dLabels = {}

        local function addLabel(player)
            if dLabels[player] then return end
            local char = player.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
            if not root then return end

            local bill = Instance.new("BillboardGui")
            bill.Adornee = root
            bill.Size = UDim2.new(0, 150, 0, 40)
            bill.StudsOffset = Vector3.new(0, 2.5, 0)
            bill.AlwaysOnTop = true
            bill.MaxDistance = math.huge
            bill.Parent = root

            local nameLabel = Instance.new("TextLabel", bill)
            nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
            nameLabel.Position = UDim2.new(0, 0, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = player.DisplayName or player.Name
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            nameLabel.TextSize = 11
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextStrokeTransparency = 0.3
            nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            local distLabel = Instance.new("TextLabel", bill)
            distLabel.Size = UDim2.new(1, 0, 0.4, 0)
            distLabel.Position = UDim2.new(0, 0, 0.6, 0)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = "0m"
            distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            distLabel.TextSize = 9
            distLabel.Font = Enum.Font.Gotham
            distLabel.TextStrokeTransparency = 0.3
            distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            dLabels[player] = {name = nameLabel, dist = distLabel, root = root}
        end

        local function removeLabel(player)
            if dLabels[player] then
                local bill = dLabels[player].name.Parent
                if bill then bill:Destroy() end
                dLabels[player] = nil
            end
        end

        local function addHighlight(player)
            if hList[player] then return end
            if player == LocalPlayer then return end

            local char = player.Character
            if not char then return end

            local humanoid = char:FindFirstChildWhichIsA("Humanoid")
            if not humanoid then return end
            if humanoid.Health <= 0 then return end

            local hl = Instance.new("Highlight")
            hl.Adornee = char
            hl.FillColor = Color3.fromRGB(255, 0, 0)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.Parent = char
            hList[player] = hl

            addLabel(player)
        end

        local function removeHighlight(player)
            if hList[player] then
                hList[player]:Destroy()
                hList[player] = nil
            end
            removeLabel(player)
        end

        local function clearAll()
            for player, _ in pairs(hList) do
                removeHighlight(player)
            end
            for player, _ in pairs(dLabels) do
                removeLabel(player)
            end
        end

        local function scanPlayers()
            clearAll()
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    addHighlight(player)
                end
            end
        end

        local function updateDistances()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            for player, labels in pairs(dLabels) do
                if labels and labels.dist and labels.dist.Parent then
                    local root = labels.root
                    if root and root.Parent then
                        local pos = root.Position
                        if pos then
                            local dist = (hrp.Position - pos).Magnitude
                            labels.dist.Text = string.format("%.1fm", dist)
                        end
                    end
                end
            end
        end

        Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                task.wait(0.3)
                if player ~= LocalPlayer then
                    addHighlight(player)
                end
            end)
        end)

        Players.PlayerRemoving:Connect(function(player)
            removeHighlight(player)
        end)

        RunService.Heartbeat:Connect(updateDistances)

        scanPlayers()

        print("玩家透视已加载（跟 Entities 一样黄色名字+红色高亮）")
    end
})

ESPTab:Button({
    Title = "透视怪物",
    Callback = function()
        local Workspace = game:GetService("Workspace")
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LocalPlayer = Players.LocalPlayer

        local hList = {}
        local dLabels = {}
        local entities = Workspace:FindFirstChild("Entities")

        if not entities then
            print("未找到 Entities 文件夹")
            return
        end

        local function isPlayer(model)
            if not model or not model:IsA("Model") then return false end
            if Players:GetPlayerFromCharacter(model) then return true end
            if model == LocalPlayer.Character then return true end
            return false
        end

        local function addLabel(model)
            if dLabels[model] then return end
            local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
            if not root then return end

            local bill = Instance.new("BillboardGui")
            bill.Adornee = root
            bill.Size = UDim2.new(0, 150, 0, 40)
            bill.StudsOffset = Vector3.new(0, 2.5, 0)
            bill.AlwaysOnTop = true
            bill.MaxDistance = math.huge
            bill.Parent = root

            local nameLabel = Instance.new("TextLabel", bill)
            nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
            nameLabel.Position = UDim2.new(0, 0, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = model.Name
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            nameLabel.TextSize = 11
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextStrokeTransparency = 0.3
            nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            local distLabel = Instance.new("TextLabel", bill)
            distLabel.Size = UDim2.new(1, 0, 0.4, 0)
            distLabel.Position = UDim2.new(0, 0, 0.6, 0)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = "0m"
            distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            distLabel.TextSize = 9
            distLabel.Font = Enum.Font.Gotham
            distLabel.TextStrokeTransparency = 0.3
            distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            dLabels[model] = {name = nameLabel, dist = distLabel, root = root}
        end

        local function removeLabel(model)
            if dLabels[model] then
                local bill = dLabels[model].name.Parent
                if bill then bill:Destroy() end
                dLabels[model] = nil
            end
        end

        local function addHighlight(model)
            if hList[model] then return end
            if not model or not model:IsA("Model") then return end
            if isPlayer(model) then return end

            local humanoid = model:FindFirstChildWhichIsA("Humanoid")
            if not humanoid then return end
            if humanoid.Health <= 0 then return end

            local hl = Instance.new("Highlight")
            hl.Adornee = model
            hl.FillColor = Color3.fromRGB(255, 0, 0)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.Parent = model
            hList[model] = hl

            addLabel(model)
        end

        local function removeHighlight(model)
            if hList[model] then
                hList[model]:Destroy()
                hList[model] = nil
            end
            removeLabel(model)
        end

        local function clearAll()
            for model, _ in pairs(hList) do
                removeHighlight(model)
            end
            for model, _ in pairs(dLabels) do
                removeLabel(model)
            end
        end

        local function scanEntities()
            clearAll()

            local count = 0
            for _, model in pairs(entities:GetChildren()) do
                if model:IsA("Model") and not isPlayer(model) then
                    addHighlight(model)
                    count = count + 1
                end
            end
            print("已标记 " .. count .. " 个 Entities NPC")
        end

        local function updateDistances()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            for model, labels in pairs(dLabels) do
                if labels and labels.dist and labels.dist.Parent then
                    local root = labels.root
                    if root and root.Parent then
                        local pos = root.Position
                        if pos then
                            local dist = (hrp.Position - pos).Magnitude
                            labels.dist.Text = string.format("%.1fm", dist)
                        end
                    end
                end
            end
        end

        entities.ChildAdded:Connect(function(model)
            task.wait(0.3)
            if model:IsA("Model") and not isPlayer(model) then
                addHighlight(model)
                print("新增 Entities: " .. model.Name)
            end
        end)

        RunService.Heartbeat:Connect(updateDistances)

        scanEntities()

        print("Entities NPC 高亮透视已加载（名字+距离）")
    end
})

ESPTab:Button({
    Title = "透视物品",
    Callback = function()
        local Workspace = game:GetService("Workspace")
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LocalPlayer = Players.LocalPlayer

        local hList = {}
        local dLabels = {}
        local currentMap = Workspace:FindFirstChild("CurrentMap")

        if not currentMap then
            print("未找到 CurrentMap")
            return
        end

        local blacklist = {
            "Clicker",
            "Drawer_Side",
            "Drawer_middle",
            "lever",
            "door",
            "Base"
        }

        local function isPlayer(model)
            if not model or not model:IsA("Model") then return false end
            if Players:GetPlayerFromCharacter(model) then return true end
            if model == LocalPlayer.Character then return true end
            return false
        end

        local function isBlacklisted(obj)
            if not obj then return false end
            for _, name in pairs(blacklist) do
                if obj.Name == name then return true end
                if obj.Parent and obj.Parent.Name == name then return true end
            end
            return false
        end

        local function hasInteractable(obj)
            if not obj then return false end
            for _, child in pairs(obj:GetDescendants()) do
                if child:IsA("ClickDetector") then return true end
                if child:IsA("ProximityPrompt") then return true end
                if child:IsA("TouchInterest") then return true end
            end
            return false
        end

        local function addLabel(obj)
            if dLabels[obj] then return end
            if not obj or not obj:IsA("BasePart") then return end

            local bill = Instance.new("BillboardGui")
            bill.Adornee = obj
            bill.Size = UDim2.new(0, 150, 0, 40)
            bill.StudsOffset = Vector3.new(0, 2.5, 0)
            bill.AlwaysOnTop = true
            bill.MaxDistance = math.huge
            bill.Parent = obj

            local nameLabel = Instance.new("TextLabel", bill)
            nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
            nameLabel.Position = UDim2.new(0, 0, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = obj.Name
            nameLabel.TextColor3 = Color3.fromRGB(0, 150, 255)
            nameLabel.TextSize = 11
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextStrokeTransparency = 0.3
            nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            local distLabel = Instance.new("TextLabel", bill)
            distLabel.Size = UDim2.new(1, 0, 0.4, 0)
            distLabel.Position = UDim2.new(0, 0, 0.6, 0)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = "0m"
            distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            distLabel.TextSize = 9
            distLabel.Font = Enum.Font.Gotham
            distLabel.TextStrokeTransparency = 0.3
            distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

            dLabels[obj] = {name = nameLabel, dist = distLabel, root = obj}
        end

        local function removeLabel(obj)
            if dLabels[obj] then
                local bill = dLabels[obj].name.Parent
                if bill then bill:Destroy() end
                dLabels[obj] = nil
            end
        end

        local function addHighlight(obj)
            if hList[obj] then return end
            if not obj or not obj:IsA("BasePart") then return end
            if isPlayer(obj.Parent) then return end
            if isBlacklisted(obj) then return end
            if not hasInteractable(obj) then return end

            local hl = Instance.new("Highlight")
            hl.Adornee = obj
            hl.FillColor = Color3.fromRGB(0, 100, 255)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.Parent = obj
            hList[obj] = hl

            addLabel(obj)
        end

        local function removeHighlight(obj)
            if hList[obj] then
                hList[obj]:Destroy()
                hList[obj] = nil
            end
            removeLabel(obj)
        end

        local function clearAll()
            for obj, _ in pairs(hList) do
                removeHighlight(obj)
            end
            for obj, _ in pairs(dLabels) do
                removeLabel(obj)
            end
        end

        local function scanCurrentMap()
            clearAll()

            local count = 0
            for _, obj in pairs(currentMap:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Part") or obj:IsA("MeshPart") then
                    if obj.Parent and not isPlayer(obj.Parent) then
                        if not isBlacklisted(obj) then
                            if hasInteractable(obj) then
                                addHighlight(obj)
                                count = count + 1
                            end
                        end
                    end
                end
            end
            print("已标记 " .. count .. " 个可互动物品")
        end

        local function updateDistances()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            for obj, labels in pairs(dLabels) do
                if labels and labels.dist and labels.dist.Parent then
                    local root = labels.root
                    if root and root.Parent then
                        local pos = root.Position
                        if pos then
                            local dist = (hrp.Position - pos).Magnitude
                            labels.dist.Text = string.format("%.1fm", dist)
                        end
                    end
                end
            end
        end

        local function checkAndAddNewItems()
            for _, obj in pairs(currentMap:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Part") or obj:IsA("MeshPart") then
                    if obj.Parent and not isPlayer(obj.Parent) then
                        if not isBlacklisted(obj) then
                            if hasInteractable(obj) then
                                if not hList[obj] then
                                    addHighlight(obj)
                                    print("新增可互动物品: " .. obj.Name)
                                end
                            end
                        end
                    end
                end
            end
        end

        RunService.Heartbeat:Connect(updateDistances)

        task.spawn(function()
            while true do
                checkAndAddNewItems()
                task.wait(2)
            end
        end)

        scanCurrentMap()

        print("可互动物品高亮透视已加载（持续检测中）")
    end
})

ESPTab:Button({
    Title = "夜视",
    Callback = function()
        local Lighting = game:GetService("Lighting")

        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 20
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
        Lighting.GlobalShadows = false
        Lighting.ClockTime = 12

        for _, atmosphere in pairs(Lighting:GetDescendants()) do
            if atmosphere:IsA("Atmosphere") then
                atmosphere:Destroy()
            end
        end

        print("✅ 超亮夜视已开启")
    end
})

WindUI:Notify({ Title = "Don't look back", Content = "By YL", Duration = 5 })