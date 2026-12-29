local Players = game:GetService("Players")
local player = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local pg = player:WaitForChild("PlayerGui", 10)
if not pg then
    warn("[Nazuna CHAPTER 1] PlayerGui not found")
    return
end
print("[Nazuna CHAPTER 1] Script loaded")

local brand = "Nazuna Nanakusa"
local mint = Color3.fromRGB(149, 240, 201)
local ink = Color3.fromRGB(13, 35, 30)
local paper = Color3.fromRGB(237, 244, 243)
local rgb = Color3.fromRGB

local function make(className, parent, props)
    local obj = Instance.new(className)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local function corner(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius)})
end
local function animate(obj, duration, props)
    local tween = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

local UI = { Width = 536, Height = 368, Header = 52, Scale = 1, IntroFadeSeconds = 0.38 }
local connections = {}
local function track(c) table.insert(connections, c) return c end
local alive = true
local onShutdown

local previous = pg:FindFirstChild("NazunaGUI")
if previous then previous:Destroy() end

local screen = make("ScreenGui", pg, {
    Name = "NazunaGUI", ResetOnSpawn = false, DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local function shutdown()
    if not alive then return end
    alive = false
    for _, c in ipairs(connections) do c:Disconnect() end
    if onShutdown then onShutdown() end
end
track(screen.Destroying:Connect(shutdown))

local root = make("Frame", screen, {
    Name = "SafeArea", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
})
local function stroke(object, color, transparency)
    return make("UIStroke", object, {Color = color, Thickness = 1,
        Transparency = transparency or 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end
local function label(parent, name, text, position, size, color, textSize)
    return make("TextLabel", parent, {
        Name = name, Text = text, Position = position, Size = size,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = textSize or 13,
        TextColor3 = color or paper, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    })
end
local function fitText(object, maximum)
    object.TextScaled = true
    make("UITextSizeConstraint", object, {MinTextSize = 8, MaxTextSize = maximum})
end
local function safeScale(width, height)
    local size = root.AbsoluteSize
    return math.max(0.1, math.min(UI.Scale, 1, (size.X - 24) / width, (size.Y - 24) / height))
end

local intro = make("Frame", root, {
    Name = "Intro", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(430, 330),
    BackgroundTransparency = 1, BorderSizePixel = 0,
})
local introScale = make("UIScale", intro, {Scale = safeScale(430, 330)})
track(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    if intro.Parent then introScale.Scale = safeScale(430, 330) end
end))
local textPlate = make("Frame", intro, {
    Name = "TextContrast", Position = UDim2.fromOffset(28, 187),
    Size = UDim2.fromOffset(374, 140), BackgroundColor3 = Color3.fromRGB(8, 12, 18),
    BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 2,
})
corner(textPlate, 16)
local introAccent = make("Frame", textPlate, {Name = "Accent", AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 2),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
make("UIGradient", introAccent, {Color = ColorSequence.new(mint, Color3.fromRGB(165, 137, 231))})
animate(introAccent, 0.72, {Size = UDim2.fromOffset(186, 2)})
local title = label(intro, "Title", "Nazuna Script", UDim2.fromOffset(40, 204), UDim2.fromOffset(350, 40), paper, 30)
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Center
title.TextColor3 = Color3.new(1, 1, 1)
title.ZIndex = 4
local introCaption = label(intro, "Mode", "Made by Nazuna Nanakusa Script", UDim2.fromOffset(40, 252),
    UDim2.fromOffset(350, 28), mint, 15)
introCaption.ZIndex = 4
introCaption.TextXAlignment = Enum.TextXAlignment.Center
local buildLabel = label(intro, "ONLY", "CHAPTER 1", UDim2.fromOffset(40, 282),
    UDim2.fromOffset(350, 24), mint, 14)
buildLabel.Font = Enum.Font.GothamBold
buildLabel.TextXAlignment = Enum.TextXAlignment.Center

local function revealLine(line, delaySeconds, top)
    line.TextTransparency = 1
    line.Position = UDim2.fromOffset(40, top + 8)
    TweenService:Create(line,
        TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, delaySeconds),
        {TextTransparency = 0, Position = UDim2.fromOffset(40, top)}):Play()
end
revealLine(title, 0.10, 197)
revealLine(introCaption, 0.22, 245)
revealLine(buildLabel, 0.34, 280)

task.wait(1.95)
if not alive or not screen.Parent then return end

local opacity = make("NumberValue", intro, {Name = "Fade", Value = 0})
for _, object in ipairs(intro:GetDescendants()) do
    if object:IsA("GuiObject") then
        object:SetAttribute("BaseBackgroundTransparency", object.BackgroundTransparency)
    end
    if object:IsA("TextLabel") then
        object:SetAttribute("BaseTextTransparency", 0)
        object:SetAttribute("BaseStrokeTransparency", object.TextStrokeTransparency)
    end
end
track(opacity.Changed:Connect(function(value)
    intro:SetAttribute("IntroFade", value)
    for _, object in ipairs(intro:GetDescendants()) do
        local function fading(attr, prop)
            local base = object:GetAttribute(attr)
            if base ~= nil then object[prop] = base + (1 - base) * value end
        end
        if object:IsA("GuiObject") then fading("BaseBackgroundTransparency", "BackgroundTransparency") end
        if object:IsA("TextLabel") then
            fading("BaseTextTransparency", "TextTransparency")
            fading("BaseStrokeTransparency", "TextStrokeTransparency")
        end
    end
end))
local fade = TweenService:Create(opacity, TweenInfo.new(UI.IntroFadeSeconds, Enum.EasingStyle.Linear), {Value = 1})
fade:Play()
fade.Completed:Wait()
intro:Destroy()
if not alive or not screen.Parent then return end

local function fitPanel()
    UI.Width = math.clamp(root.AbsoluteSize.X - 16, 240, 536)
    UI.Height = math.clamp(root.AbsoluteSize.Y - 20, 174, 368)
end
fitPanel()

local panel = make("Frame", root, {
    Name = "MainFrame", AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 48), Size = UDim2.fromOffset(UI.Width, UI.Height),
    BackgroundColor3 = Color3.fromRGB(17, 25, 32), BorderSizePixel = 0, ClipsDescendants = true,
})
corner(panel, 16)
stroke(panel, Color3.fromRGB(119, 169, 156), 0.58)
local panelScale = make("UIScale", panel, {Scale = safeScale(UI.Width, UI.Height)})

local bgImage = make("ImageLabel", panel, {
    Name = "Background", Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Image = "rbxassetid://76750421257271",
    ImageTransparency = 0.15, ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Crop, ZIndex = 1,
})
task.spawn(function()
    pcall(function() ContentProvider:PreloadAsync({bgImage}) end)
    bgImage.ImageTransparency = 0.15
end)

local titleBar = make("Frame", panel, {
    Name = "TitleBar", Size = UDim2.new(1, -48, 0, UI.Header),
    BackgroundColor3 = Color3.fromRGB(12, 12, 18), BackgroundTransparency = 0.25,
    Active = true, ZIndex = 5,
})
local accentLine = make("Frame", titleBar, {Name = "Accent", BorderSizePixel = 0,
    BackgroundColor3 = paper, Position = UDim2.new(0, 12, 1, -2), Size = UDim2.new(1, -24, 0, 2)})
make("UIGradient", accentLine, {Color = ColorSequence.new(mint, Color3.fromRGB(156, 125, 225))})
local headerTitle = label(titleBar, "Brand", brand, UDim2.fromOffset(16, 10), UDim2.new(1, -62, 0, 20), paper, 14)
headerTitle.Font = Enum.Font.GothamBold
fitText(headerTitle, 14)
label(titleBar, "Subtitle", "CHAPTER 1 Only", UDim2.fromOffset(16, 30), UDim2.new(1, -62, 0, 14), Color3.fromRGB(151, 176, 176), 10)

local minimize = make("TextButton", panel, {
    Name = "Minimize", Position = UDim2.new(1, -48, 0, 4), Size = UDim2.fromOffset(44, 44),
    Text = "−", TextColor3 = paper, TextSize = 24, Font = Enum.Font.GothamMedium,
    BackgroundTransparency = 1, ZIndex = 6,
})
local body = make("Frame", panel, {
    Name = "Content", Position = UDim2.fromOffset(0, UI.Header),
    Size = UDim2.new(1, 0, 0, UI.Height - UI.Header), BackgroundTransparency = 1, ZIndex = 4,
})
make("Frame", body, {Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 0),
    BackgroundColor3 = mint, BackgroundTransparency = 0.8, BorderSizePixel = 0})

local minimized = false
local sizeTween
local function clampPanel()
    local area = root.AbsoluteSize
    if area.X <= 0 or area.Y <= 0 then return end
    local size = panel.AbsoluteSize
    local p = panel.Position
    local x = area.X * p.X.Scale + p.X.Offset
    local y = area.Y * p.Y.Scale + p.Y.Offset
    panel.Position = UDim2.fromOffset(
        math.clamp(x, size.X, area.X),
        math.clamp(y, 0, math.max(0, area.Y - size.Y)))
end
minimize.Activated:Connect(function()
    minimized = not minimized
    minimize.Text = minimized and "+" or "−"
    body.Visible = not minimized
    if sizeTween then sizeTween:Cancel() end
    sizeTween = animate(panel, 0.22, {Size = UDim2.fromOffset(UI.Width, minimized and UI.Header or UI.Height)})
    sizeTween.Completed:Connect(clampPanel)
end)

local dragInput, dragStart, origin
local function stopDrag() dragInput = nil end
titleBar.InputBegan:Connect(function(input)
    if dragInput then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        clampPanel()
        dragInput, dragStart, origin = input, input.Position, panel.Position
    end
end)
track(UserInputService.InputChanged:Connect(function(input)
    if not dragInput then return end
    local mouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
    if input == dragInput or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        panel.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
        clampPanel()
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input == dragInput then stopDrag() end
end))
track(UserInputService.WindowFocusReleased:Connect(stopDrag))
track(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    stopDrag() fitPanel()
    if sizeTween then sizeTween:Cancel() end
    panel.Size = UDim2.fromOffset(UI.Width, minimized and UI.Header or UI.Height)
    body.Size = UDim2.new(1, 0, 0, UI.Height - UI.Header)
    panelScale.Scale = safeScale(UI.Width, UI.Height)
    task.defer(function() if panel.Parent then clampPanel() end end)
end))
clampPanel()

