local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Settings = {
    Language = "RU", -- RU или EN
    Aimbot = false,
    TargetPart = "Head", -- "Head" или "HumanoidRootPart"
    WallCheck = false,
    ESP = false,
    Tracers = false,
    HitboxExpander = false,
    FOV = 150,
    MaxFOV = 600,
    MenuOpen = false
}

-- СЛОВАРИ ДЛЯ ЛОКАЛИЗАЦИИ
local Lang = {
    EN = {
        Title = " ONE TAP | V3 MINIMAL",
        AimTab = "AIMBOT", EspTab = "ESP", MiscTab = "MISC", SettingsTab = "SETTING",
        AimBtn = "Aimbot: ", WallBtn = "Wall Check: ", TargetBtn = "Target: ",
        EspBtn = "Minimal ESP: ", TracerBtn = "Tracers: ",
        HitboxBtn = "Hitbox Expand: ",
        LangBtn = "Language: ENGLISH",
        TargetHead = "HEAD", TargetTorso = "TORSO",
        On = "ON", Off = "OFF", FovLabel = "FOV: "
    },
    RU = {
        Title = " ONE TAP | V3 МИНИМАЛ",
        AimTab = "АИМ", EspTab = "ЕСП", MiscTab = "РАЗНОЕ", SettingsTab = "НАСТР",
        AimBtn = "Аимбот: ", WallBtn = "Пров. стен: ", TargetBtn = "Цель: ",
        EspBtn = "Минимал ЕСП: ", TracerBtn = "Линии: ",
        HitboxBtn = "Хитбоксы: ",
        LangBtn = "Язык: РУССКИЙ",
        TargetHead = "ГОЛОВА", TargetTorso = "ТЕЛО",
        On = "ВКЛ", Off = "ВЫКЛ", FovLabel = "Радиус FOV: "
    }
}

local ESPBoxes = {}
local TracerLines = {}

-- СОЗДАНИЕ ИНТЕРФЕЙСА
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OneTapMinimal"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

local ToggleMenuBtn = Instance.new("TextButton", ScreenGui)
ToggleMenuBtn.Size = UDim2.new(0, 45, 0, 45)
ToggleMenuBtn.Position = UDim2.new(0, 10, 0.5, -22)
ToggleMenuBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleMenuBtn.Text = "⚙️"
ToggleMenuBtn.TextSize = 20
ToggleMenuBtn.Active = true
ToggleMenuBtn.Draggable = true
Instance.new("UICorner", ToggleMenuBtn).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", ToggleMenuBtn).Color = Color3.fromRGB(200, 200, 200)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 400, 0, 250)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -125)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", MainFrame).Color = Color3.fromRGB(50, 50, 50)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamMedium
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
local TitlePadding = Instance.new("UIPadding", Title)
TitlePadding.PaddingLeft = UDim.new(0, 15)

local TabPanel = Instance.new("Frame", MainFrame)
TabPanel.Size = UDim2.new(0, 100, 1, -35)
TabPanel.Position = UDim2.new(0, 0, 0, 35)
TabPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
TabPanel.BorderSizePixel = 0

local PageContainer = Instance.new("Frame", MainFrame)
PageContainer.Size = UDim2.new(1, -100, 1, -35)
PageContainer.Position = UDim2.new(0, 100, 0, 35)
PageContainer.BackgroundTransparency = 1

local UIButtons = {} -- Для обновления языка

local function CreateButton(parent, pos)
    local Btn = Instance.new("TextButton", parent)
    Btn.Size = UDim2.new(0.9, 0, 0, 30)
    Btn.Position = pos
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
    table.insert(UIButtons, Btn)
    return Btn
end

