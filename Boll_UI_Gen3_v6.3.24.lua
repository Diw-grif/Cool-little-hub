--[[
    Boll UI Gen 3 v6.3.24 — Standalone AutoStart + Personalization Pack
    Standalone Roblox Luau UI framework for Delta Android / Xeno Windows-style runtimes
    Inspired by modern tabbed dashboards; original implementation.
    Safe UI layer only: no targeting, remote interception, executor APIs,
    gameplay automation, or external library loading.
    Main is built in and protected. Its player carousel/spectating feature is
    intended for Roblox experiences you own/control, using standard APIs.
    Load this source in a supported Roblox Luau client runtime. The GUI
    parent is selected at runtime: gethui/hidden GUI when available, then
    CoreGui, then LocalPlayer.PlayerGui. No anti-cheat bypass, remote
    interception, gameplay automation, or external code loading is included.

    Usage from a LocalScript:
        local BollUI = require(path.to.Boll_UI_Gen3) -- Studio/module workflow
        local Window = BollUI:CreateWindow({
            Title = "Boll UI",
            Subtitle = "Custom Control Panel",
            Theme = "Midnight"
        })

        local Main = Window:GetTab("Main") -- built in; do not recreate it
        local Section = Main:CreateSection("General")
        Section:CreateButton({Name="Test notification", Callback=function()
            BollUI:Notify("Boll UI", "The interface is working.")
        end})
        Section:CreateToggle({Name="Example toggle", Default=false})

    Boll UI v6.1 Gen 3 — feature overview
    --------------------------------
    Window = BollUI:CreateWindow({Title, Subtitle, Theme, ["прозрачность"]=0..1000, Palette="Violet", RPG=5|10|15|20, Particles={Preset=1..10}, Images={{Id, X, Y, Width, Height}}})
    Tab = Window:CreateTab(name, iconText)
    Main = Window:GetTab("Main") -- protected built-in tab
    Section = Tab:CreateSection(name)

    Section widgets:
      CreateParagraph({Content})
      CreateButton({Name, Callback})
      CreateToggle({Id, Name, Default, Callback})
      CreateSlider({Id, Name, Min, Max, Default, Callback})
      CreateDropdown({Id, Name, Options, Default, Callback})
      CreateMultiDropdown({Id, Name, Options, Default, Callback})
      CreateTextbox({Id, Name, Default, Placeholder, Callback})
      CreateKeybind({Name, Default, Callback})
      CreateColorPreset({Name, Presets, Default, Callback})
      CreateColorPicker({Id, Name, Default: Color3, Callback}) -- HSV controls
      CreateDivider()
      CreateLabel({Text, TextSize, Color, Bold})
      CreateProgressBar({Name, Min, Max, Default})
      CreateStepper({Id, Name, Min, Max, Step, Default, Callback})
      CreateButtonGroup({Buttons, Callback})
      CreateRadioGroup({Id, Name, Options, Default, Callback})
      CreateSearchBox({Placeholder, Default, Callback})
      CreateConfirmButton({Name, ConfirmText, Callback})
      CreateCollapsible({Name, Height})
      CreateStatusCard({Title, Description, Color})
      CreateInfoCard({Title, Description, Height})
      CreateSegmentedControl({Id, Options, Default, Callback})
      CreateSwitchGroup({Items})
      CreateNotificationButton({Title, Message, Duration})
      CreateKeybindHint({Name, Key})
      CreatePlayerSpectator({Title})

    v6.2.0: final API, animation, storage, diagnostics and compatibility audit; targeted fixes and expanded regression checks.
    Delta/Xeno live runtime verification is not claimed.
    v6.1.8 Gen 3: performance metrics, configurable notification limits and expanded diagnostics.
    v6.1.6 Gen 3: validated profile storage, optional executor file adapter and profile listing.
    v6.1.5 Gen 3: animation preset layering, category-aware configuration,
    reduced-motion support, per-instance tween replacement and live theme refresh.
    v6.1 Gen 3: lifecycle events, semantic theme bindings, animation categories,
    safer cleanup, responsive camera handling, diagnostics and self-tests.
    v5.0: live theme propagation, storage adapter, modal confirms, filter search.
    v4.1: potato logo, built-in Credits tab (Window:RemoveTab("Credits")),
    Boll UI Doctor (Window:OpenDoctor()), reliable spectating.

    Window utilities:
      OpenDoctor()
      RegisterCommand(name, callback, description)
      OpenCommandPalette()
      CreateThemeStudio(section)
      CreateMotionStudio(section)
      CreateProfileManager(section)
      SelectTab(name), GetTab(name), RemoveTab(name)
      SetTitle(title, subtitle), Destroy()
      SetTransparency(value) -- accepts 0..1 (legacy) or 0..1000
      CreateWindow({["прозрачность"] = 350}) -- aliases: Transparency / transparency

    Profile utilities:
      BollUI:CreateProfile(name)
      BollUI:LoadProfile(name)
      BollUI:ExportProfile() -> JSON string
      BollUI:ImportProfile(jsonString)
      BollUI:GetProfiles(), BollUI:DeleteProfile(name)
      BollUI:SetProfileStorage(adapter), BollUI:CreateFileProfileStorage(options)
      BollUI:SavePersistentProfile(name), LoadPersistentProfile(name), DeletePersistentProfile(name)

    Theme utilities:
      Themes propagate to existing Boll UI controls; BindTheme adds semantic bindings for custom instances.
      BollUI:RegisterTheme(name, colorTable, optionalBaseTheme)
      BollUI:ValidateTheme(colorTable, optionalBaseTheme)
      BollUI:GetThemeSnapshot(name)
      BollUI:GetTheme(name), BollUI:GetThemes()
      BollUI:SetTheme(name), BollUI:SetBranding(title, subtitle)

    Personalization commands (all optional):
      ["прозрачность"] = 0..1000 (also Transparency / transparency)
      Palette = "Violet" (also ["цвет"]; 60+ named shades or #RRGGBB)
      RPG = 5 | 10 | 15 | 20 (rainbow UIStroke coverage; 0 disables)
      Particles = {Preset=1..10, Count=12, Speed=1, Color="Ice", ImageId=123}
      Images = {{Id=123, X=500, Y=300, Width=100, Height=100, ZIndex=81}}
      Coordinates use a 0..1000 top-left-origin canvas; offsets are pixels.

    Motion settings:
      BollUI:SetMotion({Enabled, Reduced, Speed})
      BollUI:GetMotion()

    Profile JSON is returned as text. Window:CreateProfileManager(section)
    creates a small profile panel with save/load/export/import controls.
    Persistent storage is supplied through BollUI:SetProfileStorage(adapter).
    Optional CreateFileProfileStorage() uses guarded readfile/writefile/delfile APIs;
    profile contents are JSON data only and are never executed.

]]

-- Re-executing the same build reuses the published library. A copy left by an
-- older build is destroyed and replaced, so an updated file really takes effect.
local BOLL_BUILD = "6.3.24"
local previousBollUI
pcall(function()
    local environment = _G
    if type(getgenv) == "function" then
        local ok, executorEnvironment = pcall(getgenv)
        if ok and type(executorEnvironment) == "table" then
            environment = executorEnvironment
        end
    end
    if type(environment) == "table" then
        previousBollUI = environment.BollUI
    end
end)

if type(previousBollUI) == "table"
    and previousBollUI._bollUiGen3Singleton == true
    and type(previousBollUI.Initialize) == "function" then
    if previousBollUI._bollBuild == BOLL_BUILD then
        pcall(function()
            local window = previousBollUI:Initialize()
            if window and window.Root and not window._bollSplash then
                window.Root.Visible = true
                if window.ToggleButton then window.ToggleButton.Visible = false end
            end
        end)
        return previousBollUI
    end
    pcall(function() previousBollUI:Destroy() end)
end

local BollUI = {}
BollUI.__index = BollUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local function getCurrentLocalPlayer()
    local current = Players.LocalPlayer
    if current then LocalPlayer = current end
    return current or LocalPlayer
end

-- Runtime detection is informational; UI construction still uses standard
-- Roblox Instances and services. Executor-only APIs are optional and guarded.
local function safeGlobalCall(name)
    local fn
    local ok, value = pcall(function() return _G[name] end)
    if ok and type(value) == "function" then fn = value end
    if not fn then
        local envOk, env = pcall(function()
            if type(getgenv) == "function" then return getgenv() end
            return nil
        end)
        if envOk and type(env) == "table" and type(env[name]) == "function" then
            fn = env[name]
        end
    end
    if not fn then return nil end
    local callOk, result = pcall(fn)
    if callOk then return result end
    return nil
end

local function detectRuntimeName()
    local name = safeGlobalCall("identifyexecutor") or safeGlobalCall("getexecutorname")
    if type(name) == "string" and name ~= "" then return name end
    if safeGlobalCall("gethui") then return "Executor (gethui)" end
    return "Roblox client"
end

local function resolveGuiParent(preferred)
    if preferred then
        local ok, valid = pcall(function() return preferred:IsA("Instance") end)
        if ok and valid then return preferred, "Custom" end
    end
    local hidden = safeGlobalCall("gethui") or safeGlobalCall("get_hidden_gui")
    if hidden then
        local ok, valid = pcall(function() return hidden:IsA("Instance") end)
        if ok and valid then return hidden, "HiddenGui" end
    end
    if CoreGui then return CoreGui, "CoreGui" end
    local player = getCurrentLocalPlayer()
    if player then
        local ok, playerGui = pcall(function()
            return player:FindFirstChildOfClass("PlayerGui")
        end)
        if ok and playerGui then return playerGui, "PlayerGui" end
    end
    return nil, "Unavailable"
end

-- Connections to global services outlive their UI instances unless explicitly
-- disconnected. Keep those subscriptions in one per-library registry.
local function trackConnection(library, connection)
    if library and connection then
        library._connections = library._connections or {}
        -- Prune disconnected subscriptions as camera/input sources are rebound.
        for index = #library._connections, 1, -1 do
            local current = library._connections[index]
            local ok, connected = pcall(function() return current.Connected end)
            if not ok or not connected then
                table.remove(library._connections, index)
            end
        end
        table.insert(library._connections, connection)
    end
    return connection
end

local function disconnectAll(library)
    for _, connection in ipairs(library._connections or {}) do
        pcall(function() connection:Disconnect() end)
    end
    library._connections = {}
end

local Themes = {
    Midnight = {
        Background = Color3.fromRGB(15, 17, 24),
        Panel = Color3.fromRGB(22, 25, 35),
        Panel2 = Color3.fromRGB(29, 33, 45),
        Stroke = Color3.fromRGB(54, 61, 79),
        Text = Color3.fromRGB(239, 242, 250),
        Muted = Color3.fromRGB(148, 157, 177),
        Accent = Color3.fromRGB(157, 91, 255),
        Accent2 = Color3.fromRGB(91, 125, 255),
        Good = Color3.fromRGB(72, 205, 145),
        Bad = Color3.fromRGB(245, 91, 112),
    },
    Crimson = {
        Background = Color3.fromRGB(18, 15, 20),
        Panel = Color3.fromRGB(28, 22, 29),
        Panel2 = Color3.fromRGB(39, 29, 38),
        Stroke = Color3.fromRGB(76, 49, 64),
        Text = Color3.fromRGB(248, 239, 243),
        Muted = Color3.fromRGB(177, 148, 163),
        Accent = Color3.fromRGB(255, 76, 112),
        Accent2 = Color3.fromRGB(255, 126, 91),
        Good = Color3.fromRGB(72, 205, 145),
        Bad = Color3.fromRGB(255, 91, 112),
    },
    Aurora = {
        Background = Color3.fromRGB(13, 20, 25),
        Panel = Color3.fromRGB(20, 31, 37),
        Panel2 = Color3.fromRGB(27, 43, 49),
        Stroke = Color3.fromRGB(48, 77, 79),
        Text = Color3.fromRGB(235, 249, 246),
        Muted = Color3.fromRGB(143, 177, 172),
        Accent = Color3.fromRGB(53, 218, 183),
        Accent2 = Color3.fromRGB(79, 160, 255),
        Good = Color3.fromRGB(72, 205, 145),
        Bad = Color3.fromRGB(245, 91, 112),
    },
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local Motion = {
    Speed = 1,
    Enabled = true,
    Reduced = false,
    Config = {},
    ActiveTweens = {},
    ActiveTweenOwners = setmetatable({}, {__mode = "k"}),
    ActiveTweenByObject = setmetatable({}, {__mode = "k"}),
    PresetName = "Default",
    Preset = {DurationMultiplier = 1, Enabled = true},
}

local function getOwningScreenGui(object)
    if not object then return nil end
    local ok, screen = pcall(function()
        if object:IsA("ScreenGui") then return object end
        return object:FindFirstAncestorOfClass("ScreenGui")
    end)
    return ok and screen or nil
end

local function cancelTweensForGui(gui)
    if not gui then return 0 end
    local cancelled = 0
    local pending = {}
    for activeTween, owner in pairs(Motion.ActiveTweenOwners) do
        if owner == gui then table.insert(pending, activeTween) end
    end
    for _, activeTween in ipairs(pending) do
        pcall(function() activeTween:Cancel() end)
        Motion.ActiveTweens[activeTween] = nil
        Motion.ActiveTweenOwners[activeTween] = nil
        -- Remove the weak object mapping immediately; Completed may not fire
        -- after cancellation in every runtime.
        for object, mappedTween in pairs(Motion.ActiveTweenByObject) do
            if mappedTween == activeTween then
                Motion.ActiveTweenByObject[object] = nil
            end
        end
        cancelled += 1
    end
    return cancelled
end

local function resolveEnum(enumType, value, fallback)
    if typeof(value) == "EnumItem" then return value end
    if type(value) == "string" then
        local ok, result = pcall(function() return enumType[value] end)
        if ok and result then return result end
    end
    return fallback
end

local function resolveTweenConfig(category, fallbackDuration)
    local config = {}
    local function merge(source)
        if type(source) == "table" then
            for key, value in pairs(source) do config[key] = value end
        end
    end
    -- Precedence: built-in defaults -> category preset -> selected global preset -> user default -> user category.
    merge(BollUI._animationPresets and BollUI._animationPresets.Default)
    if category then merge(BollUI._animationPresets and BollUI._animationPresets[category]) end
    merge(Motion.Preset)
    merge(Motion.Config.Default)
    if category then merge(Motion.Config[category]) end
    if config.Duration == nil then config.Duration = fallbackDuration or 0.18 end
    if config.Enabled == nil then config.Enabled = true end
    return config
end

local function tween(object, duration, properties, category)
    if not object or not properties then return nil end
    local objectOk, parent = pcall(function() return object.Parent end)
    if not objectOk or parent == nil then return nil end

    local config = resolveTweenConfig(category, duration)
    local enabled = Motion.Enabled and config.Enabled ~= false and Motion.Preset.Enabled ~= false
    local multiplier = math.clamp(tonumber(config.DurationMultiplier) or 1, 0.05, 5)
    local baseDuration = math.max(0, tonumber(config.Duration) or duration or 0.18)
    local actualDuration = enabled and (Motion.Reduced and 0.06 or (baseDuration * multiplier / math.max(0.1, Motion.Speed))) or 0
    local style = resolveEnum(Enum.EasingStyle, config.EasingStyle, Enum.EasingStyle.Quart)
    local direction = resolveEnum(Enum.EasingDirection, config.EasingDirection, Enum.EasingDirection.Out)
    local delayTime = enabled and math.clamp(tonumber(config.Delay) or 0, 0, 10) or 0
    local info = TweenInfo.new(actualDuration, style, direction, 0, false, delayTime)

    -- Prevent competing tweens on the same instance from fighting over properties.
    local previous = Motion.ActiveTweenByObject[object]
    if previous then
        pcall(function() previous:Cancel() end)
        Motion.ActiveTweens[previous] = nil
        Motion.ActiveTweenOwners[previous] = nil
        if Motion.ActiveTweenByObject[object] == previous then
            Motion.ActiveTweenByObject[object] = nil
        end
    end

    local ok, tw = pcall(TweenService.Create, TweenService, object, info, properties)
    if not ok then return nil end
    Motion.ActiveTweens[tw] = true
    Motion.ActiveTweenOwners[tw] = getOwningScreenGui(object)
    Motion.ActiveTweenByObject[object] = tw
    local completedConnection
    completedConnection = tw.Completed:Connect(function()
        Motion.ActiveTweens[tw] = nil
        Motion.ActiveTweenOwners[tw] = nil
        if Motion.ActiveTweenByObject[object] == tw then
            Motion.ActiveTweenByObject[object] = nil
        end
        if completedConnection then
            completedConnection:Disconnect()
            completedConnection = nil
        end
    end)
    tw:Play()
    return tw
end

local function label(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 20),
        TextWrapped = true,
    }, parent)
end

local function button(parent, text, theme, height)
    local b = make("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 38),
        Text = text or "",
        TextColor3 = theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
    }, parent)
    corner(b, 9)
    local outline = stroke(b, theme.Stroke, 0.2)
    b.MouseEnter:Connect(function()
        tween(outline, 0.14, {Color = theme.Accent, Transparency = 0}, "ButtonHover")
    end)
    b.MouseLeave:Connect(function()
        tween(outline, 0.14, {Color = theme.Stroke, Transparency = 0.2}, "ButtonHover")
    end)
    return b
end

function BollUI:Notify(title, message, duration, options)
    if not self.Screen or not self.Screen.Parent then return end
    options = options or {}
    local t = self.Theme
    local life = math.max(1.2, tonumber(duration) or 3.2)
    self._notifications = self._notifications or {}
    local performanceOptions = self._performanceOptions or {}
    local notificationLimit = math.clamp(math.floor(tonumber(performanceOptions.MaxNotifications) or 6), 1, 20)
    while #self._notifications >= notificationLimit do
        local oldest = table.remove(self._notifications, 1)
        if oldest then pcall(function() oldest:Destroy() end) end
    end
    local stackIndex = #self._notifications
    local toast = make("Frame", {
        Name = "BollNotification",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 360, 0, 18 + stackIndex * 88),
        Size = UDim2.fromOffset(320, 76),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Screen)
    table.insert(self._notifications, toast)
    corner(toast, 13)
    stroke(toast, options.Color or t.Accent, 0.18)

    local rail = make("Frame", {
        BackgroundColor3 = options.Color or t.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, -18),
        Position = UDim2.fromOffset(9, 9),
    }, toast)
    corner(rail, 3)

    local iconText = options.Icon or "●"
    local icon = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(22, 10),
        Size = UDim2.fromOffset(22, 22),
        Text = iconText,
        TextColor3 = options.Color or t.Accent,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
    }, toast)

    local titleLabel = label(toast, title or "Boll UI", 13, t.Text, Enum.Font.GothamBold)
    titleLabel.Position = UDim2.fromOffset(48, 10)
    titleLabel.Size = UDim2.new(1, -60, 0, 20)

    local msg = label(toast, message or "", 11, t.Muted)
    msg.Position = UDim2.fromOffset(22, 35)
    msg.Size = UDim2.new(1, -34, 0, 26)

    local progressBack = make("Frame", {
        BackgroundColor3 = t.Panel2,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 22, 1, -7),
        Size = UDim2.new(1, -34, 0, 2),
    }, toast)
    corner(progressBack, 2)
    local progress = make("Frame", {
        BackgroundColor3 = options.Color or t.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
    }, progressBack)
    corner(progress, 2)

    tween(toast, 0.32, {Position = UDim2.new(1, -18, 0, 18 + stackIndex * 88)}, "NotificationIn")
    tween(progress, life, {Size = UDim2.new(0, 0, 1, 0)}, "NotificationTimer")

    task.delay(life, function()
        if toast and toast.Parent then
            tween(toast, 0.22, {Position = UDim2.new(1, 360, 0, toast.Position.Y.Offset)}, "NotificationOut")
            task.delay(0.24, function()
                if toast then toast:Destroy() end
                for i, item in ipairs(self._notifications or {}) do
                    if item == toast then
                        table.remove(self._notifications, i)
                        break
                    end
                end
                for i, item in ipairs(self._notifications or {}) do
                    if item and item.Parent then
                        tween(item, 0.2, {Position = UDim2.new(1, -18, 0, 18 + (i - 1) * 88)}, "NotificationReflow")
                    end
                end
            end)
        end
    end)
    return toast
end

function BollUI:RegisterTheme(name, values)
    assert(type(name) == "string" and name ~= "", "Theme name must be a non-empty string")
    assert(type(values) == "table", "Theme values must be a table")
    local theme = {}
    for key, defaultValue in pairs(Themes.Midnight) do
        theme[key] = values[key] ~= nil and values[key] or defaultValue
    end
    Themes[name] = theme
    return theme
end

function BollUI:GetTheme(name)
    return Themes[name or self.ThemeName]
end

function BollUI:GetThemes()
    local names = {}
    for name in pairs(Themes) do table.insert(names, name) end
    table.sort(names)
    return names
end

function BollUI:SetTheme(name)
    local selected = Themes[name]
    if not selected then return false end
    self.ThemeName = name
    self.Theme = selected
    if self._onThemeChanged then self._onThemeChanged() end
    self:Notify("Boll UI", "Theme selected: " .. name, 2)
    return true
end

-- Profile system: serializes registered UI control values to JSON strings.
-- The caller decides where/how to store the returned string in their own game.
function BollUI:RegisterControl(controlId, control)
    assert(type(controlId) == "string" and controlId ~= "", "Control ID is required")
    self._controls = self._controls or {}
    self._seenIds = self._seenIds or {}
    self._seenIds[controlId] = (self._seenIds[controlId] or 0) + 1
    if self._seenIds[controlId] > 1 then
        warn("[Boll UI] Duplicate control ID '" .. controlId .. "'; profile registration uses the latest control.")
    end
    self._controls[controlId] = control
end

function BollUI:CaptureProfile()
    local data = {
        Library = "Boll UI",
        Version = self.Version or "4.1.0",
        Theme = self.ThemeName or "Midnight",
        Controls = {},
    }
    for id, control in pairs(self._controls or {}) do
        if type(control.Get) == "function" then
            local ok, value = pcall(control.Get)
            if ok then data.Controls[id] = value end
        end
    end
    return data
end