local function textButton(parent, name, caption)
    local button = make("TextButton", parent, {Name = name, Text = caption,
        TextColor3 = paper, BackgroundColor3 = rgb(19, 30, 35), BackgroundTransparency = 0.12,
        BorderSizePixel = 0, TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 5})
    corner(button, 7)
    return button
end
local function scroll(parent, name)
    return make("ScrollingFrame", parent, {Name = name, BackgroundTransparency = 1,
        BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 4, ScrollBarImageColor3 = mint,
        ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, ZIndex = 5})
end

local tone = make("Sound", screen, {Name = "DetectionSound", SoundId = "rbxassetid://6897623656", Volume = 0.55})
local lastTone = -math.huge
local function playTone(now)
    if now - lastTone >= 0.45 then
        lastTone = now
        SoundService:PlayLocalSound(tone)
    end
end

local function card(key, caption, closeFn, accentColor)
    local frame = make("CanvasGroup", root, {Name = key, AnchorPoint = Vector2.new(1, 1),
        Size = UDim2.fromOffset(224, 72), BackgroundColor3 = rgb(31, 32, 37),
        BackgroundTransparency = 0.06, BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 12})
    corner(frame, 10)
    make("Frame", frame, {Name = "Accent", BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 3, 1, -16),
        BackgroundColor3 = accentColor or mint})
    local heading = label(frame, "Heading", caption, UDim2.fromOffset(10, 2),
        UDim2.new(1, -40, 0, 26), paper, 12)
    fitText(heading, 12)
    heading.Font = Enum.Font.GothamBold
    local close = textButton(frame, "Dismiss", "×")
    close.Position = UDim2.new(1, -30, 0, 0)
    close.Size = UDim2.fromOffset(30, 30)
    close.BackgroundTransparency = 1
    close.Activated:Connect(closeFn)
    local list = scroll(frame, "Detections")
    list.Position = UDim2.fromOffset(10, 28)
    list.Size = UDim2.new(1, -17, 1, -32)
    local lines = label(list, "Distances", "", UDim2.fromOffset(0, 0),
        UDim2.new(1, -6, 0, 0), paper, 12)
    lines.TextWrapped = true
    lines.AutomaticSize = Enum.AutomaticSize.Y
    lines.TextYAlignment = Enum.TextYAlignment.Top
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    return frame, lines
end

