-- Rayfield UI Library - Complete and Optimized
-- Supports: Window, Tabs, Groupboxes, Toggles, Sliders, Dropdowns, Inputs, Buttons, ColorPickers, KeyPickers, Labels, Dividers, DependencyBoxes, Tabboxes

local Rayfield = {
    Registry = {},
    RegistryMap = {},
    DependencyBoxes = {},
    Signals = {},
    OpenedFrames = {},
    Toggles = {},
    Options = {},
    NotifyOnError = true,
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local CoreGui = game:GetService("CoreGui")
local Teams = game:GetService("Teams")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = CoreGui

Rayfield.ScreenGui = ScreenGui
Rayfield.Font = Enum.Font.Code
Rayfield.FontColor = Color3.fromRGB(255, 255, 255)
Rayfield.MainColor = Color3.fromRGB(28, 28, 28)
Rayfield.BackgroundColor = Color3.fromRGB(20, 20, 20)
Rayfield.AccentColor = Color3.fromRGB(0, 85, 255)
Rayfield.OutlineColor = Color3.fromRGB(50, 50, 50)
Rayfield.RiskColor = Color3.fromRGB(255, 50, 50)
Rayfield.Black = Color3.new(0, 0, 0)
Rayfield.AccentColorDark = Rayfield:GetDarkerColor(Rayfield.AccentColor)

function Rayfield:GetDarkerColor(color)
    local h, s, v = Color3.toHSV(color)
    return Color3.fromHSV(h, s, v / 1.5)
end

function Rayfield:GetTextBounds(text, font, size, resolution)
    if not text or text == "" then return 0, 0 end
    local bounds = TextService:GetTextSize(tostring(text), size, font, resolution or Vector2.new(1920, 1080))
    return bounds.X, bounds.Y
end

function Rayfield:MapValue(value, minA, maxA, minB, maxB)
    return ((value - minA) / (maxA - minA)) * (maxB - minB) + minB
end

function Rayfield:SafeCallback(fn, ...)
    if not fn then return end
    if not Rayfield.NotifyOnError then return fn(...) end
    local ok, err = pcall(fn, ...)
    if not ok then
        Rayfield:Notify(err, 3)
    end
end

function Rayfield:Create(class, properties)
    local inst = type(class) == "string" and Instance.new(class) or class
    for k, v in pairs(properties or {}) do
        inst[k] = v
    end
    return inst
end

function Rayfield:CreateLabel(properties, isHud)
    local label = Rayfield:Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Rayfield.Font,
        TextColor3 = Rayfield.FontColor,
        TextSize = 16,
        TextStrokeTransparency = 0,
    })
    Rayfield:Create("UIStroke", {
        Color = Color3.new(0, 0, 0),
        Thickness = 1,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = label,
    })
    Rayfield:AddToRegistry(label, { TextColor3 = "FontColor" }, isHud)
    return Rayfield:Create(label, properties)
end

function Rayfield:ApplyTextStroke(inst)
    inst.TextStrokeTransparency = 1
    Rayfield:Create("UIStroke", {
        Color = Color3.new(0, 0, 0),
        Thickness = 1,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = inst,
    })
end

function Rayfield:AddToRegistry(instance, properties, isHud)
    if not instance then return end
    local data = { Instance = instance, Properties = properties }
    table.insert(Rayfield.Registry, data)
    Rayfield.RegistryMap[instance] = data
    if isHud then
        if not Rayfield.HudRegistry then Rayfield.HudRegistry = {} end
        table.insert(Rayfield.HudRegistry, data)
    end
end

function Rayfield:RemoveFromRegistry(instance)
    if not instance then return end
    local data = Rayfield.RegistryMap[instance]
    if not data then return end
    for i = #Rayfield.Registry, 1, -1 do
        if Rayfield.Registry[i] == data then
            table.remove(Rayfield.Registry, i)
        end
    end
    Rayfield.RegistryMap[instance] = nil
end

function Rayfield:UpdateColors()
    for _, obj in ipairs(Rayfield.Registry) do
        if obj and obj.Instance and obj.Instance.Parent then
            for prop, colorIdx in pairs(obj.Properties) do
                if type(colorIdx) == "string" then
                    obj.Instance[prop] = Rayfield[colorIdx]
                elseif type(colorIdx) == "function" then
                    obj.Instance[prop] = colorIdx()
                end
            end
        end
    end
end

function Rayfield:GiveSignal(signal)
    if signal then table.insert(Rayfield.Signals, signal) end
end

function Rayfield:Unload()
    for i = #Rayfield.Signals, 1, -1 do
        local s = table.remove(Rayfield.Signals, i)
        pcall(s.Disconnect, s)
    end
    if Rayfield.OnUnload then Rayfield.OnUnload() end
    pcall(ScreenGui.Destroy, ScreenGui)
end

function Rayfield:OnUnload(callback)
    Rayfield.OnUnload = callback
end

function Rayfield:MakeDraggable(frame, cutoff)
    frame.Active = true
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local offset = Vector2.new(
                Mouse.X - frame.AbsolutePosition.X,
                Mouse.Y - frame.AbsolutePosition.Y
            )
            if offset.Y > (cutoff or 40) then return end
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                frame.Position = UDim2.new(
                    0, Mouse.X - offset.X + frame.Size.X.Offset * frame.AnchorPoint.X,
                    0, Mouse.Y - offset.Y + frame.Size.Y.Offset * frame.AnchorPoint.Y
                )
                RunService.RenderStepped:Wait()
            end
        end
    end)
end

function Rayfield:MouseIsOverOpenedFrame()
    for frame in pairs(Rayfield.OpenedFrames) do
        if not frame or not frame.Parent then
            Rayfield.OpenedFrames[frame] = nil
            continue
        end
        local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
        if Mouse.X >= pos.X and Mouse.X <= pos.X + size.X and Mouse.Y >= pos.Y and Mouse.Y <= pos.Y + size.Y then
            return true
        end
    end
    return false
end

function Rayfield:IsMouseOverFrame(frame)
    if not frame then return false end
    local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
    return Mouse.X >= pos.X and Mouse.X <= pos.X + size.X and Mouse.Y >= pos.Y and Mouse.Y <= pos.Y + size.Y
end

function Rayfield:AddToolTip(text, hover)
    local x, y = Rayfield:GetTextBounds(text, Rayfield.Font, 14)
    local tooltip = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        Size = UDim2.fromOffset(x + 5, y + 4),
        ZIndex = 100,
        Parent = Rayfield.ScreenGui,
        Visible = false,
    })
    local label = Rayfield:CreateLabel({
        Position = UDim2.fromOffset(3, 1),
        Size = UDim2.fromOffset(x, y),
        TextSize = 14,
        Text = text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = tooltip.ZIndex + 1,
        Parent = tooltip,
    })
    Rayfield:AddToRegistry(tooltip, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    Rayfield:AddToRegistry(label, { TextColor3 = "FontColor" })
    local hovering = false
    hover.MouseEnter:Connect(function()
        if Rayfield:MouseIsOverOpenedFrame() then return end
        hovering = true
        tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        tooltip.Visible = true
        while hovering do
            RunService.Heartbeat:Wait()
            tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        end
    end)
    hover.MouseLeave:Connect(function()
        hovering = false
        tooltip.Visible = false
    end)
end

function Rayfield:OnHighlight(highlightInst, target, onProps, offProps)
    highlightInst.MouseEnter:Connect(function()
        for prop, idx in pairs(onProps) do
            target[prop] = Rayfield[idx] or idx
            local reg = Rayfield.RegistryMap[target]
            if reg and reg.Properties[prop] then
                reg.Properties[prop] = idx
            end
        end
    end)
    highlightInst.MouseLeave:Connect(function()
        for prop, idx in pairs(offProps) do
            target[prop] = Rayfield[idx] or idx
            local reg = Rayfield.RegistryMap[target]
            if reg and reg.Properties[prop] then
                reg.Properties[prop] = idx
            end
        end
    end)
end

function Rayfield:UpdateDependencyBoxes()
    for _, box in ipairs(Rayfield.DependencyBoxes) do
        if box and box.Update then box:Update() end
    end
end

function Rayfield:AttemptSave()
    if Rayfield.SaveManager then
        Rayfield.SaveManager:Save()
    end
end

function Rayfield:Notify(text, time)
    local x, y = Rayfield:GetTextBounds(text, Rayfield.Font, 14)
    y = y + 7
    
    local outer = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 100, 0, 10),
        Size = UDim2.new(0, 0, 0, y),
        ClipsDescendants = true,
        ZIndex = 100,
        Parent = Rayfield.NotificationArea,
    })
    
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 101,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" }, true)
    
    local frame = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 102,
        Parent = inner,
    })
    
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Rayfield:GetDarkerColor(Rayfield.MainColor)),
            ColorSequenceKeypoint.new(1, Rayfield.MainColor),
        }),
        Rotation = -90,
        Parent = frame,
    })
    
    Rayfield:CreateLabel({
        Position = UDim2.new(0, 4, 0, 0),
        Size = UDim2.new(1, -4, 1, 0),
        Text = text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 14,
        ZIndex = 103,
        Parent = frame,
    })
    
    local colorBar = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.AccentColor,
        BorderSizePixel = 0,
        Position = UDim2.new(0, -1, 0, -1),
        Size = UDim2.new(0, 3, 1, 2),
        ZIndex = 104,
        Parent = outer,
    })
    Rayfield:AddToRegistry(colorBar, { BackgroundColor3 = "AccentColor" }, true)
    
    pcall(outer.TweenSize, outer, UDim2.new(0, x + 12, 0, y), "Out", "Quad", 0.4, true)
    
    task.spawn(function()
        wait(time or 5)
        pcall(outer.TweenSize, outer, UDim2.new(0, 0, 0, y), "Out", "Quad", 0.4, true)
        wait(0.4)
        pcall(outer.Destroy, outer)
    end)