function BollUI:ExportProfile()
    local HttpService = game:GetService("HttpService")
    local ok, result = pcall(function()
        return HttpService:JSONEncode(self:CaptureProfile())
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result
end

function BollUI:ImportProfile(jsonText)
    local HttpService = game:GetService("HttpService")
    local ok, data = pcall(function()
        return HttpService:JSONDecode(jsonText)
    end)
    if not ok or type(data) ~= "table" or type(data.Controls) ~= "table" then
        return false, "Invalid Boll UI profile"
    end
    if data.Library ~= nil and data.Library ~= "Boll UI" then
        return false, "Profile belongs to a different library"
    end
    if data.Controls == nil then return false, "Profile has no Controls table" end
    if data.Theme and Themes[data.Theme] then
        self:SetTheme(data.Theme)
    end
    local applied, skipped = 0, 0
    for id, value in pairs(data.Controls) do
        local control = self._controls and self._controls[id]
        if control and type(control.Set) == "function" then
            local success = pcall(control.Set, control, value)
            if success then applied = applied + 1 else skipped = skipped + 1 end
        else
            skipped = skipped + 1
        end
    end
    return true, {Applied = applied, Skipped = skipped}
end

function BollUI:CreateProfile(name)
    local profile = self:CaptureProfile()
    profile.Name = tostring(name or "Default")
    self._profiles = self._profiles or {}
    self._profiles[profile.Name] = profile
    return profile
end

function BollUI:LoadProfile(name)
    local profile = self._profiles and self._profiles[name]
    if not profile then return false, "Profile not found" end
    if profile.Theme and self.Themes[profile.Theme] then self:SetTheme(profile.Theme) end
    local applied = 0
    for id, value in pairs(profile.Controls or {}) do
        local control = self._controls and self._controls[id]
        if control and type(control.Set) == "function" then
            local ok = pcall(control.Set, control, value)
            if ok then applied = applied + 1 end
        end
    end
    return true, applied
end

function BollUI:DeleteProfile(name)
    if not self._profiles or not self._profiles[name] then return false end
    self._profiles[name] = nil
    return true
end

function BollUI:GetProfiles()
    local names = {}
    for name in pairs(self._profiles or {}) do table.insert(names, name) end
    table.sort(names)
    return names
end

function BollUI:SetMotion(options)
    if options ~= nil and type(options) ~= "table" then
        return false, "SetMotion expects an options table"
    end
    options = options or {}
    if options.Enabled ~= nil and type(options.Enabled) ~= "boolean" then
        return false, "Enabled must be a boolean"
    end
    if options.Reduced ~= nil and type(options.Reduced) ~= "boolean" then
        return false, "Reduced must be a boolean"
    end
    if options.Speed ~= nil then
        local speed = tonumber(options.Speed)
        if not speed or speed ~= speed or speed == math.huge or speed == -math.huge then
            return false, "Speed must be a finite number"
        end
        Motion.Speed = math.clamp(speed, 0.1, 5)
    end
    if options.Enabled ~= nil then
        self:SetAnimationsEnabled(options.Enabled)
    end
    if options.Reduced ~= nil then Motion.Reduced = options.Reduced end
    return {
        Enabled = Motion.Enabled,
        Reduced = Motion.Reduced,
        Speed = Motion.Speed,
    }
end

function BollUI:GetMotion()
    return {Enabled = Motion.Enabled, Reduced = Motion.Reduced, Speed = Motion.Speed}
end

function BollUI:SetBranding(name, subtitle)
    self.BrandName = tostring(name or "Boll UI")
    self.BrandSubtitle = tostring(subtitle or "Custom Interface Library")
end

function BollUI:GetRuntimeInfo()
    local parent, parentKind = resolveGuiParent()
    return {
        Runtime = detectRuntimeName(),
        GuiParent = parentKind,
        HasLocalPlayer = getCurrentLocalPlayer() ~= nil,
        HasCoreGui = CoreGui ~= nil,
        HasHiddenGui = parentKind == "HiddenGui",
        Platform = (UserInputService.TouchEnabled and UserInputService.MouseEnabled) and "Hybrid"
            or (UserInputService.TouchEnabled and "Touch")
            or (UserInputService.MouseEnabled and "Desktop")
            or "Unknown",
    }
end


-- Compatibility Engine (read-only): reports available Roblox services and
-- optional runtime capabilities. It deliberately performs no writes, input
-- synthesis, remote calls, or game/player state changes.
local function compatibilityService(name)
    local ok, service = pcall(function()
        return game:GetService(name)
    end)
    if ok and service ~= nil then
        return {Available = true, Service = service}
    end
    return {Available = false, Reason = ok and "Service unavailable" or tostring(service)}
end

local getOptionalRuntimeFunction -- defined below

local function compatibilityFunction(name)
    local fn = getOptionalRuntimeFunction(name)
    return type(fn) == "function"
end

function BollUI:GetCompatibilityReport()
    local services = {}
    local requiredServices = {
        "Players", "TweenService", "UserInputService",
        "RunService", "GuiService", "HttpService",
    }
    for _, serviceName in ipairs(requiredServices) do
        local result = compatibilityService(serviceName)
        services[serviceName] = {Available = result.Available, Reason = result.Reason}
    end

    local playerGuiAvailable = false
    local currentPlayer = getCurrentLocalPlayer()
    if currentPlayer then
        local ok, playerGui = pcall(function()
            return currentPlayer:FindFirstChildOfClass("PlayerGui")
        end)
        playerGuiAvailable = ok and playerGui ~= nil
    end

    local hiddenGuiAvailable = compatibilityFunction("gethui")
        or compatibilityFunction("get_hidden_gui")
    local screenGuiOk, screenGuiAvailable = pcall(function()
        local probe = Instance.new("ScreenGui")
        probe:Destroy()
        return true
    end)
    local gui = {
        ScreenGui = screenGuiOk and screenGuiAvailable == true,
        CoreGui = CoreGui ~= nil,
        PlayerGui = playerGuiAvailable,
        HiddenGuiParent = hiddenGuiAvailable,
        PreferredParent = select(2, resolveGuiParent()),
    }

    local input = {
        UserInputService = services.UserInputService.Available,
        TouchEnabled = false,
        MouseEnabled = false,
        KeyboardEnabled = false,
        GamepadEnabled = false,
        ActivationEvent = "GuiButton.Activated",
    }
    if services.UserInputService.Available then
        local ok, touch, mouse, keyboard, gamepad = pcall(function()
            return UserInputService.TouchEnabled, UserInputService.MouseEnabled,
                UserInputService.KeyboardEnabled, UserInputService.GamepadEnabled
        end)
        if ok then
            input.TouchEnabled, input.MouseEnabled = touch == true, mouse == true
            input.KeyboardEnabled, input.GamepadEnabled = keyboard == true, gamepad == true
        end
    end
    input.Platform = (input.TouchEnabled and input.MouseEnabled) and "Hybrid"
        or (input.TouchEnabled and "Touch")
        or (input.MouseEnabled and "Desktop")
        or (input.GamepadEnabled and "Gamepad")
        or "Unknown"

    local storageFunctions = {
        readfile = compatibilityFunction("readfile"),
        writefile = compatibilityFunction("writefile"),
        isfile = compatibilityFunction("isfile"),
        makefolder = compatibilityFunction("makefolder"),
        isfolder = compatibilityFunction("isfolder"),
        delfile = compatibilityFunction("delfile"),
        listfiles = compatibilityFunction("listfiles"),
    }
    local storage = {
        HttpServiceJSON = services.HttpService.Available,
        ProfileAdapterConfigured = type(self._profileStorage) == "table",
        OptionalFileFunctions = storageFunctions,
        FileAdapterAvailable = storageFunctions.readfile
            and storageFunctions.writefile and storageFunctions.delfile,
    }

    local animation = {
        TweenService = services.TweenService.Available,
        Create = false,
        PlaybackState = false,
        EnumEasingStyles = false,
        ReducedMotionSetting = type(self.GetMotion) == "function",
    }
    if services.TweenService.Available then
        local createOk, createAvailable = pcall(function()
            return type(TweenService.Create) == "function"
        end)
        local stateOk, stateAvailable = pcall(function()
            return Enum.PlaybackState.Completed ~= nil
        end)
        local easingOk, easingAvailable = pcall(function()
            return Enum.EasingStyle.Quad ~= nil
        end)
        animation.Create = createOk and createAvailable == true
        animation.PlaybackState = stateOk and stateAvailable == true
        animation.EnumEasingStyles = easingOk and easingAvailable == true
    end

    local runtime = {
        Name = detectRuntimeName(),
        IsStudio = false,
        IsClient = false,
    }
    local runService = compatibilityService("RunService")
    if runService.Available then
        pcall(function()
            runtime.IsStudio = runService.Service:IsStudio()
            runtime.IsClient = runService.Service:IsClient()
        end)
    end

    local warnings = {}
    local missingOptional = {}
    local function warnIfMissing(label, available)
        if not available then
            table.insert(missingOptional, label)
            table.insert(warnings, label .. " is unavailable; related optional features may be limited.")
        end
    end
    warnIfMissing("Hidden GUI parent API", gui.HiddenGuiParent)
    warnIfMissing("Persistent file storage APIs", storage.FileAdapterAvailable)
    warnIfMissing("Gamepad input", input.GamepadEnabled)
    warnIfMissing("TweenService", animation.TweenService)

    local requiredAvailable = true
    for _, item in pairs(services) do
        if not item.Available then requiredAvailable = false end
    end

    return {
        Version = self.Version,
        Runtime = runtime,
        TargetProfiles = {
            DeltaAndroid = "Best-effort capability profile; exact runtime version is not identified or certified.",
            XenoWindows = "Best-effort capability profile; exact runtime version is not identified or certified.",
        },
        Overall = requiredAvailable and "Core services available" or "Some required services unavailable",
        RequiredServices = services,
        GUI = gui,
        Input = input,
        Storage = storage,
        Animation = animation,
        OptionalCapabilities = {
            IdentifyExecutor = compatibilityFunction("identifyexecutor"),
            HiddenGuiParent = gui.HiddenGuiParent,
            FileStorage = storage.FileAdapterAvailable,
        },
        MissingOptionalCapabilities = missingOptional,
        Warnings = warnings,
        Safety = {
            ReadOnly = true,
            MutatesGameState = false,
            SendsNetworkRequests = false,
            SynthesizesInput = false,
        },
    }
end

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

-- Original potato mark drawn from frames (no image assets, crisp at any scale).
local function potatoLogo(parent, position, size)
    local holder = make("Frame", {
        Name = "PotatoLogo",
        BackgroundTransparency = 1,
        Position = position,
        Size = UDim2.fromOffset(size, size),
    }, parent)
    local function blob(x, y, w, h, color, rotation, z)
        local f = make("Frame", {
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Rotation = rotation or 0,
            ZIndex = z or 1,
        }, holder)
        make("UICorner", {CornerRadius = UDim.new(0.5, 0)}, f)
        return f
    end
    local skin = Color3.fromRGB(214, 160, 92)
    local outline = Color3.fromRGB(120, 78, 42)
    stroke(blob(0.5, 0.5, 0.92, 0.7, skin, -28), outline)
    blob(0.38, 0.36, 0.26, 0.11, Color3.fromRGB(244, 208, 146), -35, 2)
    blob(0.66, 0.34, 0.09, 0.07, outline, -20, 3)
    blob(0.34, 0.62, 0.1, 0.07, outline, 25, 3)
    blob(0.62, 0.62, 0.07, 0.05, outline, -40, 3)
    return holder
end

local CREDIT_NAMES = {"Kokofanto337", "kokofanto339", "hojshreka"}

local function buildCredits(window, t)
    local tab = window:CreateTab("Credits", "★")
    local section = tab:CreateSection("Developers")
    for _, userName in ipairs(CREDIT_NAMES) do
        local card = make("Frame", {
            Name = "CreditCard",
            BackgroundColor3 = t.Panel2,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 68),
        }, section.Frame)
        corner(card, 12)
        stroke(card, t.Stroke, 0.3)
        local avatar = make("ImageLabel", {
            BackgroundColor3 = t.Panel,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(9, 9),
            Size = UDim2.fromOffset(50, 50),
            Image = "",
        }, card)
        corner(avatar, 25)
        stroke(avatar, t.Accent, 0.1)
        local nameLabel = label(card, userName, 14, t.Text, Enum.Font.GothamBold)
        nameLabel.Position = UDim2.fromOffset(72, 13)
        nameLabel.Size = UDim2.new(1, -84, 0, 20)
        local status = label(card, "Loading avatar...", 11, t.Muted)
        status.Position = UDim2.fromOffset(72, 36)
        status.Size = UDim2.new(1, -84, 0, 18)
        -- Credits are intentionally static: opening the library does not
        -- trigger background username or thumbnail lookups.
        status.Text = "Boll UI contributor"
    end
end