local currentAlert
local function notify(message)
    if currentAlert then currentAlert:Destroy() end
    local frame, messageLabel = card("MapNotice", "NAZUNA ALERT", function()
        if currentAlert then currentAlert:Destroy() currentAlert = nil end
    end)
    currentAlert = frame
    frame.Size = UDim2.new(0, math.min(250, math.max(120, root.AbsoluteSize.X - 16)), 0, 76)
    messageLabel.Text = message
    frame.Position = UDim2.new(1, 16, 1, -12)
    animate(frame, 0.18, {Position = UDim2.new(1, -8, 1, -12), GroupTransparency = 0})
    playTone(os.clock())
    task.delay(7, function()
        if currentAlert == frame then frame:Destroy() currentAlert = nil end
    end)
end

local esp = {title = "ESP", names = {"Monster", "Mistery", "Furniture", "Exit", "Hides"}, enabled = {}}
local tps = {title = "TPs", names = {"SAFE ZONE", "EXIT ELEVATOR", "RANDOM TP"}}
local fast = {title = "Fastkeys", names = {"P · SAFE ZONE", "R · RANDOM TP"}, enabled = {}}
local others = {title = "Others", names = {"Noclip (N)", "Notify Entity"}, enabled = {}}
local extras = {title = "EXTRAS", names = {"Copy Discord Link"}}
local sections = {esp, tps, fast, others, extras}