end

function Rayfield:SetWatermarkVisibility(bool)
    if Rayfield.Watermark then
        Rayfield.Watermark.Visible = bool
    end
end

function Rayfield:SetWatermark(text)
    if not Rayfield.Watermark or not Rayfield.WatermarkText then return end
    local x, y = Rayfield:GetTextBounds(text, Rayfield.Font, 14)
    Rayfield.Watermark.Size = UDim2.new(0, x + 15, 0, y * 1.5 + 3)
    Rayfield:SetWatermarkVisibility(true)
    Rayfield.WatermarkText.Text = text
end

local BaseAddons = {}

function BaseAddons:AddColorPicker(idx, info)
    assert(info.Default, "AddColorPicker: Missing default value")
    local toggleLabel = self.TextLabel
    
    local picker = {
        Value = info.Default,
        Transparency = info.Transparency or 0,
        Type = "ColorPicker",
        Title = info.Title or "Color picker",
        Callback = info.Callback or function() end,
    }
    
    function picker:SetHSVFromRGB(color)
        local h, s, v = Color3.toHSV(color)
        picker.Hue = h
        picker.Sat = s
        picker.Vib = v
    end
    picker:SetHSVFromRGB(picker.Value)
    
    local display = Rayfield:Create("Frame", {
        BackgroundColor3 = picker.Value,
        BorderColor3 = Rayfield:GetDarkerColor(picker.Value),
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(0, 28, 0, 14),
        ZIndex = 6,
        Parent = toggleLabel,
    })
    
    if info.Transparency then
        Rayfield:Create("ImageLabel", {
            BorderSizePixel = 0,
            Size = UDim2.new(0, 27, 0, 13),
            ZIndex = 5,
            Image = "http://www.roblox.com/asset/?id=12977615774",
            Parent = display,
        })
    end
    
    local frameOuter = Rayfield:Create("Frame", {
        Name = "Color",
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.fromOffset(display.AbsolutePosition.X, display.AbsolutePosition.Y + 18),
        Size = UDim2.fromOffset(230, info.Transparency and 271 or 253),
        Visible = false,
        ZIndex = 15,
        Parent = ScreenGui,
    })
    
    display:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        frameOuter.Position = UDim2.fromOffset(display.AbsolutePosition.X, display.AbsolutePosition.Y + 18)
    end)
    
    local frameInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 16,
        Parent = frameOuter,
    })
    Rayfield:AddToRegistry(frameInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
    
    local highlight = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        ZIndex = 17,
        Parent = frameInner,
    })
    Rayfield:AddToRegistry(highlight, { BackgroundColor3 = "AccentColor" })
    
    local satMapOuter = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 4, 0, 25),
        Size = UDim2.new(0, 200, 0, 200),
        ZIndex = 17,
        Parent = frameInner,
    })
    
    local satMapInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 18,
        Parent = satMapOuter,
    })
    Rayfield:AddToRegistry(satMapInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
    
    local satMap = Rayfield:Create("ImageLabel", {
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 18,
        Image = "rbxassetid://4155801252",
        Parent = satMapInner,
    })
    
    local cursorOuter = Rayfield:Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.new(0, 6, 0, 6),
        BackgroundTransparency = 1,
        Image = "http://www.roblox.com/asset/?id=9619665977",
        ImageColor3 = Color3.new(0, 0, 0),
        ZIndex = 19,
        Parent = satMap,
    })
    
    Rayfield:Create("ImageLabel", {
        Size = UDim2.new(0, 4, 0, 4),
        Position = UDim2.new(0, 1, 0, 1),
        BackgroundTransparency = 1,
        Image = "http://www.roblox.com/asset/?id=9619665977",
        ZIndex = 20,
        Parent = cursorOuter,
    })
    
    local hueOuter = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 208, 0, 25),
        Size = UDim2.new(0, 15, 0, 200),
        ZIndex = 17,
        Parent = frameInner,
    })
    
    local hueInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 18,
        Parent = hueOuter,
    })
    
    local hueCursor = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        AnchorPoint = Vector2.new(0, 0.5),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(1, 0, 0, 1),
        ZIndex = 18,
        Parent = hueInner,
    })
    
    local sequence = {}
    for h = 0, 1, 0.1 do
        table.insert(sequence, ColorSequenceKeypoint.new(h, Color3.fromHSV(h, 1, 1)))
    end
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new(sequence),
        Rotation = 90,
        Parent = hueInner,
    })
    
    local hexOuter = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.fromOffset(4, 228),
        Size = UDim2.new(0.5, -6, 0, 20),
        ZIndex = 18,
        Parent = frameInner,
    })
    
    local hexInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 18,
        Parent = hexOuter,
    })
    Rayfield:AddToRegistry(hexInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
        }),
        Rotation = 90,
        Parent = hexInner,
    })
    
    local hexBox = Rayfield:Create("TextBox", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 5, 0, 0),
        Size = UDim2.new(1, -5, 1, 0),
        Font = Rayfield.Font,
        PlaceholderColor3 = Color3.fromRGB(190, 190, 190),
        PlaceholderText = "Hex color",
        Text = "#FFFFFF",
        TextColor3 = Rayfield.FontColor,
        TextSize = 14,
        TextStrokeTransparency = 0,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 20,
        Parent = hexInner,
    })
    Rayfield:ApplyTextStroke(hexBox)
    Rayfield:AddToRegistry(hexBox, { TextColor3 = "FontColor" })
    
    local rgbOuter = hexOuter:Clone()
    rgbOuter.Position = UDim2.new(0.5, 2, 0, 228)
    rgbOuter.Size = UDim2.new(0.5, -6, 0, 20)
    rgbOuter.Parent = frameInner
    
    local rgbBox = rgbOuter:FindFirstChildWhichIsA("TextBox") or (rgbOuter:FindFirstChild("Frame") and rgbOuter.Frame:FindFirstChild("TextBox"))
    if rgbBox then
        rgbBox.Text = "255, 255, 255"
        rgbBox.PlaceholderText = "RGB color"
        rgbBox.TextColor3 = Rayfield.FontColor
        Rayfield:AddToRegistry(rgbBox, { TextColor3 = "FontColor" })
    end
    
    local transBox, transCursor
    if info.Transparency then
        local transOuter = Rayfield:Create("Frame", {
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(4, 251),
            Size = UDim2.new(1, -8, 0, 15),
            ZIndex = 19,
            Parent = frameInner,
        })
        transBox = Rayfield:Create("Frame", {
            BackgroundColor3 = picker.Value,
            BorderColor3 = Rayfield.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 19,
            Parent = transOuter,
        })
        Rayfield:AddToRegistry(transBox, { BorderColor3 = "OutlineColor" })
        Rayfield:Create("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Image = "http://www.roblox.com/asset/?id=12978095818",
            ZIndex = 20,
            Parent = transBox,
        })
        transCursor = Rayfield:Create("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            AnchorPoint = Vector2.new(0.5, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            ZIndex = 21,
            Parent = transBox,
        })
    end
    
    Rayfield:CreateLabel({
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.fromOffset(5, 5),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 14,
        Text = picker.Title,
        TextWrapped = false,
        ZIndex = 16,
        Parent = frameInner,
    })
    
    function picker:Display()
        picker.Value = Color3.fromHSV(picker.Hue, picker.Sat, picker.Vib)
        satMap.BackgroundColor3 = Color3.fromHSV(picker.Hue, 1, 1)
        display.BackgroundColor3 = picker.Value
        display.BackgroundTransparency = picker.Transparency
        display.BorderColor3 = Rayfield:GetDarkerColor(picker.Value)
        if transBox then
            transBox.BackgroundColor3 = picker.Value
            transCursor.Position = UDim2.new(1 - picker.Transparency, 0, 0, 0)
        end
        cursorOuter.Position = UDim2.new(picker.Sat, 0, 1 - picker.Vib, 0)
        hueCursor.Position = UDim2.new(0, 0, picker.Hue, 0)
        hexBox.Text = "#" .. picker.Value:ToHex()
        if rgbBox then
            rgbBox.Text = table.concat({ math.floor(picker.Value.R * 255), math.floor(picker.Value.G * 255), math.floor(picker.Value.B * 255) }, ", ")
        end
        Rayfield:SafeCallback(picker.Callback, picker.Value)
        Rayfield:SafeCallback(picker.Changed, picker.Value)
    end
    
    function picker:OnChanged(func)
        picker.Changed = func
        func(picker.Value)
    end
    
    function picker:Show()
        for f in pairs(Rayfield.OpenedFrames) do
            if f and f.Name == "Color" then
                f.Visible = false
                Rayfield.OpenedFrames[f] = nil
            end
        end
        frameOuter.Visible = true
        Rayfield.OpenedFrames[frameOuter] = true
    end
    
    function picker:Hide()
        frameOuter.Visible = false
        Rayfield.OpenedFrames[frameOuter] = nil
    end
    
    function picker:SetValue(hsv, trans)
        picker.Transparency = trans or 0
        picker:SetHSVFromRGB(Color3.fromHSV(hsv[1], hsv[2], hsv[3]))
        picker:Display()
    end
    
    function picker:SetValueRGB(color, trans)
        picker.Transparency = trans or 0
        picker:SetHSVFromRGB(color)
        picker:Display()
    end
    
    satMap.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local minX = satMap.AbsolutePosition.X
                local maxX = minX + satMap.AbsoluteSize.X
                local minY = satMap.AbsolutePosition.Y
                local maxY = minY + satMap.AbsoluteSize.Y
                picker.Sat = (math.clamp(Mouse.X, minX, maxX) - minX) / (maxX - minX)
                picker.Vib = 1 - ((math.clamp(Mouse.Y, minY, maxY) - minY) / (maxY - minY))
                picker:Display()
                RunService.RenderStepped:Wait()
            end
            Rayfield:AttemptSave()
        end
    end)
    
    hueInner.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local minY = hueInner.AbsolutePosition.Y
                local maxY = minY + hueInner.AbsoluteSize.Y
                picker.Hue = (math.clamp(Mouse.Y, minY, maxY) - minY) / (maxY - minY)
                picker:Display()
                RunService.RenderStepped:Wait()
            end
            Rayfield:AttemptSave()
        end
    end)
    
    if transBox then
        transBox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local minX = transBox.AbsolutePosition.X
                    local maxX = minX + transBox.AbsoluteSize.X
                    picker.Transparency = 1 - ((math.clamp(Mouse.X, minX, maxX) - minX) / (maxX - minX))
                    picker:Display()
                    RunService.RenderStepped:Wait()
                end
                Rayfield:AttemptSave()
            end
        end)
    end
    
    hexBox.FocusLost:Connect(function(enter)
        if enter then
            local ok, res = pcall(Color3.fromHex, hexBox.Text)
            if ok and typeof(res) == "Color3" then
                picker.Hue, picker.Sat, picker.Vib = Color3.toHSV(res)
            end
        end
        picker:Display()
    end)
    
    if rgbBox then
        rgbBox.FocusLost:Connect(function(enter)
            if enter then
                local r, g, b = rgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
                if r and g and b then
                    picker.Hue, picker.Sat, picker.Vib = Color3.toHSV(Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)))
                end
            end
            picker:Display()
        end)
    end
    
    display.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
            if frameOuter.Visible then picker:Hide() else picker:Show() end
        end
    end)
    
    Rayfield:GiveSignal(UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if frameOuter.Visible then
                local pos, size = frameOuter.AbsolutePosition, frameOuter.AbsoluteSize
                if Mouse.X < pos.X or Mouse.X > pos.X + size.X or Mouse.Y < pos.Y - 20 or Mouse.Y > pos.Y + size.Y then
                    picker:Hide()
                end
            end
        end
    end))
    
    picker:Display()
    Rayfield.Options[idx] = picker
    return self
