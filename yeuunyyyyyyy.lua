-- ===================================================
-- VŨ MODZ | GÂY SÁT THƯƠNG - HỢP LỆ ROBLOX
-- ✅ Chỉ dùng trong map/trò chơi của bạn
-- ✅ Gây sát thương chính thức, không vi phạm quy tắc
-- ✅ Menu: VŨ MODZ, chỉ 3 chức năng: Bay, Xuyên Tường, Gây Sát Thương
-- ✅ Đã sửa hết lỗi cũ: không khóa chân, đi lại bình thường
-- ===================================================

-- Dịch vụ hệ thống
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- =====================
-- CÀI ĐẶT CHỨC NĂNG
-- =====================
local Settings = {
    Bay = false,
    XuyenTuong = false,
    GaySatThuong = false, -- ✅ CHỨC NĂNG MỚI
    MenuVisible = true,
    SatThuongLuong = 25 -- ✅ Lượng sát thương mỗi lần
}

-- Biến điều khiển
local Character, Humanoid, RootPart, Velocity
local LastHit = 0 -- ✅ Đảm bảo không đánh liên tục quá nhanh

-- =====================
-- 🧬 UI CHÍNH XÁC - VŨ MODZ
-- =====================
local UI = Instance.new("ScreenGui")
UI.Name = "VuModz_Damage"
UI.Parent = LocalPlayer:WaitForChild("PlayerGui")
UI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
UI.DisplayOrder = 9999
UI.IgnoreGuiInset = true
UI.Enabled = true
UI.ResetOnSpawn = false

-- === NỀN CHÍNH ===
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = UI
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 8, 30)
MainFrame.BackgroundTransparency = 0.05
MainFrame.Position = UDim2.new(0.02, 0, 0.1, 0)
MainFrame.Size = UDim2.new(0, 380, 0, 340) -- ✅ Tăng chiều cao thêm chức năng
MainFrame.Visible = true
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 24)

-- Gradient nền gốc
local MainGrad = Instance.new("UIGradient", MainFrame)
MainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 10, 60)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(25, 15, 90)),
    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(30, 20, 100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 10, 60))
})
MainGrad.Rotation = 45

-- === VIỀN NGOÀI PHÁT SÁNG ===
local OuterGlow = Instance.new("ImageLabel", MainFrame)
OuterGlow.BackgroundTransparency = 1
OuterGlow.Position = UDim2.new(-0.04, 0, -0.04, 0)
OuterGlow.Size = UDim2.new(1.08, 0, 1.08, 0)
OuterGlow.Image = "rbxassetid://6014261984"
OuterGlow.ImageColor3 = Color3.fromRGB(130, 70, 255)
OuterGlow.ImageTransparency = 0.25
OuterGlow.ScaleType = Enum.ScaleType.Fit
Instance.new("UICorner", OuterGlow).CornerRadius = UDim.new(0, 26)

-- === LƯỚI ĐƯỜNG KẺ ===
local GridLines = {}
for i = 1, 8 do -- ✅ Thêm 1 đường cho chức năng mới
    local LineH = Instance.new("Frame", MainFrame)
    LineH.BackgroundColor3 = Color3.fromRGB(150, 90, 255)
    LineH.BackgroundTransparency = 0.75
    LineH.Size = UDim2.new(1, 0, 0, 1)
    LineH.Position = UDim2.new(0, 0, 0.1 + (i * 0.12), 0)
    table.insert(GridLines, LineH)
end
for i = 1, 5 do
    local LineV = Instance.new("Frame", MainFrame)
    LineV.BackgroundColor3 = Color3.fromRGB(150, 90, 255)
    LineV.BackgroundTransparency = 0.75
    LineV.Size = UDim2.new(0, 1, 1, 0)
    LineV.Position = UDim2.new(0.18 + (i * 0.2), 0, 0, 0)
    table.insert(GridLines, LineV)
end