-- Boll UI Doctor: every reported issue comes from a check run on the live UI.
local function installDoctor(window, gui, t, root, scale)
    local library = window.Library
    local issues, selected, previewed = {}, nil, nil
    local history = {}
    local scanning, watching, pending = false, false, false
    local checksRun = 0

    local panel = make("Frame", {
        Name = "BollDoctor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(520, 430),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        Visible = false,
        Active = true,
        ZIndex = 60,
    }, gui)
    corner(panel, 15)
    stroke(panel, t.Accent, 0.15)
    local panelScale = make("UIScale", {Scale = 1}, panel)

    potatoLogo(panel, UDim2.fromOffset(12, 10), 30)
    local heading = label(panel, "Boll UI Doctor", 16, t.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(50, 14)
    heading.Size = UDim2.fromOffset(200, 22)
    local status = label(panel, "Not scanned", 13, t.Muted, Enum.Font.GothamBold)
    status.Position = UDim2.fromOffset(260, 14)
    status.Size = UDim2.fromOffset(190, 22)
    status.TextXAlignment = Enum.TextXAlignment.Right

    local function act(text, x, y, w)
        local b = button(panel, text, t, 30)
        b.Position = UDim2.fromOffset(x, y)
        b.Size = UDim2.fromOffset(w, 30)
        b.TextSize = 12
        return b
    end
    local close = act("×", 472, 10, 36)
    local run = act("Run Diagnostics", 12, 50, 180)
    local again = act("Scan Again", 198, 50, 150)
    local watch = act("Watch: Off", 354, 50, 154)

    local rail = make("Frame", {
        BackgroundColor3 = t.Panel2, BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 88), Size = UDim2.fromOffset(496, 4),
    }, panel)
    local fill = make("Frame", {
        BackgroundColor3 = t.Accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1),
    }, rail)
    local summary = label(panel, "Press Run Diagnostics.", 11, t.Muted)
    summary.Position = UDim2.fromOffset(12, 96)
    summary.Size = UDim2.fromOffset(496, 18)

    local function scroller(y, h)
        local s = make("ScrollingFrame", {
            BackgroundColor3 = t.Background, BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(496, h),
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4, ScrollBarImageColor3 = t.Accent,
        }, panel)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, s)
        return s
    end
    local list = scroller(118, 150)
    local detail = scroller(274, 108)
    local detailText = label(detail, "Select an issue to see its cause.", 11, t.Text)
    detailText.Size = UDim2.new(1, -10, 0, 20)
    detailText.TextYAlignment = Enum.TextYAlignment.Top

    local previewButton = act("Preview Fix", 12, 390, 160)
    local applyButton = act("Apply Fix", 180, 390, 160)
    local undoButton = act("Undo", 348, 390, 160)

    local function enable(b, on)
        b.Active = on
        b.TextTransparency = on and 0 or 0.55
    end
    local function refreshButtons()
        enable(previewButton, selected ~= nil and selected.Fix ~= nil)
        enable(applyButton, previewed ~= nil and previewed == selected)
        enable(undoButton, #history > 0)
    end

    local function describe(issue)
        return "[" .. issue.Severity .. "] " .. issue.Component
            .. "\nCause: " .. issue.Cause
            .. "\nHow to fix: " .. issue.Advice
            .. (issue.Fix and "\nSafe Fix is available." or "\nManual fix only.")
    end

    local function nameOf(object)
        local parts, current = {}, object
        while current and current ~= gui do
            local text = current.Name
            if current:IsA("TextButton") and current.Text ~= "" then
                text = "Button '" .. string.sub(current.Text, 1, 24) .. "'"
            end
            table.insert(parts, 1, text)
            current = current.Parent
        end
        while #parts > 4 do table.remove(parts, 1) end
        return table.concat(parts, " > ")
    end

    local function shown(object)
        local current = object
        while current and current ~= gui do
            if current:IsA("GuiObject") and not current.Visible then return false end
            current = current.Parent
        end
        return true
    end

    local function insideScroller(object)
        local current = object.Parent
        while current and current ~= root do
            if current:IsA("ScrollingFrame") then return current end
            current = current.Parent
        end
        return nil
    end

    local function luminance(c)
        local function channel(v)
            return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
        end
        return 0.2126 * channel(c.R) + 0.7152 * channel(c.G) + 0.0722 * channel(c.B)
    end
    local function contrast(a, b)
        local x, y = luminance(a), luminance(b)
        return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
    end
    local function backgroundOf(object)
        local current = object
        while current and current:IsA("GuiObject") do
            if current.BackgroundTransparency < 0.5 then return current.BackgroundColor3 end
            current = current.Parent
        end
        return nil
    end

    local function add(severity, component, cause, advice, fix)
        table.insert(issues, {Severity = severity, Component = component,
            Cause = cause, Advice = advice, Fix = fix})
    end

    local function checkScreen()
        checksRun += 1
        if not root.Visible then
            add("Info", "Window", "The window is hidden, so layout checks were skipped.",
                "Show the window and scan again.")
            return
        end
        local screen = gui.AbsoluteSize
        local p, s = root.AbsolutePosition - gui.AbsolutePosition, root.AbsoluteSize
        if p.X < -1 or p.Y < -1 or p.X + s.X > screen.X + 1 or p.Y + s.Y > screen.Y + 1 then
            local fit = math.min(scale.Scale, screen.X / root.Size.X.Offset, screen.Y / root.Size.Y.Offset)
            add("Error", "Window", "The window extends past the screen edge.",
                "Center the window and scale it to fit.", {
                    {root, "Position", UDim2.fromScale(0.5, 0.5)},
                    {scale, "Scale", fit},
                })
        end
    end

    local function checkTabs()
        checksRun += 1
        if not window.Tabs.Main then
            add("Error", "Tabs", "The built-in Main tab is missing.", "Recreate the window.")
            return
        end
        local visible, broken = 0, false
        for name, tab in pairs(window.Tabs) do
            checksRun += 1
            if not (tab.Page.Parent and tab.Button.Parent) then
                broken = true
                add("Error", "Tab " .. name, "Its page or navigation button was destroyed.",
                    "Remove it with Window:RemoveTab and create it again.")
            else
                if tab.Page.Visible then visible += 1 end
                if not tab.Page:FindFirstChildWhichIsA("GuiObject") then
                    add("Warning", "Tab " .. name, "The tab has no content.",
                        "Add a section with Tab:CreateSection, or remove the tab.")
                end
            end
        end
        local active = window.ActiveTab
        if not broken and (visible ~= 1 or not active or not active.Page.Visible) then
            local fix = {{window, "ActiveTab", window.Tabs.Main}}
            for name, tab in pairs(window.Tabs) do
                table.insert(fix, {tab.Page, "Visible", name == "Main"})
            end
            add("Error", "Tabs", "Visible pages do not match the active tab.",
                "Show only the Main page.", fix)
        end
    end

    local function checkIds()
        checksRun += 1
        for id, count in pairs(library._seenIds or {}) do
            if count > 1 then
                add("Error", "Control ID '" .. id .. "'", "Registered " .. count
                    .. " times; only the last control is saved in profiles.",
                    "Give each control a unique Id in your code.")
            end
        end
        checksRun += 1
        if library.Theme ~= t then
            add("Info", "Theme", "The selected theme differs from the one this window was built with.",
                "Create the window again with the new Theme to restyle it.")
        end
    end

    local function checkElement(object)
        if not object:IsA("GuiObject") or not object.Parent then return end
        checksRun += 1
        if object:GetAttribute("BollMissingHandler") then
            add("Warning", nameOf(object), "The button has no Callback, so pressing it does nothing.",
                "Pass a Callback when creating it.")
        end
        if object.Name == "Section" then
            local widgets = 0
            for _, child in ipairs(object:GetChildren()) do
                if child:IsA("GuiObject") then widgets += 1 end
            end
            if widgets <= 1 then
                add("Info", nameOf(object), "The section only has a heading.", "Add widgets or remove it.")
            end
        end
        if not root.Visible or not shown(object) then return end

        local size = object.AbsoluteSize
        local interactive = object:IsA("GuiButton") or object:IsA("TextBox")
        if interactive then
            if size.X <= 0 or size.Y <= 0 then
                add("Error", nameOf(object), "The control has zero size and cannot be used.",
                    "Give it a positive size.", {{object, "Size", UDim2.fromOffset(120, 32)}})
                return
            elseif size.Y < 18 and UserInputService.TouchEnabled then
                add("Info", nameOf(object), "Small touch target (" .. math.floor(size.Y) .. " px high).",
                    "Make it taller for phones and tablets.")
            end
            for _, other in ipairs(object.Parent:GetChildren()) do
                if other ~= object and (other:IsA("GuiButton") or other:IsA("TextBox")) and other.Visible then
                    local a, b = object.AbsolutePosition, other.AbsolutePosition
                    local w = math.min(a.X + size.X, b.X + other.AbsoluteSize.X) - math.max(a.X, b.X)
                    local h = math.min(a.Y + size.Y, b.Y + other.AbsoluteSize.Y) - math.max(a.Y, b.Y)
                    -- report each pair once
                    if w > 4 and h > 4 and (a.Y < b.Y or (a.Y == b.Y and a.X < b.X)) then
                        add("Warning", nameOf(object), "Overlaps " .. nameOf(other) .. ".",
                            "Change the Position or Size of one of them.")
                    end
                end
            end
        end

        local scrolling = insideScroller(object)
        local bounds = scrolling or root
        local over = object.AbsolutePosition.X + size.X - (bounds.AbsolutePosition.X + bounds.AbsoluteSize.X)
        if over > 2 and object.Rotation == 0 then
            local current = object.Size
            add("Warning", nameOf(object), "Sticks out " .. math.floor(over) .. " px past the right edge of its container.",
                "Reduce its width.", {{object, "Size", UDim2.new(current.X.Scale,
                    current.X.Offset - math.ceil(over / math.max(0.1, scale.Scale)),
                    current.Y.Scale, current.Y.Offset)}})
        end

        if object:IsA("ImageLabel") and object.Image == "" then
            add("Info", nameOf(object), "The image is empty (still loading or failed to load).",
                "Scan again later, or check the image source.")
        end

        if (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Text ~= "" then
            if not object.TextFits and not object.TextScaled and size.X > 0 then
                local limit = Instance.new("UITextSizeConstraint")
                limit.MaxTextSize = object.TextSize
                limit.MinTextSize = 8
                add("Warning", nameOf(object), "The text does not fit and is cut off.",
                    "Let the text shrink to fit.", {
                        {limit, "Parent", object},
                        {object, "TextScaled", true},
                    })
            end
            local background = backgroundOf(object)
            if background and contrast(object.TextColor3, background) < 2.2 then
                local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
                add("Warning", nameOf(object), "Text is hard to read on this background.",
                    "Use a text color with more contrast.", {{object, "TextColor3",
                        contrast(white, background) > contrast(black, background) and white or black}})
            end
        end
    end

    local function select(issue)
        selected, previewed = issue, nil
        detailText.Text = describe(issue)
        refreshButtons()
    end

    local function render()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local errors, warnings = 0, 0
        local rank = {Error = 1, Warning = 2, Info = 3}
        table.sort(issues, function(a, b) return rank[a.Severity] < rank[b.Severity] end)
        for index, issue in ipairs(issues) do
            if issue.Severity == "Error" then errors += 1 end
            if issue.Severity == "Warning" then warnings += 1 end
            local item = button(list, " [" .. issue.Severity .. "] " .. issue.Component, t, 28)
            item.Size = UDim2.new(1, -8, 0, 28)
            item.LayoutOrder = index
            item.TextSize = 11
            item.TextXAlignment = Enum.TextXAlignment.Left
            item.TextTruncate = Enum.TextTruncate.AtEnd
            item.Activated:Connect(function() select(issue) end)
        end
        status.Text = errors > 0 and "Error" or (warnings > 0 and "Warning" or "Healthy")
        status.TextColor3 = errors > 0 and t.Bad
            or (warnings > 0 and Color3.fromRGB(255, 190, 80) or t.Good)
        summary.Text = "Checks: " .. checksRun .. "   Issues: " .. #issues
            .. "   (geometry: visible tab only)"
        selected, previewed = nil, nil
        detailText.Text = #issues > 0 and "Select an issue to see its cause." or "No issues found."
        refreshButtons()
    end

    local function scan()
        if scanning or not gui.Parent then return end
        scanning = true
        task.spawn(function()
            local ok, err = pcall(function()
                issues, checksRun = {}, 0
                status.Text = "Scanning..."
                status.TextColor3 = t.Muted
                fill.Size = UDim2.fromScale(0, 1)
                task.wait() -- let layout settle
                checkScreen()
                checkTabs()
                checkIds()
                local objects = root:GetDescendants()
                for index, object in ipairs(objects) do
                    checkElement(object)
                    if index % 100 == 0 then
                        fill.Size = UDim2.fromScale(index / #objects, 1)
                        task.wait()
                    end
                end
                fill.Size = UDim2.fromScale(1, 1)
                render()
            end)
            scanning = false
            if not ok then
                status.Text = "Scan failed"
                summary.Text = tostring(err)
            end
        end)
    end

    -- Debounced, event-driven re-check: no polling loop.
    local function changed()
        if not watching or pending or not panel.Visible then return end
        pending = true
        task.delay(0.6, function()
            pending = false
            if watching and panel.Visible then scan() end
        end)
    end

    local function fitPanel()
        local screen = gui.AbsoluteSize
        if screen.X > 0 then
            panelScale.Scale = math.clamp(math.min(screen.X / 540, screen.Y / 450), 0.5, 1)
        end
        changed()
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPanel)
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(changed)
    library._onThemeChanged = changed
    window._onTabChanged = changed

    run.Activated:Connect(scan)
    again.Activated:Connect(scan)
    watch.Activated:Connect(function()
        watching = not watching
        watch.Text = watching and "Watch: On" or "Watch: Off"
    end)
    close.Activated:Connect(function() panel.Visible = false end)

    previewButton.Activated:Connect(function()
        if not (selected and selected.Fix) then return end
        local lines = {"Preview (nothing changed yet):"}
        for _, change in ipairs(selected.Fix) do
            local object, property, value = change[1], change[2], change[3]
            local target = object == window and "Window" or object.ClassName
            local function show(v)
                if type(v) == "table" then return v.Name end
                if typeof(v) == "Instance" then return v.Name end
                return tostring(v)
            end
            table.insert(lines, target .. "." .. property .. ": " .. show(object[property]) .. "  →  " .. show(value))
        end
        previewed = selected
        detailText.Text = table.concat(lines, "\n")
        refreshButtons()
    end)

    applyButton.Activated:Connect(function()
        if not previewed or previewed ~= selected or scanning then return end
        local undo = {}
        local ok = pcall(function()
            for _, change in ipairs(selected.Fix) do
                local object, property, value = change[1], change[2], change[3]
                local old = object[property]
                object[property] = value
                table.insert(undo, {object, property, old})
            end
        end)
        if #undo > 0 then table.insert(history, undo) end
        library:Notify("Boll UI Doctor", ok and "Fix applied." or "Fix could not be fully applied; use Undo.", 3)
        scan()
    end)

    undoButton.Activated:Connect(function()
        if scanning then return end
        local undo = table.remove(history)
        if not undo then return end
        for index = #undo, 1, -1 do
            pcall(function() undo[index][1][undo[index][2]] = undo[index][3] end)
        end
        library:Notify("Boll UI Doctor", "Last fix undone.", 3)
        scan()
    end)

    function window:OpenDoctor()
        root.Visible = true
        if library.ToggleButton then library.ToggleButton.Visible = false end
        panel.Visible = true
        fitPanel()
        refreshButtons()
    end
    window:RegisterCommand("Boll UI Doctor", function() window:OpenDoctor() end, "Diagnose the interface")
end

function BollUI:CreateWindow(options)
    options = options or {}
    local themeName = options.Theme or "Midnight"
    self.ThemeName = Themes[themeName] and themeName or "Midnight"
    self.Theme = Themes[self.ThemeName]
    local t = self.Theme
    self._seenIds = {} -- duplicate IDs are tracked per window

    local gui = make("ScreenGui", {
        Name = "Boll_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    }, nil)

    local guiParent, guiParentKind = resolveGuiParent(options.GuiParent)
    local parented = false
    if guiParent then
        local ok = pcall(function() gui.Parent = guiParent end)
        parented = ok and gui.Parent == guiParent
    end
    local currentPlayer = getCurrentLocalPlayer()
    if not parented and currentPlayer then
        local fallbackOk, playerGui = pcall(function()
            return currentPlayer:FindFirstChildOfClass("PlayerGui")
                or currentPlayer:WaitForChild("PlayerGui", 8)
        end)
        if fallbackOk and playerGui then
            local ok = pcall(function() gui.Parent = playerGui end)
            parented = ok and gui.Parent == playerGui
            if parented then guiParentKind = "PlayerGui" end
        end
    end
    if not parented then
        pcall(function() gui:Destroy() end)
        error("Boll UI: no supported GUI parent was available (gethui/CoreGui/PlayerGui)")
    end
    self.RuntimeInfo = {
        Runtime = detectRuntimeName(),
        GuiParent = guiParentKind,
        Platform = (UserInputService.TouchEnabled and UserInputService.MouseEnabled) and "Hybrid"
            or (UserInputService.TouchEnabled and "Touch")
            or (UserInputService.MouseEnabled and "Desktop")
            or "Unknown",
    }
    -- Shared press feedback for every TextButton created inside this window.
    -- Exactly three variants are selected independently of the active theme.
    local pressRandom = Random.new()
    local pressState = setmetatable({}, {__mode = "k"})
    local function bindPressAnimation(target)
        if not target or not target:IsA("TextButton") then return end
        if target:GetAttribute("BollPressAnimationBound") then return end
        target:SetAttribute("BollPressAnimationBound", true)

        local scale = target:FindFirstChild("BollPressScale")
        if not scale then
            scale = Instance.new("UIScale")
            scale.Name = "BollPressScale"
            scale.Scale = 1
            scale.Parent = target
        end

        target.Activated:Connect(function()
            if not target.Parent then return end
            local previous = pressState[target]
            if previous then
                for _, activeTween in ipairs(previous) do
                    pcall(function() activeTween:Cancel() end)
                end
            end

            local variant = pressRandom:NextInteger(1, 3)
            local state = {}
            pressState[target] = state

            local function playSequence(object, firstGoal, secondGoal)
                local first = TweenService:Create(
                    object,
                    TweenInfo.new(0.085, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    firstGoal
                )
                state[#state + 1] = first
                first.Completed:Connect(function(playbackState)
                    if playbackState ~= Enum.PlaybackState.Completed
                        or pressState[target] ~= state or not object.Parent then
                        return
                    end
                    local second = TweenService:Create(
                        object,
                        TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                        secondGoal
                    )
                    state[#state + 1] = second
                    second:Play()
                end)
                first:Play()
            end

            if variant == 1 then
                -- Soft compression and recovery.
                playSequence(scale, {Scale = 0.965}, {Scale = 1})
            elseif variant == 2 then
                -- Small scale impulse and recovery.
                playSequence(scale, {Scale = 1.035}, {Scale = 1})
            else
                -- Brief transparency pulse, then restore the exact prior value.
                local originalTransparency = target.BackgroundTransparency
                playSequence(target,
                    {BackgroundTransparency = math.clamp(originalTransparency + 0.13, 0, 1)},
                    {BackgroundTransparency = originalTransparency}
                )
            end
        end)
    end

    local function scanPressButtons(container)
        for _, descendant in ipairs(container:GetDescendants()) do
            bindPressAnimation(descendant)
        end
    end
    scanPressButtons(gui)
    local pressAddedConnection = gui.DescendantAdded:Connect(bindPressAnimation)
    gui.Destroying:Connect(function()
        if pressAddedConnection then pressAddedConnection:Disconnect() end
        for _, state in pairs(pressState) do
            for _, activeTween in ipairs(state) do
                pcall(function() activeTween:Cancel() end)
            end
        end
        table.clear(pressState)
    end)

    self.Screen = gui
    gui.Destroying:Connect(function()
        if self.Screen == gui then
            disconnectAll(self)
            self.Screen = nil
            self.ToggleButton = nil
        end
        for instance in pairs(self._themeBindings or {}) do
            local belongsToGui = false
            if instance then
                local ok, result = pcall(function()
                    return instance == gui or instance:IsDescendantOf(gui)
                end)
                belongsToGui = ok and result
            end
            if belongsToGui then
                self._themeBindings[instance] = nil
            end
        end
    end)

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(760, 500),
        BackgroundColor3 = t.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, self.CornerRadius or 16)
    root.BackgroundTransparency = self.Transparency or 0
    stroke(root, t.Stroke, 0.05)

    -- Soft entrance animation.
    root.Size = UDim2.fromOffset(720, 470)
    tween(root, 0.32, {Size = UDim2.fromOffset(760, 500)}, "Open")

    local scale = make("UIScale", {Scale = 1}, root)
    local responsiveEnabled = options.Responsive ~= false
    local responsiveMinScale = math.clamp(tonumber(options.MinScale) or 0.35, 0.25, 1)
    local responsivePadding = math.max(8, tonumber(options.ResponsivePadding) or 16)
    local lastViewport = Vector2.new(0, 0)

    local function currentViewport()
        local camera = workspace.CurrentCamera
        if not camera then return nil end
        return camera.ViewportSize
    end

    local function clampRootToViewport(viewport)
        viewport = viewport or currentViewport()
        if not viewport or not root.Parent then return end
        local absolute = root.AbsoluteSize
        local halfX, halfY = absolute.X * 0.5, absolute.Y * 0.5
        local minX, maxX = halfX + responsivePadding, viewport.X - halfX - responsivePadding
        local minY, maxY = halfY + responsivePadding, viewport.Y - halfY - responsivePadding
        local position = root.Position
        local centerX = viewport.X * position.X.Scale + position.X.Offset
        local centerY = viewport.Y * position.Y.Scale + position.Y.Offset
        if minX <= maxX then
            centerX = math.clamp(centerX, minX, maxX)
        else
            centerX = viewport.X * 0.5
        end
        if minY <= maxY then
            centerY = math.clamp(centerY, minY, maxY)
        else
            centerY = viewport.Y * 0.5
        end
        root.Position = UDim2.fromOffset(centerX, centerY)
    end

    local function fitScale()
        local viewport = currentViewport()
        if not viewport then return end
        lastViewport = viewport
        if responsiveEnabled then
            local availableX = math.max(1, viewport.X - responsivePadding * 2)
            local availableY = math.max(1, viewport.Y - responsivePadding * 2)
            local fit = math.min(availableX / 760, availableY / 500)
            scale.Scale = math.clamp(fit, responsiveMinScale, 1)
        else
            scale.Scale = math.clamp(tonumber(options.Scale) or 1, 0.25, 2)
        end
        task.defer(function()
            if root.Parent then clampRootToViewport(viewport) end
        end)
    end
    fitScale()
    local viewportConnection
    local function bindViewportCamera()
        if viewportConnection then
            pcall(function() viewportConnection:Disconnect() end)
            viewportConnection = nil
        end
        local camera = workspace.CurrentCamera
        if camera then
            viewportConnection = trackConnection(self, camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale))
        end
        fitScale()
    end
    trackConnection(self, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportCamera))
    bindViewportCamera()

    local top = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
    }, root)
    local accent = make("Frame", {
        BackgroundColor3 = t.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
    }, top)
    local brandName = options.Title or options.Brand or self.BrandName or "Boll UI"
    local brandSubtitle = options.Subtitle or self.BrandSubtitle or "Custom Interface Library"
    local title = label(top, brandName, 18, t.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(66, 10)
    title.Size = UDim2.new(1, -150, 0, 25)
    potatoLogo(top, UDim2.fromOffset(14, 11), 42)
    local subtitle = label(top, brandSubtitle, 11, t.Muted)
    subtitle.Position = UDim2.fromOffset(67, 36)
    subtitle.Size = UDim2.new(1, -150, 0, 18)

    local close = button(top, "×", t, 34)
    close.Size = UDim2.fromOffset(36, 34)
    close.Position = UDim2.new(1, -52, 0, 16)
    close.TextSize = 22
    close.Activated:Connect(function()
        local closeConfig = Motion.Config.Close or Motion.Config.Default
            or (BollUI._animationPresets and BollUI._animationPresets.Close) or {}
        tween(root, 0.22, {Size = UDim2.fromOffset(720, 470)}, "Close")
        local closeDuration = 0
        if Motion.Enabled and closeConfig.Enabled ~= false then
            closeDuration = Motion.Reduced and 0.06
                or ((tonumber(closeConfig.Duration) or 0.22) / math.max(0.25, Motion.Speed))
        end
        local closeDelay = math.max(0, tonumber(closeConfig.Delay) or 0)
        task.delay(closeDuration + closeDelay + 0.03, function()
            if root.Parent then
                root.Visible = false
                root.Size = UDim2.fromOffset(760, 500)
            end
            if self.ToggleButton then self.ToggleButton.Visible = true end
        end)
    end)

    local nav = make("Frame", {
        Name = "Navigation",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(0, 176, 1, -66),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
    }, root)
    local navList = make("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 56),
        Size = UDim2.new(1, -20, 1, -108),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = t.Accent,
    }, nav)
    make("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, navList)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(176, 66),
        Size = UDim2.new(1, -176, 1, -66),
        BackgroundColor3 = t.Background,
        BorderSizePixel = 0,
    }, root)

    local toggle = make("TextButton", {
        Name = "Reopen",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(54, 54),
        BackgroundColor3 = t.Accent,
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        Visible = false,
        AutoButtonColor = false,
    }, gui)
    corner(toggle, 18)
    potatoLogo(toggle, UDim2.fromOffset(8, 8), 38)
    stroke(toggle, t.Text, 0.75)
    toggle.Activated:Connect(function()
        root.Visible = true
        root.Size = UDim2.fromOffset(720, 470)
        tween(root, 0.32, {Size = UDim2.fromOffset(760, 500)}, "Open")
        toggle.Visible = false
    end)
    self.ToggleButton = toggle

    -- Dragging by the top bar; supports mouse and touch.
    local dragging, dragInput, dragTouch, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragTouch = input
            dragStart = input.Position
            startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    trackConnection(self, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragTouch or (input == dragInput and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            clampRootToViewport(lastViewport)
        end
    end))

    local window = setmetatable({
        Library = self,
        Gui = gui,
        Root = root,
        Nav = navList,
        Content = content,
        Tabs = {},
        ActiveTab = nil,
    }, Window)
    window.TitleLabel = title
    window.SubtitleLabel = subtitle
    window.Topbar = top
    window.ToggleButton = toggle
    window.LogoObjects = {}

    -- Public responsive controls. Defaults preserve the original centered layout;
    -- callers can opt out or request a new fit after changing the viewport.
    function window:SetResponsiveEnabled(enabled)
        if type(enabled) ~= "boolean" then
            return false, "Enabled must be a boolean"
        end
        responsiveEnabled = enabled
        fitScale()
        return true
    end

    function window:GetResponsiveInfo()
        local viewport = currentViewport() or lastViewport
        return {
            Enabled = responsiveEnabled,
            Scale = scale.Scale,
            Viewport = viewport,
            Platform = self.Library:GetRuntimeInfo().Platform,
            MinScale = responsiveMinScale,
            Padding = responsivePadding,
        }
    end

    function window:Center()
        local viewport = currentViewport()
        if not viewport then return false end
        root.Position = UDim2.fromScale(0.5, 0.5)
        task.defer(function()
            if root.Parent then clampRootToViewport(viewport) end
        end)
        return true
    end

    function window:CreateTab(tabName, iconText)
        assert(type(tabName) == "string" and tabName ~= "", "Tab name is required")
        if self.Tabs[tabName] then
            return self.Tabs[tabName]
        end
        local tabPage = make("ScrollingFrame", {
            Name = tabName:gsub("%W", "") .. "Page",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(18, 16),
            Size = UDim2.new(1, -36, 1, -32),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = t.Accent,
            Visible = false,
        }, self.Content)
        local pageList = make("UIListLayout", {
            Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, tabPage)

        local navButton = button(self.Nav, (iconText and (iconText .. "   ") or "") .. tabName, t, 40)
        navButton.TextXAlignment = Enum.TextXAlignment.Left
        navButton.Text = "   " .. navButton.Text

        local tabObject = setmetatable({
            Name = tabName,
            Page = tabPage,
            Button = navButton,
            Window = self,
            Theme = t,
        }, Tab)

        navButton.Activated:Connect(function()
            self:SelectTab(tabName)
        end)
        self.Tabs[tabName] = tabObject
        if not self.ActiveTab then self:SelectTab(tabName) end
        return tabObject
    end

    function window:SelectTab(tabName)
        local chosen = self.Tabs[tabName]
        if not chosen then return false end
        for name, tabObject in pairs(self.Tabs) do
            local active = name == tabName
            if active then
                tabObject.Page.Visible = true
                tabObject.Page.Position = UDim2.fromOffset(25, 16)
                tween(tabObject.Page, 0.22, {Position = UDim2.fromOffset(18, 16)}, "TabSwitch")
            else
                tabObject.Page.Visible = false
            end
            tween(tabObject.Button, 0.18, {
                BackgroundColor3 = active and t.Accent:Lerp(t.Panel2, 0.48) or t.Panel2
            }, "TabButton")
        end
        self.ActiveTab = chosen
        if self._onTabChanged then self._onTabChanged() end
        return true
    end

    function window:CreateThemeStudio(section)
        -- Adds a theme picker to a section. Themes are registered by user code.
        local themeNames = self.Library:GetThemes()
        return section:CreateDropdown({
            Name = "Theme Studio",
            Options = themeNames,
            Default = self.Library.ThemeName or "Midnight",
            Callback = function(themeName)
                self.Library:SetTheme(themeName)
                self.Library:Notify("Theme Studio", "Theme applied to existing controls and future elements.", 4)
            end,
        })
    end

    function window:CreateProfileManager(section)
        local profileName = section:CreateTextbox({
            Name = "Profile name",
            Default = "My Profile",
            Placeholder = "Enter profile name",
        })
        local profileData = section:CreateTextbox({
            Name = "Profile JSON",
            Default = "",
            Placeholder = "Exported profile JSON appears here",
        })
        local selectedProfile = nil
        local function collectProfileNames()
            local names, seen = {}, {}
            for _, name in ipairs(self.Library:GetProfiles()) do
                if not seen[name] then seen[name] = true; table.insert(names, name) end
            end
            local persistentOk, persistentNames = self.Library:ListPersistentProfiles()
            if persistentOk then
                for _, name in ipairs(persistentNames) do
                    if not seen[name] then seen[name] = true; table.insert(names, name) end
                end
            end
            table.sort(names)
            return names
        end
        local profilePicker = section:CreateDropdown({
            Name = "Saved profiles",
            Options = collectProfileNames(),
            Default = "None",
            Callback = function(value) selectedProfile = value end,
        })
        section:CreateButton({
            Name = "Save current profile",
            Callback = function()
                local name = profileName:Get()
                if name == "" then
                    self.Library:Notify("Profiles", "Enter a profile name first.", 2)
                    return
                end
                self.Library:CreateProfile(name)
                profilePicker:Refresh(self.Library:GetProfiles())
                profilePicker:Set(name)
                selectedProfile = name
                self.Library:Notify("Profiles", "Saved: " .. name, 2)
            end,
        })
        section:CreateButton({
            Name = "Load selected profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:LoadProfile(selectedProfile)
                self.Library:Notify("Profiles", ok and ("Loaded " .. selectedProfile) or tostring(result), 2)
            end,
        })
        section:CreateButton({
            Name = "Export profile to JSON",
            Callback = function()
                local json, err = self.Library:ExportProfile()
                if json then
                    profileData:Set(json)
                    self.Library:Notify("Profiles", "JSON is ready in the field.", 2)
                else
                    self.Library:Notify("Profiles", tostring(err), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Import JSON from field",
            Callback = function()
                local ok, result = self.Library:ImportProfile(profileData:Get())
                if ok then
                    self.Library:Notify("Profiles", "Imported. Controls applied: " .. tostring(result.Applied), 3)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Save persistent profile",
            Callback = function()
                local ok, result = self.Library:SavePersistentProfile(profileName:Get())
                if ok then
                    profilePicker:Refresh(collectProfileNames())
                    self.Library:Notify("Profiles", "Persistent profile saved.", 2)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Load persistent profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:LoadPersistentProfile(selectedProfile)
                if ok then
                    self.Library:Notify("Profiles", "Persistent profile loaded. Controls applied: " .. tostring(result.Applied), 3)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Delete persistent profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:DeletePersistentProfile(selectedProfile)
                if ok then
                    selectedProfile = nil
                    profilePicker:Refresh(collectProfileNames())
                    self.Library:Notify("Profiles", "Persistent profile deleted.", 2)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        return {
            NameInput = profileName,
            JsonInput = profileData,
            Refresh = function()
                profilePicker:Refresh(collectProfileNames())
            end,
        }
    end

    function window:CreateMotionStudio(section)
        local enabled = section:CreateToggle({
            Name = "Smooth animations",
            Default = true,
            Callback = function(value) self.Library:SetMotion({Enabled = value}) end,
        })
        local reduced = section:CreateToggle({
            Name = "Reduced motion",
            Default = false,
            Callback = function(value) self.Library:SetMotion({Reduced = value}) end,
        })
        local speed = section:CreateSlider({
            Name = "Animation speed",
            Min = 0.5,
            Max = 2,
            Default = 1,
            Callback = function(value) self.Library:SetMotion({Speed = value}) end,
        })
        return {Enabled = enabled, Reduced = reduced, Speed = speed}
    end

    function window:SetTitle(newTitle, newSubtitle)
        local topbar = self.Root:FindFirstChild("Topbar")
        if not topbar then return end
        local titleLabel = topbar:FindFirstChildWhichIsA("TextLabel")
        if titleLabel then titleLabel.Text = tostring(newTitle or "Boll UI") end
        local subtitleLabel = topbar:FindFirstChildWhichIsA("TextLabel", true)
        -- Subtitle is the second TextLabel in the topbar; locate it by position.
        for _, item in ipairs(topbar:GetChildren()) do
            if item:IsA("TextLabel") and item.Position.Y.Offset >= 30 then
                item.Text = tostring(newSubtitle or "Custom Interface Library")
            end
        end
        self.Library:SetBranding(newTitle, newSubtitle)
    end

    function window:GetTab(tabName)
        return self.Tabs[tabName]
    end

    -- Main is a protected built-in tab. Removing it can break core navigation
    -- and the player carousel; extend it with CreateSection instead.
    function window:RemoveTab(tabName)
        if tabName == "Main" or tabName == "Mine" then
            warn("[Boll UI] Main is a protected built-in tab and cannot be removed.")
            self.Library:Notify("Boll UI", "Main is protected. Add your own sections instead.", 3)
            return false
        end
        local tabObject = self.Tabs[tabName]
        if not tabObject then return false end
        local wasActive = self.ActiveTab == tabObject
        if wasActive then
            self.ActiveTab = nil
        end
        tabObject.Page:Destroy()
        tabObject.Button:Destroy()
        self.Tabs[tabName] = nil
        if wasActive then
            self:SelectTab("Main")
        elseif self._onTabChanged then
            self._onTabChanged()
        end
        return true
    end

    function window:Destroy()
        if self._destroyed or self._destroying then return false end
        self._destroying = true
        self._destroyed = true

        local library = self.Library
        local ownedGui = self.Gui or gui
        cancelTweensForGui(ownedGui)

        -- Remove only notifications belonging to this window's ScreenGui.
        local remainingNotifications = {}
        for _, toast in ipairs(library._notifications or {}) do
            local belongsToWindow = false
            if toast then
                local ok, result = pcall(function()
                    return toast == ownedGui or toast:IsDescendantOf(ownedGui)
                end)
                belongsToWindow = ok and result
                if belongsToWindow then
                    pcall(function() toast:Destroy() end)
                elseif toast.Parent then
                    table.insert(remainingNotifications, toast)
                end
            end
        end
        library._notifications = remainingNotifications

        -- Remove this window from the library registry without resetting
        -- unrelated entries as the previous implementation did.
        for index = #(library._windows or {}), 1, -1 do
            if library._windows[index] == self then
                table.remove(library._windows, index)
            end
        end

        if ownedGui and ownedGui.Parent then
            pcall(function() ownedGui:Destroy() end)
        end

        local hasLiveWindow = false
        for index = #(library._windows or {}), 1, -1 do
            local candidate = library._windows[index]
            local candidateGui = candidate and candidate.Gui
            if candidate and not candidate._destroyed and candidateGui and candidateGui.Parent then
                hasLiveWindow = true
            else
                table.remove(library._windows, index)
            end
        end

        if not hasLiveWindow then
            library._controls = {}
            library._windows = {}
            library._notifications = {}
            if library.Screen == ownedGui or not (library.Screen and library.Screen.Parent) then
                library.Screen = nil
                library.ToggleButton = nil
            end
            disconnectAll(library)
        elseif library.Screen == ownedGui then
            local replacement = library._windows[#library._windows]
            library.Screen = replacement and replacement.Gui or nil
            library.ToggleButton = replacement and replacement.ToggleButton or nil
        end

        self._destroying = nil
        return true
    end

    -- Command Palette: register actions and invoke them from a searchable overlay.
    window.Commands = {}
    function window:RegisterCommand(commandName, callback, description)
        assert(type(commandName) == "string" and type(callback) == "function", "Command name and callback are required")
        self.Commands[commandName] = {Callback = callback, Description = description or ""}
    end

    function window:OpenCommandPalette()
        if self.Palette and self.Palette.Parent then
            self.Palette.Visible = true
            if self.PaletteSearch then self.PaletteSearch:CaptureFocus() end
            return
        end
        local overlay = make("Frame", {
            Name = "CommandPalette",
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.38,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 100,
        }, gui)
        local panel = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, -320),
            Size = UDim2.fromOffset(470, 330),
            BackgroundColor3 = t.Panel,
            BorderSizePixel = 0,
            ZIndex = 101,
        }, overlay)
        corner(panel, 15)
        stroke(panel, t.Accent, 0.15)
        tween(panel, 0.25, {Position = UDim2.new(0.5, 0, 0, 70)}, "CommandPalette")
        local search = make("TextBox", {
            PlaceholderText = "Search commands...",
            ClearTextOnFocus = false,
            Text = "",
            Position = UDim2.fromOffset(14, 14),
            Size = UDim2.new(1, -28, 0, 40),
            BackgroundColor3 = t.Panel2,
            BorderSizePixel = 0,
            TextColor3 = t.Text,
            PlaceholderColor3 = t.Muted,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 102,
        }, panel)
        corner(search, 9)
        make("UIPadding", {PaddingLeft = UDim.new(0, 12)}, search)
        local results = make("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(14, 64),
            Size = UDim2.new(1, -28, 1, -78),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = t.Accent,
            ZIndex = 102,
        }, panel)
        make("UIListLayout", {Padding = UDim.new(0, 6)}, results)

        local function rebuild()
            for _, child in ipairs(results:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end
            local query = string.lower(search.Text)
            local names = {}
            for name in pairs(self.Commands) do table.insert(names, name) end
            table.sort(names)
            for _, name in ipairs(names) do
                local command = self.Commands[name]
                if query == "" or string.find(string.lower(name), query, 1, true)
                    or string.find(string.lower(command.Description), query, 1, true) then
                    local item = button(results, name .. (command.Description ~= "" and "   —   " .. command.Description or ""), t, 36)
                    item.TextXAlignment = Enum.TextXAlignment.Left
                    item.ZIndex = 103
                    item.Activated:Connect(function()
                        overlay:Destroy()
                        task.spawn(command.Callback)
                    end)
                end
            end
        end
        search:GetPropertyChangedSignal("Text"):Connect(rebuild)
        search.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                local first
                for name, command in pairs(self.Commands) do
                    if string.find(string.lower(name), string.lower(search.Text), 1, true) then
                        first = command
                        break
                    end
                end
                if first then overlay:Destroy(); task.spawn(first.Callback) end
            end
        end)
        self.Palette = overlay
        self.PaletteSearch = search
        rebuild()
        search:CaptureFocus()
    end

    local paletteHint = button(nav, "⌕   Command Palette", t, 34)
    paletteHint.Position = UDim2.fromOffset(10, 12)
    paletteHint.Size = UDim2.new(1, -20, 0, 34)
    local doctorButton = button(nav, "✚   Boll UI Doctor", t, 34)
    doctorButton.Position = UDim2.new(0, 10, 1, -44)
    doctorButton.Size = UDim2.new(1, -20, 0, 34)
    installDoctor(window, gui, t, root, scale)
    doctorButton.Activated:Connect(function() window:OpenDoctor() end)
    paletteHint.Activated:Connect(function() window:OpenCommandPalette() end)
    window:RegisterCommand("Toggle UI", function()
        root.Visible = not root.Visible
        toggle.Visible = not root.Visible
    end, "Show or hide the main window")
    window:RegisterCommand("Open Main", function() window:SelectTab("Main"); root.Visible = true end, "Open the built-in page")
    window:RegisterCommand("Close Palette", function()
        if window.Palette then window.Palette:Destroy(); window.Palette = nil; window.PaletteSearch = nil end
    end, "Close the command search")

    -- Built-in Main tab: always created first and protected from removal.
    local mainTab = window:CreateTab("Main", "⌂")
    local playerSection = mainTab:CreateSection("Player Overview")
    playerSection:CreatePlayerSpectator({
        Title = "Players in this server",
    })
    local welcomeSection = mainTab:CreateSection("Welcome")
    welcomeSection:CreateParagraph({
        Content = "Welcome to Boll UI. Add your own sections to Main, or create additional tabs for your project settings.",
    })

    buildCredits(window, t)

    return window
end

function Tab:CreateSection(sectionName)
    local t = self.Theme
    local frame = make("Frame", {
        Name = "Section",
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 60),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, self.Page)
    corner(frame, 12)
    stroke(frame, t.Stroke, 0.35)
    local padding = make("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 13),
        PaddingRight = UDim.new(0, 13),
    }, frame)
    local list = make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)
    local heading = label(frame, sectionName or "Section", 14, t.Text, Enum.Font.GothamBold)
    heading.Size = UDim2.new(1, 0, 0, 22)
    return setmetatable({Frame = frame, Theme = t, Library = self.Window.Library}, Section)