end

function BaseAddons:AddKeyPicker(idx, info)
    assert(info.Default, "AddKeyPicker: Missing default value")
    local toggleLabel = self.TextLabel
    
    local picker = {
        Value = info.Default,
        Toggled = false,
        Mode = info.Mode or "Toggle",
        Type = "KeyPicker",
        Callback = info.Callback or function() end,
        ChangedCallback = info.ChangedCallback or function() end,
        SyncToggleState = info.SyncToggleState or false,
    }
    
    if picker.SyncToggleState then
        info.Modes = { "Toggle" }
        info.Mode = "Toggle"
    end
    
    local pickOuter = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(0, 28, 0, 15),
        ZIndex = 6,
        Parent = toggleLabel,
    })
    
    local pickInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 7,
        Parent = pickOuter,
    })
    Rayfield:AddToRegistry(pickInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
    
    local displayLabel = Rayfield:CreateLabel({
        Size = UDim2.new(1, 0, 1, 0),
        TextSize = 13,
        Text = info.Default,
        TextWrapped = true,
        ZIndex = 8,
        Parent = pickInner,
    })
    
    local modeOuter = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.fromOffset(toggleLabel.AbsolutePosition.X + toggleLabel.AbsoluteSize.X + 4, toggleLabel.AbsolutePosition.Y + 1),
        Size = UDim2.new(0, 60, 0, 45 + 2),
        Visible = false,
        ZIndex = 14,
        Parent = ScreenGui,
    })
    
    toggleLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        modeOuter.Position = UDim2.fromOffset(toggleLabel.AbsolutePosition.X + toggleLabel.AbsoluteSize.X + 4, toggleLabel.AbsolutePosition.Y + 1)
    end)
    
    local modeInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 15,
        Parent = modeOuter,
    })
    Rayfield:AddToRegistry(modeInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
    Rayfield:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = modeInner,
    })
    
    local containerLabel = Rayfield:CreateLabel({
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 18),
        TextSize = 13,
        Visible = false,
        ZIndex = 110,
        Parent = Rayfield.KeybindContainer,
    }, true)
    
    local modes = info.Modes or { "Always", "Toggle", "Hold" }
    local modeButtons = {}
    
    for _, mode in ipairs(modes) do
        local btn = {}
        local label = Rayfield:CreateLabel({
            Active = false,
            Size = UDim2.new(1, 0, 0, 15),
            TextSize = 13,
            Text = mode,
            ZIndex = 16,
            Parent = modeInner,
        })
        
        function btn:Select()
            for _, b in pairs(modeButtons) do b:Deselect() end
            picker.Mode = mode
            label.TextColor3 = Rayfield.AccentColor
            if Rayfield.RegistryMap[label] then
                Rayfield.RegistryMap[label].Properties.TextColor3 = "AccentColor"
            end
            modeOuter.Visible = false
        end
        
        function btn:Deselect()
            picker.Mode = nil
            label.TextColor3 = Rayfield.FontColor
            if Rayfield.RegistryMap[label] then
                Rayfield.RegistryMap[label].Properties.TextColor3 = "FontColor"
            end
        end
        
        label.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                btn:Select()
                Rayfield:AttemptSave()
            end
        end)
        
        if mode == picker.Mode then btn:Select() end
        modeButtons[mode] = btn
    end
    
    function picker:Update()
        if info.NoUI then return end
        if not containerLabel or not containerLabel.Parent then return end
        local state = picker:GetState()
        containerLabel.Text = string.format("[%s] %s (%s)", picker.Value, info.Text, picker.Mode)
        containerLabel.Visible = true
        containerLabel.TextColor3 = state and Rayfield.AccentColor or Rayfield.FontColor
        if Rayfield.RegistryMap[containerLabel] then
            Rayfield.RegistryMap[containerLabel].Properties.TextColor3 = state and "AccentColor" or "FontColor"
        end
        local ySize, xSize = 0, 0
        for _, label in ipairs(Rayfield.KeybindContainer:GetChildren()) do
            if label:IsA("TextLabel") and label.Visible then
                ySize = ySize + 18
                local bounds = TextService:GetTextSize(label.Text, 13, Rayfield.Font, Vector2.new(1000, 1000))
                xSize = math.max(xSize, bounds.X)
            end
        end
        Rayfield.KeybindFrame.Size = UDim2.new(0, math.max(xSize + 10, 210), 0, ySize + 23)
    end
    
    function picker:GetState()
        if picker.Mode == "Always" then
            return true
        elseif picker.Mode == "Hold" then
            if picker.Value == "None" then return false end
            local key = picker.Value
            if key == "MB1" or key == "MB2" then
                return (key == "MB1" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) or
                       (key == "MB2" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
            else
                return UserInputService:IsKeyDown(Enum.KeyCode[key])
            end
        else
            return picker.Toggled
        end
    end
    
    function picker:SetValue(data)
        local key, mode = data[1], data[2]
        displayLabel.Text = key
        picker.Value = key
        if modeButtons[mode] then modeButtons[mode]:Select() end
        picker:Update()
    end
    
    function picker:OnClick(callback)
        picker.Clicked = callback
    end
    
    function picker:OnChanged(callback)
        picker.Changed = callback
        callback(picker.Value)
    end
    
    if self.Addons then table.insert(self.Addons, picker) end
    
    function picker:DoClick()
        if self.Type == "Toggle" and picker.SyncToggleState then
            self:SetValue(not self.Value)
        end
        Rayfield:SafeCallback(picker.Callback, picker.Toggled)
        Rayfield:SafeCallback(picker.Clicked, picker.Toggled)
    end
    
    local picking = false
    pickOuter.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
            picking = true
            displayLabel.Text = ""
            local breakFlag = false
            local text = ""
            task.spawn(function()
                while not breakFlag do
                    text = text == "..." and "" or text .. "."
                    displayLabel.Text = text
                    wait(0.4)
                end
            end)
            wait(0.2)
            local event
            event = UserInputService.InputBegan:Connect(function(inp)
                local key
                if inp.UserInputType == Enum.UserInputType.Keyboard then
                    key = inp.KeyCode.Name
                elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    key = "MB1"
                elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
                    key = "MB2"
                end
                breakFlag = true
                picking = false
                displayLabel.Text = key
                picker.Value = key
                Rayfield:SafeCallback(picker.ChangedCallback, inp.KeyCode or inp.UserInputType)
                Rayfield:SafeCallback(picker.Changed, inp.KeyCode or inp.UserInputType)
                Rayfield:AttemptSave()
                if event then event:Disconnect() end
            end)
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not Rayfield:MouseIsOverOpenedFrame() then
            modeOuter.Visible = true
        end
    end)
    
    Rayfield:GiveSignal(UserInputService.InputBegan:Connect(function(input)
        if not picking then
            if picker.Mode == "Toggle" then
                local key = picker.Value
                if key == "MB1" or key == "MB2" then
                    if (key == "MB1" and input.UserInputType == Enum.UserInputType.MouseButton1) or
                       (key == "MB2" and input.UserInputType == Enum.UserInputType.MouseButton2) then
                        picker.Toggled = not picker.Toggled
                        picker:DoClick()
                    end
                elseif input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key then
                    picker.Toggled = not picker.Toggled
                    picker:DoClick()
                end
            end
            picker:Update()
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if not modeOuter or not modeOuter.Parent then return end
            local pos, size = modeOuter.AbsolutePosition, modeOuter.AbsoluteSize
            if Mouse.X < pos.X or Mouse.X > pos.X + size.X or Mouse.Y < pos.Y - 20 or Mouse.Y > pos.Y + size.Y then
                modeOuter.Visible = false
            end
        end
    end))
    
    Rayfield:GiveSignal(UserInputService.InputEnded:Connect(function()
        if not picking then picker:Update() end
    end))
    
    picker:Update()
    Rayfield.Options[idx] = picker
    return self