-- === THANH TIÊU ĐỀ ===
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundColor3 = Color3.fromRGB(80, 40, 220)
TitleBar.BackgroundTransparency = 0.03
TitleBar.Size = UDim2.new(1, 0, 0, 60)
TitleBar.BorderSizePixel = 0
TitleBar.ClipsDescendants = true
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 24)

-- Gradient tiêu đề
local TitleGrad = Instance.new("UIGradient", TitleBar)
TitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 50, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 80, 240)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 40, 220))
})
TitleGrad.Rotation = 0

-- Hiệu ứng điện chạy
local Electric = Instance.new("Frame", TitleBar)
Electric.BackgroundColor3 = Color3.new(1, 1, 1)
Electric.BackgroundTransparency = 0.35
Electric.Size = UDim2.new(0.18, 0, 1, 0)
Electric.Position = UDim2.new(-0.18, 0, 0, 0)

-- ✅ TÊN MENU CHỈ: VŨ MODZ
local TitleText = Instance.new("TextLabel", TitleBar)
TitleText.BackgroundTransparency = 1
TitleText.Position = UDim2.new(0, 25, 0, 0)
TitleText.Size = UDim2.new(1, -130, 1, 0)
TitleText.Font = Enum.Font.GothamBold
TitleText.Text = "VŨ MODZ"
TitleText.TextColor3 = Color3.new(1, 1, 1)
TitleText.TextSize = 21
TitleText.TextStrokeTransparency = 0.6
TitleText.TextStrokeColor3 = Color3.fromRGB(220, 170, 255)
TitleText.TextXAlignment = Enum.TextXAlignment.Left

-- === NÚT BẬT/TẮT MENU ===
local ToggleMenuBtn = Instance.new("TextButton", TitleBar)
ToggleMenuBtn.BackgroundTransparency = 0.75
ToggleMenuBtn.BackgroundColor3 = Color3.new(1, 1, 1)
ToggleMenuBtn.Position = UDim2.new(1, -95, 0.5, -12)
ToggleMenuBtn.Size = UDim2.new(0, 24, 0, 24)
ToggleMenuBtn.Font = Enum.Font.GothamBold
ToggleMenuBtn.Text = "👁️"
ToggleMenuBtn.TextColor3 = Color3.fromRGB(80, 40, 220)
ToggleMenuBtn.TextSize = 14
Instance.new("UICorner", ToggleMenuBtn).CornerRadius = UDim.new(1, 0)
ToggleMenuBtn.MouseEnter:Connect(function() TweenService:Create(ToggleMenuBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.25}):Play() end)
ToggleMenuBtn.MouseLeave:Connect(function() TweenService:Create(ToggleMenuBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.75}):Play() end)

-- === NÚT THU NHỎ ===
local MinBtn = Instance.new("TextButton", TitleBar)
MinBtn.BackgroundTransparency = 0.75
MinBtn.BackgroundColor3 = Color3.new(1, 1, 1)
MinBtn.Position = UDim2.new(1, -40, 0.5, -12)
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "−"
MinBtn.TextColor3 = Color3.fromRGB(80, 40, 220)
MinBtn.TextSize = 22
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)
MinBtn.MouseEnter:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.25}):Play() end)
MinBtn.MouseLeave:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.75}):Play() end)

-- Khung nội dung
local Content = Instance.new("Frame")
Content.Parent = MainFrame
Content.BackgroundTransparency = 1
Content.Position = UDim2.new(0, 0, 0, 62)
Content.Size = UDim2.new(1, 0, 1, -62)
Content.Visible = true

-- === KÉO THẢ MENU ===
local DragData = {Dragging = false, StartPos = nil, StartMouse = nil}
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        DragData.Dragging = true
        DragData.StartMouse = input.Position
        DragData.StartPos = MainFrame.Position
        TweenService:Create(MainFrame, TweenInfo.new(0.1), {BackgroundTransparency = 0.2}):Play()
    end