local categories = {
    Gofan = "Monster", BoogieDummy = "Mistery",
    Blocker_Dresser = "Furniture", Blocker_Desk = "Furniture",
    MainEntrance = "Exit",
    Blocker_Bed = "Hides", Blocker_Wardrobe = "Hides", Blocker_ShowerTub = "Hides",
}
local colors = {
    Monster = rgb(255, 97, 99), Mistery = rgb(183, 148, 245),
    Furniture = rgb(255, 195, 82), Exit = mint, Hides = rgb(134, 199, 255),
}
local destinations = {
    ["SAFE ZONE"] = Vector3.new(-68.89, 5.27, -21.56),
    ["EXIT ELEVATOR"] = Vector3.new(-57.39, 5.42, 20.74),
}

local targets = {}
local highlights = {}
local labelsGui = {}
local markerFolder = make("Folder", screen, {Name = "MapMarkers"})
local labelFolder = make("Folder", screen, {Name = "MapLabels"})

local function anchorOf(obj)
    if obj:IsA("BasePart") then return obj end
    if obj.PrimaryPart then return obj.PrimaryPart end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function updateMarker(obj)
    local category = categories[obj.Name]
    local enabled = targets[obj] and category and esp.enabled[category]
    if enabled and category == "Monster" then
        enabled = obj:IsA("Model") and obj:FindFirstAncestor("Monster") ~= nil
    end
    local anchor = enabled and anchorOf(obj)

    if not anchor then
        if highlights[obj] then highlights[obj]:Destroy() highlights[obj] = nil end
        if labelsGui[obj] then labelsGui[obj]:Destroy() labelsGui[obj] = nil end
        return
    end

    if not highlights[obj] then
        highlights[obj] = make("Highlight", markerFolder, {
            Name = obj.Name, Adornee = obj,
            FillTransparency = 0.65, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        })
    end
    highlights[obj].FillColor = colors[category]
    highlights[obj].OutlineColor = colors[category]

    if not labelsGui[obj] then
        local tag = make("BillboardGui", labelFolder, {
            Name = obj.Name, AlwaysOnTop = true,
            Size = UDim2.fromOffset(160, 22),
            StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0),
        })
        local caption = label(tag, "Caption", obj.Name, UDim2.new(), UDim2.fromScale(1, 1), colors[category], 13)
        caption.TextXAlignment = Enum.TextXAlignment.Center
        caption.TextStrokeTransparency = 0.2
        caption.TextStrokeColor3 = rgb(10, 12, 16)
        labelsGui[obj] = tag
    end
    labelsGui[obj].Adornee = anchor
end

local function refreshMarkers()
    for obj in pairs(targets) do updateMarker(obj) end
end

local function register(obj)
    if categories[obj.Name] and (obj:IsA("BasePart") or obj:IsA("Model")) then
        targets[obj] = true
        updateMarker(obj)
    end
end

local function changedPart(obj)
    if not obj:IsA("BasePart") then return end
    local parent = obj.Parent
    while parent and parent ~= Workspace do
        if targets[parent] then
            local model = parent
            task.defer(function() if alive and targets[model] then updateMarker(model) end end)
        end
        parent = parent.Parent
    end
end