local AimPage = Instance.new("Frame", PageContainer); AimPage.Size = UDim2.new(1, 0, 1, 0); AimPage.BackgroundTransparency = 1
local ESPPage = Instance.new("Frame", PageContainer); ESPPage.Size = UDim2.new(1, 0, 1, 0); ESPPage.BackgroundTransparency = 1; ESPPage.Visible = false
local MiscPage = Instance.new("Frame", PageContainer); MiscPage.Size = UDim2.new(1, 0, 1, 0); MiscPage.BackgroundTransparency = 1; MiscPage.Visible = false
local SettPage = Instance.new("Frame", PageContainer); SettPage.Size = UDim2.new(1, 0, 1, 0); SettPage.BackgroundTransparency = 1; SettPage.Visible = false

local AimTabBtn = CreateButton(TabPanel, UDim2.new(0.05, 0, 0.05, 0))
local ESPTabBtn = CreateButton(TabPanel, UDim2.new(0.05, 0, 0.22, 0))
local MiscTabBtn = CreateButton(TabPanel, UDim2.new(0.05, 0, 0.39, 0))
local SettTabBtn = CreateButton(TabPanel, UDim2.new(0.05, 0, 0.80, 0))

AimTabBtn.MouseButton1Click:Connect(function() AimPage.Visible=true; ESPPage.Visible=false; MiscPage.Visible=false; SettPage.Visible=false end)
ESPTabBtn.MouseButton1Click:Connect(function() AimPage.Visible=false; ESPPage.Visible=true; MiscPage.Visible=false; SettPage.Visible=false end)
MiscTabBtn.MouseButton1Click:Connect(function() AimPage.Visible=false; ESPPage.Visible=false; MiscPage.Visible=true; SettPage.Visible=false end)
SettTabBtn.MouseButton1Click:Connect(function() AimPage.Visible=false; ESPPage.Visible=false; MiscPage.Visible=false; SettPage.Visible=true end)

local AimbotBtn = CreateButton(AimPage, UDim2.new(0.05, 0, 0.05, 0))
local TargetBtn = CreateButton(AimPage, UDim2.new(0.05, 0, 0.22, 0))
local WallCheckBtn = CreateButton(AimPage, UDim2.new(0.05, 0, 0.39, 0))

local ESPBtn = CreateButton(ESPPage, UDim2.new(0.05, 0, 0.05, 0))
local TracerBtn = CreateButton(ESPPage, UDim2.new(0.05, 0, 0.22, 0))

local HitboxBtn = CreateButton(MiscPage, UDim2.new(0.05, 0, 0.05, 0))

local LangBtn = CreateButton(SettPage, UDim2.new(0.05, 0, 0.05, 0))

local FOVLabel = Instance.new("TextLabel", AimPage)
FOVLabel.Size = UDim2.new(0.9, 0, 0, 20)
FOVLabel.Position = UDim2.new(0.05, 0, 0.6, 0)
FOVLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FOVLabel.BackgroundTransparency = 1
FOVLabel.Font = Enum.Font.Gotham

local SliderBg = Instance.new("Frame", AimPage)
SliderBg.Size = UDim2.new(0.9, 0, 0, 4)
SliderBg.Position = UDim2.new(0.05, 0, 0.75, 0)
SliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)