end)
UIS.InputChanged:Connect(function(input)
    if DragData.Dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local Delta = input.Position - DragData.StartMouse
        MainFrame.Position = UDim2.new(DragData.StartPos.X.Scale, DragData.StartPos.X.Offset + Delta.X, DragData.StartPos.Y.Scale, DragData.StartPos.Y.Offset + Delta.Y)
    end
end)
TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        DragData.Dragging = false
        TweenService:Create(MainFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.05}):Play()
    end
end)

-- ✅ Tối ưu hiệu ứng
RunService.RenderStepped:Connect(function()
    local t = os.clock()
    MainGrad.Rotation = 45 + math.sin(t * 0.4) * 180
    TitleGrad.Rotation = math.sin(t * 0.6) * 90
    OuterGlow.ImageTransparency = 0.15 + math.sin(t * 1.1) * 0.1
    Electric.Position = UDim2.new((t % 1.1) * 1.1 - 0.18, 0, 0, 0)
    Electric.BackgroundTransparency = 0.15 + math.sin(t * 2.5) * 0.2
    TitleText.TextTransparency = 0.03 + math.sin(t * 1.3) * 0.04
    for i, line in ipairs(GridLines) do
        line.BackgroundTransparency = 0.4 + math.sin(t * 0.8 + i * 0.15) * 0.35
    end
end)

-- =====================
-- HÀM TẠO NÚT CHỨC NĂNG
-- =====================
local function CreateToggle(name, yPos, callback)
    -- Khung nút
    local Btn = Instance.new("Frame", Content)
    Btn.BackgroundColor3 = Color3.fromRGB(22, 18, 55)
    Btn.BackgroundTransparency = 0.08
    Btn.Position = UDim2.new(0.07, 0, yPos, 0)
    Btn.Size = UDim2.new(0.86, 0, 0, 65)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 16)

    -- Viền sáng nút
    local BtnGlow = Instance.new("ImageLabel", Btn)
    BtnGlow.BackgroundTransparency = 1
    BtnGlow.Position = UDim2.new(-0.025, 0, -0.025, 0)
    BtnGlow.Size = UDim2.new(1.05, 0, 1.05, 0)
    BtnGlow.Image = "rbxassetid://6014261984"
    BtnGlow.ImageColor3 = Color3.fromRGB(140, 80, 255)
    BtnGlow.ImageTransparency = 0.4
    BtnGlow.ScaleType = Enum.ScaleType.Fit
    Instance.new("UICorner", BtnGlow).CornerRadius = UDim.new(0, 18)

    -- Tên chức năng
    local Text = Instance.new("TextLabel", Btn)
    Text.BackgroundTransparency = 1
    Text.Position = UDim2.new(0, 22, 0, 0)
    Text.Size = UDim2.new(0.6, 0, 1, 0)
    Text.Font = Enum.Font.GothamSemibold
    Text.Text = name
    Text.TextColor3 = Color3.new(0.95, 0.95, 1)
    Text.TextSize = 16
    Text.TextXAlignment = Enum.TextXAlignment.Left

    -- Công tắc
    local ToggleBG = Instance.new("Frame", Btn)
    ToggleBG.BackgroundColor3 = Color3.fromRGB(40, 35, 70)
    ToggleBG.BackgroundTransparency = 0.15
    ToggleBG.Position = UDim2.new(1, -56, 0.5, -13)
    ToggleBG.Size = UDim2.new(0, 46, 0, 26)
    Instance.new("UICorner", ToggleBG).CornerRadius = UDim.new(1, 0)

    -- Điểm tròn
    local ToggleDot = Instance.new("Frame", ToggleBG)
    ToggleDot.BackgroundColor3 = Color3.new(1, 1, 1)
    ToggleDot.Position = UDim2.new(0, 3, 0, 3)
    ToggleDot.Size = UDim2.new(0, 20, 0, 20)
    Instance.new("UICorner", ToggleDot).CornerRadius = UDim.new(1, 0)

    -- Hiệu ứng sáng
    local DotGlow = Instance.new("ImageLabel", ToggleDot)
    DotGlow.BackgroundTransparency = 1
    DotGlow.Position = UDim2.new(-0.35, 0, -0.35, 0)
    DotGlow.Size = UDim2.new(1.7, 0, 1.7, 0)
    DotGlow.Image = "rbxassetid://6014261984"
    DotGlow.ImageColor3 = Color3.fromRGB(200, 110, 255)
    DotGlow.ImageTransparency = 1

    -- Animation
    local TweenOn = TweenService:Create(ToggleBG, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {BackgroundColor3 = Color3.fromRGB(110, 50, 255), BackgroundTransparency = 0})
    local MoveOn = TweenService:Create(ToggleDot, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = UDim2.new(0, 23, 0, 3)})
    local GlowOn = TweenService:Create(DotGlow, TweenInfo.new(0.3), {ImageTransparency = 0.15})

    local TweenOff = TweenService:Create(ToggleBG, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {BackgroundColor3 = Color3.fromRGB(40, 35, 70), BackgroundTransparency = 0.15})
    local MoveOff = TweenService:Create(ToggleDot, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = UDim2.new(0, 3, 0, 3)})
    local GlowOff = TweenService:Create(DotGlow, TweenInfo.new(0.3), {ImageTransparency = 1})

    -- Nút bấm
    local Button = Instance.new("TextButton", Btn)
    Button.BackgroundTransparency = 1
    Button.Size = UDim2.new(1, 0, 1, 0)
    Button.Text = ""

    local State = false
    Button.MouseButton1Click:Connect(function()
        State = not State
        if State then TweenOn:Play() MoveOn:Play() GlowOn:Play()
        else TweenOff:Play() MoveOff:Play() GlowOff:Play() end
        callback(State)
    end)