end

local BaseGroupbox = {}

function BaseGroupbox:AddBlank(size)
    if not self.Container then return end
    Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, size),
        ZIndex = 1,
        Parent = self.Container,
    })
end

function BaseGroupbox:AddLabel(text, wrap)
    local container = self.Container
    if not container then return end
    
    local label = Rayfield:CreateLabel({
        Size = UDim2.new(1, -4, 0, 15),
        TextSize = 14,
        Text = text,
        TextWrapped = wrap or false,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = container,
    })
    
    if wrap then
        local y = select(2, Rayfield:GetTextBounds(text, Rayfield.Font, 14, Vector2.new(label.AbsoluteSize.X, math.huge)))
        label.Size = UDim2.new(1, -4, 0, y)
    end
    
    local obj = { TextLabel = label, Container = container }
    function obj:SetText(newText)
        label.Text = newText
        if wrap then
            local y = select(2, Rayfield:GetTextBounds(newText, Rayfield.Font, 14, Vector2.new(label.AbsoluteSize.X, math.huge)))
            label.Size = UDim2.new(1, -4, 0, y)
        end
        if self.Resize then self:Resize() end
    end
    
    self:AddBlank(5)
    if self.Resize then self:Resize() end
    return obj
end

function BaseGroupbox:AddDivider()
    local container = self.Container
    if not container then return end
    
    self:AddBlank(2)
    local outer = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(1, -4, 0, 5),
        ZIndex = 5,
        Parent = container,
    })
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
        Parent = outer,
    })
    Rayfield:AddToRegistry(outer, { BorderColor3 = "Black" })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    self:AddBlank(9)
    if self.Resize then self:Resize() end
end

function BaseGroupbox:AddButton(...)
    local btn = {}
    local props = select(1, ...)
    if type(props) == "table" then
        btn.Text = props.Text
        btn.Func = props.Func
        btn.DoubleClick = props.DoubleClick
        btn.Tooltip = props.Tooltip
    else
        btn.Text = select(1, ...)
        btn.Func = select(2, ...)
    end
    assert(type(btn.Func) == "function", "AddButton: Missing callback")
    
    local container = self.Container
    if not container then return end
    
    local function createBase(button)
        local outer = Rayfield:Create("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, -4, 0, 20),
            ZIndex = 5,
        })
        local inner = Rayfield:Create("Frame", {
            BackgroundColor3 = Rayfield.MainColor,
            BorderColor3 = Rayfield.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = outer,
        })
        Rayfield:AddToRegistry(outer, { BorderColor3 = "Black" })
        Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
        Rayfield:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
            }),
            Rotation = 90,
            Parent = inner,
        })
        local label = Rayfield:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 14,
            Text = button.Text,
            ZIndex = 6,
            Parent = inner,
        })
        Rayfield:OnHighlight(outer, outer,
            { BorderColor3 = "AccentColor" },
            { BorderColor3 = "Black" }
        )
        return outer, inner, label
    end
    
    local function initEvents(button)
        button.Outer.InputBegan:Connect(function(input)
            if Rayfield:MouseIsOverOpenedFrame() then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            if button.Locked then return end
            
            if button.DoubleClick then
                Rayfield:RemoveFromRegistry(button.Label)
                Rayfield:AddToRegistry(button.Label, { TextColor3 = "AccentColor" })
                button.Label.TextColor3 = Rayfield.AccentColor
                button.Label.Text = "Are you sure?"
                button.Locked = true
                
                local bindable = Instance.new("BindableEvent")
                local conn = button.Outer.InputBegan:Once(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
                        bindable:Fire(true)
                    else
                        bindable:Fire(false)
                    end
                end)
                task.delay(0.5, function()
                    pcall(conn.Disconnect, conn)
                    bindable:Fire(false)
                end)
                local clicked = bindable.Event:Wait()
                
                Rayfield:RemoveFromRegistry(button.Label)
                Rayfield:AddToRegistry(button.Label, { TextColor3 = "FontColor" })
                button.Label.TextColor3 = Rayfield.FontColor
                button.Label.Text = button.Text
                button.Locked = false
                
                if clicked then Rayfield:SafeCallback(button.Func) end
                return
            end
            Rayfield:SafeCallback(button.Func)
        end)
    end
    
    btn.Outer, btn.Inner, btn.Label = createBase(btn)
    btn.Outer.Parent = container
    initEvents(btn)
    
    function btn:AddTooltip(text)
        if type(text) == "string" then Rayfield:AddToolTip(text, self.Outer) end
        return self
    end
    
    function btn:AddButton(...)
        local sub = {}
        local subProps = select(1, ...)
        if type(subProps) == "table" then
            sub.Text = subProps.Text
            sub.Func = subProps.Func
            sub.DoubleClick = subProps.DoubleClick
            sub.Tooltip = subProps.Tooltip
        else
            sub.Text = select(1, ...)
            sub.Func = select(2, ...)
        end
        assert(type(sub.Func) == "function", "SubButton: Missing callback")
        
        self.Outer.Size = UDim2.new(0.5, -2, 0, 20)
        sub.Outer, sub.Inner, sub.Label = createBase(sub)
        sub.Outer.Position = UDim2.new(1, 3, 0, 0)
        sub.Outer.Size = UDim2.fromOffset(self.Outer.AbsoluteSize.X - 2, self.Outer.AbsoluteSize.Y)
        sub.Outer.Parent = self.Outer
        
        function sub:AddTooltip(text)
            if type(text) == "string" then Rayfield:AddToolTip(text, self.Outer) end
            return sub
        end
        
        if type(sub.Tooltip) == "string" then sub:AddTooltip(sub.Tooltip) end
        initEvents(sub)
        return sub
    end
    
    if type(btn.Tooltip) == "string" then btn:AddTooltip(btn.Tooltip) end
    self:AddBlank(5)
    if self.Resize then self:Resize() end
    return btn
end

function BaseGroupbox:AddInput(idx, info)
    assert(info.Text, "AddInput: Missing Text")
    local textbox = {
        Value = info.Default or "",
        Numeric = info.Numeric or false,
        Finished = info.Finished or false,
        Type = "Input",
        Callback = info.Callback or function() end,
    }
    
    local container = self.Container
    if not container then return end
    
    Rayfield:CreateLabel({
        Size = UDim2.new(1, 0, 0, 15),
        TextSize = 14,
        Text = info.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = container,
    })
    self:AddBlank(1)
    
    local outer = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(1, -4, 0, 20),
        ZIndex = 5,
        Parent = container,
    })
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    Rayfield:OnHighlight(outer, outer,
        { BorderColor3 = "AccentColor" },
        { BorderColor3 = "Black" }
    )
    if type(info.Tooltip) == "string" then Rayfield:AddToolTip(info.Tooltip, outer) end
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
        }),
        Rotation = 90,
        Parent = inner,
    })
    
    local containerInner = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Position = UDim2.new(0, 5, 0, 0),
        Size = UDim2.new(1, -5, 1, 0),
        ZIndex = 7,
        Parent = inner,
    })
    
    local box = Rayfield:Create("TextBox", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(5, 1),
        Font = Rayfield.Font,
        PlaceholderColor3 = Color3.fromRGB(190, 190, 190),
        PlaceholderText = info.Placeholder or "",
        Text = info.Default or "",
        TextColor3 = Rayfield.FontColor,
        TextSize = 14,
        TextStrokeTransparency = 0,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7,
        Parent = containerInner,
    })
    Rayfield:ApplyTextStroke(box)
    Rayfield:AddToRegistry(box, { TextColor3 = "FontColor" })
    
    function textbox:SetValue(text)
        if info.MaxLength and #text > info.MaxLength then
            text = text:sub(1, info.MaxLength)
        end
        if textbox.Numeric and not tonumber(text) and #text > 0 then
            text = textbox.Value
        end
        textbox.Value = text
        box.Text = text
        Rayfield:SafeCallback(textbox.Callback, textbox.Value)
        Rayfield:SafeCallback(textbox.Changed, textbox.Value)
    end
    
    if textbox.Finished then
        box.FocusLost:Connect(function(enter)
            if enter then
                textbox:SetValue(box.Text)
                Rayfield:AttemptSave()
            end
        end)
    else
        box:GetPropertyChangedSignal("Text"):Connect(function()
            textbox:SetValue(box.Text)
            Rayfield:AttemptSave()
        end)
    end
    
    function textbox:OnChanged(func)
        textbox.Changed = func
        func(textbox.Value)
    end
    
    self:AddBlank(5)
    if self.Resize then self:Resize() end
    Rayfield.Options[idx] = textbox
    return textbox