end

function Section:CreateParagraph(options)
    options = options or {}
    local wrap = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 54),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, self.Frame)
    corner(wrap, 8)
    local pad = make("UIPadding", {
        PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    }, wrap)
    local txt = label(wrap, options.Content or "", 12, self.Theme.Muted)
    txt.Size = UDim2.new(1, 0, 0, 0)
    return {Set = function(_, value) txt.Text = tostring(value) end}
end

function Section:CreateButton(options)
    options = options or {}
    local b = button(self.Frame, options.Name or "Button", self.Theme, 38)
    if not options.Callback then b:SetAttribute("BollMissingHandler", true) end
    b.Activated:Connect(function()
        if options.Callback then task.spawn(options.Callback) end
    end)
    return {Button = b, SetText = function(_, value) b.Text = tostring(value) end}
end

function Section:CreateToggle(options)
    options = options or {}
    local value = options.Default == true
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
    }, self.Frame)
    local name = label(row, options.Name or "Toggle", 13, self.Theme.Text, Enum.Font.GothamMedium)
    name.Size = UDim2.new(1, -70, 1, 0)
    local track = make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = value and self.Theme.Accent or self.Theme.Panel2,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(48, 26),
    }, row)
    corner(track, 13)
    local knob = make("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(20, 20),
        Position = value and UDim2.new(1, -23, 0.5, -10) or UDim2.fromOffset(3, 3),
    }, track)
    corner(knob, 10)
    local api = {}
    local function set(nextValue, fire)
        value = nextValue == true
        tween(track, 0.15, {BackgroundColor3 = value and self.Theme.Accent or self.Theme.Panel2}, "Toggle")
        tween(knob, 0.15, {Position = value and UDim2.new(1, -23, 0.5, -10) or UDim2.fromOffset(3, 3)}, "Toggle")
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    track.Activated:Connect(function() set(not value, true) end)
    api.Set = function(_, nextValue) set(nextValue, false) end
    api.Get = function() return value end
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSlider(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58)}, self.Frame)
    local title = label(row, options.Name or "Slider", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -70, 0, 20)
    local valueText = make("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(65, 20),
        Text = tostring(value), TextColor3 = self.Theme.Accent,
        TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local rail = make("TextButton", {
        AutoButtonColor = false, Text = "", BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, 32),
        Size = UDim2.new(1, 0, 0, 7),
    }, row)
    corner(rail, 5)
    local fill = make("Frame", {
        BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0,
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
    }, rail)
    corner(fill, 5)
    local dragging = false
    local function set(v, fire)
        value = math.clamp(tonumber(v) or min, min, max)
        local alpha = (value - min) / (max - min)
        tween(fill, 0.08, {Size = UDim2.new(alpha, 0, 1, 0)}, "SliderDrag")
        valueText.Text = tostring(math.floor(value * 100 + 0.5) / 100)
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    local function fromX(x)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        set(min + (max - min) * alpha, true)
    end
    rail.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)
    trackConnection(self.Library, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end))
    trackConnection(self.Library, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    local api = {
        Set = function(_, v) set(v, false) end,
        Get = function() return value end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateDropdown(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1] or "None"
    local open = false
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ClipsDescendants = true,
    }, self.Frame)
    local head = button(holder, (options.Name or "Dropdown") .. "   •   " .. tostring(selected) .. "   ▾", self.Theme, 36)
    head.Activated:Connect(function()
        open = not open
        holder.Size = UDim2.new(1, 0, 0, open and (40 + math.min(#values, 5) * 34) or 38)
        head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected) .. (open and "   ▴" or "   ▾")
    end)
    local list = make("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent,
    }, holder)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, list)
    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        for _, item in ipairs(values) do
            local opt = button(list, tostring(item), self.Theme, 30)
            opt.Activated:Connect(function()
                selected = item
                open = false
                holder.Size = UDim2.new(1, 0, 0, 38)
                head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected) .. "   ▾"
                if options.Callback then task.spawn(options.Callback, selected) end
            end)
        end
    end
    refresh()
    local api = {
        Set = function(_, v)
            selected = v
            head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected) .. "   ▾"
        end,
        Get = function() return selected end,
        Refresh = function(_, newValues) values = newValues or {}; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

-- Built-in player carousel + local camera spectating.
-- Intended for experiences you own/control. It uses standard Roblox APIs only.
function Section:CreatePlayerSpectator(options)
    options = options or {}
    local t = self.Theme
    local localPlayer = Players.LocalPlayer
    local currentPlayers = {}
    local selectedIndex = 1
    local spectatingPlayer = nil
    local previousCameraSubject = nil
    local followConnection = nil
    local shownPlayer = nil
    local alive = true

    local shell = make("Frame", {
        Name = "PlayerCarousel",
        BackgroundColor3 = t.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 154),
    }, self.Frame)
    corner(shell, 12)
    stroke(shell, t.Stroke, 0.15)

    local header = label(shell, options.Title or "Players in this server", 12, t.Muted, Enum.Font.GothamBold)
    header.Position = UDim2.fromOffset(12, 8)
    header.Size = UDim2.new(1, -24, 0, 18)

    local left = button(shell, "‹", t, 34)
    left.Size = UDim2.fromOffset(36, 34)
    left.Position = UDim2.fromOffset(10, 48)
    left.TextSize = 22

    local right = button(shell, "›", t, 34)
    right.Size = UDim2.fromOffset(36, 34)
    right.Position = UDim2.new(1, -46, 0, 48)
    right.TextSize = 22

    local card = make("Frame", {
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(54, 38),
        Size = UDim2.new(1, -108, 0, 76),
    }, shell)
    corner(card, 10)
    stroke(card, t.Accent, 0.35)

    local avatar = make("ImageLabel", {
        BackgroundColor3 = t.Panel2,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(9, 8),
        Size = UDim2.fromOffset(60, 60),
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
    }, card)
    corner(avatar, 30)
    stroke(avatar, t.Accent, 0.1)

    local displayName = label(card, "No players", 13, t.Text, Enum.Font.GothamBold)
    displayName.Position = UDim2.fromOffset(78, 13)
    displayName.Size = UDim2.new(1, -88, 0, 20)

    local username = label(card, "", 11, t.Muted)
    username.Position = UDim2.fromOffset(78, 36)
    username.Size = UDim2.new(1, -88, 0, 18)

    local counter = label(shell, "0 / 0", 10, t.Muted)
    counter.Position = UDim2.new(0, 0, 0, 119)
    counter.Size = UDim2.new(1, 0, 0, 14)
    counter.TextXAlignment = Enum.TextXAlignment.Center

    local spectate = button(shell, "Spectate", t, 30)
    spectate.Position = UDim2.new(0, 10, 1, -38)
    spectate.Size = UDim2.new(1, -20, 0, 28)
    spectate.BackgroundColor3 = t.Accent
    spectate.TextColor3 = Color3.new(1, 1, 1)

    local function getCamera()
        return workspace.CurrentCamera
    end

    local function subjectOf(player)
        local character = player and player.Character
        if not character then return nil end
        return character:FindFirstChildOfClass("Humanoid")
            or character:FindFirstChild("HumanoidRootPart")
            or character.PrimaryPart
    end

    local function restoreCamera()
        if followConnection then
            followConnection:Disconnect()
            followConnection = nil
        end
        spectatingPlayer = nil
        spectate.Text = "Spectate"
        local camera = getCamera()
        if not camera then return end
        camera.CameraSubject = subjectOf(localPlayer) or previousCameraSubject
        camera.CameraType = Enum.CameraType.Custom
    end

    -- Runs every frame only while spectating, so respawns (theirs or yours)
    -- and camera resets by other scripts do not drop the view.
    local function follow()
        local camera = getCamera()
        if not camera or not spectatingPlayer then return end
        local subject = subjectOf(spectatingPlayer)
        if subject then
            if camera.CameraSubject ~= subject then camera.CameraSubject = subject end
            if camera.CameraType ~= Enum.CameraType.Custom then camera.CameraType = Enum.CameraType.Custom end
        end
        local selectedTarget = currentPlayers[selectedIndex]
        local text = not subject and "Waiting for character..."
            or (selectedTarget == spectatingPlayer and "Stop spectating" or "Spectate")
        if spectate.Text ~= text then spectate.Text = text end
    end

    local function startSpectating(target)
        local camera = getCamera()
        if not camera then return end
        if not spectatingPlayer then
            previousCameraSubject = camera.CameraSubject
        end
        spectatingPlayer = target
        if not followConnection then
            followConnection = trackConnection(self.Library, game:GetService("RunService").RenderStepped:Connect(follow))
        end
        follow()
    end

    local function rebuildPlayers()
        currentPlayers = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                table.insert(currentPlayers, player)
            end
        end
        table.sort(currentPlayers, function(a, b)
            return string.lower(a.DisplayName) < string.lower(b.DisplayName)
        end)
        if #currentPlayers == 0 then
            selectedIndex = 1
        else
            selectedIndex = math.clamp(selectedIndex, 1, #currentPlayers)
        end
    end

    local function renderSelected()
        rebuildPlayers()
        -- keep the same person selected when others join or leave
        local index = shownPlayer and table.find(currentPlayers, shownPlayer)
        if index then selectedIndex = index end
        shownPlayer = currentPlayers[selectedIndex]
        local target = currentPlayers[selectedIndex]
        if not target then
            avatar.Image = ""
            displayName.Text = "No other players"
            username.Text = "Waiting for players..."
            counter.Text = "0 / 0"
            spectate.Text = "Spectate"
            spectate.Active = false
            spectate.AutoButtonColor = false
            spectate.BackgroundTransparency = 0.35
            if spectatingPlayer then restoreCamera() end
            return
        end

        spectate.Active = true
        spectate.BackgroundTransparency = 0
        displayName.Text = target.DisplayName
        username.Text = "(" .. target.Name .. ")"
        counter.Text = tostring(selectedIndex) .. " / " .. tostring(#currentPlayers)

        -- Keep the player carousel local-only; do not request remote avatar
        -- thumbnails when the selection changes.
        avatar.Image = ""
        spectate.Text = "Spectate"
        follow()
    end

    left.Activated:Connect(function()
        if #currentPlayers == 0 then return end
        selectedIndex = ((selectedIndex - 2) % #currentPlayers) + 1
        shownPlayer = currentPlayers[selectedIndex]
        renderSelected()
        if spectatingPlayer and shownPlayer then startSpectating(shownPlayer) end
    end)
    right.Activated:Connect(function()
        if #currentPlayers == 0 then return end
        selectedIndex = (selectedIndex % #currentPlayers) + 1
        shownPlayer = currentPlayers[selectedIndex]
        renderSelected()
        if spectatingPlayer and shownPlayer then startSpectating(shownPlayer) end
    end)

    spectate.Activated:Connect(function()
        local target = currentPlayers[selectedIndex]
        if not target then return end
        if spectatingPlayer == target then
            restoreCamera()
            return
        end
        startSpectating(target)
    end)

    trackConnection(self.Library, Players.PlayerAdded:Connect(function()
        if alive then renderSelected() end
    end))
    trackConnection(self.Library, Players.PlayerRemoving:Connect(function(player)
        if player == spectatingPlayer then
            restoreCamera()
        end
        if alive then
            task.defer(renderSelected)
        end
    end))

    self.Library.Screen.Destroying:Connect(function()
        alive = false
        if spectatingPlayer then restoreCamera() end
    end)

    renderSelected()
    return {
        Refresh = renderSelected,
        GetSelectedPlayer = function() return currentPlayers[selectedIndex] end,
        StopSpectating = restoreCamera,
    }
end

function Section:CreateDivider()
    local line = make("Frame", {
        BackgroundColor3 = self.Theme.Stroke,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
    }, self.Frame)
    return line
end

function Section:CreateMultiDropdown(options)
    options = options or {}
    local values = options.Options or {}
    local selected = {}
    for _, item in ipairs(options.Default or {}) do selected[item] = true end
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ClipsDescendants = true,
    }, self.Frame)
    local head = button(holder, options.Name or "Select items", self.Theme, 36)
    local list = make("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent,
    }, holder)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, list)
    local function getValues()
        local result = {}
        for _, item in ipairs(values) do if selected[item] then table.insert(result, item) end end
        return result
    end
    local function updateTitle()
        local chosen = getValues()
        head.Text = (options.Name or "Select items") .. " • " .. (#chosen > 0 and table.concat(chosen, ", ") or "None")
    end
    local updaters = {}
    for _, item in ipairs(values) do
        local optionButton = button(list, tostring(item), self.Theme, 30)
        local function updateOption()
            optionButton.Text = (selected[item] and "✓  " or "＋  ") .. tostring(item)
            optionButton.BackgroundColor3 = selected[item] and self.Theme.Accent:Lerp(self.Theme.Panel2, 0.55) or self.Theme.Panel2
        end
        updateOption()
        table.insert(updaters, updateOption)
        optionButton.Activated:Connect(function()
            selected[item] = not selected[item]
            updateOption()
            updateTitle()
            if options.Callback then task.spawn(options.Callback, getValues()) end
        end)
    end
    local expanded = false
    head.Activated:Connect(function()
        expanded = not expanded
        holder.Size = UDim2.new(1, 0, 0, expanded and (40 + math.min(#values, 5) * 34) or 38)
    end)
    updateTitle()
    local api = {
        Get = getValues,
        Set = function(_, newSelection)
            selected = {}
            for _, item in ipairs(newSelection or {}) do selected[item] = true end
            for _, updateOption in ipairs(updaters) do updateOption() end
            updateTitle()
        end,
        Refresh = function() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateColorPicker(options)
    options = options or {}
    local initial = typeof(options.Default) == "Color3" and options.Default or Color3.fromRGB(157, 91, 255)
    local hue, saturation, brightness = initial:ToHSV()
    local row = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 34),
    }, self.Frame)
    corner(row, 8)
    local swatch = make("Frame", {
        BackgroundColor3 = initial,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.fromOffset(20, 20),
    }, row)
    corner(swatch, 6)
    local caption = label(row, options.Name or "Color", 12, self.Theme.Text)
    caption.Position = UDim2.fromOffset(36, 0)
    caption.Size = UDim2.new(1, -44, 1, 0)

    local updating = false
    local hueControl, saturationControl, brightnessControl
    local function currentColor()
        return Color3.fromHSV(hue, saturation, brightness)
    end
    local function update(fire)
        local color = currentColor()
        swatch.BackgroundColor3 = color
        if options.Callback and fire then task.spawn(options.Callback, color) end
        return color
    end
    hueControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Hue",
        Min = 0, Max = 360, Default = hue * 360,
        Callback = function(v)
            if updating then return end
            hue = (v % 360) / 360
            update(true)
        end,
    })
    saturationControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Saturation",
        Min = 0, Max = 1, Default = saturation,
        Callback = function(v)
            if updating then return end
            saturation = v
            update(true)
        end,
    })
    brightnessControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Brightness",
        Min = 0, Max = 1, Default = brightness,
        Callback = function(v)
            if updating then return end
            brightness = v
            update(true)
        end,
    })
    local api = {
        Get = function() return currentColor() end,
        Set = function(_, color)
            if typeof(color) ~= "Color3" then return false end
            hue, saturation, brightness = color:ToHSV()
            updating = true
            hueControl:Set(hue * 360)
            saturationControl:Set(saturation)
            brightnessControl:Set(brightness)
            updating = false
            update(false)
            return true
        end,
        Object = row,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateColorPreset(options)
    options = options or {}
    local presets = options.Presets or {
        {Name = "Violet", Color = Color3.fromRGB(157, 91, 255)},
        {Name = "Ocean", Color = Color3.fromRGB(65, 160, 255)},
        {Name = "Rose", Color = Color3.fromRGB(255, 91, 143)},
        {Name = "Mint", Color = Color3.fromRGB(65, 218, 175)},
    }
    local selected = options.Default or presets[1]
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42)}, self.Frame)
    local title = label(row, options.Name or "Accent preset", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(0.45, 0, 1, 0)
    local choices = make("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.55, 0, 0, 30),
    }, row)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 7),
    }, choices)
    for _, preset in ipairs(presets) do
        local swatch = make("TextButton", {
            AutoButtonColor = false, Text = "", BackgroundColor3 = preset.Color,
            BorderSizePixel = 0, Size = UDim2.fromOffset(26, 26),
        }, choices)
        corner(swatch, 13)
        stroke(swatch, self.Theme.Text, 0.55)
        swatch.Activated:Connect(function()
            selected = preset
            if options.Callback then task.spawn(options.Callback, preset.Color, preset.Name) end
        end)
    end
    local api = {
        Get = function() return selected end,
        Set = function(_, value)
            for _, preset in ipairs(presets) do
                if preset.Name == value or preset == value then selected = preset break end
            end
        end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateLabel(options)
    options = options or {}
    local txt = label(self.Frame, options.Text or options.Name or "Label", options.TextSize or 12,
        options.Color or self.Theme.Muted, options.Bold and Enum.Font.GothamBold or Enum.Font.Gotham)
    txt.Size = UDim2.new(1, 0, 0, options.Height or 22)
    txt.TextXAlignment = options.Alignment or Enum.TextXAlignment.Left
    local api = {
        Set = function(_, value) txt.Text = tostring(value) end,
        Get = function() return txt.Text end,
        Object = txt,
    }
    return api
end

function Section:CreateProgressBar(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48)}, self.Frame)
    local title = label(row, options.Name or "Progress", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -70, 0, 18)
    local valueLabel = make("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(65, 18),
        Text = tostring(value), TextColor3 = self.Theme.Muted, TextSize = 11,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local rail = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 8),
    }, row)
    corner(rail, 5)
    local fill = make("Frame", {
        BackgroundColor3 = options.Color or self.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
    }, rail)
    corner(fill, 5)
    local function set(v)
        value = math.clamp(tonumber(v) or min, min, max)
        tween(fill, 0.22, {Size = UDim2.new((value - min) / (max - min), 0, 1, 0)}, "SliderUpdate")
        valueLabel.Text = tostring(math.floor(value * 100 + 0.5) / 100)
    end
    return {Set = function(_, v) set(v) end, Get = function() return value end}
end

