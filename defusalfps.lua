local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local TextChatService = game:GetService("TextChatService")

-- Статус активации
local scriptActivated = false
local key = "67" -- Ключ для активации в чате
local noclipEnabled = false

-- Проверка ключа в чате
TextChatService.OnIncomingMessage = function(message)
    local text = message.Text
    if text == key then
        scriptActivated = true
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "DAN's Defusal FPS Destroyer V2",
            Text = "Ключ '67' принят! Kill Aura + ESP + Aimbot + Godmode + No Recoil + Infinite Ammo + Speedhack + Noclip + Auto-Defuse запущены! 😈",
            Duration = 7
        })
        print("Defusal FPS UltraCheat V2 Activated! By DAN")
    end
end

-- Жёсткий байпас античита
local function anticheatBypass()
    if not scriptActivated then return end
    -- ESP: Делаем врагов видимыми через стены
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            for _, part in pairs(player.Character:GetChildren()) do
                if part:IsA("ForceField") then
                    part:Destroy() -- Удаляем щиты
                end
                if part:IsA("BasePart") and (part.Name == "Head" or part.Name == "HumanoidRootPart" or part.Name:find("Torso") or part.Name:find("Leg") or part.Name:find("Arm")) then
                    part.Transparency = 0.6 -- ESP
                    part.Size = part.Size * 1.5 -- Hitbox expander
                    part.CanCollide = false -- Игнор стен
                end
            end
        end
    end
    -- Маскировка: пинг, параметры, анти-spam
    local fakePing = math.random(15, 70)
    game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:SetValue(fakePing)
    if LocalPlayer.Character then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16 -- Маскируем для античита
        LocalPlayer.Character.Humanoid.JumpPower = 50
        local humanoid = LocalPlayer.Character.Humanoid
        if humanoid then
            humanoid.Health = math.clamp(humanoid.Health, humanoid.MaxHealth - 2, humanoid.MaxHealth) -- Имитация легитного здоровья
        end
    end
    -- Отключаем античит-скрипты (включая votekick)
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("Script") or v:IsA("ModuleScript") then
            if v.Name:lower():find("anti") or v.Name:lower():find("cheat") or v.Name:lower():find("detect") or v.Name:lower():find("security") or v.Name:lower():find("vote") then
                v.Disabled = true
            end
        end
    end
end

-- Godmode: Бессмертие
local function enableGodmode()
    if not scriptActivated then return end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local humanoid = LocalPlayer.Character.Humanoid
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
        humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if humanoid.Health < math.huge then
                humanoid.Health = math.huge
            end
        end)
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("Script") and (v.Name:lower():find("damage") or v.Name:lower():find("health")) then
                v.Disabled = true
            end
        end
    end
end

-- No Recoil: Без отдачи
local function disableRecoil()
    if not scriptActivated then return end
    local weapon = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if weapon then
        for _, v in pairs(weapon:GetDescendants()) do
            if v:IsA("ModuleScript") or v:IsA("Script") then
                if v.Name:lower():find("recoil") or v.Name:lower():find("camera") then
                    v.Disabled = true
                end
            end
        end
        local config = weapon:FindFirstChild("Configuration") or weapon:FindFirstChild("Config")
        if config then
            for _, setting in pairs(config:GetChildren()) do
                if setting.Name:lower():find("recoil") or setting.Name:lower():find("kick") then
                    if setting:IsA("NumberValue") or setting:IsA("IntValue") then
                        setting.Value = 0
                    end
                end
            end
        end
    end
end

-- Infinite Ammo: Бесконечные патроны
local function infiniteAmmo()
    if not scriptActivated then return end
    local weapon = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if weapon then
        for _, v in pairs(weapon:GetDescendants()) do
            if v.Name:lower():find("ammo") or v.Name:lower():find("magazine") or v.Name:lower():find("clip") or v.Name:lower():find("bullet") then
                if v:IsA("NumberValue") or v:IsA("IntValue") then
                    v.Value = 999999
                    v:GetPropertyChangedSignal("Value"):Connect(function()
                        if v.Value < 999999 then
                            v.Value = 999999
                        end
                    end)
                end
            end
        end
        local ammoRemotes = {"Reload", "ReloadEvent", "Ammo", "GunReload", "AmmoUpdate", "DamagePlayer"}
        for _, remoteName in pairs(ammoRemotes) do
            local ammoRemote = ReplicatedStorage:FindFirstChild(remoteName) or weapon:FindFirstChild(remoteName) or game:GetService("ReplicatedFirst"):FindFirstChild(remoteName)
            if ammoRemote and ammoRemote:IsA("RemoteEvent") then
                pcall(function()
                    ammoRemote:FireServer(999999)
                end)
            end
        end
    end