end

function BaseGroupbox:AddToggle(idx, info)
    assert(info.Text, "AddToggle: Missing Text")
    local toggle = {
        Value = info.Default or false,
        Type = "Toggle",
        Callback = info.Callback or function() end,
        Addons = {},
        Risky = info.Risky,
    }
    
    local container = self.Container
    if not container then return end
    
    local outer = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(0, 13, 0, 13),
        ZIndex = 5,
        Parent = container,
    })
    Rayfield:AddToRegistry(outer, { BorderColor3 = "Black" })
    
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    
    local label = Rayfield:CreateLabel({
        Size = UDim2.new(0, 216, 1, 0),
        Position = UDim2.new(1, 6, 0, 0),
        TextSize = 14,
        Text = info.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = inner,
    })
    Rayfield:Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = label,
    })
    
    local region = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 170, 1, 0),
        ZIndex = 8,
        Parent = outer,
    })
    Rayfield:OnHighlight(region, outer,
        { BorderColor3 = "AccentColor" },
        { BorderColor3 = "Black" }
    )
    
    function toggle:Display()
        inner.BackgroundColor3 = toggle.Value and Rayfield.AccentColor or Rayfield.MainColor
        inner.BorderColor3 = toggle.Value and Rayfield.AccentColorDark or Rayfield.OutlineColor
        if Rayfield.RegistryMap[inner] then
            Rayfield.RegistryMap[inner].Properties.BackgroundColor3 = toggle.Value and "AccentColor" or "MainColor"
            Rayfield.RegistryMap[inner].Properties.BorderColor3 = toggle.Value and "AccentColorDark" or "OutlineColor"
        end
    end
    
    function toggle:OnChanged(func)
        toggle.Changed = func
        func(toggle.Value)
    end
    
    function toggle:SetValue(bool)
        bool = not not bool
        toggle.Value = bool
        toggle:Display()
        for _, addon in ipairs(toggle.Addons) do
            if addon.Type == "KeyPicker" and addon.SyncToggleState then
                addon.Toggled = bool
                addon:Update()
            end
        end
        Rayfield:SafeCallback(toggle.Callback, toggle.Value)
        Rayfield:SafeCallback(toggle.Changed, toggle.Value)
        Rayfield:UpdateDependencyBoxes()
    end
    
    if type(info.Tooltip) == "string" then Rayfield:AddToolTip(info.Tooltip, region) end
    
    region.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
            toggle:SetValue(not toggle.Value)
            Rayfield:AttemptSave()
        end
    end)
    
    if toggle.Risky then
        Rayfield:RemoveFromRegistry(label)
        label.TextColor3 = Rayfield.RiskColor
        Rayfield:AddToRegistry(label, { TextColor3 = "RiskColor" })
    end
    
    toggle:Display()
    self:AddBlank(info.BlankSize or 7)
    if self.Resize then self:Resize() end
    toggle.TextLabel = label
    toggle.Container = container
    setmetatable(toggle, BaseAddons)
    Rayfield.Toggles[idx] = toggle
    Rayfield:UpdateDependencyBoxes()
    return toggle
end

function BaseGroupbox:AddSlider(idx, info)
    assert(info.Default, "AddSlider: Missing default")
    assert(info.Text, "AddSlider: Missing text")
    assert(info.Min ~= nil, "AddSlider: Missing min")
    assert(info.Max ~= nil, "AddSlider: Missing max")
    assert(info.Rounding ~= nil, "AddSlider: Missing rounding")
    
    local slider = {
        Value = info.Default,
        Min = info.Min,
        Max = info.Max,
        Rounding = info.Rounding,
        MaxSize = 232,
        Type = "Slider",
        Callback = info.Callback or function() end,
    }
    
    local container = self.Container
    if not container then return end
    
    if not info.Compact then
        Rayfield:CreateLabel({
            Size = UDim2.new(1, 0, 0, 10),
            TextSize = 14,
            Text = info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Bottom,
            ZIndex = 5,
            Parent = container,
        })
        self:AddBlank(3)
    end
    
    local outer = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(1, -4, 0, 13),
        ZIndex = 5,
        Parent = container,
    })
    Rayfield:AddToRegistry(outer, { BorderColor3 = "Black" })
    
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    
    local fill = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.AccentColor,
        BorderColor3 = Rayfield.AccentColorDark,
        Size = UDim2.new(0, 0, 1, 0),
        ZIndex = 7,
        Parent = inner,
    })
    Rayfield:AddToRegistry(fill, { BackgroundColor3 = "AccentColor", BorderColor3 = "AccentColorDark" })
    
    local hideBorder = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.AccentColor,
        BorderSizePixel = 0,
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        ZIndex = 8,
        Parent = fill,
    })
    Rayfield:AddToRegistry(hideBorder, { BackgroundColor3 = "AccentColor" })
    
    local displayLabel = Rayfield:CreateLabel({
        Size = UDim2.new(1, 0, 1, 0),
        TextSize = 14,
        Text = "Infinite",
        ZIndex = 9,
        Parent = inner,
    })
    Rayfield:OnHighlight(outer, outer,
        { BorderColor3 = "AccentColor" },
        { BorderColor3 = "Black" }
    )
    if type(info.Tooltip) == "string" then Rayfield:AddToolTip(info.Tooltip, outer) end
    
    function slider:Display()
        local suffix = info.Suffix or ""
        if info.Compact then
            displayLabel.Text = info.Text .. ": " .. slider.Value .. suffix
        elseif info.HideMax then
            displayLabel.Text = string.format("%s", slider.Value .. suffix)
        else
            displayLabel.Text = string.format("%s/%s", slider.Value .. suffix, slider.Max .. suffix)
        end
        local x = math.ceil(Rayfield:MapValue(slider.Value, slider.Min, slider.Max, 0, slider.MaxSize))
        fill.Size = UDim2.new(0, x, 1, 0)
        hideBorder.Visible = not (x == slider.MaxSize or x == 0)
    end
    
    function slider:OnChanged(func)
        slider.Changed = func
        func(slider.Value)
    end
    
    local function round(value)
        if slider.Rounding == 0 then return math.floor(value) end
        return tonumber(string.format("%." .. slider.Rounding .. "f", value))
    end
    
    function slider:GetValueFromXOffset(x)
        return round(Rayfield:MapValue(x, 0, slider.MaxSize, slider.Min, slider.Max))
    end
    
    function slider:SetValue(str)
        local num = tonumber(str)
        if not num then return end
        num = math.clamp(num, slider.Min, slider.Max)
        slider.Value = num
        slider:Display()
        Rayfield:SafeCallback(slider.Callback, slider.Value)
        Rayfield:SafeCallback(slider.Changed, slider.Value)
    end
    
    inner.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
            local mPos = Mouse.X
            local gPos = fill.Size.X.Offset
            local diff = mPos - (fill.AbsolutePosition.X + gPos)
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local nMPos = Mouse.X
                local nX = math.clamp(gPos + (nMPos - mPos) + diff, 0, slider.MaxSize)
                local nValue = slider:GetValueFromXOffset(nX)
                if nValue ~= slider.Value then
                    slider.Value = nValue
                    slider:Display()
                    Rayfield:SafeCallback(slider.Callback, slider.Value)
                    Rayfield:SafeCallback(slider.Changed, slider.Value)
                end
                RunService.RenderStepped:Wait()
            end
            Rayfield:AttemptSave()
        end
    end)
    
    slider:Display()
    self:AddBlank(info.BlankSize or 6)
    if self.Resize then self:Resize() end
    Rayfield.Options[idx] = slider
    return slider
end