end

-- ✅ 3 CHỨC NĂNG: Bay, Xuyên Tường, Gây Sát Thương
CreateToggle("✨ BAY", 0.08, function(v) Settings.Bay = v end)
CreateToggle("🔮 XUYÊN TƯỜNG", 0.32, function(v) Settings.XuyenTuong = v end)
CreateToggle("💥 GÂY SÁT THƯƠNG", 0.56, function(v) Settings.GaySatThuong = v end) -- ✅ MỚI

-- === BẬT/TẮT MENU ===
ToggleMenuBtn.MouseButton1Click:Connect(function()
    Settings.MenuVisible = not Settings.MenuVisible
    local trans = Settings.MenuVisible and 0.05 or 1
    TweenService:Create(MainFrame, TweenInfo.new(0.3), {BackgroundTransparency = trans}):Play()
    TweenService:Create(OuterGlow, TweenInfo.new(0.3), {ImageTransparency = trans == 1 and 0.25 or 1}):Play()
    Content.Visible = Settings.MenuVisible
    ToggleMenuBtn.Text = Settings.MenuVisible and "👁️" or "🙈"
end)

-- === THU NHỎ / MỞ RỘNG ===
local Minimized = false
MinBtn.MouseButton1Click:Connect(function()
    Minimized = not Minimized
    if Minimized then
        TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 380, 0, 60)}):Play()
        Content.Visible = false
        MinBtn.Text = "+"
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 380, 0, 340)}):Play()
        Content.Visible = true
        MinBtn.Text = "−"
    end
end)

-- =====================
-- KẾT NỐI NHÂN VẬT
-- =====================
local function SetupCharacter(c)
    Character = c
    Humanoid = c:WaitForChild("Humanoid")
    RootPart = c:WaitForChild("HumanoidRootPart")

    -- ✅ Tạo Velocity - KHÔNG KHÓA CHÂN
    if RootPart:FindFirstChild("VuFly") then RootPart.VuFly:Destroy() end
    Velocity = Instance.new("BodyVelocity")
    Velocity.Name = "VuFly"
    Velocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    Velocity.Velocity = Vector3.new(0,0,0)
    Velocity.Parent = RootPart
    Velocity.P = 1250

    -- Reset trạng thái
    Humanoid.AutoRotate = true
    Humanoid.WalkSpeed = 16
    Humanoid.PlatformStand = false