function Section:CreateStepper(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 10
    local step = math.max(tonumber(options.Step) or 1, 0.001)
    if max < min then max = min end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local title = label(row, options.Name or "Value", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -132, 1, 0)
    local minus = button(row, "−", self.Theme, 30)
    minus.Size = UDim2.fromOffset(32, 30)
    minus.Position = UDim2.new(1, -112, 0, 4)
    local valueLabel = make("TextLabel", {
        BackgroundColor3 = self.Theme.Panel2, BorderSizePixel = 0,
        Position = UDim2.new(1, -76, 0, 4), Size = UDim2.fromOffset(40, 30),
        Text = tostring(value), TextColor3 = self.Theme.Text, TextSize = 12,
        Font = Enum.Font.GothamBold,
    }, row)
    corner(valueLabel, 7)
    local plus = button(row, "+", self.Theme, 30)
    plus.Size = UDim2.fromOffset(32, 30)
    plus.Position = UDim2.new(1, -32, 0, 4)
    local function set(v, fire)
        value = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
        valueLabel.Text = tostring(value)
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    minus.Activated:Connect(function() set(value - step, true) end)
    plus.Activated:Connect(function() set(value + step, true) end)
    local api = {Set = function(_, v) set(v, false) end, Get = function() return value end}
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateButtonGroup(options)
    options = options or {}
    local items = options.Buttons or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Padding = UDim.new(0, 7),
    }, row)
    local refs = {}
    local width = (#items > 0) and (1 / #items) or 1
    for index, item in ipairs(items) do
        local name = type(item) == "table" and item.Name or tostring(item)
        local callback = type(item) == "table" and item.Callback or nil
        local b = button(row, name, self.Theme, 36)
        b.Size = UDim2.new(width, -7, 0, 36)
        if not callback and not options.Callback then b:SetAttribute("BollMissingHandler", true) end
        b.Activated:Connect(function()
            if callback then task.spawn(callback) end
            if options.Callback then task.spawn(options.Callback, name, index) end
        end)
        refs[index] = b
    end
    return refs
end

function Section:CreateRadioGroup(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1]
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, math.max(1, #values) * 34),
    }, self.Frame)
    local layout = make("UIListLayout", {Padding = UDim.new(0, 4)}, row)
    local buttons = {}
    local function refresh()
        for value, b in pairs(buttons) do
            b.BackgroundColor3 = value == selected and self.Theme.Accent:Lerp(self.Theme.Panel2, 0.45) or self.Theme.Panel2
            b.Text = (value == selected and "◉   " or "○   ") .. tostring(value)
        end
    end
    for _, value in ipairs(values) do
        local b = button(row, tostring(value), self.Theme, 30)
        b.TextXAlignment = Enum.TextXAlignment.Left
        buttons[value] = b
        b.Activated:Connect(function()
            selected = value
            refresh()
            if options.Callback then task.spawn(options.Callback, selected) end
        end)
    end
    refresh()
    local api = {
        Get = function() return selected end,
        Set = function(_, value) selected = value; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSearchBox(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40)}, self.Frame)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Search...",
        Text = options.Default or "",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    corner(input, 9)
    make("UIPadding", {PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11)}, input)
    local connection = input:GetPropertyChangedSignal("Text"):Connect(function()
        if options.Callback then task.spawn(options.Callback, input.Text) end
    end)
    return {
        Get = function() return input.Text end,
        Set = function(_, value) input.Text = tostring(value) end,
        Disconnect = function() connection:Disconnect() end,
    }
end

function Section:CreateConfirmButton(options)
    options = options or {}
    local state = false
    local b = button(self.Frame, options.Name or "Confirm action", self.Theme, 38)
    if not options.Callback then b:SetAttribute("BollMissingHandler", true) end
    b.Activated:Connect(function()
        if not state then
            state = true
            b.Text = options.ConfirmText or "Tap again to confirm"
            b.BackgroundColor3 = self.Theme.Bad
            task.delay(options.ConfirmWindow or 3, function()
                if b and b.Parent and state then
                    state = false
                    b.Text = options.Name or "Confirm action"
                    b.BackgroundColor3 = self.Theme.Panel2
                end
            end)
            return
        end
        state = false
        b.Text = options.Name or "Confirm action"
        b.BackgroundColor3 = self.Theme.Panel2
        if options.Callback then task.spawn(options.Callback) end
    end)
    return b
end

function Section:CreateCollapsible(options)
    options = options or {}
    local heading = button(self.Frame, (options.Name or "More settings") .. "   ▾", self.Theme, 36)
    local body = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
    }, self.Frame)
    corner(body, 9)
    local opened = false
    heading.Activated:Connect(function()
        opened = not opened
        local targetHeight = opened and (options.Height or 120) or 0
        tween(body, 0.2, {Size = UDim2.new(1, 0, 0, targetHeight)}, "SectionExpand")
        heading.Text = (options.Name or "More settings") .. (opened and "   ▴" or "   ▾")
    end)
    return body
end

function Section:CreateStatusCard(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 68),
    }, self.Frame)
    corner(card, 10)
    stroke(card, self.Theme.Stroke, 0.35)
    local dot = make("Frame", {
        BackgroundColor3 = options.Color or self.Theme.Good,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 24),
        Size = UDim2.fromOffset(10, 10),
    }, card)
    corner(dot, 5)
    local title = label(card, options.Title or "System status", 12, self.Theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(32, 12)
    title.Size = UDim2.new(1, -44, 0, 18)
    local detail = label(card, options.Description or "Everything is running normally.", 11, self.Theme.Muted)
    detail.Position = UDim2.fromOffset(32, 34)
    detail.Size = UDim2.new(1, -44, 0, 18)
    return {
        SetStatus = function(_, text, color)
            detail.Text = tostring(text)
            if color then tween(dot, 0.18, {BackgroundColor3 = color}, "StatusColor") end
        end,
        SetTitle = function(_, text) title.Text = tostring(text) end,
        Object = card,
    }
end

function Section:CreateInfoCard(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, options.Height or 82),
    }, self.Frame)
    corner(card, 10)
    stroke(card, self.Theme.Stroke, 0.4)
    local heading = label(card, options.Title or "Information", 13, self.Theme.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(12, 9)
    heading.Size = UDim2.new(1, -24, 0, 20)
    local body = label(card, options.Description or "", 11, self.Theme.Muted)
    body.Position = UDim2.fromOffset(12, 32)
    body.Size = UDim2.new(1, -24, 0, options.Height and options.Height - 38 or 40)
    return {
        SetTitle = function(_, value) heading.Text = tostring(value) end,
        SetDescription = function(_, value) body.Text = tostring(value) end,
        Object = card,
    }
end

function Section:CreateSegmentedControl(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1]
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Padding = UDim.new(0, 5),
    }, row)
    local buttons = {}
    local function refresh()
        for value, item in pairs(buttons) do
            local active = value == selected
            tween(item, 0.12, {
                BackgroundColor3 = active and self.Theme.Accent or self.Theme.Panel2,
            }, "SegmentedSwitch")
            item.TextColor3 = active and Color3.new(1, 1, 1) or self.Theme.Text
        end
    end
    for _, value in ipairs(values) do
        local item = button(row, tostring(value), self.Theme, 36)
        item.Size = UDim2.new(1 / math.max(1, #values), -5, 0, 36)
        buttons[value] = item
        item.Activated:Connect(function()
            selected = value
            refresh()
            if options.Callback then task.spawn(options.Callback, value) end
        end)
    end
    refresh()
    local api = {
        Get = function() return selected end,
        Set = function(_, value) selected = value; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSwitchGroup(options)
    options = options or {}
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, math.max(1, # (options.Items or {})) * 38),
    }, self.Frame)
    make("UIListLayout", {Padding = UDim.new(0, 2)}, row)
    local controls = {}
    for _, item in ipairs(options.Items or {}) do
        local toggle = Section.CreateToggle({
            Frame = row,
            Theme = self.Theme,
            Library = self.Library,
        }, {
            Id = item.Id,
            Name = item.Name,
            Default = item.Default,
            Callback = item.Callback,
        })
        controls[item.Id or item.Name] = toggle
    end
    return controls
end

function Section:CreateNotificationButton(options)
    options = options or {}
    local b = button(self.Frame, options.Name or "Show notification", self.Theme, 38)
    b.Activated:Connect(function()
        self.Library:Notify(
            options.Title or "Boll UI",
            options.Message or "This is a themed notification.",
            options.Duration or 3,
            options.NotificationOptions or {}
        )
    end)
    return b
end

function Section:CreateKeybindHint(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 42),
    }, self.Frame)
    corner(card, 8)
    local title = label(card, options.Name or "Shortcut", 11, self.Theme.Muted)
    title.Position = UDim2.fromOffset(10, 0)
    title.Size = UDim2.new(1, -90, 1, 0)
    local key = make("TextLabel", {
        BackgroundColor3 = self.Theme.Panel,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(68, 26),
        Text = options.Key or "CTRL + P",
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
    }, card)
    corner(key, 6)
    return {SetKey = function(_, value) key.Text = tostring(value) end, Object = card}
end

function Section:CreateTextbox(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62)}, self.Frame)
    local title = label(row, options.Name or "Text input", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, 0, 0, 18)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        Text = options.Default or "",
        PlaceholderText = options.Placeholder or "Enter text...",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 36),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    corner(input, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, input)
    input.FocusLost:Connect(function(enterPressed)
        if options.Callback then task.spawn(options.Callback, input.Text, enterPressed) end
    end)
    local api = {Set = function(_, v) input.Text = tostring(v) end, Get = function() return input.Text end}
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateKeybind(options)
    options = options or {}
    local current = options.Default or Enum.KeyCode.RightShift
    local listening = false
    local b = button(self.Frame, (options.Name or "Keybind") .. "   •   " .. current.Name, self.Theme, 38)
    b.Activated:Connect(function()
        listening = true
        b.Text = (options.Name or "Keybind") .. "   •   press a key"
    end)
    local connection
    connection = trackConnection(self.Library, UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            current = input.KeyCode
            listening = false
            b.Text = (options.Name or "Keybind") .. "   •   " .. current.Name
            if options.Callback then task.spawn(options.Callback, current) end
        elseif not listening and input.KeyCode == current then
            if options.Callback then task.spawn(options.Callback, current) end
        end
    end))
    return {
        Set = function(_, key)
            if typeof(key) == "EnumItem" then current = key end
            b.Text = (options.Name or "Keybind") .. "   •   " .. current.Name
        end,
        Get = function() return current end,
        Disconnect = function() if connection then connection:Disconnect() end end,
    }
end


--[[
    Boll UI 5.0 extension layer
    --------------------------
    Live palette propagation, optional persistence adapter, modal confirmation,
    searchable target filtering, responsive camera replacement handling and
    runtime diagnostics. The public v4.x widget API remains available.
]]

local function paletteColor(value, oldTheme, newTheme)
    if typeof(value) ~= "Color3" then return value end
    for key, oldColor in pairs(oldTheme or {}) do
        if typeof(oldColor) == "Color3" and value == oldColor and newTheme[key] then
            return newTheme[key]
        end
    end
    return value
end

local function recolorTree(root, oldTheme, newTheme)
    if not root or not root.Parent then return end
    local function recolor(instance)
        -- Use a bounded property list, guarded per property for class compatibility.
        local candidates = {
            "BackgroundColor3", "TextColor3", "ImageColor3", "BorderColor3",
            "ScrollBarImageColor3", "PlaceholderColor3", "Color",
        }
        for _, property in ipairs(candidates) do
            local success, current = pcall(function() return instance[property] end)
            if success and typeof(current) == "Color3" then
                local nextColor = paletteColor(current, oldTheme, newTheme)
                if nextColor ~= current then
                    pcall(function() instance[property] = nextColor end)
                end
            end
        end
    end
    recolor(root)
    for _, descendant in ipairs(root:GetDescendants()) do
        recolor(descendant)
    end
end

local _originalSetTheme = BollUI.SetTheme
function BollUI:SetTheme(name)
    local nextTheme = Themes[name]
    if not nextTheme then return false, "Unknown theme: " .. tostring(name) end
    local previous = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    self.ThemeName = name
    self.Theme = nextTheme

    local windows = self._windows or {}
    for index = #windows, 1, -1 do
        local window = windows[index]
        if not window or not window.Library or not window.Library.Screen or not window.Library.Screen.Parent then
            table.remove(windows, index)
        else
            recolorTree(window.Library.Screen, window._appliedTheme or previous, nextTheme)
            window._appliedTheme = nextTheme
            window.Theme = nextTheme
            for _, tab in pairs(window.Tabs or {}) do
                tab.Theme = nextTheme
            end
            for _, section in ipairs(window._sections or {}) do
                section.Theme = nextTheme
            end
        end
    end

    if self._onThemeChanged then
        local ok, err = pcall(self._onThemeChanged, name, nextTheme, previous)
        if not ok then warn("[Boll UI] Theme change callback failed: " .. tostring(err)) end
    end
    self:Notify("Boll UI", "Theme applied: " .. name, 2)
    return true
end

-- Persistence is adapter-based. The library never assumes a filesystem API exists.
-- Adapter methods use the legacy dot-call contract: Save(name, json), Load(name), Delete(name).
local PROFILE_NAME_MAX = 48
local PROFILE_JSON_MAX = 1024 * 1024

local function normalizeProfileName(value)
    local name = tostring(value or "")
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return nil, "Profile name is required" end
    if #name > PROFILE_NAME_MAX then return nil, "Profile name is too long (max 48 characters)" end
    if name == "." or name == ".." then return nil, "Invalid profile name" end
    if name:find("[/\\:%*%?%\"<>|%c]") then
        return nil, "Profile name contains unsupported characters"
    end
    return name
end

function getOptionalRuntimeFunction(name)
    local fn
    pcall(function()
        if type(_G) == "table" and type(_G[name]) == "function" then fn = _G[name] end
    end)
    if not fn then
        pcall(function()
            if type(getgenv) == "function" then
                local env = getgenv()
                if type(env) == "table" and type(env[name]) == "function" then fn = env[name] end
            end
        end)
    end
    return fn
end

function BollUI:ValidateProfile(jsonText)
    if type(jsonText) ~= "string" then return false, "Profile data must be a JSON string" end
    if #jsonText > PROFILE_JSON_MAX then return false, "Profile JSON exceeds the 1 MB safety limit" end
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(jsonText)
    end)
    if not ok or type(data) ~= "table" then return false, "Invalid Boll UI profile JSON" end
    if data.Library ~= nil and data.Library ~= "Boll UI" then
        return false, "Profile belongs to a different library"
    end
    if type(data.Controls) ~= "table" then return false, "Profile has no Controls table" end
    if data.Theme ~= nil and type(data.Theme) ~= "string" then
        return false, "Profile Theme must be a string"
    end
    for id in pairs(data.Controls) do
        if type(id) ~= "string" then return false, "Profile control IDs must be strings" end
    end
    return true, data
end

function BollUI:SetProfileStorage(adapter)
    if adapter == nil then
        self._profileStorage = nil
        return true
    end
    if type(adapter) ~= "table"
        or type(adapter.Save) ~= "function"
        or type(adapter.Load) ~= "function"
        or type(adapter.Delete) ~= "function" then
        return false, "Storage adapter must implement Save(name, json), Load(name), and Delete(name)"
    end
    if adapter.List ~= nil and type(adapter.List) ~= "function" then
        return false, "Optional adapter List() must be a function"
    end
    self._profileStorage = adapter
    return true
end

function BollUI:GetProfileStorageInfo()
    local adapter = self._profileStorage
    return {
        Configured = type(adapter) == "table",
        CanSave = type(adapter) == "table" and type(adapter.Save) == "function",
        CanLoad = type(adapter) == "table" and type(adapter.Load) == "function",
        CanDelete = type(adapter) == "table" and type(adapter.Delete) == "function",
        CanList = type(adapter) == "table" and type(adapter.List) == "function",
        Backend = type(adapter) == "table" and (adapter.Name or "Custom adapter") or "None",
    }
end

function BollUI:ListPersistentProfiles()
    local adapter = self._profileStorage
    if not adapter then return false, "No profile storage adapter configured" end
    if type(adapter.List) ~= "function" then
        return false, "The configured storage adapter does not support listing profiles"
    end
    local ok, result = pcall(adapter.List)
    if not ok then return false, tostring(result) end
    if type(result) ~= "table" then return false, "Storage adapter List() must return a table" end
    local names, seen = {}, {}
    for _, value in ipairs(result) do
        local name = normalizeProfileName(value)
        if name and not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    table.sort(names)
    return true, names
end

function BollUI:SavePersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local profile = self:CaptureProfile()
    profile.Name = safeName
    local ok, jsonOrError = pcall(function()
        return game:GetService("HttpService"):JSONEncode(profile)
    end)
    if not ok then return false, tostring(jsonOrError) end
    if type(jsonOrError) ~= "string" or #jsonOrError > PROFILE_JSON_MAX then
        return false, "Encoded profile exceeds the 1 MB safety limit"
    end
    local saved, result = pcall(self._profileStorage.Save, safeName, jsonOrError)
    if not saved then return false, tostring(result) end
    if result == false then return false, "Storage adapter rejected the save operation" end
    return true, result
end

function BollUI:LoadPersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local ok, jsonOrError = pcall(self._profileStorage.Load, safeName)
    if not ok then return false, tostring(jsonOrError) end
    local valid, dataOrError = self:ValidateProfile(jsonOrError)
    if not valid then return false, dataOrError end
    return self:ImportProfile(jsonOrError)
end

function BollUI:DeletePersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local ok, result = pcall(self._profileStorage.Delete, safeName)
    if not ok then return false, tostring(result) end
    if result == false then return false, "Storage adapter rejected the delete operation" end
    return true, result
end

-- Optional adapter for executors that expose the common file functions.
-- It only reads/writes JSON profile files; it never loads or executes file contents.
function BollUI:CreateFileProfileStorage(options)
    options = options or {}
    if type(options) ~= "table" then return nil, "Options must be a table" end
    local readfileFn = getOptionalRuntimeFunction("readfile")
    local writefileFn = getOptionalRuntimeFunction("writefile")
    local isfileFn = getOptionalRuntimeFunction("isfile")
    local makefolderFn = getOptionalRuntimeFunction("makefolder")
    local isfolderFn = getOptionalRuntimeFunction("isfolder")
    local delfileFn = getOptionalRuntimeFunction("delfile")
    local listfilesFn = getOptionalRuntimeFunction("listfiles")
    if not readfileFn or not writefileFn or not delfileFn then
        return nil, "This runtime does not expose the required readfile/writefile/delfile functions"
    end

    local folder = tostring(options.Folder or "BollUI_Profiles")
    folder = folder:gsub("\\", "/"):gsub("^/+", ""):gsub("/+$", "")
    if folder == "" or folder:find("//", 1, true) or folder:find("[%c:*?\"<>|]") then
        return nil, "Invalid profile storage folder"
    end
    for segment in folder:gmatch("[^/]+") do
        if segment == "." or segment == ".." then
            return nil, "Invalid profile storage folder"
        end
    end

    local function ensureFolder()
        if not makefolderFn then
            if isfolderFn then
                local ok, exists = pcall(isfolderFn, folder)
                if ok and exists then return true end
            end
            return false, "makefolder is unavailable and the profile folder may not exist"
        end
        local current = ""
        for segment in folder:gmatch("[^/]+") do
            current = current == "" and segment or (current .. "/" .. segment)
            local exists = false
            if isfolderFn then
                local checkOk, result = pcall(isfolderFn, current)
                exists = checkOk and result == true
            end
            if not exists then
                local makeOk, makeResult = pcall(makefolderFn, current)
                if not makeOk or makeResult == false then
                    if isfolderFn then
                        local checkOk, result = pcall(isfolderFn, current)
                        if checkOk and result == true then
                            exists = true
                        else
                            return false, tostring(makeResult)
                        end
                    else
                        return false, makeOk and "makefolder returned false" or tostring(makeResult)
                    end
                end
            end
        end
        return true
    end

    local adapter = {Name = "Executor filesystem"}
    function adapter.Save(name, json)
        local safeName, err = normalizeProfileName(name)
        if not safeName then return false, err end
        local folderOk, folderError = ensureFolder()
        if not folderOk then error(folderError) end
        local path = folder .. "/" .. safeName .. ".json"
        local ok, writeResult = pcall(writefileFn, path, json)
        if not ok then error(writeResult) end
        if writeResult == false then error("writefile returned false") end
        return true
    end
    function adapter.Load(name)
        local safeName, err = normalizeProfileName(name)
        if not safeName then error(err) end
        local path = folder .. "/" .. safeName .. ".json"
        if isfileFn then
            local ok, exists = pcall(isfileFn, path)
            if not ok or not exists then return nil end
        end
        local readOk, contents = pcall(readfileFn, path)
        if not readOk then error(contents) end
        return contents
    end
    function adapter.Delete(name)
        local safeName, err = normalizeProfileName(name)
        if not safeName then error(err) end
        local path = folder .. "/" .. safeName .. ".json"
        if isfileFn then
            local ok, exists = pcall(isfileFn, path)
            if ok and not exists then return false end
        end
        local deleteOk, deleteError = pcall(delfileFn, path)
        if not deleteOk then error(deleteError) end
        return true
    end
    if listfilesFn then
        function adapter.List()
            local folderOk = ensureFolder()
            if not folderOk then return {} end
            local listOk, paths = pcall(listfilesFn, folder)
            if not listOk then return {} end
            local names = {}
            if type(paths) == "table" then
                for _, path in ipairs(paths) do
                    if type(path) == "string" then
                        local base = path:match("([^/\\]+)%.json$")
                        local safeName = base and normalizeProfileName(base)
                        if safeName then table.insert(names, safeName) end
                    end
                end
            end
            return names
        end
    end
    return adapter
end

function BollUI:RunSelfTests()
    local results = {}
    local function test(name, callback)
        local ok, detail = pcall(callback)
        table.insert(results, {Name = name, Passed = ok and detail ~= false, Detail = ok and (detail or "OK") or tostring(detail)})
    end
    test("Theme registry", function()
        return type(self:GetThemes()) == "table" and self:GetTheme(self.ThemeName or "Midnight") ~= nil
    end)
    test("Profile capture", function()
        local data = self:CaptureProfile()
        return type(data) == "table" and type(data.Controls) == "table"
    end)
    test("JSON codec", function()
        local json, err = self:ExportProfile()
        assert(json, err)
        local decoded = game:GetService("HttpService"):JSONDecode(json)
        return type(decoded) == "table" and type(decoded.Controls) == "table"
    end)
    test("Profile validation", function()
        local sample = game:GetService("HttpService"):JSONEncode({Library = "Boll UI", Controls = {}})
        local valid = self:ValidateProfile(sample)
        local invalid = self:ValidateProfile("not-json")
        return valid == true and invalid == false
    end)
    test("Profile storage info", function()
        local info = self:GetProfileStorageInfo()
        return type(info) == "table" and type(info.Configured) == "boolean"
    end)
    test("Control registry", function()
        return type(self._controls or {}) == "table"
    end)
    test("GUI root", function()
        return self.Screen == nil or (self.Screen:IsA("ScreenGui") and self.Screen.Parent ~= nil)
    end)
    local passed = 0
    for _, item in ipairs(results) do
        if item.Passed then passed = passed + 1 end
    end
    return {Passed = passed, Failed = #results - passed, Total = #results, Results = results}
end

local _originalCreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    local window = _originalCreateWindow(self, options)
    window._appliedTheme = self.Theme
    window.Theme = self.Theme
    window._sections = {}
    self._windows = self._windows or {}
    table.insert(self._windows, window)
    if self.Logo then
        local function applyLogo(parent, position, size)
            local image = make("ImageLabel", {
                Name = "BollCustomLogo",
                BackgroundTransparency = 1,
                Position = position,
                Size = UDim2.fromOffset(size, size),
                Image = self.Logo,
                ScaleType = Enum.ScaleType.Fit,
            }, parent)
            table.insert(window.LogoObjects, image)
        end
        applyLogo(window.Topbar, UDim2.fromOffset(14, 11), 42)
        applyLogo(window.ToggleButton, UDim2.fromOffset(8, 8), 38)
    end

    -- Camera replacement and viewport subscriptions are handled by the
    -- original CreateWindow implementation above; do not install a second
    -- CurrentCamera watcher here.

    local originalCreateTab = window.CreateTab
    function window:CreateTab(name, iconText)
        local tab = originalCreateTab(self, name, iconText)
        tab.Theme = self.Library.Theme
        return tab
    end

    function window:Confirm(options)
        options = options or {}
        local guiRoot = self.Library.Screen
        if not guiRoot or not guiRoot.Parent then return false, "Window is closed" end
        local overlay = make("Frame", {
            Name = "ConfirmOverlay",
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.42,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 220,
        }, guiRoot)
        local panel = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(360, 178),
            BackgroundColor3 = self.Library.Theme.Panel,
            BorderSizePixel = 0,
            ZIndex = 221,
        }, overlay)
        corner(panel, 13)
        stroke(panel, self.Library.Theme.Stroke, 0.1)
        local title = label(panel, options.Title or "Confirm action", 15, self.Library.Theme.Text, Enum.Font.GothamBold)
        title.Position = UDim2.fromOffset(16, 13)
        title.Size = UDim2.new(1, -32, 0, 24)
        title.ZIndex = 222
        local body = label(panel, options.Message or "Are you sure you want to continue?", 12, self.Library.Theme.Muted)
        body.Position = UDim2.fromOffset(16, 43)
        body.Size = UDim2.new(1, -32, 0, 64)
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.ZIndex = 222
        local cancel = button(panel, options.CancelText or "Cancel", self.Library.Theme, 34)
        cancel.Position = UDim2.new(0, 16, 1, -48)
        cancel.Size = UDim2.new(0.5, -22, 0, 34)
        cancel.ZIndex = 223
        local accept = button(panel, options.ConfirmText or "Confirm", self.Library.Theme, 34)
        accept.Position = UDim2.new(0.5, 6, 1, -48)
        accept.Size = UDim2.new(0.5, -22, 0, 34)
        accept.BackgroundColor3 = self.Library.Theme.Accent
        accept.ZIndex = 223
        local finished = false
        local function close(confirmed)
            if finished then return end
            finished = true
            overlay:Destroy()
            local callback = confirmed and options.OnConfirm or options.OnCancel
            if callback then task.spawn(callback) end
        end
        cancel.Activated:Connect(function() close(false) end)
        accept.Activated:Connect(function() close(true) end)
        return {Close = function() close(false) end, Object = overlay}
    end

    function window:CreateConfirmDialog(section, options)
        options = options or {}
        local trigger = section:CreateButton({
            Name = options.ButtonText or "Open confirmation",
            Callback = function()
                self:Confirm(options)
            end,
        })
        return trigger
    end

    return window