function BaseGroupbox:AddDropdown(idx, info)
    if info.SpecialType == "Player" then
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(list, p.Name) end
        table.sort(list)
        info.Values = list
        info.AllowNull = true
    elseif info.SpecialType == "Team" then
        local list = {}
        for _, t in ipairs(Teams:GetTeams()) do table.insert(list, t.Name) end
        table.sort(list)
        info.Values = list
        info.AllowNull = true
    end
    
    assert(info.Values, "AddDropdown: Missing values")
    assert(info.AllowNull or info.Default, "AddDropdown: Missing default")
    
    if not info.Text then info.Compact = true end
    
    local dropdown = {
        Values = info.Values,
        Value = info.Multi and {},
        Multi = info.Multi,
        Type = "Dropdown",
        SpecialType = info.SpecialType,
        Callback = info.Callback or function() end,
    }
    
    local container = self.Container
    if not container then return end
    
    if not info.Compact then
        Rayfield:CreateLabel({
            Size = UDim2.new(1, 0, 0, 10),
            TextSize = 14,
            Text = info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Bottom,
            ZIndex = 5,
            Parent = container,
        })
        self:AddBlank(3)
    end
    
    local outer = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Size = UDim2.new(1, -4, 0, 20),
        ZIndex = 5,
        Parent = container,
    })
    Rayfield:AddToRegistry(outer, { BorderColor3 = "Black" })
    
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
        }),
        Rotation = 90,
        Parent = inner,
    })
    
    local arrow = Rayfield:Create("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.new(0, 12, 0, 12),
        Image = "http://www.roblox.com/asset/?id=6282522798",
        ZIndex = 8,
        Parent = inner,
    })
    
    local itemList = Rayfield:CreateLabel({
        Position = UDim2.new(0, 5, 0, 0),
        Size = UDim2.new(1, -5, 1, 0),
        TextSize = 14,
        Text = "--",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 7,
        Parent = inner,
    })
    Rayfield:OnHighlight(outer, outer,
        { BorderColor3 = "AccentColor" },
        { BorderColor3 = "Black" }
    )
    if type(info.Tooltip) == "string" then Rayfield:AddToolTip(info.Tooltip, outer) end
    
    local MAX_ITEMS = 8
    local listOuter = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        ZIndex = 20,
        Visible = false,
        Parent = ScreenGui,
    })
    
    local function recalcPos()
        listOuter.Position = UDim2.fromOffset(outer.AbsolutePosition.X, outer.AbsolutePosition.Y + outer.Size.Y.Offset + 1)
    end
    local function recalcSize(ySize)
        listOuter.Size = UDim2.fromOffset(outer.AbsoluteSize.X, ySize or (MAX_ITEMS * 20 + 2))
    end
    
    recalcPos()
    recalcSize()
    outer:GetPropertyChangedSignal("AbsolutePosition"):Connect(recalcPos)
    
    local listInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 21,
        Parent = listOuter,
    })
    Rayfield:AddToRegistry(listInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    
    local scrolling = Rayfield:Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 21,
        Parent = listInner,
        TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
        BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Rayfield.AccentColor,
    })
    Rayfield:AddToRegistry(scrolling, { ScrollBarImageColor3 = "AccentColor" })
    Rayfield:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scrolling,
    })
    
    function dropdown:Display()
        local str = ""
        if info.Multi then
            for _, v in ipairs(dropdown.Values) do
                if dropdown.Value[v] then
                    str = str .. v .. ", "
                end
            end
            str = str:sub(1, #str - 2)
        else
            str = dropdown.Value or ""
        end
        itemList.Text = (str == "" and "--" or str)
    end
    
    function dropdown:GetActiveValues()
        if info.Multi then
            local t = {}
            for v in pairs(dropdown.Value) do table.insert(t, v) end
            return t
        else
            return dropdown.Value and 1 or 0
        end
    end
    
    function dropdown:BuildDropdownList()
        for _, child in ipairs(scrolling:GetChildren()) do
            if not child:IsA("UIListLayout") then child:Destroy() end
        end
        local count = 0
        local buttons = {}
        for _, value in ipairs(dropdown.Values) do
            count = count + 1
            local btn = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.MainColor,
                BorderColor3 = Rayfield.OutlineColor,
                BorderMode = Enum.BorderMode.Middle,
                Size = UDim2.new(1, -1, 0, 20),
                ZIndex = 23,
                Active = true,
                Parent = scrolling,
            })
            Rayfield:AddToRegistry(btn, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
            local label = Rayfield:CreateLabel({
                Active = false,
                Size = UDim2.new(1, -6, 1, 0),
                Position = UDim2.new(0, 6, 0, 0),
                TextSize = 14,
                Text = value,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 25,
                Parent = btn,
            })
            Rayfield:OnHighlight(btn, btn,
                { BorderColor3 = "AccentColor", ZIndex = 24 },
                { BorderColor3 = "OutlineColor", ZIndex = 23 }
            )
            local selected = info.Multi and dropdown.Value[value] or dropdown.Value == value
            local tbl = {}
            function tbl:UpdateButton()
                selected = info.Multi and dropdown.Value[value] or dropdown.Value == value
                label.TextColor3 = selected and Rayfield.AccentColor or Rayfield.FontColor
                if Rayfield.RegistryMap[label] then
                    Rayfield.RegistryMap[label].Properties.TextColor3 = selected and "AccentColor" or "FontColor"
                end
            end
            label.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    local try = not selected
                    if dropdown:GetActiveValues() == 1 and not try and not info.AllowNull then return end
                    if info.Multi then
                        selected = try
                        if selected then dropdown.Value[value] = true else dropdown.Value[value] = nil end
                    else
                        selected = try
                        if selected then dropdown.Value = value else dropdown.Value = nil end
                        for _, b in pairs(buttons) do b:UpdateButton() end
                    end
                    tbl:UpdateButton()
                    dropdown:Display()
                    Rayfield:SafeCallback(dropdown.Callback, dropdown.Value)
                    Rayfield:SafeCallback(dropdown.Changed, dropdown.Value)
                    Rayfield:AttemptSave()
                end
            end)
            tbl:UpdateButton()
            buttons[btn] = tbl
        end
        scrolling.CanvasSize = UDim2.fromOffset(0, count * 20 + 1)
        recalcSize(math.clamp(count * 20, 0, MAX_ITEMS * 20) + 1)
    end
    
    function dropdown:SetValues(newValues)
        if newValues then dropdown.Values = newValues end
        dropdown:BuildDropdownList()
    end
    
    function dropdown:Open()
        listOuter.Visible = true
        Rayfield.OpenedFrames[listOuter] = true
        arrow.Rotation = 180
    end
    
    function dropdown:Close()
        listOuter.Visible = false
        Rayfield.OpenedFrames[listOuter] = nil
        arrow.Rotation = 0
    end
    
    function dropdown:OnChanged(func)
        dropdown.Changed = func
        func(dropdown.Value)
    end
    
    function dropdown:SetValue(val)
        if info.Multi then
            local tbl = {}
            for v in pairs(val) do
                if table.find(dropdown.Values, v) then tbl[v] = true end
            end
            dropdown.Value = tbl
        else
            if not val then dropdown.Value = nil
            elseif table.find(dropdown.Values, val) then dropdown.Value = val end
        end
        dropdown:BuildDropdownList()
        Rayfield:SafeCallback(dropdown.Callback, dropdown.Value)
        Rayfield:SafeCallback(dropdown.Changed, dropdown.Value)
    end
    
    outer.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
            if listOuter.Visible then dropdown:Close() else dropdown:Open() end
        end
    end)
    
    UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if listOuter.Visible then
                local pos, size = listOuter.AbsolutePosition, listOuter.AbsoluteSize
                if Mouse.X < pos.X or Mouse.X > pos.X + size.X or Mouse.Y < pos.Y - 20 or Mouse.Y > pos.Y + size.Y then
                    dropdown:Close()
                end
            end
        end
    end)
    
    dropdown:BuildDropdownList()
    dropdown:Display()
    
    local defaults = {}
    if type(info.Default) == "string" then
        local idx = table.find(dropdown.Values, info.Default)
        if idx then table.insert(defaults, idx) end
    elseif type(info.Default) == "table" then
        for _, v in ipairs(info.Default) do
            local idx = table.find(dropdown.Values, v)
            if idx then table.insert(defaults, idx) end
        end
    elseif type(info.Default) == "number" and dropdown.Values[info.Default] then
        table.insert(defaults, info.Default)
    end
    
    if #defaults > 0 then
        for i = 1, #defaults do
            local idx = defaults[i]
            if info.Multi then dropdown.Value[dropdown.Values[idx]] = true
            else dropdown.Value = dropdown.Values[idx] end
            if not info.Multi then break end
        end
        dropdown:BuildDropdownList()
        dropdown:Display()
    end
    
    self:AddBlank(info.BlankSize or 5)
    if self.Resize then self:Resize() end
    Rayfield.Options[idx] = dropdown
    return dropdown
end

function BaseGroupbox:AddDependencyBox()
    local depbox = { Dependencies = {} }
    local container = self.Container
    if not container then return end
    
    local holder = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Visible = false,
        Parent = container,
    })
    
    local frame = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Visible = true,
        Parent = holder,
    })
    
    local layout = Rayfield:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = frame,
    })
    
    function depbox:Resize()
        holder.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y)
        if self.Resize then self:Resize() end
    end
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        depbox:Resize()
    end)
    holder:GetPropertyChangedSignal("Visible"):Connect(function()
        depbox:Resize()
    end)
    
    function depbox:Update()
        for _, dep in ipairs(depbox.Dependencies) do
            local elem, val = dep[1], dep[2]
            if elem.Type == "Toggle" and elem.Value ~= val then
                holder.Visible = false
                depbox:Resize()
                return
            end
        end
        holder.Visible = true
        depbox:Resize()
    end
    
    function depbox:SetupDependencies(deps)
        for _, dep in ipairs(deps) do
            assert(type(dep) == "table", "Invalid dependency")
            assert(dep[1], "Missing element")
            assert(dep[2] ~= nil, "Missing value")
        end
        depbox.Dependencies = deps
        depbox:Update()
    end
    
    depbox.Container = frame
    setmetatable(depbox, BaseGroupbox)
    table.insert(Rayfield.DependencyBoxes, depbox)
    return depbox
end