local SliderFill = Instance.new("Frame", SliderBg)
SliderFill.Size = UDim2.new(Settings.FOV / Settings.MaxFOV, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

local SliderBtn = Instance.new("TextButton", SliderBg)
SliderBtn.Size = UDim2.new(1, 0, 1, 0)
SliderBtn.BackgroundTransparency = 1
SliderBtn.Text = ""

-- ФУНКЦИЯ ОБНОВЛЕНИЯ ТЕКСТА ПО ЯЗЫКУ
local function UpdateUI()
    local L = Lang[Settings.Language]
    Title.Text = L.Title
    AimTabBtn.Text = L.AimTab
    ESPTabBtn.Text = L.EspTab
    MiscTabBtn.Text = L.MiscTab
    SettTabBtn.Text = L.SettingsTab
    
    AimbotBtn.Text = L.AimBtn .. (Settings.Aimbot and L.On or L.Off)
    TargetBtn.Text = L.TargetBtn .. (Settings.TargetPart == "Head" and L.TargetHead or L.TargetTorso)
    WallCheckBtn.Text = L.WallBtn .. (Settings.WallCheck and L.On or L.Off)
    
    ESPBtn.Text = L.EspBtn .. (Settings.ESP and L.On or L.Off)
    TracerBtn.Text = L.TracerBtn .. (Settings.Tracers and L.On or L.Off)
    HitboxBtn.Text = L.HitboxBtn .. (Settings.HitboxExpander and L.On or L.Off)
    
    LangBtn.Text = L.LangBtn
    FOVLabel.Text = L.FovLabel .. Settings.FOV
    
    -- Цвета активных кнопок
    local OnCol = Color3.fromRGB(200, 200, 200)
    local OffCol = Color3.fromRGB(30, 30, 30)
    local TOnCol = Color3.fromRGB(15, 15, 15)
    local TOffCol = Color3.fromRGB(200, 200, 200)

    AimbotBtn.BackgroundColor3 = Settings.Aimbot and OnCol or OffCol
    AimbotBtn.TextColor3 = Settings.Aimbot and TOnCol or TOffCol

    ESPBtn.BackgroundColor3 = Settings.ESP and OnCol or OffCol
    ESPBtn.TextColor3 = Settings.ESP and TOnCol or TOffCol

    HitboxBtn.BackgroundColor3 = Settings.HitboxExpander and OnCol or OffCol
    HitboxBtn.TextColor3 = Settings.HitboxExpander and TOnCol or TOffCol
end

-- ЛОГИКА КНОПОК
LangBtn.MouseButton1Click:Connect(function()
    Settings.Language = Settings.Language == "RU" and "EN" or "RU"
    UpdateUI()
end)

AimbotBtn.MouseButton1Click:Connect(function() Settings.Aimbot = not Settings.Aimbot; UpdateUI() end)
WallCheckBtn.MouseButton1Click:Connect(function() Settings.WallCheck = not Settings.WallCheck; UpdateUI() end)
ESPBtn.MouseButton1Click:Connect(function() Settings.ESP = not Settings.ESP; UpdateUI() end)
TracerBtn.MouseButton1Click:Connect(function() Settings.Tracers = not Settings.Tracers; UpdateUI() end)
HitboxBtn.MouseButton1Click:Connect(function() Settings.HitboxExpander = not Settings.HitboxExpander; UpdateUI() end)

TargetBtn.MouseButton1Click:Connect(function()
    Settings.TargetPart = Settings.TargetPart == "Head" and "HumanoidRootPart" or "Head"
    UpdateUI()
end)

ToggleMenuBtn.MouseButton1Click:Connect(function()
    Settings.MenuOpen = not Settings.MenuOpen
    MainFrame.Visible = Settings.MenuOpen
end)

-- СЛАЙДЕР FOV
local dragging = false
SliderBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local pct = math.clamp((i.Position.X - SliderBg.AbsolutePosition.X) / SliderBg.AbsoluteSize.X, 0, 1)
        SliderFill.Size = UDim2.new(pct, 0, 1, 0)
        Settings.FOV = math.floor(pct * Settings.MaxFOV)
        UpdateUI()
    end
end)

UpdateUI() -- Инициализация текстов

-- ИНИЦИАЛИЗАЦИЯ FOV
local FOVCircle = Drawing.new("Circle")

local function IsVisible(targetPart)
    if not Settings.WallCheck then return true end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return false end
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local hit = workspace:Raycast(origin, direction, rayParams)
    return hit and hit.Instance:IsDescendantOf(targetPart.Parent) or not hit
end

local function GetAllTargets()
    local targets = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj.Parent and obj.Health > 0 and obj.Parent ~= LocalPlayer.Character then
            if obj.Parent:FindFirstChild(Settings.TargetPart) then
                table.insert(targets, obj.Parent)
            end
        end
    end
    return targets