end

local _originalCreateSection = Tab.CreateSection
function Tab:CreateSection(name)
    local section = _originalCreateSection(self, name)
    self.Window._sections = self.Window._sections or {}
    table.insert(self.Window._sections, section)
    section.Theme = self.Window.Library.Theme
    return section
end

function Section:CreateSearchFilter(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40)}, self.Frame)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Filter items...",
        Text = "",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
    }, row)
    corner(input, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, input)

    local targets = {}
    local function apply(query)
        local normalized = string.lower(tostring(query or ""))
        for _, item in ipairs(targets) do
            local object = item.Object
            if object and object.Parent then
                local searchable = string.lower(tostring(item.Text or object:GetAttribute("BollSearchText") or object.Name))
                object.Visible = normalized == "" or string.find(searchable, normalized, 1, true) ~= nil
            end
        end
        if options.Callback then task.spawn(options.Callback, query) end
    end
    local connection = input:GetPropertyChangedSignal("Text"):Connect(function()
        apply(input.Text)
    end)
    local api = {
        SetItems = function(_, items)
            targets = {}
            for _, item in ipairs(items or {}) do
                if typeof(item) == "Instance" then
                    table.insert(targets, {Object = item, Text = item:GetAttribute("BollSearchText") or item.Name})
                elseif type(item) == "table" and item.Object then
                    table.insert(targets, item)
                end
            end
            apply(input.Text)
        end,
        Set = function(_, value) input.Text = tostring(value or "") end,
        Get = function() return input.Text end,
        Disconnect = function() connection:Disconnect() end,
    }
    api:SetItems(options.Items or {})
    return api
end


-- Public customization API (Gen 2/3 compatibility layer).
BollUI._animationPresets = BollUI._animationPresets or {
    Default = {Duration = 0.18, EasingStyle = "Quart", EasingDirection = "Out"},
    Open = {Duration = 0.32, EasingStyle = "Back", EasingDirection = "Out"},
    Close = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "In"},
    TabSwitch = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "Out"},
    TabButton = {Duration = 0.18, EasingStyle = "Sine", EasingDirection = "Out"},
    ButtonHover = {Duration = 0.14, EasingStyle = "Sine", EasingDirection = "Out"},
    Notification = {Duration = 0.28, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationIn = {Duration = 0.32, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationOut = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "In"},
    NotificationReflow = {Duration = 0.20, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationTimer = {EasingStyle = "Linear", EasingDirection = "Out"},
    CommandPalette = {Duration = 0.25, EasingStyle = "Quart", EasingDirection = "Out"},
    Toggle = {Duration = 0.15, EasingStyle = "Sine", EasingDirection = "Out"},
    SliderDrag = {Duration = 0.08, EasingStyle = "Linear", EasingDirection = "Out"},
    SliderUpdate = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "Out"},
    SectionExpand = {Duration = 0.20, EasingStyle = "Quart", EasingDirection = "Out"},
    StatusColor = {Duration = 0.18, EasingStyle = "Sine", EasingDirection = "Out"},
    SegmentedSwitch = {Duration = 0.12, EasingStyle = "Sine", EasingDirection = "Out"},
}

function BollUI:SetColor(key, color)
    if type(key) ~= "string" or typeof(color) ~= "Color3" then
        return false, "SetColor expects a theme key and Color3"
    end
    local current = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local updated = table.clone(current)
    updated[key] = color
    self:RegisterTheme(self.ThemeName or "Custom", updated)
    return self:SetTheme(self.ThemeName or "Custom")
end

function BollUI:SetTitle(title, subtitle)
    self:SetBranding(title, subtitle)
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            if window.TitleLabel then window.TitleLabel.Text = tostring(title or "Boll UI") end
            if window.SubtitleLabel and subtitle ~= nil then
                window.SubtitleLabel.Text = tostring(subtitle)
            end
        end
    end
    return true
end

function BollUI:SetLogo(asset)
    if type(asset) ~= "string" or asset == "" then
        return false, "Logo must be a non-empty asset URI"
    end
    if not (asset:match("^rbxassetid://%d+$") or asset:match("^https://")) then
        return false, "Logo must use rbxassetid:// or https://"
    end
    self.Logo = asset
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            for _, object in ipairs(window.LogoObjects or {}) do
                if object and object.Parent then object.Image = asset end
            end
        end
    end
    return true
end

function BollUI:SetAnimation(name, config)
    if type(name) ~= "string" or type(config) ~= "table" then
        return false, "SetAnimation expects a name and configuration table"
    end
    local merged = table.clone(Motion.Config[name] or self._animationPresets[name] or {})
    for key, value in pairs(config) do merged[key] = value end
    if merged.Duration ~= nil then
        local value = tonumber(merged.Duration)
        if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 or value > 10 then
            return false, "Animation Duration must be a finite number between 0 and 10 seconds"
        end
        merged.Duration = value
    end
    if merged.Delay ~= nil then
        local value = tonumber(merged.Delay)
        if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 or value > 10 then
            return false, "Animation Delay must be a finite number between 0 and 10 seconds"
        end
        merged.Delay = value
    end
    if merged.Enabled ~= nil and type(merged.Enabled) ~= "boolean" then
        return false, "Animation Enabled must be a boolean"
    end
    if merged.EasingStyle and not resolveEnum(Enum.EasingStyle, merged.EasingStyle, nil) then
        return false, "Invalid EasingStyle"
    end
    if merged.EasingDirection and not resolveEnum(Enum.EasingDirection, merged.EasingDirection, nil) then
        return false, "Invalid EasingDirection"
    end
    Motion.Config[name] = merged
    return true
end

function BollUI:SetAnimationSpeed(speed)
    speed = tonumber(speed)
    if not speed or speed ~= speed or speed == math.huge or speed == -math.huge or speed < 0.1 or speed > 5 then
        return false, "Speed must be a finite number between 0.1 and 5"
    end
    Motion.Speed = speed
    return true
end

local function cancelActiveTweens()
    local active = {}
    for tw in pairs(Motion.ActiveTweens) do
        table.insert(active, tw)
    end
    for _, tw in ipairs(active) do
        pcall(function() tw:Cancel() end)
        Motion.ActiveTweens[tw] = nil
        Motion.ActiveTweenOwners[tw] = nil
    end
    for object, activeTween in pairs(Motion.ActiveTweenByObject) do
        if not Motion.ActiveTweens[activeTween] then
            Motion.ActiveTweenByObject[object] = nil
        end
    end
end

function BollUI:SetAnimationsEnabled(enabled)
    Motion.Enabled = enabled == true
    if not Motion.Enabled then
        cancelActiveTweens()
    end
    return Motion.Enabled
end

BollUI._motionPresets = BollUI._motionPresets or {
    Default = {DurationMultiplier = 1, Enabled = true, EasingStyle = "Quart", EasingDirection = "Out"},
    Smooth = {DurationMultiplier = 1.25, Enabled = true, EasingStyle = "Sine", EasingDirection = "Out"},
    Snappy = {DurationMultiplier = 0.72, Enabled = true, EasingStyle = "Quint", EasingDirection = "Out"},
    Soft = {DurationMultiplier = 1.05, Enabled = true, EasingStyle = "Quad", EasingDirection = "Out"},
    Reduced = {DurationMultiplier = 0.55, Enabled = true, EasingStyle = "Linear", EasingDirection = "Out", Reduced = true},
    Off = {DurationMultiplier = 0, Enabled = false, EasingStyle = "Linear", EasingDirection = "Out"},
}

function BollUI:SetAnimationPreset(name)
    if type(name) ~= "string" then return false, "Preset name must be a string" end
    local preset = self._motionPresets[name]
    if preset then
        Motion.PresetName = name
        Motion.Preset = table.clone(preset)
        Motion.Reduced = preset.Reduced == true
        if preset.Speed then Motion.Speed = math.clamp(preset.Speed, 0.1, 5) end
        if preset.Enabled == false then
            cancelActiveTweens()
        end
        return true
    end
    -- Backward compatibility: older builds treated category names as a default preset.
    local legacyPreset = self._animationPresets and self._animationPresets[name]
    if legacyPreset then
        Motion.PresetName = "Custom:" .. name
        Motion.Preset = {DurationMultiplier = 1, Enabled = true}
        Motion.Reduced = false
        Motion.Config.Default = table.clone(legacyPreset)
        return true
    end
    return false, "Unknown animation preset: " .. name
end

function BollUI:GetAnimationPreset()
    return Motion.PresetName or "Default"
end

function BollUI:GetAnimationConfig(category)
    if category ~= nil and type(category) ~= "string" then
        return nil, "Animation category must be a string"
    end
    return table.clone(resolveTweenConfig(category, nil))
end

local function normalizeBollTransparency(value)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 then
        return nil
    end
    -- Backward compatibility: values in 0..1 retain the original fractional API.
    -- Values above 1 use the new 0..1000 command scale.
    if value <= 1 then return value end
    if value <= 1000 then return value / 1000 end
    return nil
end

local function applyBollTransparency(window, alpha)
    if not window then return end
    local gui = window.Gui or window.Screen or window.Root
    if not gui or not gui.Parent then return end

    local function applyObject(object)
        local splash = window._bollSplash
        if splash and (object == splash or object:IsDescendantOf(splash)) then return end
        if object:IsA("GuiObject") then
            local base = object:GetAttribute("BollBaseBackgroundTransparency")
            if base == nil then
                base = object.BackgroundTransparency
                object:SetAttribute("BollBaseBackgroundTransparency", base)
            end
            object.BackgroundTransparency = base + (1 - base) * alpha
        end
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            local base = object:GetAttribute("BollBaseImageTransparency")
            if base == nil then
                base = object.ImageTransparency
                object:SetAttribute("BollBaseImageTransparency", base)
            end
            object.ImageTransparency = base + (1 - base) * alpha
        end
        if object:IsA("UIStroke") then
            local base = object:GetAttribute("BollBaseStrokeTransparency")
            if base == nil then
                base = object.Transparency
                object:SetAttribute("BollBaseStrokeTransparency", base)
            end
            object.Transparency = base + (1 - base) * alpha
        end
    end

    applyObject(gui)
    for _, descendant in ipairs(gui:GetDescendants()) do applyObject(descendant) end

    if window._bollTransparencyAdded then
        window._bollTransparencyAdded:Disconnect()
        window._bollTransparencyAdded = nil
    end
    window._bollTransparencyAdded = gui.DescendantAdded:Connect(function(descendant)
        task.defer(function()
            if descendant and descendant.Parent and gui.Parent then
                pcall(applyObject, descendant)
            end
        end)
    end)
end

function BollUI:SetTransparency(value)
    local alpha = normalizeBollTransparency(value)
    if alpha == nil then
        return false, "Transparency must be 0..1 or 0..1000 (for example 350)"
    end
    self.Transparency = alpha
    for _, window in ipairs(self._windows or {}) do
        if window and window.Root and window.Root.Parent then
            applyBollTransparency(window, alpha)
        end
    end
    if self.DefaultWindow and self.DefaultWindow.Root and self.DefaultWindow.Root.Parent then
        applyBollTransparency(self.DefaultWindow, alpha)
    end
    return true
end

function BollUI:SetCornerRadius(radius)
    radius = tonumber(radius)
    if not radius or radius ~= radius or radius == math.huge or radius == -math.huge or radius < 0 or radius > 40 then
        return false, "Radius must be a finite number between 0 and 40"
    end
    self.CornerRadius = radius
    for _, window in ipairs(self._windows or {}) do
        if window and window.Root and window.Root.Parent then
            local uiCorner = window.Root:FindFirstChildOfClass("UICorner")
            if uiCorner then uiCorner.CornerRadius = UDim.new(0, radius) end
        end
    end
    return true
end

function BollUI:CreateConfirmDialog(window, options)
    if not window or type(window.Confirm) ~= "function" then
        return nil, "A valid Boll UI window is required"
    end
    return window:Confirm(options or {})
end

function BollUI:GetVersion()
    return self.Version
end

BollUI.Themes = Themes


--[[
    Boll UI Gen 3 compatibility layer
    ---------------------------------
    Additive public APIs: event subscriptions and semantic theme bindings.
    Existing v4/v5 methods remain available. No HTTP or game-manipulation APIs.
]]

BollUI.Version = "6.2.0-stage10-autostart"
BollUI.Generation = "Gen 3"

local function ensureGen3State(library)
    library._gen3Events = library._gen3Events or {}
    library._themeBindings = library._themeBindings or {}
    library._gen3Destroyed = library._gen3Destroyed or false
    library._errorLog = library._errorLog or {}
    library._errorSequence = library._errorSequence or 0
    library._errorLogLimit = library._errorLogLimit or 100
end

local function emitGen3(library, eventName, ...)
    ensureGen3State(library)
    local listeners = library._gen3Events[eventName]
    if not listeners then return 0 end
    local snapshot = {}
    for handle in pairs(listeners) do
        if handle.Connected then
            table.insert(snapshot, handle)
        end
    end
    local called = 0
    for _, handle in ipairs(snapshot) do
        if handle.Connected then
            local ok, err = pcall(handle.Callback, ...)
            if not ok then
                if type(library.LogError) == "function" then
                    library:LogError("Event:" .. tostring(eventName), err)
                else
                    warn("[Boll UI] Event '" .. tostring(eventName) .. "' listener failed: " .. tostring(err))
                end
            else
                called += 1
            end
        end
    end
    return called
end

-- Subscribe to lifecycle events. Returns a small connection object with
-- Disconnect(), matching the familiar RBXScriptConnection pattern.
function BollUI:On(eventName, callback)
    if type(eventName) ~= "string" or eventName == "" then
        return nil, "Event name must be a non-empty string"
    end
    if type(callback) ~= "function" then
        return nil, "Event callback must be a function"
    end
    ensureGen3State(self)
    local listeners = self._gen3Events[eventName]
    if not listeners then
        listeners = {}
        self._gen3Events[eventName] = listeners
    end
    local handle = {Connected = true, Callback = callback}
    function handle:Disconnect()
        if not self.Connected then return end
        self.Connected = false
        self.Callback = nil
        listeners[self] = nil
    end
    listeners[handle] = true
    return handle
end

function BollUI:Off(handle)
    if type(handle) ~= "table" or type(handle.Disconnect) ~= "function" then
        return false, "A connection returned by BollUI:On is required"
    end
    handle:Disconnect()
    for _, listeners in pairs(self._gen3Events or {}) do
        listeners[handle] = nil
    end
    return true
end

-- Bind one or more GUI properties to semantic theme keys.
-- Example: BollUI:BindTheme(myFrame, {BackgroundColor3 = "Panel"})
function BollUI:BindTheme(instance, propertyMap)
    if typeof(instance) ~= "Instance" then
        return false, "BindTheme expects an Instance"
    end
    if type(propertyMap) ~= "table" then
        return false, "BindTheme expects a property-to-theme-key table"
    end
    local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local validated = {}
    for propertyName, themeKey in pairs(propertyMap) do
        if type(propertyName) ~= "string" or type(themeKey) ~= "string" then
            return false, "Theme bindings must map property names to theme-key strings"
        end
        if theme[themeKey] == nil then
            return false, "Unknown theme key: " .. themeKey
        end
        local ok = pcall(function() return instance[propertyName] end)
        if not ok then
            return false, "Instance does not expose property: " .. propertyName
        end
        validated[propertyName] = themeKey
    end
    ensureGen3State(self)
    self._themeBindings[instance] = validated
    for propertyName, themeKey in pairs(validated) do
        pcall(function()
            instance[propertyName] = theme[themeKey]
        end)
    end
    return true
end

function BollUI:UnbindTheme(instance)
    ensureGen3State(self)
    if self._themeBindings[instance] == nil then return false end
    self._themeBindings[instance] = nil
    return true
end

function BollUI:RefreshThemeBindings()
    ensureGen3State(self)
    local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local removed = 0
    for instance, propertyMap in pairs(self._themeBindings) do
        local alive = false
        if instance then
            local ok, parent = pcall(function() return instance.Parent end)
            alive = ok and parent ~= nil
        end
        if not alive then
            self._themeBindings[instance] = nil
            removed += 1
        else
            for propertyName, themeKey in pairs(propertyMap) do
                local value = theme[themeKey]
                if value ~= nil then
                    pcall(function() instance[propertyName] = value end)
                end
            end
        end
    end
    return true, removed
end

-- Strict theme registration: preserve unspecified base colors and reject
-- non-Color3 palette values so malformed themes cannot break UI creation.
local _gen3RegisterTheme = BollUI.RegisterTheme
function BollUI:ValidateTheme(values, baseName)
    if type(values) ~= "table" then
        return false, "Theme values must be a table"
    end
    local base = Themes[baseName or "Midnight"]
    if not base then return false, "Unknown base theme: " .. tostring(baseName) end
    local merged = table.clone(base)
    for key, value in pairs(values) do
        if type(key) ~= "string" or typeof(value) ~= "Color3" then
            return false, "Theme entries must be string keys with Color3 values"
        end
        merged[key] = value
    end
    return true, merged
end

function BollUI:RegisterTheme(name, values, baseName)
    if type(name) ~= "string" or name == "" then
        return false, "Theme name must be a non-empty string"
    end
    local ok, merged = self:ValidateTheme(values, baseName or "Midnight")
    if not ok then return false, merged end
    Themes[name] = merged
    -- Preserve the legacy API contract: successful registration returns the palette table.
    return table.clone(merged)
end

function BollUI:GetThemeSnapshot(name)
    local theme = Themes[name or self.ThemeName] or self.Theme
    if type(theme) ~= "table" then return nil end
    return table.clone(theme)
end

-- Lightweight, opt-in performance measurements. No polling loops or
-- background tasks are created; metrics are collected only around explicit calls.
local function ensurePerformanceState(library)
    library._performanceOptions = library._performanceOptions or {
        MetricsEnabled = true,
        MaxNotifications = 6,
        MetricSamples = 60,
    }
    library._performanceMetrics = library._performanceMetrics or {}
end

function BollUI:SetPerformanceOptions(options)
    if type(options) ~= "table" then return false, "Options must be a table" end
    ensurePerformanceState(self)

    -- Validate and normalize the entire request before mutating live state.
    local current = self._performanceOptions
    local nextOptions = table.clone(current)
    local function finiteNumber(value)
        local number = tonumber(value)
        if not number or number ~= number or number == math.huge or number == -math.huge then
            return nil
        end
        return number
    end

    if options.MetricsEnabled ~= nil then
        if type(options.MetricsEnabled) ~= "boolean" then
            return false, "MetricsEnabled must be boolean"
        end
        nextOptions.MetricsEnabled = options.MetricsEnabled
    end
    if options.MaxNotifications ~= nil then
        local value = finiteNumber(options.MaxNotifications)
        if not value then return false, "MaxNotifications must be a finite number" end
        nextOptions.MaxNotifications = math.clamp(math.floor(value), 1, 20)
    end
    if options.MetricSamples ~= nil then
        local value = finiteNumber(options.MetricSamples)
        if not value then return false, "MetricSamples must be a finite number" end
        nextOptions.MetricSamples = math.clamp(math.floor(value), 10, 200)
    end

    self._performanceOptions = nextOptions
    if options.MetricSamples ~= nil then
        for _, metric in pairs(self._performanceMetrics) do
            while #metric.Samples > nextOptions.MetricSamples do
                table.remove(metric.Samples, 1)
            end
        end
    end
    return true, table.clone(nextOptions)
end

function BollUI:GetPerformanceInfo()
    ensurePerformanceState(self)
    local metrics = {}
    for name, metric in pairs(self._performanceMetrics) do
        local total, maximum = 0, 0
        for _, sample in ipairs(metric.Samples) do
            total += sample
            if sample > maximum then maximum = sample end
        end
        metrics[name] = {
            Calls = metric.Calls,
            LastMs = metric.LastMs,
            AverageMs = #metric.Samples > 0 and (total / #metric.Samples) or 0,
            MaxMs = maximum,
            Samples = #metric.Samples,
        }
    end
    local activeTweens = 0
    for _ in pairs(Motion.ActiveTweens) do activeTweens += 1 end
    local activeNotifications = 0
    for _, notification in ipairs(self._notifications or {}) do
        if notification and notification.Parent then activeNotifications += 1 end
    end
    return {
        Enabled = self._performanceOptions.MetricsEnabled,
        Options = table.clone(self._performanceOptions),
        ActiveTweens = activeTweens,
        ActiveNotifications = activeNotifications,
        Metrics = metrics,
    }
end

function BollUI:Measure(labelName, callback, ...)
    if type(callback) ~= "function" then return false, "Callback must be a function" end
    ensurePerformanceState(self)
    local enabled = self._performanceOptions.MetricsEnabled
    local started = os.clock()
    local packed = table.pack(pcall(callback, ...))
    local elapsed = math.max(0, os.clock() - started)
    if enabled then
        local key = tostring(labelName or "Operation")
        local metric = self._performanceMetrics[key] or {Calls = 0, LastMs = 0, Samples = {}}
        metric.Calls += 1
        metric.LastMs = elapsed * 1000
        table.insert(metric.Samples, metric.LastMs)
        local limit = self._performanceOptions.MetricSamples
        while #metric.Samples > limit do table.remove(metric.Samples, 1) end
        self._performanceMetrics[key] = metric
    end
    if not packed[1] then error(packed[2], 0) end
    return table.unpack(packed, 2, packed.n)
end

-- Keep the existing tree recolor pass for legacy controls, then apply explicit
-- semantic bindings and publish a reliable event for application code.
local _gen3SetTheme = BollUI.SetTheme
function BollUI:SetTheme(name)
    return self:Measure("SetTheme", function()
        local previousName = self.ThemeName
        local previousTheme = self.Theme or Themes[previousName] or Themes.Midnight
        local ok, err = _gen3SetTheme(self, name)
        if not ok then return false, err end
        self:RefreshThemeBindings()
        emitGen3(self, "ThemeChanged", name, self.Theme, previousTheme, previousName)
        return true
    end)
end

function BollUI:SetColor(key, color)
    if type(key) ~= "string" or key == "" or typeof(color) ~= "Color3" then
        return false, "SetColor expects a theme key and Color3"
    end
    local current = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    if current[key] == nil then
        return false, "Unknown theme color key: " .. key
    end
    local updated = table.clone(current)
    updated[key] = color
    local themeName = self.ThemeName or "Midnight"
    local registered, result = self:RegisterTheme(themeName, updated)
    if not registered then return false, result end
    return self:SetTheme(themeName)
end

-- Bounded, in-memory error journal. Entries contain diagnostic text only;
-- no profile values, player data, or external files are collected.
function BollUI:LogError(source, message, metadata)
    ensureGen3State(self)
    self._errorSequence += 1
    local entry = {
        Id = self._errorSequence,
        Time = os.time(),
        Source = tostring(source or "Unknown"),
        Message = tostring(message or "Unknown error"),
        Metadata = type(metadata) == "table" and table.clone(metadata) or nil,
    }
    table.insert(self._errorLog, entry)
    local limit = math.clamp(tonumber(self._errorLogLimit) or 100, 1, 500)
    while #self._errorLog > limit do table.remove(self._errorLog, 1) end
    return entry.Id