-- Setup UI elements (watermark, keybind frame, notification area)
do
    Rayfield.NotificationArea = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 40),
        Size = UDim2.new(0, 300, 0, 200),
        ZIndex = 100,
        Parent = ScreenGui,
    })
    Rayfield:Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Rayfield.NotificationArea,
    })
    
    local watermark = Rayfield:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 100, 0, -25),
        Size = UDim2.new(0, 213, 0, 20),
        ZIndex = 200,
        Visible = false,
        Parent = ScreenGui,
    })
    local wmInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.AccentColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 201,
        Parent = watermark,
    })
    Rayfield:AddToRegistry(wmInner, { BorderColor3 = "AccentColor" })
    local wmFrame = Rayfield:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 202,
        Parent = wmInner,
    })
    Rayfield:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Rayfield:GetDarkerColor(Rayfield.MainColor)),
            ColorSequenceKeypoint.new(1, Rayfield.MainColor),
        }),
        Rotation = -90,
        Parent = wmFrame,
    })
    local wmLabel = Rayfield:CreateLabel({
        Position = UDim2.new(0, 5, 0, 0),
        Size = UDim2.new(1, -4, 1, 0),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = wmFrame,
    })
    Rayfield.Watermark = watermark
    Rayfield.WatermarkText = wmLabel
    Rayfield:MakeDraggable(watermark)
    
    local keybindFrame = Rayfield:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.new(0, 210, 0, 20),
        Visible = false,
        ZIndex = 100,
        Parent = ScreenGui,
    })
    local kbInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 101,
        Parent = keybindFrame,
    })
    Rayfield:AddToRegistry(kbInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" }, true)
    local colorBar = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        ZIndex = 102,
        Parent = kbInner,
    })
    Rayfield:AddToRegistry(colorBar, { BackgroundColor3 = "AccentColor" }, true)
    Rayfield:CreateLabel({
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.fromOffset(5, 2),
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Keybinds",
        ZIndex = 104,
        Parent = kbInner,
    })
    local kbContainer = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -20),
        Position = UDim2.new(0, 0, 0, 20),
        ZIndex = 1,
        Parent = kbInner,
    })
    Rayfield:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = kbContainer,
    })
    Rayfield:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 5),
        Parent = kbContainer,
    })
    Rayfield.KeybindFrame = keybindFrame
    Rayfield.KeybindContainer = kbContainer
    Rayfield:MakeDraggable(keybindFrame)
end