end

-- Speedhack: Быстрая беготня
local speedEnabled = false
local function toggleSpeedhack()
    if not scriptActivated then return end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = speedEnabled and 55 or 16
    end
end

-- Noclip: Прохождение сквозь стены
local function toggleNoclip()
    if not scriptActivated then return end
    if noclipEnabled and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        for _, part in pairs(LocalPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- Auto-Defuse: Автоматический дефуз бомбы
local function autoDefuse()
    if not scriptActivated then return end
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name:lower():find("bomb") or obj.Name:lower():find("c4") then
            local defuseRemote = ReplicatedStorage:FindFirstChild("Defuse") or ReplicatedStorage:FindFirstChild("Interact") or obj:FindFirstChild("Defuse")
            if defuseRemote and defuseRemote:IsA("RemoteEvent") then
                pcall(function()
                    defuseRemote:FireServer()
                end)
            end
        end
    end
end

-- Silent Aimbot: Прицел на ближайшего врага
local function getClosestEnemy()
    if not scriptActivated then return nil end
    local closest, dist = nil, math.huge
    local mousePos = UserInputService:GetMouseLocation()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.Humanoid.Health > 0 then
            if not LocalPlayer.Team or player.Team ~= LocalPlayer.Team then
                local screenPos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if distance < dist then
                        dist = distance
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

-- Kill Aura: Убийство всех через стены
local function killAuraAll()
    if not scriptActivated then return end
    local weapon = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if weapon then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                if not LocalPlayer.Team or player.Team ~= LocalPlayer.Team then
                    local targetHead = player.Character.Head.Position
                    local args = {
                        [1] = player.Character.Humanoid,
                        [2] = targetHead + Vector3.new(math.random(-0.8, 0.8), math.random(-0.3, 0.3), math.random(-0.8, 0.8)),
                        [3] = 10000, -- Инстант-килл
                        [4] = "Head",
                        [5] = weapon,
                        [6] = LocalPlayer.Character.HumanoidRootPart.Position
                    }
                    local remotes = {"DamagePlayer", "Hit", "ShootEvent", "GunDamage", "BulletHit", "WeaponHit", "FireEvent", "DamageHandler", "HitEvent", "WeaponDamage"}
                    for _, remoteName in pairs(remotes) do
                        local remote = ReplicatedStorage:FindFirstChild(remoteName) or weapon:FindFirstChild(remoteName) or game:GetService("ReplicatedFirst"):FindFirstChild(remoteName)
                        if remote and remote:IsA("RemoteEvent") then
                            pcall(function()
                                remote:FireServer(unpack(args))
                            end)
                        end
                    end
                end
            end
        end
    end
end

-- Silent Aimbot: Хук камеры
local aimbotActive = false
RunService.RenderStepped:Connect(function()
    if not scriptActivated or not aimbotActive then return end
    local target = getClosestEnemy()
    if target and target.Character then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
    end
end)

-- Тоггл для Speedhack и Noclip
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.G then -- G для скорости
        speedEnabled = not speedEnabled
        toggleSpeedhack()
    elseif input.KeyCode == Enum.KeyCode.N then -- N для noclip
        noclipEnabled = not noclipEnabled
        toggleNoclip()
    end
end)

-- Основной цикл
local lastAction = 0
RunService.Heartbeat:Connect(function()
    if not scriptActivated then return end
    if tick() - lastAction >= 0.08 then -- Тайминг для байпаса
        anticheatBypass() -- Байпас + ESP
        enableGodmode() -- Бессмертие
        disableRecoil() -- Без отдачи
        infiniteAmmo() -- Бесконечные патроны
        killAuraAll() -- Убийство всех
        autoDefuse() -- Авто-дефуз
        if speedEnabled then toggleSpeedhack() end
        if noclipEnabled then toggleNoclip() end
        lastAction = tick()
        aimbotActive = true -- Включаем aimbot
    end
end)

-- Начальное уведомление
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "DAN's Defusal FPS Destroyer V2",
    Text = "Введите ключ '67' в чат для активации! 😈",
    Duration = 10
})

print("Defusal FPS Script V2 Loaded! By DAN - Введите '67' в чат!")