end

function BollUI:GetErrorLog(limit)
    ensureGen3State(self)
    local result = {}
    local count = #self._errorLog
    local requested = tonumber(limit)
    local first = requested and math.max(1, count - math.clamp(math.floor(requested), 1, 500) + 1) or 1
    for index = first, count do
        local item = self._errorLog[index]
        table.insert(result, {
            Id = item.Id, Time = item.Time, Source = item.Source,
            Message = item.Message,
            Metadata = type(item.Metadata) == "table" and table.clone(item.Metadata) or nil,
        })
    end
    return result
end

function BollUI:ClearErrorLog()
    ensureGen3State(self)
    local removed = #self._errorLog
    table.clear(self._errorLog)
    return removed
end

-- Execute optional application callbacks without allowing one failure to
-- unwind the UI caller. Returns true plus callback values, or false plus error.
function BollUI:SafeCall(source, callback, ...)
    if type(callback) ~= "function" then
        local message = "SafeCall expects a function"
        self:LogError(source or "SafeCall", message)
        return false, message
    end
    local args = table.pack(...)
    local packed = table.pack(pcall(function()
        return callback(table.unpack(args, 1, args.n))
    end))
    if not packed[1] then
        self:LogError(source or "Callback", packed[2])
        return false, packed[2]
    end
    return true, table.unpack(packed, 2, packed.n)
end

function BollUI:GetDiagnostics()
    ensureGen3State(self)
    local eventCount = 0
    for _, listeners in pairs(self._gen3Events) do
        for handle in pairs(listeners) do
            if handle.Connected then eventCount += 1 end
        end
    end
    local bindingCount = 0
    for instance in pairs(self._themeBindings) do
        if instance and instance.Parent ~= nil then bindingCount += 1 end
    end
    local windowCount = 0
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then windowCount += 1 end
    end
    return {
        Version = self.Version,
        Runtime = (self.RuntimeInfo and self.RuntimeInfo.Runtime) or detectRuntimeName(),
        GuiParent = (self.RuntimeInfo and self.RuntimeInfo.GuiParent) or "NotCreated",
        Theme = self.ThemeName,
        Windows = windowCount,
        ThemeBindings = bindingCount,
        EventListeners = eventCount,
        TrackedConnections = #(self._connections or {}),
        ErrorCount = #(self._errorLog or {}),
        LastError = (self._errorLog and self._errorLog[#self._errorLog]) and self._errorLog[#self._errorLog].Message or nil,
        ErrorLogLimit = self._errorLogLimit or 100,
        Performance = self:GetPerformanceInfo(),
        Compatibility = self:GetCompatibilityReport(),
        Controls = (function()
            local count = 0
            for _ in pairs(self._controls or {}) do count += 1 end
            return count
        end)(),
    }
end

-- Extend the previous self-test suite without claiming to perform visual or
-- live Roblox Studio interaction tests.
local _gen3RunSelfTests = BollUI.RunSelfTests
function BollUI:RunSelfTests()
    local report = _gen3RunSelfTests(self)
    local function add(name, callback)
        local ok, result = pcall(callback)
        table.insert(report.Results, {
            Name = name,
            Passed = ok and result ~= false,
            Detail = ok and (result or "OK") or tostring(result),
        })
    end
    add("Gen 3 event registry", function()
        ensureGen3State(self)
        return type(self._gen3Events) == "table"
    end)
    add("Gen 3 theme binding registry", function()
        ensureGen3State(self)
        return type(self._themeBindings) == "table"
    end)
    add("Gen 3 theme palette", function()
        local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
        for key, value in pairs(theme) do
            assert(type(key) == "string" and typeof(value) == "Color3", "Invalid theme entry: " .. tostring(key))
        end
        return true
    end)
    add("Diagnostics error journal", function()
        ensureGen3State(self)
        return type(self._errorLog) == "table" and type(self.LogError) == "function"
            and type(self.GetErrorLog) == "function" and type(self.ClearErrorLog) == "function"
    end)
    add("Safe callback wrapper", function()
        local ok, value = self:SafeCall("SelfTest", function() return "OK" end)
        return ok == true and value == "OK"
    end)
    add("Performance metrics", function()
        local result = self:Measure("SelfTest", function() return 17 end)
        local info = self:GetPerformanceInfo()
        return result == 17 and type(info.Metrics) == "table" and info.Metrics.SelfTest ~= nil
    end)
    add("Performance option validation and atomic rejection", function()
        local before = table.clone(self:GetPerformanceInfo().Options)
        local ok = self:SetPerformanceOptions({MaxNotifications = 8, MetricSamples = 30})
        local info = self:GetPerformanceInfo()
        local rejectedNaN = self:SetPerformanceOptions({MetricsEnabled = not before.MetricsEnabled, MaxNotifications = 12, MetricSamples = 0/0})
        local afterRejected = self:GetPerformanceInfo().Options
        self:SetPerformanceOptions(before)
        return ok == true
            and info.Options.MaxNotifications == 8
            and info.Options.MetricSamples == 30
            and rejectedNaN == false
            and afterRejected.MetricsEnabled == info.Options.MetricsEnabled
            and afterRejected.MaxNotifications == info.Options.MaxNotifications
            and afterRejected.MetricSamples == info.Options.MetricSamples
    end)
    add("Runtime detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Runtime) == "table"
            and type(compatibility.Runtime.Name) == "string"
    end)
    add("GUI capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.GUI) == "table"
            and type(compatibility.GUI.ScreenGui) == "boolean"
            and type(compatibility.GUI.CoreGui) == "boolean"
            and type(compatibility.GUI.PlayerGui) == "boolean"
    end)
    add("Input capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Input) == "table"
            and type(compatibility.Input.TouchEnabled) == "boolean"
            and type(compatibility.Input.MouseEnabled) == "boolean"
            and type(compatibility.Input.KeyboardEnabled) == "boolean"
            and type(compatibility.Input.GamepadEnabled) == "boolean"
    end)
    add("Storage capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Storage) == "table"
            and type(compatibility.Storage.OptionalFileFunctions) == "table"
            and type(compatibility.Storage.FileAdapterAvailable) == "boolean"
    end)
    add("Animation capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Animation) == "table"
            and type(compatibility.Animation.TweenService) == "boolean"
            and type(compatibility.Animation.Create) == "boolean"
    end)
    add("Required Roblox service detection", function()
        local compatibility = self:GetCompatibilityReport()
        for _, name in ipairs({"Players", "TweenService", "UserInputService", "RunService", "GuiService", "HttpService"}) do
            local item = compatibility.RequiredServices[name]
            if type(item) ~= "table" or type(item.Available) ~= "boolean" then
                return false
            end
        end
        return true
    end)
    add("Compatibility report shape", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility) == "table"
            and type(compatibility.RequiredServices) == "table"
            and type(compatibility.GUI) == "table"
            and type(compatibility.Input) == "table"
            and type(compatibility.Storage) == "table"
            and type(compatibility.Animation) == "table"
    end)
    add("Compatibility report is read-only", function()
        local compatibility = self:GetCompatibilityReport()
        return compatibility.Safety.ReadOnly == true
            and compatibility.Safety.MutatesGameState == false
            and compatibility.Safety.SendsNetworkRequests == false
            and compatibility.Safety.SynthesizesInput == false
    end)
    add("Missing optional capability list", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.MissingOptionalCapabilities) == "table"
            and type(compatibility.Warnings) == "table"
    end)
    add("Animation preset Reduced-to-Default reset", function()
        local previousName = Motion.PresetName
        local previousPreset = table.clone(Motion.Preset)
        local previousReduced = Motion.Reduced
        local previousSpeed = Motion.Speed
        local previousEnabled = Motion.Enabled
        local reducedOk = self:SetAnimationPreset("Reduced")
        local defaultOk = self:SetAnimationPreset("Default")
        local resetCorrectly = reducedOk == true and defaultOk == true and Motion.Reduced == false
        Motion.PresetName = previousName
        Motion.Preset = previousPreset
        Motion.Reduced = previousReduced
        Motion.Speed = previousSpeed
        Motion.Enabled = previousEnabled
        return resetCorrectly
    end)
    add("Diagnostics compatibility field", function()
        local diagnostics = self:GetDiagnostics()
        return type(diagnostics) == "table"
            and type(diagnostics.Compatibility) == "table"
            and type(diagnostics.Performance) == "table"
            and diagnostics.Version == self.Version
    end)
    report.Passed = 0
    report.Failed = 0
    report.Total = #report.Results
    for _, item in ipairs(report.Results) do
        if item.Passed then report.Passed += 1 else report.Failed += 1 end
    end
    report.Generation = "Gen 3"
    return report
end

function BollUI:GetVersion()
    return self.Version
end

-- Publish window lifecycle events without replacing the underlying window
-- implementation. Destroy is wrapped once per returned window.
local _gen3CreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    local window = _gen3CreateWindow(self, options)
    emitGen3(self, "WindowCreated", window)
    if window and not window._gen3LifecycleWrapped then
        window._gen3LifecycleWrapped = true

        local originalDestroy = window.Destroy
        function window:Destroy(...)
            if self._destroyed or self._destroying then return false end
            emitGen3(self.Library, "WindowDestroyed", self)
            return originalDestroy(self, ...)
        end

        local originalSelectTab = window.SelectTab
        if type(originalSelectTab) == "function" then
            function window:SelectTab(tabName, ...)
                local previous = self.ActiveTab
                local result = originalSelectTab(self, tabName, ...)
                local current = self.ActiveTab
                if current ~= previous then
                    emitGen3(self.Library, "TabChanged", self, current, previous, tabName)
                end
                return result
            end
        end
    end
    return window
end


-- BOLL_UI_STAGE10_SPLASH_RUNTIME
-- Branded loading layer. Uses the user's original Boll UI artwork by default.
-- Optional split layers can be supplied through CreateWindow options:
-- SplashImage, SplashHatImage, SplashHatLayerReady (true only with a clean background).
local _bollCreateWindowBeforeSplash = BollUI.CreateWindow