function Rayfield:CreateWindow(...)
    local config = { AnchorPoint = Vector2.zero }
    local args = { ... }
    if type(args[1]) == "table" then
        config = args[1]
    else
        config.Title = args[1]
        config.AutoShow = args[2] or false
    end
    
    if type(config.Title) ~= "string" then config.Title = "No title" end
    if type(config.TabPadding) ~= "number" then config.TabPadding = 0 end
    if type(config.MenuFadeTime) ~= "number" then config.MenuFadeTime = 0.2 end
    if typeof(config.Position) ~= "UDim2" then config.Position = UDim2.fromOffset(175, 50) end
    if typeof(config.Size) ~= "UDim2" then config.Size = UDim2.fromOffset(550, 600) end
    
    if config.Center then
        config.AnchorPoint = Vector2.new(0.5, 0.5)
        config.Position = UDim2.fromScale(0.5, 0.5)
    end
    
    local window = { Tabs = {} }
    
    local outer = Rayfield:Create("Frame", {
        AnchorPoint = config.AnchorPoint,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Position = config.Position,
        Size = config.Size,
        Visible = false,
        ZIndex = 1,
        Parent = ScreenGui,
    })
    Rayfield:MakeDraggable(outer, 25)
    
    local inner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.AccentColor,
        BorderMode = Enum.BorderMode.Inset,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 1,
        Parent = outer,
    })
    Rayfield:AddToRegistry(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "AccentColor" })
    
    local titleLabel = Rayfield:CreateLabel({
        Position = UDim2.new(0, 7, 0, 0),
        Size = UDim2.new(0, 0, 0, 25),
        Text = config.Title,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 1,
        Parent = inner,
    })
    
    local mainOuter = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Rayfield.OutlineColor,
        Position = UDim2.new(0, 8, 0, 25),
        Size = UDim2.new(1, -16, 1, -33),
        ZIndex = 1,
        Parent = inner,
    })
    Rayfield:AddToRegistry(mainOuter, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
    
    local mainInner = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.BackgroundColor,
        BorderColor3 = Color3.new(0, 0, 0),
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 1,
        Parent = mainOuter,
    })
    Rayfield:AddToRegistry(mainInner, { BackgroundColor3 = "BackgroundColor" })
    
    local tabArea = Rayfield:Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 8),
        Size = UDim2.new(1, -16, 0, 21),
        ZIndex = 1,
        Parent = mainInner,
    })
    local tabLayout = Rayfield:Create("UIListLayout", {
        Padding = UDim.new(0, config.TabPadding),
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tabArea,
    })
    
    local tabContainer = Rayfield:Create("Frame", {
        BackgroundColor3 = Rayfield.MainColor,
        BorderColor3 = Rayfield.OutlineColor,
        Position = UDim2.new(0, 8, 0, 30),
        Size = UDim2.new(1, -16, 1, -38),
        ZIndex = 2,
        Parent = mainInner,
    })
    Rayfield:AddToRegistry(tabContainer, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
    
    function window:SetWindowTitle(title)
        titleLabel.Text = title
    end
    
    function window:AddTab(name)
        local tab = { Groupboxes = {}, Tabboxes = {} }
        local width = Rayfield:GetTextBounds(name, Rayfield.Font, 16)
        
        local btn = Rayfield:Create("Frame", {
            BackgroundColor3 = Rayfield.BackgroundColor,
            BorderColor3 = Rayfield.OutlineColor,
            Size = UDim2.new(0, width + 12, 1, 0),
            ZIndex = 1,
            Parent = tabArea,
        })
        Rayfield:AddToRegistry(btn, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
        
        local btnLabel = Rayfield:CreateLabel({
            Size = UDim2.new(1, 0, 1, -1),
            Text = name,
            ZIndex = 1,
            Parent = btn,
        })
        
        local blocker = Rayfield:Create("Frame", {
            BackgroundColor3 = Rayfield.MainColor,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = btn,
        })
        Rayfield:AddToRegistry(blocker, { BackgroundColor3 = "MainColor" })
        
        local tabFrame = Rayfield:Create("Frame", {
            Name = "TabFrame",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ZIndex = 2,
            Parent = tabContainer,
        })
        
        local leftSide = Rayfield:Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 7, 0, 7),
            Size = UDim2.new(0.5, -10, 0, 507),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            BottomImage = "",
            TopImage = "",
            ScrollBarThickness = 0,
            ZIndex = 2,
            Parent = tabFrame,
        })
        local rightSide = Rayfield:Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0.5, 3, 0, 7),
            Size = UDim2.new(0.5, -10, 0, 507),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            BottomImage = "",
            TopImage = "",
            ScrollBarThickness = 0,
            ZIndex = 2,
            Parent = tabFrame,
        })
        
        Rayfield:Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Parent = leftSide,
        })
        Rayfield:Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Parent = rightSide,
        })
        
        for _, side in ipairs({ leftSide, rightSide }) do
            side:WaitForChild("UIListLayout"):GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                side.CanvasSize = UDim2.fromOffset(0, side.UIListLayout.AbsoluteContentSize.Y)
            end)
        end
        
        function tab:ShowTab()
            for _, t in pairs(window.Tabs) do t:HideTab() end
            blocker.BackgroundTransparency = 0
            btn.BackgroundColor3 = Rayfield.MainColor
            if Rayfield.RegistryMap[btn] then
                Rayfield.RegistryMap[btn].Properties.BackgroundColor3 = "MainColor"
            end
            tabFrame.Visible = true
        end
        
        function tab:HideTab()
            blocker.BackgroundTransparency = 1
            btn.BackgroundColor3 = Rayfield.BackgroundColor
            if Rayfield.RegistryMap[btn] then
                Rayfield.RegistryMap[btn].Properties.BackgroundColor3 = "BackgroundColor"
            end
            tabFrame.Visible = false
        end
        
        function tab:SetLayoutOrder(pos)
            btn.LayoutOrder = pos
            tabLayout:ApplyLayout()
        end
        
        function tab:AddGroupbox(info)
            local box = {}
            local outer = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.BackgroundColor,
                BorderColor3 = Rayfield.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 0, 507),
                ZIndex = 2,
                Parent = info.Side == 1 and leftSide or rightSide,
            })
            Rayfield:AddToRegistry(outer, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
            
            local inner = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.BackgroundColor,
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, -2, 1, -2),
                Position = UDim2.new(0, 1, 0, 1),
                ZIndex = 4,
                Parent = outer,
            })
            Rayfield:AddToRegistry(inner, { BackgroundColor3 = "BackgroundColor" })
            
            local highlight = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 2),
                ZIndex = 5,
                Parent = inner,
            })
            Rayfield:AddToRegistry(highlight, { BackgroundColor3 = "AccentColor" })
            
            Rayfield:CreateLabel({
                Size = UDim2.new(1, 0, 0, 18),
                Position = UDim2.new(0, 4, 0, 2),
                TextSize = 14,
                Text = info.Name,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                Parent = inner,
            })
            
            local container = Rayfield:Create("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 4, 0, 20),
                Size = UDim2.new(1, -4, 1, -20),
                ZIndex = 1,
                Parent = inner,
            })
            Rayfield:Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = container,
            })
            
            function box:Resize()
                local size = 0
                for _, child in ipairs(box.Container:GetChildren()) do
                    if not child:IsA("UIListLayout") and child.Visible then
                        size = size + child.Size.Y.Offset
                    end
                end
                outer.Size = UDim2.new(1, 0, 0, 20 + size + 4)
            end
            
            box.Container = container
            setmetatable(box, BaseGroupbox)
            box:AddBlank(3)
            box:Resize()
            tab.Groupboxes[info.Name] = box
            return box
        end
        
        function tab:AddLeftGroupbox(name)
            return tab:AddGroupbox({ Side = 1, Name = name })
        end
        
        function tab:AddRightGroupbox(name)
            return tab:AddGroupbox({ Side = 2, Name = name })
        end
        
        function tab:AddTabbox(info)
            local tabbox = { Tabs = {} }
            local outer = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.BackgroundColor,
                BorderColor3 = Rayfield.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 0, 0),
                ZIndex = 2,
                Parent = info.Side == 1 and leftSide or rightSide,
            })
            Rayfield:AddToRegistry(outer, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
            
            local inner = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.BackgroundColor,
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, -2, 1, -2),
                Position = UDim2.new(0, 1, 0, 1),
                ZIndex = 4,
                Parent = outer,
            })
            Rayfield:AddToRegistry(inner, { BackgroundColor3 = "BackgroundColor" })
            
            local highlight = Rayfield:Create("Frame", {
                BackgroundColor3 = Rayfield.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 2),
                ZIndex = 10,
                Parent = inner,
            })
            Rayfield:AddToRegistry(highlight, { BackgroundColor3 = "AccentColor" })
            
            local btnArea = Rayfield:Create("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, 1),
                Size = UDim2.new(1, 0, 0, 18),
                ZIndex = 5,
                Parent = inner,
            })
            Rayfield:Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = btnArea,
            })
            
            function tabbox:AddTab(name)
                local t = {}
                local button = Rayfield:Create("Frame", {
                    BackgroundColor3 = Rayfield.MainColor,
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(0.5, 0, 1, 0),
                    ZIndex = 6,
                    Parent = btnArea,
                })
                Rayfield:AddToRegistry(button, { BackgroundColor3 = "MainColor" })
                
                local buttonLabel = Rayfield:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0),
                    TextSize = 14,
                    Text = name,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 7,
                    Parent = button,
                })
                
                local block = Rayfield:Create("Frame", {
                    BackgroundColor3 = Rayfield.BackgroundColor,
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    Visible = false,
                    ZIndex = 9,
                    Parent = button,
                })
                Rayfield:AddToRegistry(block, { BackgroundColor3 = "BackgroundColor" })
                
                local container = Rayfield:Create("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 4, 0, 20),
                    Size = UDim2.new(1, -4, 1, -20),
                    ZIndex = 1,
                    Visible = false,
                    Parent = inner,
                })
                Rayfield:Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = container,
                })
                
                function t:Show()
                    for _, tab in pairs(tabbox.Tabs) do tab:Hide() end
                    container.Visible = true
                    block.Visible = true
                    button.BackgroundColor3 = Rayfield.BackgroundColor
                    if Rayfield.RegistryMap[button] then
                        Rayfield.RegistryMap[button].Properties.BackgroundColor3 = "BackgroundColor"
                    end
                    t:Resize()
                end
                
                function t:Hide()
                    container.Visible = false
                    block.Visible = false
                    button.BackgroundColor3 = Rayfield.MainColor
                    if Rayfield.RegistryMap[button] then
                        Rayfield.RegistryMap[button].Properties.BackgroundColor3 = "MainColor"
                    end
                end
                
                function t:Resize()
                    local count = 0
                    for _ in pairs(tabbox.Tabs) do count = count + 1 end
                    for _, b in ipairs(btnArea:GetChildren()) do
                        if not b:IsA("UIListLayout") then
                            b.Size = UDim2.new(1 / count, 0, 1, 0)
                        end
                    end
                    if not container.Visible then return end
                    local size = 0
                    for _, child in ipairs(t.Container:GetChildren()) do
                        if not child:IsA("UIListLayout") and child.Visible then
                            size = size + child.Size.Y.Offset
                        end
                    end
                    outer.Size = UDim2.new(1, 0, 0, 20 + size + 4)
                end
                
                button.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 and not Rayfield:MouseIsOverOpenedFrame() then
                        t:Show()
                    end
                end)
                
                t.Container = container
                tabbox.Tabs[name] = t
                setmetatable(t, BaseGroupbox)
                t:AddBlank(3)
                t:Resize()
                
                if #btnArea:GetChildren() == 2 then t:Show() end
                return t
            end
            
            tab.Tabboxes[info.Name or ""] = tabbox
            return tabbox
        end
        
        function tab:AddLeftTabbox(name)
            return tab:AddTabbox({ Name = name, Side = 1 })
        end
        
        function tab:AddRightTabbox(name)
            return tab:AddTabbox({ Name = name, Side = 2 })
        end
        
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                tab:ShowTab()
            end
        end)
        
        if #tabContainer:GetChildren() == 1 then
            tab:ShowTab()
        end
        
        window.Tabs[name] = tab
        return tab
    end
    
    local modal = Rayfield:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 0, 0),
        Visible = true,
        Text = "",
        Modal = false,
        Parent = ScreenGui,
    })
    
    local transCache = {}
    local toggled = false
    local fading = false
    
    function Rayfield:Toggle()
        if fading then return end
        fading = true
        toggled = not toggled
        modal.Modal = toggled
        
        if toggled then
            outer.Visible = true
            task.spawn(function()
                local state = UserInputService.MouseIconEnabled
                local cursor = Drawing.new("Triangle")
                cursor.Thickness = 1
                cursor.Filled = true
                cursor.Visible = true
                local outline = Drawing.new("Triangle")
                outline.Thickness = 1
                outline.Filled = false
                outline.Color = Color3.new(0, 0, 0)
                outline.Visible = true
                while toggled and ScreenGui.Parent do
                    UserInputService.MouseIconEnabled = false
                    local pos = UserInputService:GetMouseLocation()
                    cursor.Color = Rayfield.AccentColor
                    cursor.PointA = Vector2.new(pos.X, pos.Y)
                    cursor.PointB = Vector2.new(pos.X + 16, pos.Y + 6)
                    cursor.PointC = Vector2.new(pos.X + 6, pos.Y + 16)
                    outline.PointA = cursor.PointA
                    outline.PointB = cursor.PointB
                    outline.PointC = cursor.PointC
                    RunService.RenderStepped:Wait()
                end
                UserInputService.MouseIconEnabled = state
                cursor:Remove()
                outline:Remove()
            end)
        end
        
        for _, desc in ipairs(outer:GetDescendants()) do
            local props = {}
            if desc:IsA("ImageLabel") then
                table.insert(props, "ImageTransparency")
                table.insert(props, "BackgroundTransparency")
            elseif desc:IsA("TextLabel") or desc:IsA("TextBox") then
                table.insert(props, "TextTransparency")
            elseif desc:IsA("Frame") or desc:IsA("ScrollingFrame") then
                table.insert(props, "BackgroundTransparency")
            elseif desc:IsA("UIStroke") then
                table.insert(props, "Transparency")
            end
            local cache = transCache[desc]
            if not cache then
                cache = {}
                transCache[desc] = cache
            end
            for _, prop in ipairs(props) do
                if not cache[prop] then cache[prop] = desc[prop] end
                if cache[prop] == 1 then continue end
                pcall(function()
                    TweenService:Create(desc, TweenInfo.new(config.MenuFadeTime, Enum.EasingStyle.Linear), {
                        [prop] = toggled and cache[prop] or 1
                    }):Play()
                end)
            end
        end
        
        task.wait(config.MenuFadeTime)
        outer.Visible = toggled
        fading = false
    end
    
    Rayfield:GiveSignal(UserInputService.InputBegan:Connect(function(input, processed)
        if type(Rayfield.ToggleKeybind) == "table" and Rayfield.ToggleKeybind.Type == "KeyPicker" then
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == Rayfield.ToggleKeybind.Value then
                task.spawn(Rayfield.Toggle)
            end
        elseif input.KeyCode == Enum.KeyCode.RightControl or (input.KeyCode == Enum.KeyCode.RightShift and not processed) then
            task.spawn(Rayfield.Toggle)
        end
    end))
    
    if config.AutoShow then task.spawn(Rayfield.Toggle) end
    
    window.Holder = outer
    return window
end

-- Player list updates for dropdowns
Players.PlayerAdded:Connect(function()
    for _, opt in pairs(Rayfield.Options) do
        if opt and opt.Type == "Dropdown" and opt.SpecialType == "Player" then
            local list = {}
            for _, p in ipairs(Players:GetPlayers()) do table.insert(list, p.Name) end
            table.sort(list)
            opt:SetValues(list)
        end
    end
end)
Players.PlayerRemoving:Connect(function()
    for _, opt in pairs(Rayfield.Options) do
        if opt and opt.Type == "Dropdown" and opt.SpecialType == "Player" then
            local list = {}
            for _, p in ipairs(Players:GetPlayers()) do table.insert(list, p.Name) end
            table.sort(list)
            opt:SetValues(list)
        end
    end
end)

getgenv().Rayfield = Rayfield
getgenv().Options = Rayfield.Options
getgenv().Toggles = Rayfield.Toggles
return Rayfield
