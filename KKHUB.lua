-- 라이벌(Rivals) 궁극기 스크립트 (Aimbot & Speed Boost Upgraded)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Config = {
    ESP = true,
    Aimbot = true,
    Wallbang = true,
    SpeedHack = false,
    SpeedValue = 100, -- 이동 속도 설정
    FOVRadius = 300 -- 조준 범위 확대
}

-- [UI 및 설정]
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 220, 0, 300)
MainFrame.Position = UDim2.new(0.5, -110, 0.4, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Active = true
MainFrame.Draggable = true

-- [기능 강화 로직]
local function GetClosestTarget()
    local closestHead = nil
    local shortestDist = Config.FOVRadius

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)

            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude

                if dist < shortestDist then
                    -- 벽뚫샷 로직: Visibility 체크 생략 또는 필터 무시
                    if Config.Wallbang then
                        closestHead = head
                        shortestDist = dist
                    else
                        local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * 1000)
                        local hit = Workspace:FindPartOnWithIgnoreList(ray, {LocalPlayer.Character})
                        if hit and hit:IsDescendantOf(player.Character) then
                            closestHead = head
                            shortestDist = dist
                        end
                    end
                end
            end
        end
    end
    return closestHead
end

-- [메인 업데이트 루프]
RunService.RenderStepped:Connect(function()
    -- 1. 고성능 에임봇 (헤드 예측샷)
    if Config.Aimbot then
        local targetHead = GetClosestTarget()
        if targetHead then
            -- 예측 조준 (적의 이동 속도에 따라 조준점을 앞서 이동)
            local prediction = targetHead.Velocity * 0.15 
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetHead.Position + prediction)
        end
    end

    -- 2. 스피드 핵
    if Config.SpeedHack and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = Config.SpeedValue
    elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16 -- 기본 속도 복구
    end
end)

-- [메뉴 추가 (토글용)]
local function CreateButton(text, yPos, configKey)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.Text = text .. ": " .. (Config[configKey] and "ON" or "OFF")
    btn.TextColor3 = Color3.new(1,1,1)
    
    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        btn.Text = text .. ": " .. (Config[configKey] and "ON" or "OFF")
    end)
end

CreateButton("Aimbot (Head Predict)", 20, "Aimbot")
CreateButton("Wallbang", 70, "Wallbang")
CreateButton("Speed Hack", 120, "SpeedHack")

-- RightShift 메뉴 토글
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)