track(Workspace.DescendantAdded:Connect(function(obj) register(obj) changedPart(obj) end))
track(Workspace.DescendantRemoving:Connect(function(obj)
    targets[obj] = nil
    if highlights[obj] then highlights[obj]:Destroy() highlights[obj] = nil end
    if labelsGui[obj] then labelsGui[obj]:Destroy() labelsGui[obj] = nil end
    changedPart(obj)
end))
for _, obj in ipairs(Workspace:GetDescendants()) do register(obj) end

local function getMonsterPosition()
    local monster = Workspace:FindFirstChild("Gofan", true)
    if monster then
        local anchor = anchorOf(monster)
        if anchor then return anchor.Position end
    end
    for obj in pairs(targets) do
        if categories[obj.Name] == "Monster" then
            local anchor = anchorOf(obj)
            if anchor then return anchor.Position end
        end
    end
    return nil
end

local rng = Random.new()
local lastTpTarget
local function teleport(name)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid or humanoid.Health <= 0 then
        notify("Wait for your character to spawn.")
        return
    end

    local spot = destinations[name]
    if name == "RANDOM TP" then
        local monsterPos = getMonsterPosition()
        local choices = {}
        local fallback = {}
        for obj in pairs(targets) do
            if categories[obj.Name] == "Furniture" and obj:IsDescendantOf(Workspace) and anchorOf(obj) then
                local anchor = anchorOf(obj)
                local distToMonster = monsterPos and (anchor.Position - monsterPos).Magnitude or math.huge
                local sameAsLast = obj == lastTpTarget
                local distToPlayer = (anchor.Position - hrp.Position).Magnitude
                if not sameAsLast and distToPlayer > 8 then
                    table.insert(fallback, {obj = obj, dist = distToMonster})
                    if distToMonster >= 120 then
                        table.insert(choices, obj)
                    end
                end
            end
        end
        if #choices == 0 then
            if #fallback == 0 then
                notify("No safe furniture loaded.")
                return
            end
            table.sort(fallback, function(a, b) return a.dist > b.dist end)
            choices = {}
            for i = 1, math.min(5, #fallback) do
                table.insert(choices, fallback[i].obj)
            end
        end
        local obj = choices[rng:NextInteger(1, #choices)]
        lastTpTarget = obj
        local cf, size
        if obj:IsA("Model") then cf, size = obj:GetBoundingBox()
        else cf, size = obj.CFrame, obj.Size end

        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char, obj}
        params.RespectCanCollide = true

        local charCF, charSize = char:GetBoundingBox()
        local lift = hrp.Position.Y - (charCF.Position.Y - charSize.Y * 0.5)
        local gap = math.max(charSize.X, charSize.Z) * 0.5 + 1

        local found = false
        for _, edge in ipairs({
            Vector3.new(0, 0, size.Z / 2 + gap),
            Vector3.new(0, 0, -size.Z / 2 - gap),
            Vector3.new(size.X / 2 + gap, 0, 0),
            Vector3.new(-size.X / 2 - gap, 0, 0),
        }) do
            local side = cf:PointToWorldSpace(edge)
            local up = size.Y / 2 + 3
            local hit = Workspace:Raycast(side + Vector3.yAxis * up, -Vector3.yAxis * (up + 12), params)
            if hit and hit.Normal.Y > 0.65 then
                spot = hit.Position + Vector3.yAxis * (lift + 0.15)
                found = true
                break
            end
        end
        if not found then notify("No floor found next to furniture.") return end
    end

    if spot then
        char:PivotTo(char:GetPivot() + (spot - hrp.Position))
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local noclipEnabled = false
local noclipConnection
local function setNoclip(state)
    noclipEnabled = state
    others.enabled["Noclip (N)"] = state
    if state then
        if not noclipConnection then
            noclipConnection = RunService.Stepped:Connect(function()
                if not noclipEnabled then return end
                local char = player.Character
                if not char then return end
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end)
        end
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        local char = player.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

local notifyEntityEnabled = false
local notifyEntityConnection
local lastEntityNotify = 0
local function setNotifyEntity(state)
    notifyEntityEnabled = state
    others.enabled["Notify Entity"] = state
    if state then
        if not notifyEntityConnection then
            notifyEntityConnection = RunService.Heartbeat:Connect(function()
                if not notifyEntityEnabled then return end
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local monsterPos = getMonsterPosition()
                if not monsterPos then return end
                local dist = (monsterPos - hrp.Position).Magnitude
                local now = os.clock()
                if dist <= 120 and now - lastEntityNotify >= 5 then
                    lastEntityNotify = now
                    notify(("Monster nearby: Gofan · %d studs"):format(math.floor(dist + 0.5)))
                end
            end)
        end
    else
        if notifyEntityConnection then
            notifyEntityConnection:Disconnect()
            notifyEntityConnection = nil
        end
    end
end

local nav = scroll(body, "Sections")
nav.Position = UDim2.fromOffset(6, 6)
nav.Size = UDim2.new(0.36, -8, 1, -36)
local options = scroll(body, "Options")
options.Position = UDim2.new(0.36, 2, 0, 6)
options.Size = UDim2.new(0.64, -8, 1, -36)

local footer = label(body, "Controls", "", UDim2.new(0, 8, 1, -26), UDim2.new(1, -16, 0, 24), paper, 11)
footer.BackgroundColor3 = rgb(16, 23, 28)
footer.BackgroundTransparency = 0.15
footer.TextXAlignment = Enum.TextXAlignment.Center
fitText(footer, 11)

local reopen = textButton(root, "OpenMenu", "Open Menu (O)")
reopen.Position = UDim2.fromOffset(8, 8)
reopen.Size = UDim2.fromOffset(120, 40)
reopen.Visible = false

local mobileHide = textButton(root, "MobileHide", "Hide UI")
mobileHide.AnchorPoint = Vector2.new(1, 0)
mobileHide.Position = UDim2.new(1, -8, 0, 8)
mobileHide.Size = UDim2.fromOffset(80, 36)
mobileHide.Visible = UserInputService.TouchEnabled

local active, selected = 1, 1
local rows, navButtons = {}, {}
local ROW = 46
local hint = "1–5 Section · ↑ ↓ Row · L Select · O Hide/Show · N Noclip"
footer.Text = hint

local DISCORD_LINK = "https://discord.gg/gkf8sW7sYK"
local copyBox = make("TextBox", body, {
    Name = "DiscordLink", Text = DISCORD_LINK,
    ClearTextOnFocus = false, TextEditable = true, Visible = false,
    TextColor3 = ink, BackgroundColor3 = mint, TextSize = 13,
    Size = UDim2.new(0.64, -10, 0, 32), Position = UDim2.new(0.36, 3, 0, 56), ZIndex = 8,
})
corner(copyBox, 6)

local function copyToClipboard(text)
    if typeof(setclipboard) == "function" then
        local ok = pcall(setclipboard, text)
        if ok then return true end
    end
    if typeof(Clipboard) == "table" and typeof(Clipboard.set) == "function" then
        local ok = pcall(Clipboard.set, text)
        if ok then return true end
    end
    if typeof(toclipboard) == "function" then
        local ok = pcall(toclipboard, text)
        if ok then return true end
    end
    return false
end

local function showLink()
    copyBox.Text = DISCORD_LINK
    copyBox.Visible = true
    copyBox:CaptureFocus()
    copyBox.CursorPosition = #copyBox.Text + 1
    copyBox.SelectionStart = 1
    footer.Text = "Ctrl+C / ⌘C to copy · Enter to return"
    if copyToClipboard(DISCORD_LINK) then
        notify("Link copied to clipboard.")
    else
        notify("Copy the text manually (Ctrl+C).")
    end
end
local function closeLink()
    copyBox.Visible = false
    footer.Text = hint
end
copyBox.FocusLost:Connect(closeLink)

local function ensureVisible(scroller, index)
    if index <= 0 then return end
    local top = (index - 1) * ROW
    local view = scroller.AbsoluteWindowSize.Y / math.max(0.1, panelScale.Scale)
    local y = scroller.CanvasPosition.Y
    if top < y then y = top elseif top + ROW > y + view then y = top + ROW - view end
    scroller.CanvasPosition = Vector2.new(0, math.max(0, y))
end

local function paintRow(i)
    local row = rows[i]
    if not row then return end
    local rule = sections[active]
    local on = rule.enabled and rule.enabled[row.name]
    row.button.Text = rule == tps and "TP" or rule == extras and "LINK" or (on and "ON" or "OFF")
    row.button.BackgroundColor3 = (on or not rule.enabled) and mint or rgb(56, 66, 70)
    row.button.TextColor3 = (on or not rule.enabled) and ink or paper
    row.frame.BackgroundColor3 = i == selected and rgb(40, 72, 65) or rgb(19, 27, 32)
    row.edge.Color = i == selected and rgb(183, 166, 231) or rgb(90, 96, 119)
    row.edge.Transparency = i == selected and 0.25 or 0.76
    row.label.Font = i == selected and Enum.Font.GothamBold or Enum.Font.GothamMedium
end

local function selectRow(index, reveal)
    if #rows == 0 then selected = 0 return end
    local old = selected
    selected = math.clamp(index, 1, #rows)
    paintRow(old)
    paintRow(selected)
    if reveal then ensureVisible(options, selected) end
end

local function activate(index)
    local row = rows[index]
    if not row then return end
    selectRow(index, false)
    local rule = sections[active]
    if rule == tps then
        teleport(row.name)
    elseif rule == extras then
        showLink()
    elseif rule == others then
        if row.name == "Noclip (N)" then
            setNoclip(not noclipEnabled)
        elseif row.name == "Notify Entity" then
            setNotifyEntity(not notifyEntityEnabled)
        end
        paintRow(index)
    else
        rule.enabled[row.name] = not rule.enabled[row.name]
        if rule == esp then refreshMarkers() end
        paintRow(index)
    end
end

local function addRow(name)
    local index = #rows + 1
    local frame = textButton(options, "Row", "")
    frame.Position = UDim2.fromOffset(1, (index - 1) * ROW + 1)
    frame.Size = UDim2.new(1, -7, 0, ROW - 3)
    frame.AutoButtonColor = false
    local edge = stroke(frame, mint, 1)
    local caption = label(frame, "Name", name, UDim2.fromOffset(7, 0),
        UDim2.new(1, -61, 1, 0), paper, 13)
    caption.TextWrapped = true
    fitText(caption, 13)
    local button = textButton(frame, "Action", "")
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, -6, 0.5, 0)
    button.Size = UDim2.fromOffset(43, 24)
    button.TextSize = 11
    rows[index] = {name = name, frame = frame, button = button, label = caption, edge = edge}
    frame.Activated:Connect(function() activate(index) end)
    button.Activated:Connect(function() activate(index) end)
    paintRow(index)
end

local function rebuild()
    for _, row in ipairs(rows) do row.frame:Destroy() end
    table.clear(rows)
    selected = 1
    for _, name in ipairs(sections[active].names) do addRow(name) end
    options.CanvasSize = UDim2.fromOffset(0, #rows * ROW)
    options.CanvasPosition = Vector2.zero
end

local function bulkButton(caption, side, enabled)
    local button = textButton(body, enabled and "EnableAll" or "DisableAll", caption)
    button.Position = UDim2.new(0.36 + side * 0.32, 2, 0, 6)
    button.Size = UDim2.new(0.32, -6, 0, 24)
    button.BackgroundColor3 = enabled and mint or Color3.fromRGB(58, 41, 45)
    button.TextColor3 = enabled and ink or paper
    fitText(button, 13)
    button.Activated:Connect(function()
        local rule = sections[active]
        if not rule.enabled then return end
        for index, row in ipairs(rows) do
            rule.enabled[row.name] = enabled
            paintRow(index)
        end
        if rule == esp then refreshMarkers() end
        if rule == others then
            setNoclip(enabled)
            setNotifyEntity(enabled)
            rebuild()
        end
    end)
    return button
end
local enableAll = bulkButton("Enable All", 0, true)
local disableAll = bulkButton("Disable All", 1, false)

local function switchSection(index)
    if not sections[index] then return end
    closeLink()
    active = index
    local hasToggles = sections[index].enabled ~= nil
    enableAll.Visible = hasToggles
    disableAll.Visible = hasToggles
    local toolbarHeight = hasToggles and 28 or 0
    options.Position = UDim2.new(0.36, 2, 0, 6 + toolbarHeight)
    options.Size = UDim2.new(0.64, -8, 1, -36 - toolbarHeight)
    for i, button in ipairs(navButtons) do
        button.BackgroundColor3 = i == index and rgb(199, 186, 237) or rgb(29, 32, 46)
        button.Caption.TextColor3 = i == index and ink or paper
        button.Shortcut.TextColor3 = i == index and rgb(68, 56, 90) or rgb(192, 183, 216)
    end
    ensureVisible(nav, index)
    rebuild()
end

for i, rule in ipairs(sections) do
    local button = textButton(nav, "Section" .. i, "")
    local keyLabel = label(button, "Shortcut", tostring(i), UDim2.fromOffset(4, 0),
        UDim2.new(0, 22, 1, 0), rgb(192, 183, 216), 11)
    keyLabel.Font = Enum.Font.Code
    keyLabel.TextXAlignment = Enum.TextXAlignment.Center
    local sectionLabel = label(button, "Caption", rule.title, UDim2.fromOffset(29, 0),
        UDim2.new(1, -34, 1, 0), paper, 13)
    sectionLabel.TextWrapped = true
    fitText(sectionLabel, 13)
    button.Position = UDim2.fromOffset(1, (i - 1) * ROW + 1)
    button.Size = UDim2.new(1, -7, 0, ROW - 3)
    button.TextWrapped = true
    fitText(button, 13)
    button.Activated:Connect(function() switchSection(i) end)
    navButtons[i] = button
end
nav.CanvasSize = UDim2.fromOffset(0, #sections * ROW)
switchSection(1)

local function setPanelVisible(visible)
    panel.Visible = visible
    reopen.Visible = not visible and not UserInputService.TouchEnabled
    mobileHide.Visible = visible and UserInputService.TouchEnabled
    stopDrag()
end
reopen.Activated:Connect(function() setPanelVisible(true) end)
mobileHide.Activated:Connect(function() setPanelVisible(false) end)

local noclipButton = textButton(root, "MobileNoclip", "Noclip")
noclipButton.AnchorPoint = Vector2.new(1, 0)
noclipButton.Position = UDim2.new(1, -8, 0, 52)
noclipButton.Size = UDim2.fromOffset(80, 36)
noclipButton.Visible = UserInputService.TouchEnabled
noclipButton.Activated:Connect(function()
    setNoclip(not noclipEnabled)
    noclipButton.BackgroundColor3 = noclipEnabled and mint or rgb(19, 30, 35)
    noclipButton.TextColor3 = noclipEnabled and ink or paper
end)

local digits = {}
local bindings = {
    Enum.KeyCode.O, Enum.KeyCode.P, Enum.KeyCode.R, Enum.KeyCode.L,
    Enum.KeyCode.N, Enum.KeyCode.Up, Enum.KeyCode.Down,
}
for i, name in ipairs({"One", "Two", "Three", "Four", "Five"}) do
    for _, key in ipairs({Enum.KeyCode[name], Enum.KeyCode["Keypad" .. name]}) do
        digits[key] = i
        table.insert(bindings, key)
    end
end

local actionName = "NazunaMAP5Menu"
local function handleKey(_, state, input)
    local pass = Enum.ContextActionResult.Pass
    if state ~= Enum.UserInputState.Begin then return pass end
    if UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen then return pass end

    local key = input.KeyCode

    if key == Enum.KeyCode.O then
        setPanelVisible(not panel.Visible)
        return Enum.ContextActionResult.Sink
    end

    if key == Enum.KeyCode.N then
        setNoclip(not noclipEnabled)
        noclipButton.BackgroundColor3 = noclipEnabled and mint or rgb(19, 30, 35)
        noclipButton.TextColor3 = noclipEnabled and ink or paper
        if sections[active] == others then rebuild() end
        return Enum.ContextActionResult.Sink
    end

    if key == Enum.KeyCode.P and fast.enabled[fast.names[1]] then
        teleport("SAFE ZONE")
        return Enum.ContextActionResult.Sink
    elseif key == Enum.KeyCode.R and fast.enabled[fast.names[2]] then
        teleport("RANDOM TP")
        return Enum.ContextActionResult.Sink
    end

    if not panel.Visible or minimized then return pass end

    if digits[key] then switchSection(digits[key])
    elseif key == Enum.KeyCode.Up then selectRow(selected - 1, true)
    elseif key == Enum.KeyCode.Down then selectRow(selected + 1, true)
    elseif key == Enum.KeyCode.L then activate(selected)
    else return pass end
    return Enum.ContextActionResult.Sink
end
ContextActionService:BindActionAtPriority(actionName, handleKey, false,
    Enum.ContextActionPriority.High.Value + 1, table.unpack(bindings))

onShutdown = function()
    ContextActionService:UnbindAction(actionName)
    if noclipConnection then noclipConnection:Disconnect() end
    if notifyEntityConnection then notifyEntityConnection:Disconnect() end
    if currentAlert then currentAlert:Destroy() end
end

task.defer(function()
    task.wait(0.35)
    notify("Press O to hide/show the menu. P = Safe Zone · R = Random TP · N = Noclip.")
end)