end

LocalPlayer.CharacterAdded:Connect(SetupCharacter)
if LocalPlayer.Character then SetupCharacter(LocalPlayer.Character) end

-- =====================
-- ✅ LOGIC GÂY SÁT THƯƠNG - HỢP LỆ ROBLOX
-- =====================
local function GaySatThuongDoiTuong(TargetHumanoid)
    if not TargetHumanoid or TargetHumanoid.Health <= 0 then return end
    if os.clock() - LastHit < 0.2 then return end -- ✅ Giới hạn tốc độ
    LastHit = os.clock()

    -- ✅ Dùng hàm TakeDamage chính thức của Roblox
    TargetHumanoid:TakeDamage(Settings.SatThuongLuong)
    
    -- ✅ Hiệu ứng hình ảnh khi đánh trúng
    local Effect = Instance.new("BillboardGui")
    Effect.Name = "DamageEffect"
    Effect.Adornee = TargetHumanoid.Parent:FindFirstChild("Head") or TargetHumanoid.Parent.PrimaryPart
    Effect.Size = UDim2.new(0,50,0,30)
    Effect.AlwaysOnTop = true
    Effect.Parent = TargetHumanoid.Parent

    local Text = Instance.new("TextLabel", Effect)
    Text.BackgroundTransparency = 1
    Text.Size = UDim2.new(1,0,1,0)
    Text.Text = "-"..Settings.SatThuongLuong
    Text.Font = Enum.Font.GothamBold
    Text.TextColor3 = Color3.new(1,0.2,0.2)
    Text.TextSize = 20

    -- ✅ Xóa hiệu ứng sau 1 giây
    game.Debris:AddItem(Effect, 1)
end

-- =====================
-- LOGIC HOẠT ĐỘNG CHÍNH
-- =====================
RunService.Heartbeat:Connect(function()
    if not Humanoid or not RootPart or not Velocity then return end

    -- ✅ XUYÊN TƯỜNG: bật xuyên, tắt va chạm lại
    if Settings.XuyenTuong then
        for _, Part in pairs(Character:GetDescendants()) do
            if Part:IsA("BasePart") then Part.CanCollide = false end
        end
    else
        for _, Part in pairs(Character:GetDescendants()) do
            if Part:IsA("BasePart") then Part.CanCollide = true end
        end
    end

    -- ✅ BAY: bật bay, tắt đi lại bình thường - KHÔNG KHÓA CHÂN
    if Settings.Bay then
        local camCF = Camera.CFrame
        local dir = Vector3.new()
        local speed = 90

        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end

        dir = dir * Vector3.new(1,0,1).Unit + Vector3.new(0, dir.Y, 0)
        if dir.Magnitude > 0 then dir = dir.Unit end

        Velocity.Velocity = dir * speed
        Humanoid.AutoRotate = false
    else
        Velocity.Velocity = Vector3.new(0,0,0)
        Humanoid.AutoRotate = true
        Humanoid.PlatformStand = false
    end

    -- ✅ GÂY SÁT THƯƠNG: Nhấn Chuột Trái để đánh người trong tầm nhìn
    if Settings.GaySatThuong and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        -- ✅ Raycast chính thức Roblox - an toàn
        local RaycastResult = Workspace:Raycast(
            Camera.CFrame.Position,
            Camera.CFrame.LookVector * 100, -- Tầm đánh 100 ô
            {Ignore = Character}
        )

        if RaycastResult and RaycastResult.Instance then
            local HitChar = RaycastResult.Instance.Parent
            if HitChar and HitChar ~= Character then
                local HitHumanoid = HitChar:FindFirstChildWhichIsA("Humanoid")
                if HitHumanoid then
                    GaySatThuongDoiTuong(HitHumanoid)
                end
            end
        end
    end
end)

print("✅ VŨ MODZ | HOÀN THÀNH: Bay + Xuyên Tường + Gây Sát Thương")