local function bollMakeSplash(parent, className, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        pcall(function() object[key] = value end)
    end
    object.Parent = parent
    return object
end

local function bollSplashTween(object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tweenObject = TweenService:Create(object, info, properties)
    tweenObject:Play()
    return tweenObject
end

function BollUI:CreateWindow(options)
    options = options or {}
    local window = _bollCreateWindowBeforeSplash(self, options)

    if options.Splash == false or not window or not window.Gui or not window.Root then
        return window
    end

    local imageId = options.SplashImage or "rbxassetid://94723890247502"
    local duration = tonumber(options.SplashDuration) or 3.6
    duration = math.clamp(duration, 1.5, 12)

    local splash = bollMakeSplash(window.Gui, "Frame", {
        Name = "BollUI_BrandedSplash",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(5, 10, 25),
        BorderSizePixel = 0,
        Active = true, -- block clicks behind the loading screen
        ZIndex = 100,
    })
    -- Everything sits on one 16:9 stage, so the bar stays on the artwork on
    -- phones, tablets and PC alike.
    local stage = bollMakeSplash(splash, "Frame", {
        Name = "Stage",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 101,
    })
    bollMakeSplash(stage, "UIAspectRatioConstraint", {AspectRatio = 1536 / 864})
    local stageScale = bollMakeSplash(stage, "UIScale", {Scale = 0.92})

    local function box(name, x, y, w, h, color, z, radius, parent)
        local frame = bollMakeSplash(parent or stage, "Frame", {
            Name = name,
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            ZIndex = z,
        })
        if radius then bollMakeSplash(frame, "UICorner", {CornerRadius = UDim.new(radius, 0)}) end
        return frame
    end
    local function text(name, value, x, y, w, h, color, font, z, parent)
        return bollMakeSplash(parent or stage, "TextLabel", {
            Name = name,
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Font = font,
            Text = value,
            TextColor3 = color,
            TextScaled = true,
            ZIndex = z,
        })
    end

    -- Drawn card: visible until the PNG arrives, or instead of it if it fails.
    local card = box("FallbackCard", 0.232, 0.245, 0.536, 0.51, Color3.fromRGB(33, 42, 66), 102, 0.06)
    bollMakeSplash(card, "UIStroke", {Color = Color3.fromRGB(95, 160, 255), Thickness = 2, Transparency = 0.25})
    text("FallbackTitle", "Boll UI", 0.15, 0.14, 0.7, 0.34, Color3.fromRGB(238, 244, 255), Enum.Font.GothamBlack, 102, card)

    local art = bollMakeSplash(stage, "ImageLabel", {
        Name = "Artwork",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = imageId,
        ScaleType = Enum.ScaleType.Fit,
        ImageTransparency = 1,
        ZIndex = 103,
    })
    -- Cover the "68%" and "LOADING..." painted into the picture.
    box("PercentPatch", 0.561, 0.560, 0.038, 0.032, Color3.fromRGB(41, 49, 74), 104)
    box("CaptionPatch", 0.452, 0.664, 0.096, 0.034, Color3.fromRGB(32, 39, 64), 104, 0.3)

    local track = box("AnimatedProgressTrack", 0.303, 0.598, 0.394, 0.047, Color3.fromRGB(17, 18, 42), 105, 1)
    bollMakeSplash(track, "UIStroke", {Color = Color3.fromRGB(127, 125, 190), Thickness = 1.5, Transparency = 0.12})
    local fill = box("Fill", 0, 0.12, 0, 0.76, Color3.new(1, 1, 1), 106, 1, track)
    bollMakeSplash(fill, "UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(174, 53, 255)),
            ColorSequenceKeypoint.new(0.52, Color3.fromRGB(95, 119, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(62, 231, 255)),
        }),
    })
    local shine = box("Shine", -0.2, 0, 0.14, 1, Color3.new(1, 1, 1), 107, 1, track)
    shine.BackgroundTransparency = 0.75
    track.ClipsDescendants = true

    local percent = text("ProgressPercent", "0%", 0.555, 0.558, 0.05, 0.035, Color3.fromRGB(190, 231, 255), Enum.Font.GothamMedium, 108)
    local loading = text("LoadingCaption", "LOADING", 0.405, 0.661, 0.19, 0.04, Color3.fromRGB(194, 207, 232), Enum.Font.Gotham, 108)

    bollSplashTween(stageScale, 0.6, {Scale = 1}, Enum.EasingStyle.Back)

    -- Show the artwork only once it is really loaded. A Decal id does not render
    -- directly, so a thumbnail URL of the same asset is tried second.
    task.spawn(function()
        local ContentProvider = game:GetService("ContentProvider")
        local candidates = {imageId}
        local numericId = string.match(tostring(imageId), "%d+$")
        if numericId then
            table.insert(candidates, "rbxthumb://type=Asset&id=" .. numericId .. "&w=420&h=420")
        end
        for _, candidate in ipairs(candidates) do
            if not art.Parent then return end
            art.Image = candidate
            pcall(function() ContentProvider:PreloadAsync({art}) end)
            local deadline = os.clock() + 1.2
            while art.Parent and not art.IsLoaded and os.clock() < deadline do task.wait(0.05) end
            if art.Parent and art.IsLoaded then
                bollSplashTween(art, 0.35, {ImageTransparency = 0})
                return
            end
        end
    end)

    -- Optional separately uploaded transparent hat layer. Only enable it when
    -- SplashImage is a clean plate with the original baked-in hat removed.
    local hatImage = options.SplashHatImage
    local hatLayerReady = options.SplashHatLayerReady == true
    if type(hatImage) == "string" and hatImage ~= "" and hatLayerReady then
        bollMakeSplash(stage, "ImageLabel", {
            Name = "SantaHat",
            BackgroundTransparency = 1,
            Image = hatImage,
            Position = UDim2.fromScale(0.18, 0.135),
            Size = UDim2.fromScale(0.19, 0.32),
            Rotation = -1,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 109,
        })
    end

    -- Ambient cyan/violet dust, kept lightweight and destroyed with the splash.
    local particles = {}
    local random = Random.new()
    for index = 1, 18 do
        local diameter = random:NextInteger(2, 5)
        local particle = bollMakeSplash(splash, "Frame", {
            Name = "Dust_" .. index,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(random:NextNumber(0.04, 0.96), random:NextNumber(0.06, 0.94)),
            Size = UDim2.fromOffset(diameter, diameter),
            BackgroundColor3 = (index % 2 == 0)
                and Color3.fromRGB(67, 224, 255)
                or Color3.fromRGB(185, 88, 255),
            BackgroundTransparency = random:NextNumber(0.12, 0.42),
            BorderSizePixel = 0,
            ZIndex = 110,
        })
        bollMakeSplash(particle, "UICorner", {CornerRadius = UDim.new(1, 0)})
        particles[#particles + 1] = particle
    end

    window._bollSplash = splash
    window.Root.Visible = false

    task.spawn(function()
        local animationOk, animationError = pcall(function()
            local started = os.clock()
            local alive = true
            while alive and splash.Parent and window.Gui.Parent do
                local alpha = math.clamp((os.clock() - started) / duration, 0, 1)
                -- Ease-in/out progress to avoid a robotic constant-rate fill.
                local eased = alpha * alpha * (3 - 2 * alpha)
                fill.Size = UDim2.new(eased, 0, 0.76, 0)
                percent.Text = tostring(math.floor(eased * 100 + 0.5)) .. "%"
                shine.Position = UDim2.fromScale(((os.clock() - started) * 0.9 % 1) * (eased + 0.14) - 0.14, 0)
                loading.Text = "LOADING" .. string.rep(".", math.floor((os.clock() - started) * 3) % 4)
                for _, particle in ipairs(particles) do
                    if particle.Parent and random:NextNumber() < 0.045 then
                        local nextPosition = UDim2.fromScale(
                            math.clamp(particle.Position.X.Scale + random:NextNumber(-0.035, 0.035), 0.02, 0.98),
                            math.clamp(particle.Position.Y.Scale + random:NextNumber(-0.045, 0.045), 0.02, 0.98)
                        )
                        bollSplashTween(particle, random:NextNumber(0.7, 1.5), {
                            Position = nextPosition,
                            BackgroundTransparency = random:NextNumber(0.15, 0.7),
                        }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    end
                end
                if alpha >= 1 then break end
                task.wait(0.03)
            end

            if not splash.Parent or not window.Gui.Parent then return end
            percent.Text = "100%"
            fill.Size = UDim2.new(1, 0, 0.76, 0)
            loading.Text = "READY"

            -- Scatter the dust away from the original artwork, then dissolve.
            for _, particle in ipairs(particles) do
                if particle.Parent then
                    local p = particle.Position
                    bollSplashTween(particle, 0.62, {
                        Position = UDim2.fromScale(
                            math.clamp(p.X.Scale + random:NextNumber(-0.18, 0.18), 0, 1),
                            math.clamp(p.Y.Scale + random:NextNumber(-0.18, 0.18), 0, 1)
                        ),
                        Size = UDim2.fromOffset(1, 1),
                        BackgroundTransparency = 1,
                    }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                end
            end

            task.wait(0.2)
            -- Fade the whole screen out, including the card and patches.
            local fading = splash:GetDescendants()
            table.insert(fading, splash)
            for _, object in ipairs(fading) do
                if string.sub(object.Name, 1, 5) ~= "Dust_" then
                    if object:IsA("UIStroke") then
                        bollSplashTween(object, 0.5, {Transparency = 1})
                    elseif object:IsA("GuiObject") then
                        local goal = {BackgroundTransparency = 1}
                        if object:IsA("TextLabel") then goal.TextTransparency = 1 end
                        if object:IsA("ImageLabel") then goal.ImageTransparency = 1 end
                        bollSplashTween(object, 0.5, goal)
                    end
                end
            end
            bollSplashTween(stageScale, 0.5, {Scale = 1.06})
            task.wait(0.66)

            if splash.Parent then splash:Destroy() end
            window._bollSplash = nil
            if window.Gui.Parent and not window._destroyed then
                window.Root.Visible = true
                window.Root.Size = UDim2.fromOffset(744, 486)
                bollSplashTween(window.Root, 0.28, {
                    Size = UDim2.fromOffset(760, 500),
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            end
        end)

        if not animationOk then
            warn("[Boll UI Gen 3] Splash animation failed: " .. tostring(animationError))
            pcall(function()
                if splash and splash.Parent then splash:Destroy() end
                window._bollSplash = nil
                if window.Gui and window.Gui.Parent and not window._destroyed then
                    window.Root.Visible = true
                    window.Root.Size = UDim2.fromOffset(760, 500)
                end
            end)
        end
    end)

    -- Watchdog: an interrupted animation must never leave the main window hidden.
    task.delay(duration + 8, function()
        pcall(function()
            if window.Gui and window.Gui.Parent and not window._destroyed
                and window.Root and not window.Root.Visible then
                if splash and splash.Parent then splash:Destroy() end
                window.Root.Visible = true
                window.Root.Size = UDim2.fromOffset(760, 500)
                warn("[Boll UI Gen 3] Splash watchdog revealed the main window.")
            end
        end)
    end)


    return window
end
-- END BOLL_UI_STAGE10_SPLASH_RUNTIME

function BollUI:Destroy()
    local windows = {}
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            table.insert(windows, window)
        end
    end
    local destroyed = 0
    for _, window in ipairs(windows) do
        local ok, result = pcall(function() return window:Destroy() end)
        if ok and result ~= false then destroyed += 1 end
    end
    if #windows == 0 then
        if self.Screen and self.Screen.Parent then
            pcall(function() self.Screen:Destroy() end)
        end
        disconnectAll(self)
        self._controls = {}
        self._windows = {}
        self._notifications = {}
        self.Screen = nil
        self.ToggleButton = nil
    end
    return destroyed
end

BollUI.Events = {
    ThemeChanged = "ThemeChanged",
    WindowCreated = "WindowCreated",
    WindowDestroyed = "WindowDestroyed",
    TabChanged = "TabChanged",
}

local exportedBollUI = setmetatable(BollUI, BollUI)
exportedBollUI._bollUiGen3Singleton = true
exportedBollUI._bollBuild = BOLL_BUILD

-- BOLL UI TRANSPARENCY OPTION (final wrapper; keeps the original UI/API intact).
-- Usage: BollUI:CreateWindow({["прозрачность"] = 350})
-- English aliases: Transparency / transparency. Omitted option means the normal opaque UI.
local _bollCreateWindowBeforeTransparency = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    options = type(options) == "table" and table.clone(options) or {}
    local requestedTransparency = options["прозрачность"]
    if requestedTransparency == nil then requestedTransparency = options.Transparency end
    if requestedTransparency == nil then requestedTransparency = options.transparency end

    local alpha = requestedTransparency ~= nil and normalizeBollTransparency(requestedTransparency) or nil
    if requestedTransparency ~= nil and alpha == nil then
        warn("[Boll UI] Invalid transparency option; expected 0..1 or 0..1000. Using normal UI opacity.")
    end

    local previousTransparency = self.Transparency
    -- Build from opaque base values, then apply one consistent alpha pass.
    self.Transparency = 0
    local window = _bollCreateWindowBeforeTransparency(self, options)
    local finalTransparency = requestedTransparency ~= nil and (alpha or 0)
        or previousTransparency or 0
    self.Transparency = finalTransparency
    if window then
        applyBollTransparency(window, finalTransparency)
    end
    return window
end

-- Standalone startup: executing this source creates the default interface.
-- Requiring it as a ModuleScript only returns the library API.
function exportedBollUI:Initialize(options)
    self._startupAttemptId = (self._startupAttemptId or 0) + 1
    if self.DefaultWindow and not self.DefaultWindow._destroyed
        and self.DefaultWindow.Gui and self.DefaultWindow.Gui.Parent then
        return self.DefaultWindow
    end

    local createOptions = type(options) == "table" and options or {
        Title = "Boll UI Gen 3",
        Subtitle = "Your interface. Your workspace.",
        Theme = "Midnight",
        Splash = true,
    }

    self._initializing = true
    local ok, result = pcall(function()
        return self:CreateWindow(createOptions)
    end)
    self._initializing = false
    if not ok then
        -- remove a half-built interface so the next attempt starts clean
        if self.Screen then pcall(function() self.Screen:Destroy() end) end
        self.StartupError = tostring(result)
        warn("[Boll UI Gen 3] Startup failed: " .. self.StartupError)
        return nil, self.StartupError
    end
    if not result or not result.Gui or not result.Gui.Parent or not result.Root then
        self.StartupError = "CreateWindow returned an incomplete window (missing Gui or Root)."
        warn("[Boll UI Gen 3] Startup failed: " .. self.StartupError)
        return nil, self.StartupError
    end

    self.StartupError = nil
    self.DefaultWindow = result
    self.Window = result
    return result
end

-- Show a small diagnostic surface if construction fails, instead of failing silently.
local function showStartupError(message, attemptId)
    -- The diagnostic is intentionally delayed; a transient startup stall gets
    -- time to recover before the user sees the failure surface. A later retry
    -- invalidates this pending diagnostic.
    task.delay(1, function()
        if attemptId ~= exportedBollUI._startupAttemptId or not exportedBollUI.StartupError then
            return
        end
        local parent = select(1, resolveGuiParent())
        if not parent then
            warn("[Boll UI Gen 3] No GUI parent is available for the startup diagnostic.")
            return
        end

        pcall(function()
            local old = parent:FindFirstChild("BollUI_StartupDiagnostic")
            if old then old:Destroy() end

            local diagnostic = Instance.new("ScreenGui")
            diagnostic.Name = "BollUI_StartupDiagnostic"
            diagnostic.ResetOnSpawn = false
            diagnostic.IgnoreGuiInset = true
            diagnostic.DisplayOrder = 10000
            diagnostic.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            diagnostic.Parent = parent

            local panel = Instance.new("Frame")
            panel.Name = "Panel"
            panel.AnchorPoint = Vector2.new(0.5, 0.5)
            panel.Position = UDim2.fromScale(0.5, 0.5)
            panel.Size = UDim2.new(0.9, 0, 0, 360)
            panel.BackgroundColor3 = Color3.fromRGB(20, 23, 34)
            panel.BorderSizePixel = 0
            panel.Parent = diagnostic
            Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
            local sizeLimit = Instance.new("UISizeConstraint")
            sizeLimit.MinSize = Vector2.new(260, 300)
            sizeLimit.MaxSize = Vector2.new(520, 360)
            sizeLimit.Parent = panel

            local heading = Instance.new("TextLabel")
            heading.BackgroundTransparency = 1
            heading.Position = UDim2.fromOffset(18, 14)
            heading.Size = UDim2.new(1, -58, 0, 28)
            heading.Font = Enum.Font.GothamBold
            heading.Text = "Boll UI Gen 3"
            heading.TextColor3 = Color3.fromRGB(255, 115, 130)
            heading.TextSize = 17
            heading.TextXAlignment = Enum.TextXAlignment.Left
            heading.Parent = panel

            local close = Instance.new("TextButton")
            close.Name = "Close"
            close.AnchorPoint = Vector2.new(1, 0)
            close.Position = UDim2.new(1, -10, 0, 9)
            close.Size = UDim2.fromOffset(34, 34)
            close.BackgroundColor3 = Color3.fromRGB(54, 59, 78)
            close.BorderSizePixel = 0
            close.Font = Enum.Font.GothamBold
            close.Text = "×"
            close.TextColor3 = Color3.new(1, 1, 1)
            close.TextSize = 22
            close.Parent = panel
            Instance.new("UICorner", close).CornerRadius = UDim.new(0, 9)
            close.Activated:Connect(function()
                if diagnostic and diagnostic.Parent then diagnostic:Destroy() end
            end)

            local detail = Instance.new("TextLabel")
            detail.Name = "Message"
            detail.BackgroundTransparency = 1
            detail.Position = UDim2.fromOffset(18, 54)
            detail.Size = UDim2.new(1, -36, 0, 224)
            detail.Font = Enum.Font.Gotham
            detail.Text = "Boll UI Gen 3 не удалось запустить.\n\nОшибка:\n" .. tostring(message)
                .. "\n\nСделайте скриншот этого окна, чтобы исправить причину."
            detail.TextColor3 = Color3.fromRGB(225, 230, 242)
            detail.TextSize = 12
            detail.TextWrapped = true
            detail.TextXAlignment = Enum.TextXAlignment.Left
            detail.TextYAlignment = Enum.TextYAlignment.Top
            detail.Parent = panel

            local ratingLabel = Instance.new("TextLabel")
            ratingLabel.BackgroundTransparency = 1
            ratingLabel.Position = UDim2.fromOffset(18, 286)
            ratingLabel.Size = UDim2.new(1, -36, 0, 20)
            ratingLabel.Font = Enum.Font.GothamMedium
            ratingLabel.Text = "Оцените Boll UI (необязательно)"
            ratingLabel.TextColor3 = Color3.fromRGB(190, 198, 215)
            ratingLabel.TextSize = 12
            ratingLabel.TextXAlignment = Enum.TextXAlignment.Left
            ratingLabel.Parent = panel

            local selectedRating = 0
            local starButtons = {}
            local starRow = Instance.new("Frame")
            starRow.Name = "Rating"
            starRow.BackgroundTransparency = 1
            starRow.Position = UDim2.fromOffset(16, 310)
            starRow.Size = UDim2.new(1, -32, 0, 38)
            starRow.Parent = panel

            local starLayout = Instance.new("UIListLayout")
            starLayout.FillDirection = Enum.FillDirection.Horizontal
            starLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            starLayout.SortOrder = Enum.SortOrder.LayoutOrder
            starLayout.Padding = UDim.new(0, 5)
            starLayout.Parent = starRow

            local function refreshStars()
                for index, star in ipairs(starButtons) do
                    star.TextColor3 = index <= selectedRating
                        and Color3.fromRGB(255, 198, 72)
                        or Color3.fromRGB(105, 113, 132)
                end
            end

            for index = 1, 5 do
                local star = Instance.new("TextButton")
                star.Name = "Star" .. index
                star.LayoutOrder = index
                star.Size = UDim2.fromOffset(34, 34)
                star.BackgroundTransparency = 1
                star.BorderSizePixel = 0
                star.Font = Enum.Font.GothamBold
                star.Text = "★"
                star.TextSize = 27
                star.TextColor3 = Color3.fromRGB(105, 113, 132)
                star.Parent = starRow
                star.Activated:Connect(function()
                    selectedRating = index
                    exportedBollUI.StartupRating = selectedRating -- local session only
                    refreshStars()
                end)
                starButtons[index] = star
            end
            refreshStars()

            exportedBollUI.StartupDiagnosticGui = diagnostic
        end)
    end)
end

-- BOLL UI GEN 3 v6.3.23 — PERSONALIZATION COMMAND PACK
-- Optional CreateWindow commands: Transparency/прозрачность, Palette/цвет,
-- RPG, Particles/частички, and Images. These are additive wrappers; the
-- existing window, tabs, widgets, startup and public methods remain intact.

BollUI.Version = BOLL_BUILD
BollUI.Generation = "Gen 3"

local BollColorPalette = {
    -- Neutral / monochrome
    Obsidian="#111318", Graphite="#252A33", Slate="#46505F", Steel="#718096", Silver="#AEB8C5", Pearl="#E8EDF2", Snow="#FFFFFF", Ivory="#FFF4D6",
    -- Reds / pinks
    Ruby="#9B1C31", Crimson="#D7263D", Scarlet="#F04438", Coral="#FF6F61", Salmon="#FA8E82", Rose="#E84A8A", Pink="#F28AB2", Blush="#F7C6D0", Magenta="#C026D3", Fuchsia="#E879F9",
    -- Oranges / yellows / browns
    Burgundy="#6D213C", Wine="#722F37", Maroon="#800000", Rust="#B45309", Terracotta="#C66B4E", Copper="#B87333", Amber="#D97706", Orange="#F97316", Peach="#FDBA9A", Gold="#EAB308", Lemon="#FDE047", Cream="#FFF1B8", Sand="#D6B98C", Chocolate="#6B4226", Coffee="#493323",
    -- Greens
    Forest="#14532D", Emerald="#059669", Jade="#0F9D78", Mint="#6EE7B7", Sage="#9CAF88", Olive="#68732F", Lime="#84CC16", Chartreuse="#A3E635", Seafoam="#80CBC4", Teal="#0F766E",
    -- Blues / cyans
    Navy="#172554", MidnightBlue="#1E3A8A", RoyalBlue="#3156C8", Cobalt="#2457C5", Azure="#168AAD", Sky="#38BDF8", Ice="#BAE6FD", Cyan="#06B6D4", Turquoise="#2DD4BF", Aqua="#67E8F9", Denim="#35618D",
    -- Purples
    Indigo="#4338CA", Violet="#7C3AED", Purple="#9333EA", Lavender="#B9A5F5", Lilac="#C8A2C8", Orchid="#DA70D6", Plum="#7E3F8F", Amethyst="#9966CC",
    -- Extra muted / pastel shades
    DustyBlue="#7895B2", DustyRose="#C08081", Mauve="#B784A7", Mushroom="#B6A89A", Moss="#667C4A", Arctic="#D9F0F2", Butter="#F5E6A8",
}
BollUI.ColorPalette = BollColorPalette

local function bollResolveColor(value)
    if typeof(value) == "Color3" then return value end
    if type(value) ~= "string" then return nil end
    local named = BollColorPalette[value] or BollColorPalette[string.gsub(value, "%s+", "")]
    if named then return Color3.fromHex(named) end
    local hex = string.match(value, "^#?(%x%x%x%x%x%x)$")
    if hex then return Color3.fromHex("#" .. hex) end
    return nil
end

function BollUI:GetColorPalette()
    local result = {}
    for name, hex in pairs(BollColorPalette) do result[name] = hex end
    return result
end

function BollUI:CreatePaletteTheme(colorValue, baseTheme)
    local color = bollResolveColor(colorValue)
    if not color then return false, "Unknown palette color or invalid hex color" end
    local baseName = baseTheme or self.ThemeName or "Midnight"
    local base = Themes[baseName] or Themes.Midnight
    local values = table.clone(base)
    values.Accent = color
    values.Accent2 = color:Lerp(Color3.new(1, 1, 1), 0.22)
    values.Stroke = color:Lerp(values.Background, 0.58)
    local themeName = "BollCustom_" .. tostring(math.floor(color.R * 255)) .. "_" .. tostring(math.floor(color.G * 255)) .. "_" .. tostring(math.floor(color.B * 255))
    local registered, result = self:RegisterTheme(themeName, values, baseName)
    if not registered then return false, result end
    local ok, err = self:SetTheme(themeName)
    if not ok then return false, err end
    return true, themeName
end

local function bollNormalizePercent(value, defaultValue)
    local n = tonumber(value)
    if not n or n ~= n or n == math.huge or n == -math.huge then return defaultValue end
    return math.clamp(n, 0, 100) / 100
end

local function bollApplyTransparency(window, amount)
    if not window or not window.Gui then return false end
    applyBollTransparency(window, amount)
    return true
end

local function bollApplyRPG(window, level)
    if not window or not window.Gui then return false end
    local allowed = {[5]=true,[10]=true,[15]=true,[20]=true}
    local percent = tonumber(level) or 0
    if percent == 0 then
        if window._bollRPGConnection then pcall(function() window._bollRPGConnection:Disconnect() end) end
        window._bollRPGConnection = nil
        if window._bollRPGAddedConnection then window._bollRPGAddedConnection:Disconnect() end
        window._bollRPGAddedConnection = nil
        for _, strokeObject in ipairs(window._bollRPGStrokes or {}) do
            if strokeObject and strokeObject.Parent then
                local original = strokeObject:GetAttribute("BollRPGOriginalColor")
                if typeof(original) == "Color3" then strokeObject.Color = original end
            end
        end
        window._bollRPGStrokes = {}
        return true
    end
    if not allowed[percent] then return false, "RPG accepts only 5, 10, 15, 20 or 0 (off)" end
    if window._bollRPGConnection then pcall(function() window._bollRPGConnection:Disconnect() end) end
    local all = {}
    for _, item in ipairs(window.Gui:GetDescendants()) do
        if item:IsA("UIStroke") and not (window._bollSplash and item:IsDescendantOf(window._bollSplash)) then
            table.insert(all, item)
        end
    end
    local count = math.max(1, math.ceil(#all * percent / 100))
    window._bollRPGStrokes = {}
    local function rememberStroke(item)
        if item and item:IsA("UIStroke") and #window._bollRPGStrokes < count then
            if item:GetAttribute("BollRPGOriginalColor") == nil then
                item:SetAttribute("BollRPGOriginalColor", item.Color)
            end
            table.insert(window._bollRPGStrokes, item)
        end
    end
    for index = 1, count do
        local item = all[index]
        if item then rememberStroke(item) end
    end
    if window._bollRPGAddedConnection then pcall(function() window._bollRPGAddedConnection:Disconnect() end) end
    window._bollRPGAddedConnection = window.Gui.DescendantAdded:Connect(function(item)
        if #window._bollRPGStrokes < count then rememberStroke(item) end
    end)
    local hue = 0
    window._bollRPGConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        if not window.Gui or not window.Gui.Parent then
            if window._bollRPGConnection then window._bollRPGConnection:Disconnect() end
            window._bollRPGConnection = nil
            return
        end
        hue = (hue + dt * 0.12) % 1
        local color = Color3.fromHSV(hue, 0.82, 1)
        for _, item in ipairs(window._bollRPGStrokes) do
            if item and item.Parent then item.Color = color end
        end
    end)
    window._bollRPGLevel = percent
    return true
end

local BollParticlePresets = {
    "✦", "✧", "•", "❋", "✿", "❄", "★", "◇", "＋", "♥",
}
BollUI.ParticlePresets = BollParticlePresets

local function bollStartParticles(window, config)
    config = type(config) == "table" and config or {}
    if not window or not window.Gui then return false end
    if window._bollParticleFolder then pcall(function() window._bollParticleFolder:Destroy() end) end
    local folder = Instance.new("Frame")
    folder.Name = "BollUI_CustomParticles"
    folder.BackgroundTransparency = 1
    folder.Size = UDim2.fromScale(1, 1)
    folder.ClipsDescendants = true
    folder.ZIndex = tonumber(config.ZIndex) or 2
    folder.Parent = window.Gui
    window._bollParticleFolder = folder
    local preset = math.clamp(math.floor(tonumber(config.Preset) or 1), 1, #BollParticlePresets)
    local imageId = config.ImageId or config.PNG or config.Image
    local amount = math.clamp(math.floor(tonumber(config.Count) or 12), 1, 30)
    local speed = math.clamp(tonumber(config.Speed) or 1, 0.25, 3)
    local tint = bollResolveColor(config.Color) or Color3.fromRGB(220, 225, 255)
    local rng = Random.new()
    local active = 0
    local function spawnParticle(prewarm)
        if not folder.Parent or active >= amount then return end
        active += 1
        local size = rng:NextInteger(10, 22)
        local x = rng:NextNumber(0.03, 0.97)
        local y = prewarm and rng:NextNumber(0.15, 1.0) or 1.05
        local object, transparencyKey
        if imageId then
            object = Instance.new("ImageLabel")
            local id = tostring(imageId)
            object.Image = string.match(id, "^rbx") and id or ("rbxassetid://" .. id)
            object.ImageColor3 = tint
            object.Size = UDim2.fromOffset(size, size)
            transparencyKey = "ImageTransparency"
        else
            object = Instance.new("TextLabel")
            object.Size = UDim2.fromOffset(size + 8, size + 8)
            object.Font = Enum.Font.GothamBold
            object.Text = BollParticlePresets[preset]
            object.TextColor3 = tint
            object.TextSize = size
            transparencyKey = "TextTransparency"
        end
        object.BackgroundTransparency = 1
        object[transparencyKey] = 1
        object.AnchorPoint = Vector2.new(0.5, 0.5)
        object.Position = UDim2.fromScale(x, y)
        object.Rotation = rng:NextInteger(-35, 35)
        object.ZIndex = folder.ZIndex + 1
        object.Parent = folder
        local duration = math.max(1, (rng:NextNumber(7, 12) / speed) * (y + 0.1) / 1.15)
        TweenService:Create(object, TweenInfo.new(0.8), {[transparencyKey] = rng:NextNumber(0.2, 0.55)}):Play()
        TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Position = UDim2.fromScale(math.clamp(x + rng:NextNumber(-0.1, 0.1), 0, 1), -0.1),
            Rotation = object.Rotation + rng:NextInteger(-90, 90),
        }):Play()
        task.delay(duration, function()
            active -= 1
            pcall(function() object:Destroy() end)
        end)
    end
    for _ = 1, amount do spawnParticle(true) end
    local running = true
    task.spawn(function()
        while running and folder.Parent and window.Gui and window.Gui.Parent do
            task.wait(math.clamp(0.6 / speed, 0.2, 2))
            folder.Visible = window.Root.Visible
            if folder.Visible then spawnParticle(false) end
        end
    end)
    window._bollStopParticles = function()
        running = false
        if folder and folder.Parent then folder:Destroy() end
    end
    return true
end

local function bollAddCustomImages(window, images)
    if not window or not window.Gui or type(images) ~= "table" then return false end
    local folder = window.Gui:FindFirstChild("BollUI_CustomImages")
    if not folder then
        folder = Instance.new("Frame")
        folder.Name = "BollUI_CustomImages"
        folder.BackgroundTransparency = 1
        folder.Size = UDim2.fromScale(1, 1)
        folder.ZIndex = 80
        folder.Parent = window.Gui
    end
    local created = {}
    for _, item in ipairs(images) do
        if type(item) == "table" and item.Id then
            local image = Instance.new("ImageLabel")
            image.Name = tostring(item.Name or "CustomImage")
            image.BackgroundTransparency = 1
            image.Image = tostring(item.Id):match("^rbxassetid://") and tostring(item.Id) or ("rbxassetid://" .. tostring(item.Id))
            image.AnchorPoint = Vector2.new(0.5, 0.5)
            -- Boll coordinates: X/Y are 0..1000, origin is top-left; optional
            -- OffsetX/OffsetY are pixels. This is intentionally separate from Roblox UDim2.
            local x = math.clamp(tonumber(item.X) or 500, 0, 1000) / 1000
            local y = math.clamp(tonumber(item.Y) or 500, 0, 1000) / 1000
            image.Position = UDim2.new(x, tonumber(item.OffsetX) or 0, y, tonumber(item.OffsetY) or 0)
            image.Size = UDim2.fromOffset(math.clamp(tonumber(item.Width) or 80, 8, 800), math.clamp(tonumber(item.Height) or 80, 8, 800))
            image.ScaleType = Enum.ScaleType.Fit
            image.ImageTransparency = math.clamp(tonumber(item.Transparency) or 0, 0, 1)
            image.ZIndex = math.clamp(math.floor(tonumber(item.ZIndex) or 81), 1, 200)
            image.Parent = folder
            table.insert(created, image)
        end
    end
    return created
end

local _bollPersonalizationCreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    options = type(options) == "table" and table.clone(options) or {}
    local transparency = options["прозрачность"]
    if transparency == nil then transparency = options.Transparency or options.transparency end
    local palette = options["цвет"] or options.Palette or options.palette or options.Color
    local rpg = options.RPG or options["радуга"] or options.Rgb or options.RGB
    local particles = options["частички"] or options.Particles or options.particles
    local images = options.Images or options["картинки"]
    if palette ~= nil then
        local color = bollResolveColor(palette)
        if color then
            local baseName = Themes[options.Theme] and options.Theme or "Midnight"
            local values = table.clone(Themes[baseName])
            values.Accent = color
            values.Accent2 = color:Lerp(Color3.new(1, 1, 1), 0.22)
            values.Stroke = color:Lerp(values.Background, 0.58)
            options.Theme = "BollPalette_" .. color:ToHex()
            self:RegisterTheme(options.Theme, values, baseName)
        else
            warn("[Boll UI] Unknown palette color: " .. tostring(palette))
        end
    end

    -- One window only: a developer's own window replaces the autostart one.
    local default = self.DefaultWindow
    if default and not self._initializing and not default._destroyed then
        self.DefaultWindow, self.Window = nil, nil
        pcall(function() default:Destroy() end)
    end

    local window = _bollPersonalizationCreateWindow(self, options)
    if not window then return window end
    if transparency ~= nil then
        local raw = tonumber(transparency)
        if raw and raw > 1 then raw = raw / 1000 end
        if raw then bollApplyTransparency(window, math.clamp(raw, 0, 1)) end
    end
    if rpg ~= nil then
        local level = type(rpg) == "boolean" and (rpg and 20 or 0) or tonumber(rpg)
        local ok, err = bollApplyRPG(window, level or 0)
        if not ok then self:LogError("RPGCommand", err) end
    end
    if particles ~= nil and particles ~= false then
        bollStartParticles(window, type(particles) == "table" and particles or {})
    end
    if type(images) == "table" then window.CustomImages = bollAddCustomImages(window, images) end
    window.SetTransparency = function(_, value)
        local raw = tonumber(value)
        if not raw then return false end
        if raw > 1 then raw = raw / 1000 end
        return bollApplyTransparency(window, math.clamp(raw, 0, 1))
    end
    window.SetRPG = function(_, value) return bollApplyRPG(window, value) end
    window.SetParticles = function(_, config) return bollStartParticles(window, config) end
    window.AddImages = function(_, list) return bollAddCustomImages(window, list) end
    local oldDestroy = window.Destroy
    if type(oldDestroy) == "function" and not window._bollPersonalizationDestroyWrapped then
        window._bollPersonalizationDestroyWrapped = true
        function window:Destroy(...)
            if self._bollRPGConnection then pcall(function() self._bollRPGConnection:Disconnect() end) end
            if self._bollRPGAddedConnection then pcall(function() self._bollRPGAddedConnection:Disconnect() end) end
            if self._bollTransparencyConnection then pcall(function() self._bollTransparencyConnection:Disconnect() end) end
            if self._bollStopParticles then pcall(self._bollStopParticles) end
            return oldDestroy(self, ...)
        end
    end
    return window
end


-- Publish the API before startup so the same environment can extend it later.
pcall(function()
    local environment = _G
    if type(getgenv) == "function" then
        local ok, executorEnvironment = pcall(getgenv)
        if ok and type(executorEnvironment) == "table" then
            environment = executorEnvironment
        end
    end
    if type(environment) == "table" then
        environment.BollUI = exportedBollUI
    end
end)

-- ModuleScripts remain opt-in. Standalone chunks wait briefly for the client GUI
-- context so an early execution cannot capture a nil LocalPlayer/PlayerGui.
local runningAsModule = false
pcall(function()
    -- some injectors hand scripts a fake, unparented ModuleScript
        runningAsModule = typeof(script) == "Instance" and script:IsA("ModuleScript") and script.Parent ~= nil
end)

-- Set getgenv().BollUI_NoAutoStart = true before loading to use only the API.
local autoStartDisabled = false
pcall(function()
    local environment = type(getgenv) == "function" and getgenv() or _G
    autoStartDisabled = environment.BollUI_NoAutoStart == true
end)

if not runningAsModule and not autoStartDisabled then
    local function startStandalone()
        local readyOk, readyError = pcall(function()
            pcall(function()
                if not game:IsLoaded() then game.Loaded:Wait() end
            end)

            local deadline = os.clock() + 12
            while not getCurrentLocalPlayer() and os.clock() < deadline do
                task.wait(0.1)
            end
        end)

        if not readyOk then
            warn("[Boll UI Gen 3] Readiness check warning: " .. tostring(readyError))
        end

        local window, startupError = exportedBollUI:Initialize()
        if not window then
            showStartupError(
                startupError or exportedBollUI.StartupError or "Unknown startup error",
                exportedBollUI._startupAttemptId
            )
        elseif exportedBollUI.StartupDiagnosticGui then
            pcall(function() exportedBollUI.StartupDiagnosticGui:Destroy() end)
            exportedBollUI.StartupDiagnosticGui = nil
        end
    end

    local spawnOk = pcall(function() task.spawn(startStandalone) end)
    if not spawnOk then startStandalone() end
end

return exportedBollUI
