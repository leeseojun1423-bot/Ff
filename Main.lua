-- Rayfield UI Library - Minimal Working Version
-- Simple, functional, no dependencies

local Rayfield = {}
Rayfield.ScreenGui = Instance.new("ScreenGui")
Rayfield.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
Rayfield.ScreenGui.Parent = game:GetService("CoreGui")

Rayfield.Font = Enum.Font.SourceSans
Rayfield.FontColor = Color3.fromRGB(255,255,255)
Rayfield.MainColor = Color3.fromRGB(30,30,30)
Rayfield.AccentColor = Color3.fromRGB(0,120,255)
Rayfield.OutlineColor = Color3.fromRGB(50,50,50)
Rayfield.BackgroundColor = Color3.fromRGB(20,20,20)

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Mouse = game:GetService("Players").LocalPlayer:GetMouse()

local function Create(Class, Props)
    local inst = Instance.new(Class)
    for k,v in pairs(Props or {}) do
        inst[k] = v
    end
    return inst
end

function Rayfield:Notify(text, time)
    time = time or 3
    local frame = Create("Frame", {
        BackgroundColor3 = self.MainColor,
        BorderColor3 = self.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(0, 300, 0, 40),
        Position = UDim2.new(0.5, -150, 0.3, 0),
        ZIndex = 1000,
        Parent = self.ScreenGui,
        Visible = true,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = self.Font,
        Text = text,
        TextColor3 = self.FontColor,
        TextSize = 16,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = frame,
    })
    TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {Position = UDim2.new(0.5, -150, 0.4, 0)}):Play()
    task.wait(time)
    TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {Position = UDim2.new(0.5, -150, 0.3, 0)}):Play()
    task.wait(0.6)
    frame:Destroy()
end