end

RunService.RenderStepped:Connect(function()
    -- ЖЕСТКАЯ ПРОВЕРКА И ОТРИСОВКА КРУГА
    if not FOVCircle then
        FOVCircle = Drawing.new("Circle")
    end
    
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Position = center
    FOVCircle.Radius = Settings.FOV
    FOVCircle.Thickness = 1
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Filled = false
    FOVCircle.Transparency = 1 -- Изменено на 1 для полной видимости
    FOVCircle.Visible = Settings.Aimbot

    local currentTargets = GetAllTargets()
    local nearestTarget = nil
    local shortestDist = Settings.FOV

    for _, char in pairs(currentTargets) do
        local part = char:FindFirstChild(Settings.TargetPart)
        local head = char:FindFirstChild("Head") or char:FindFirstChild("HeadHitbox")
        local root = char:FindFirstChild("HumanoidRootPart")

        -- ИСПРАВЛЕННЫЙ HITBOX EXPANDER (Работает на всех мешах)
        if head then
            if Settings.HitboxExpander then
                head.Size = Vector3.new(4, 4, 4)
                head.CanCollide = false
                head.Transparency = 0.7
                if head:FindFirstChildOfClass("SpecialMesh") then
                    head:FindFirstChildOfClass("SpecialMesh").Scale = Vector3.new(3, 3, 3)
                end
            else
                head.Size = Vector3.new(1.2, 1.2, 1.2)
                head.Transparency = 0
                if head:FindFirstChildOfClass("SpecialMesh") then
                    head:FindFirstChildOfClass("SpecialMesh").Scale = Vector3.new(1, 1, 1)
                end
            end
        end

        -- ПОИСК ДЛЯ АИМБОТА
        if part and Settings.Aimbot then
            local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                if dist < shortestDist and IsVisible(part) then
                    shortestDist = dist
                    nearestTarget = part
                end
            end
        end

        -- МИНИМАЛИСТИЧНЫЙ ESP (Белые тонкие рамки)
        if root then
            if not ESPBoxes[char] then
                local box = Drawing.new("Square")
                box.Thickness = 1
                box.Color = Color3.fromRGB(255, 255, 255) -- Белый реалистичный цвет
                box.Filled = false
                ESPBoxes[char] = box
            end
            
            if not TracerLines[char] then
                local line = Drawing.new("Line")
                line.Thickness = 1
                line.Color = Color3.fromRGB(255, 255, 255)
                line.Transparency = 0.5
                TracerLines[char] = line
            end

            local vector, onScreen = Camera:WorldToViewportPoint(root.Position)

            if onScreen then
                if Settings.ESP then
                    local rootTop, _ = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
                    local rootBottom, _ = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.5, 0))
                    local h = math.abs(rootTop.Y - rootBottom.Y)
                    local w = h * 0.5
                    ESPBoxes[char].Size = Vector2.new(w, h)
                    ESPBoxes[char].Position = Vector2.new(vector.X - w / 2, rootTop.Y)
                    ESPBoxes[char].Visible = true
                else
                    ESPBoxes[char].Visible = false
                end

                if Settings.Tracers then
                    TracerLines[char].From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    TracerLines[char].To = Vector2.new(vector.X, vector.Y)
                    TracerLines[char].Visible = true
                else
                    TracerLines[char].Visible = false
                end
            else
                ESPBoxes[char].Visible = false
                TracerLines[char].Visible = false
            end
        end
    end

    -- НАВОДКА
    if nearestTarget then
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, nearestTarget.Position), 0.5)
    end

    -- ОЧИСТКА МУСОРА
    for char, box in pairs(ESPBoxes) do
        if not char or not char.Parent or char:FindFirstChildOfClass("Humanoid").Health <= 0 then
            box:Remove(); ESPBoxes[char] = nil
            if TracerLines[char] then TracerLines[char]:Remove(); TracerLines[char] = nil end
        end
    end
end)