function Rayfield:CreateWindow(config)
    config = config or {}
    local window = {Tabs = {}}
    
    local MainFrame = Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(0,0,0),
        BorderSizePixel = 0,
        Position = config.Position or UDim2.new(0.5, -250, 0.3, 0),
        Size = config.Size or UDim2.new(0, 500, 0, 400),
        Visible = false,
        ZIndex = 1,
        Parent = self.ScreenGui,
    })
    
    local InnerFrame = Create("Frame", {
        BackgroundColor3 = self.MainColor,
        BorderColor3 = self.AccentColor,
        BorderMode = Enum.BorderMode.Inset,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 1,
        Parent = MainFrame,
    })
    
    -- Title Bar
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = self.Font,
        Text = config.Title or "Rayfield",
        TextColor3 = self.FontColor,
        TextSize = 18,
        Position = UDim2.new(0, 10, 0, 2),
        Size = UDim2.new(1, -20, 0, 25),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
        Parent = InnerFrame,
    })
    
    -- Tab Area
    local TabArea = Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 28),
        Size = UDim2.new(1, -16, 0, 25),
        ZIndex = 2,
        Parent = InnerFrame,
    })
    local TabLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TabArea,
    })
    
    -- Tab Container
    local TabContainer = Create("Frame", {
        BackgroundColor3 = self.BackgroundColor,
        BorderColor3 = self.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Position = UDim2.new(0, 8, 0, 56),
        Size = UDim2.new(1, -16, 1, -64),
        ZIndex = 2,
        Parent = InnerFrame,
    })
    
    -- Make draggable
    MainFrame.Active = true
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local offset = Vector2.new(
                Mouse.X - MainFrame.AbsolutePosition.X,
                Mouse.Y - MainFrame.AbsolutePosition.Y
            )
            if offset.Y > 30 then return end
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                MainFrame.Position = UDim2.new(0, Mouse.X - offset.X, 0, Mouse.Y - offset.Y)
                RunService.RenderStepped:Wait()
            end
        end
    end)
    
    local function AddTab(name)
        local tab = {Groupboxes = {}}
        local btn = Create("Frame", {
            BackgroundColor3 = self.BackgroundColor,
            BorderColor3 = self.OutlineColor,
            Size = UDim2.new(0, 80, 1, 0),
            ZIndex = 3,
            Parent = TabArea,
        })
        Create("TextLabel", {
            BackgroundTransparency = 1,
            Font = self.Font,
            Text = name,
            TextColor3 = self.FontColor,
            TextSize = 14,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 4,
            Parent = btn,
        })
        local blocker = Create("Frame", {
            BackgroundColor3 = self.MainColor,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 1,
            ZIndex = 5,
            Parent = btn,
        })
        
        local tabFrame = Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ZIndex = 2,
            Parent = TabContainer,
        })
        
        local LeftSide = Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 4, 0, 4),
            Size = UDim2.new(0.5, -6, 1, -8),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 3,
            ZIndex = 2,
            Parent = tabFrame,
        })
        local RightSide = Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0.5, 2, 0, 4),
            Size = UDim2.new(0.5, -6, 1, -8),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 3,
            ZIndex = 2,
            Parent = tabFrame,
        })
        
        Create("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = LeftSide,
        })
        Create("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = RightSide,
        })
        
        for _, side in ipairs({LeftSide, RightSide}) do
            side:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                side.CanvasSize = UDim2.new(0, 0, 0, side.UIListLayout.AbsoluteContentSize.Y + 10)
            end)
        end
        
        function tab:Show()
            for _, t in pairs(window.Tabs) do t:Hide() end
            blocker.BackgroundTransparency = 0
            btn.BackgroundColor3 = self.MainColor
            tabFrame.Visible = true
        end
        
        function tab:Hide()
            blocker.BackgroundTransparency = 1
            btn.BackgroundColor3 = self.BackgroundColor
            tabFrame.Visible = false
        end
        
        function tab:AddLeftGroupbox(name)
            return tab:AddGroupbox(name, LeftSide)
        end
        
        function tab:AddRightGroupbox(name)
            return tab:AddGroupbox(name, RightSide)
        end
        
        function tab:AddGroupbox(name, parent)
            local box = {}
            local outer = Create("Frame", {
                BackgroundColor3 = self.BackgroundColor,
                BorderColor3 = self.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 0, 30),
                ZIndex = 2,
                Parent = parent,
            })
            Create("TextLabel", {
                BackgroundTransparency = 1,
                Font = self.Font,
                Text = name,
                TextColor3 = self.FontColor,
                TextSize = 14,
                Position = UDim2.new(0, 6, 0, 2),
                Size = UDim2.new(1, -12, 0, 18),
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 3,
                Parent = outer,
            })
            local container = Create("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 4, 0, 22),
                Size = UDim2.new(1, -8, 1, -26),
                ZIndex = 1,
                Parent = outer,
            })
            Create("UIListLayout", {
                Padding = UDim.new(0, 4),
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = container,
            })
            
            function box:AddToggle(text, default, callback)
                callback = callback or function() end
                local frame = Create("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    ZIndex = 1,
                    Parent = container,
                })
                local toggle = Create("Frame", {
                    BackgroundColor3 = default and self.AccentColor or self.MainColor,
                    BorderColor3 = self.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(0, 20, 0, 20),
                    ZIndex = 2,
                    Parent = frame,
                })
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = text,
                    TextColor3 = self.FontColor,
                    TextSize = 14,
                    Position = UDim2.new(0, 26, 0, 0),
                    Size = UDim2.new(1, -30, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2,
                    Parent = frame,
                })
                local state = default or false
                toggle.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        state = not state
                        toggle.BackgroundColor3 = state and self.AccentColor or self.MainColor
                        callback(state)
                    end
                end)
                return toggle
            end
            
            function box:AddButton(text, callback)
                callback = callback or function() end
                local frame = Create("Frame", {
                    BackgroundColor3 = self.MainColor,
                    BorderColor3 = self.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 0, 22),
                    ZIndex = 1,
                    Parent = container,
                })
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = text,
                    TextColor3 = self.FontColor,
                    TextSize = 14,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 2,
                    Parent = frame,
                })
                frame.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        callback()
                    end
                end)
                return frame
            end
            
            function box:AddLabel(text)
                local label = Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = text,
                    TextColor3 = self.FontColor,
                    TextSize = 14,
                    Size = UDim2.new(1, 0, 0, 18),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 1,
                    Parent = container,
                })
                return label
            end
            
            function box:AddDivider()
                Create("Frame", {
                    BackgroundColor3 = self.OutlineColor,
                    Size = UDim2.new(1, 0, 0, 1),
                    ZIndex = 1,
                    Parent = container,
                })
            end
            
            function box:AddSlider(text, min, max, default, callback)
                callback = callback or function() end
                local frame = Create("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 30),
                    ZIndex = 1,
                    Parent = container,
                })
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = text,
                    TextColor3 = self.FontColor,
                    TextSize = 13,
                    Size = UDim2.new(1, 0, 0, 15),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2,
                    Parent = frame,
                })
                local slider = Create("Frame", {
                    BackgroundColor3 = self.MainColor,
                    BorderColor3 = self.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 0, 0, 15),
                    Size = UDim2.new(1, 0, 0, 12),
                    ZIndex = 2,
                    Parent = frame,
                })
                local fill = Create("Frame", {
                    BackgroundColor3 = self.AccentColor,
                    BorderSizePixel = 0,
                    Size = UDim2.new((default-min)/(max-min), 0, 1, 0),
                    ZIndex = 3,
                    Parent = slider,
                })
                local value = default or min
                slider.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                            local pos = math.clamp((Mouse.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                            value = math.round(min + (max - min) * pos)
                            fill.Size = UDim2.new(pos, 0, 1, 0)
                            callback(value)
                            RunService.RenderStepped:Wait()
                        end
                    end
                end)
                return fill
            end
            
            function box:AddDropdown(text, values, default, callback)
                callback = callback or function() end
                local frame = Create("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 24),
                    ZIndex = 1,
                    Parent = container,
                })
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = text,
                    TextColor3 = self.FontColor,
                    TextSize = 13,
                    Size = UDim2.new(1, 0, 0, 12),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2,
                    Parent = frame,
                })
                local dropdown = Create("Frame", {
                    BackgroundColor3 = self.MainColor,
                    BorderColor3 = self.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 0, 0, 12),
                    Size = UDim2.new(1, 0, 0, 12),
                    ZIndex = 2,
                    Parent = frame,
                })
                local label = Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = self.Font,
                    Text = default or values[1] or "",
                    TextColor3 = self.FontColor,
                    TextSize = 12,
                    Size = UDim2.new(1, 0, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 3,
                    Parent = dropdown,
                })
                local selected = default or values[1] or ""
                dropdown.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        local list = Create("Frame", {
                            BackgroundColor3 = self.MainColor,
                            BorderColor3 = self.OutlineColor,
                            BorderMode = Enum.BorderMode.Inset,
                            Position = UDim2.new(0, 0, 1, 0),
                            Size = UDim2.new(1, 0, 0, 0),
                            ZIndex = 10,
                            Parent = dropdown,
                            Visible = true,
                            ClipsDescendants = true,
                        })
                        local layout = Create("UIListLayout", {
                            Padding = UDim.new(0, 0),
                            FillDirection = Enum.FillDirection.Vertical,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Parent = list,
                        })
                        for _, v in ipairs(values) do
                            local item = Create("TextLabel", {
                                BackgroundColor3 = self.BackgroundColor,
                                Font = self.Font,
                                Text = v,
                                TextColor3 = self.FontColor,
                                TextSize = 12,
                                Size = UDim2.new(1, 0, 0, 18),
                                ZIndex = 11,
                                Parent = list,
                            })
                            item.InputBegan:Connect(function(inp)
                                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                                    selected = v
                                    label.Text = v
                                    callback(v)
                                    list:Destroy()
                                end
                            end)
                        end
                        list.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y)
                    end
                end)
                return dropdown
            end
            
            function box:Resize()
                local size = 0
                for _, child in ipairs(container:GetChildren()) do
                    if not child:IsA("UIListLayout") and child.Visible then
                        size = size + child.Size.Y.Offset
                    end
                end
                outer.Size = UDim2.new(1, 0, 0, math.max(size + 26, 30))
            end
            
            container:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                box:Resize()
            end)
            box:Resize()
            return box
        end
        
        if #window.Tabs == 0 then
            tab:Show()
        end
        
        window.Tabs[name] = tab
        return tab
    end
    
    function window:AddTab(name)
        return AddTab(name)
    end
    
    function window:Toggle()
        MainFrame.Visible = not MainFrame.Visible
    end
    
    -- Toggle with RightControl
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.RightControl then
            window:Toggle()
        end
    end)
    
    if config.AutoShow then
        task.wait(0.5)
        MainFrame.Visible = true
    end
    
    return window
end

getgenv().Rayfield = Rayfield
return Rayfield
