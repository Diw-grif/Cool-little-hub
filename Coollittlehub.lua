-- Полезная панель v3.3 — full merge (v2.9 + v3.0 + v3.1 + Santa + UI polish + все патчи)
print("[PoleznayaPanel] loading v3.3...")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera

local function nowClock()
    local ok, val = pcall(os.clock)
    if ok and type(val) == "number" then return val end
    return tick()
end

local THEME = {
    bg = Color3.fromRGB(18, 18, 22), surface = Color3.fromRGB(32, 32, 39),
    ceramic = Color3.fromRGB(238, 232, 222), red = Color3.fromRGB(230, 57, 70),
    red_hi = Color3.fromRGB(250, 90, 102), white = Color3.fromRGB(255, 255, 255),
    text = Color3.fromRGB(240, 236, 228), muted = Color3.fromRGB(130, 130, 140),
    energy = Color3.fromRGB(255, 196, 92), warn = Color3.fromRGB(255, 132, 66),
}

local function hasFS()
    return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

-- ═══════════ AUTOSAVE DASH ═══════════
local AUTO_SAVE_FILE = "poleznaya_autosave.json"
local dashSettings = {
    power = 72, cooldown = 0.9, buttonSize = 56, maxButtonSize = 120,
    enabled = true, locked = false, noCooldown = false, unlimitedPower = false,
    betaEcho = false, lookDash = false, cameraSnap = true, modeDetached = false,
    windupTime = 0.055, spoolTime = 0.08, thrustTime = 0.17, brakeTime = 0.28,
    visualEffectsEnabled = true, windEnabled = true,
}
local function loadAutoDash()
    if not hasFS() then return end
    local ok, exists = pcall(isfile, AUTO_SAVE_FILE)
    if not ok or not exists then return end
    local okR, raw = pcall(readfile, AUTO_SAVE_FILE)
    if not okR or type(raw) ~= "string" then return end
    local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
    if okD and type(dec) == "table" then
        for k, v in pairs(dec) do if dashSettings[k] ~= nil then dashSettings[k] = v end end
    end
end
local function saveAutoDash()
    if not hasFS() then return end
    pcall(function()
        writefile(AUTO_SAVE_FILE, HttpService:JSONEncode({
            power = dashSettings.power, cooldown = dashSettings.cooldown,
            buttonSize = dashSettings.buttonSize, enabled = dashSettings.enabled,
            locked = dashSettings.locked, noCooldown = dashSettings.noCooldown,
            unlimitedPower = dashSettings.unlimitedPower, betaEcho = dashSettings.betaEcho,
            lookDash = dashSettings.lookDash, cameraSnap = dashSettings.cameraSnap,
            modeDetached = dashSettings.modeDetached,
            visualEffectsEnabled = dashSettings.visualEffectsEnabled,
            windEnabled = dashSettings.windEnabled,
        }))
    end)
end
loadAutoDash()

local old = CoreGui:FindFirstChild("PoleznayaPanel") or CoreGui:FindFirstChild("SpectatePanel")
if not old and plr:FindFirstChild("PlayerGui") then
    old = plr.PlayerGui:FindFirstChild("PoleznayaPanel") or plr.PlayerGui:FindFirstChild("SpectatePanel")
end
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PoleznayaPanel"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local okp = pcall(function() gui.Parent = CoreGui end)
if not okp then gui.Parent = plr:WaitForChild("PlayerGui") end

-- ═══════════ SECRET SERVER PANEL (manual JobId only) ═══════════
-- The short startup prompt accepts the unlock word "картошка" for 10 seconds.
-- It intentionally does not search for players or reveal another player's server.
local SECRET_UNLOCK_WORD = "картошка"
local secretPanel = Instance.new("Frame")
secretPanel.Name = "SecretServerPanel"
secretPanel.Size = UDim2.new(0, 286, 0, 190)
secretPanel.Position = UDim2.new(1, -300, 0.5, -95)
secretPanel.BackgroundColor3 = THEME.bg
secretPanel.BorderSizePixel = 0
local SECRET_PANEL_DISMISSED_FILE = "poleznaya_secret_panel_closed.flag"
local secretPanelDismissed = false
if hasFS() then
    local okDismissed, existsDismissed = pcall(isfile, SECRET_PANEL_DISMISSED_FILE)
    secretPanelDismissed = okDismissed and existsDismissed == true
end
secretPanel.Visible = not secretPanelDismissed
secretPanel.ZIndex = 500
secretPanel.Parent = gui
Instance.new("UICorner", secretPanel).CornerRadius = UDim.new(0, 12)
local secretStroke = Instance.new("UIStroke")
secretStroke.Color = THEME.energy
secretStroke.Thickness = 1.4
secretStroke.Transparency = 0.15
secretStroke.Parent = secretPanel

local secretTitle = Instance.new("TextLabel")
secretTitle.Size = UDim2.new(1, -52, 0, 30)
secretTitle.Position = UDim2.new(0, 10, 0, 8)
secretTitle.BackgroundTransparency = 1
secretTitle.Text = "SECRET ACCESS"
secretTitle.TextColor3 = THEME.energy
secretTitle.Font = Enum.Font.GothamBold
secretTitle.TextSize = 16
secretTitle.TextXAlignment = Enum.TextXAlignment.Left
secretTitle.ZIndex = 501
secretTitle.Parent = secretPanel

local secretCloseButton = Instance.new("TextButton")
secretCloseButton.Name = "CloseSecretPanelForever"
secretCloseButton.Size = UDim2.new(0, 26, 0, 26)
secretCloseButton.Position = UDim2.new(1, -32, 0, 7)
secretCloseButton.BackgroundColor3 = THEME.surface
secretCloseButton.Text = "×"
secretCloseButton.TextColor3 = THEME.white
secretCloseButton.Font = Enum.Font.GothamBold
secretCloseButton.TextSize = 18
secretCloseButton.BorderSizePixel = 0
secretCloseButton.ZIndex = 503
secretCloseButton.Parent = secretPanel
Instance.new("UICorner", secretCloseButton).CornerRadius = UDim.new(0, 7)
secretCloseButton.MouseButton1Click:Connect(function()
    secretPanelDismissed = true
    if hasFS() then pcall(writefile, SECRET_PANEL_DISMISSED_FILE, "closed") end
    if secretPanel and secretPanel.Parent then secretPanel:Destroy() end
end)

local secretHint = Instance.new("TextLabel")
secretHint.Size = UDim2.new(1, -20, 0, 28)
secretHint.Position = UDim2.new(0, 10, 0, 38)
secretHint.BackgroundTransparency = 1
secretHint.Text = "Введите код для открытия панели"
secretHint.TextColor3 = THEME.muted
secretHint.Font = Enum.Font.Gotham
secretHint.TextSize = 11
secretHint.TextXAlignment = Enum.TextXAlignment.Left
secretHint.ZIndex = 501
secretHint.Parent = secretPanel

local unlockBox = Instance.new("TextBox")
unlockBox.Size = UDim2.new(1, -20, 0, 34)
unlockBox.Position = UDim2.new(0, 10, 0, 72)
unlockBox.BackgroundColor3 = THEME.surface
unlockBox.TextColor3 = THEME.text
unlockBox.PlaceholderColor3 = THEME.muted
unlockBox.PlaceholderText = "Код доступа..."
unlockBox.Text = ""
unlockBox.ClearTextOnFocus = false
unlockBox.Font = Enum.Font.Gotham
unlockBox.TextSize = 14
unlockBox.ZIndex = 501
unlockBox.Parent = secretPanel
Instance.new("UICorner", unlockBox).CornerRadius = UDim.new(0, 7)

local unlockButton = Instance.new("TextButton")
unlockButton.Size = UDim2.new(1, -20, 0, 34)
unlockButton.Position = UDim2.new(0, 10, 0, 116)
unlockButton.BackgroundColor3 = THEME.red
unlockButton.TextColor3 = THEME.white
unlockButton.Text = "ОТКРЫТЬ"
unlockButton.Font = Enum.Font.GothamBold
unlockButton.TextSize = 13
unlockButton.ZIndex = 501
unlockButton.Parent = secretPanel
Instance.new("UICorner", unlockButton).CornerRadius = UDim.new(0, 7)

local secretJobBox = Instance.new("TextBox")
secretJobBox.Size = UDim2.new(1, -20, 0, 34)
secretJobBox.Position = UDim2.new(0, 10, 0, 48)
secretJobBox.BackgroundColor3 = THEME.surface
secretJobBox.TextColor3 = THEME.text
secretJobBox.PlaceholderColor3 = THEME.muted
secretJobBox.PlaceholderText = "JobId сервера (только этот Place)"
secretJobBox.Text = ""
secretJobBox.ClearTextOnFocus = false
secretJobBox.Font = Enum.Font.Gotham
secretJobBox.TextSize = 12
secretJobBox.ZIndex = 502
secretJobBox.Visible = false
secretJobBox.Parent = secretPanel
Instance.new("UICorner", secretJobBox).CornerRadius = UDim.new(0, 7)

local secretPlayButton = Instance.new("TextButton")
secretPlayButton.Size = UDim2.new(1, -20, 0, 34)
secretPlayButton.Position = UDim2.new(0, 10, 0, 92)
secretPlayButton.BackgroundColor3 = THEME.red
secretPlayButton.TextColor3 = THEME.white
secretPlayButton.Text = "PLAY / ЗАЙТИ"
secretPlayButton.Font = Enum.Font.GothamBold
secretPlayButton.TextSize = 13
secretPlayButton.ZIndex = 502
secretPlayButton.Visible = false
secretPlayButton.Parent = secretPanel
Instance.new("UICorner", secretPlayButton).CornerRadius = UDim.new(0, 7)

local function secretStatus(message, color)
    secretHint.Text = message
    secretHint.TextColor3 = color or THEME.muted
end

local function unlockSecretPanel()
    if string.lower((unlockBox.Text or ""):gsub("%s+", "")) ~= SECRET_UNLOCK_WORD then
        secretStatus("Неверный код доступа", THEME.warn)
        return
    end
    secretTitle.Text = "SERVER JOIN"
    secretHint.Position = UDim2.new(0, 10, 0, 10)
    secretHint.Size = UDim2.new(1, -20, 0, 30)
    secretStatus("Вставь JobId сервера этой игры", THEME.muted)
    unlockBox.Visible = false
    unlockButton.Visible = false
    secretJobBox.Visible = true
    secretPlayButton.Visible = true
    secretPanel.Size = UDim2.new(0, 286, 0, 142)
    secretPanel.Position = UDim2.new(1, -300, 0.5, -71)
end

unlockButton.MouseButton1Click:Connect(unlockSecretPanel)
unlockBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then unlockSecretPanel() end
end)

secretPlayButton.MouseButton1Click:Connect(function()
    local jobId = (secretJobBox.Text or ""):gsub("%s+", "")
    if #jobId < 8 or #jobId > 100 or not jobId:match("^[%w%-]+$") then
        secretStatus("Проверь JobId: формат неверный", THEME.warn)
        return
    end
    if jobId == game.JobId then
        secretStatus("Ты уже находишься на этом сервере", THEME.energy)
        return
    end
    secretStatus("Пробуем подключиться к серверу...", THEME.energy)
    local okTeleport, teleportErr = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, plr)
    end)
    if not okTeleport then
        secretStatus("Не удалось начать переход: " .. tostring(teleportErr), THEME.warn)
    end
end)

task.delay(10, function()
    if secretPanel and secretPanel.Parent and not secretJobBox.Visible then
        secretPanel.Visible = false
    end
end)


-- ═══════════ SPLASH + SANTA ═══════════
local SPLASH_FILL_TIME, SPLASH_HOLD_TIME = 2.4, 0.85
local splashFrame = Instance.new("Frame")
splashFrame.Name = "SplashScreen"; splashFrame.Size = UDim2.new(0, 276, 0, 132); splashFrame.Position = UDim2.new(0.5, -138, 0.5, -66)
splashFrame.BackgroundColor3 = THEME.bg; splashFrame.BorderSizePixel = 0; splashFrame.ZIndex = 300; splashFrame.Parent = gui
Instance.new("UICorner", splashFrame).CornerRadius = UDim.new(0, 16)
local splashStroke = Instance.new("UIStroke"); splashStroke.Color = THEME.red; splashStroke.Thickness = 1.5; splashStroke.Transparency = 0.25; splashStroke.Parent = splashFrame

local SANTA_ASSET = "rbxassetid://16717388455"  -- ← замени на свой Santa PNG ID
local santaImg = Instance.new("ImageLabel")
santaImg.Name = "SantaImage"; santaImg.Size = UDim2.new(0, 96, 0, 96); santaImg.Position = UDim2.new(1, -104, 0.5, -48)
santaImg.BackgroundTransparency = 1; santaImg.Image = SANTA_ASSET; santaImg.ScaleType = Enum.ScaleType.Fit; santaImg.ZIndex = 302; santaImg.Parent = splashFrame

local santaFallback = Instance.new("TextLabel")
santaFallback.Size = UDim2.new(0, 96, 0, 96); santaFallback.Position = UDim2.new(1, -104, 0.5, -48)
santaFallback.BackgroundTransparency = 1; santaFallback.Text = "🎅"; santaFallback.TextColor3 = THEME.red_hi
santaFallback.Font = Enum.Font.FredokaOne; santaFallback.TextSize = 58; santaFallback.ZIndex = 302; santaFallback.Visible = false; santaFallback.Parent = splashFrame
-- ImageLabel не имеет события ImageFailed; проверяем загрузку через IsLoaded.
task.delay(3, function()
    if santaImg and santaImg.Parent and not santaImg.IsLoaded then
        santaImg.Visible = false
        santaFallback.Visible = true
    end
end)

for i = 1, 6 do
    local flake = Instance.new("TextLabel"); local sz = math.random(14, 24)
    flake.Size = UDim2.new(0, sz, 0, sz); flake.Position = UDim2.new(1, -110 + math.random(-30, 30), 0.5, -50 + math.random(-30, 30))
    flake.BackgroundTransparency = 1; flake.Text = "❄"; flake.TextColor3 = THEME.ceramic
    flake.TextTransparency = 0.35 + math.random() * 0.3; flake.Font = Enum.Font.FredokaOne; flake.TextSize = sz; flake.ZIndex = 301; flake.Parent = splashFrame
    task.spawn(function()
        local basePos = flake.Position; local t = math.random() * 6.28
        while flake and flake.Parent do
            task.wait(0.15)
            if not flake or not flake.Parent then break end
            t = t + 0.15
            local ok = pcall(function() flake.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + math.sin(t) * 4, basePos.Y.Scale, basePos.Y.Offset + math.cos(t * 0.7) * 3) end)
            if not ok then break end
        end
    end)
end

local hubBadge = Instance.new("Frame"); hubBadge.Size = UDim2.new(0, 56, 0, 56); hubBadge.Position = UDim2.new(0, 16, 0.5, -28); hubBadge.BackgroundColor3 = THEME.surface; hubBadge.BorderSizePixel = 0; hubBadge.ZIndex = 301; hubBadge.Parent = splashFrame; Instance.new("UICorner", hubBadge).CornerRadius = UDim.new(0, 14)
local hubMark = Instance.new("TextLabel"); hubMark.Size = UDim2.new(1, 0, 1, 0); hubMark.BackgroundTransparency = 1; hubMark.Text = "П"; hubMark.TextColor3 = THEME.red_hi; hubMark.Font = Enum.Font.Fondamento; hubMark.TextSize = 26; hubMark.ZIndex = 303; hubMark.Parent = hubBadge

local splashTitle = Instance.new("TextLabel")
splashTitle.Size = UDim2.new(1, -200, 0, 34)
splashTitle.Position = UDim2.new(0, 82, 0, 22)
splashTitle.BackgroundTransparency = 1
splashTitle.Text = "Полезная панель"
splashTitle.TextColor3 = THEME.ceramic
splashTitle.TextXAlignment = Enum.TextXAlignment.Left
splashTitle.Font = Enum.Font.Fondamento
splashTitle.TextScaled = true
splashTitle.ZIndex = 301
splashTitle.Parent = splashFrame

local splashSub = Instance.new("TextLabel")
splashSub.Size = UDim2.new(1, -200, 0, 30)
splashSub.Position = UDim2.new(0, 83, 0, 58)
splashSub.BackgroundTransparency = 1
splashSub.Text = "мини-хаб от Максима · v3.3"
splashSub.TextColor3 = THEME.muted
splashSub.TextXAlignment = Enum.TextXAlignment.Left
splashSub.TextWrapped = true
splashSub.TextScaled = true
splashSub.Font = Enum.Font.Gotham
splashSub.ZIndex = 301
splashSub.Parent = splashFrame

local splashTitleStroke = Instance.new("UIStroke")
splashTitleStroke.Color = Color3.fromRGB(0, 0, 0); splashTitleStroke.Thickness = 1.5; splashTitleStroke.Transparency = 0.55; splashTitleStroke.Parent = splashTitle

local barBg = Instance.new("Frame"); barBg.Size = UDim2.new(1, -32, 0, 4); barBg.Position = UDim2.new(0, 16, 1, -18); barBg.BackgroundColor3 = THEME.surface; barBg.BorderSizePixel = 0; barBg.ZIndex = 301; barBg.Parent = splashFrame; Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)
local barFill = Instance.new("Frame"); barFill.Size = UDim2.new(0.08, 0, 1, 0); barFill.BackgroundColor3 = THEME.red; barFill.BorderSizePixel = 0; barFill.ZIndex = 302; barFill.Parent = barBg; Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

task.spawn(function()
    local tw = TweenService:Create(barFill, TweenInfo.new(SPLASH_FILL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 1, 0) })
    tw:Play(); task.wait(SPLASH_FILL_TIME + SPLASH_HOLD_TIME)
    if splashFrame and splashFrame.Parent then
        for _, obj in ipairs(splashFrame:GetDescendants()) do
            if obj:IsA("TextLabel") then pcall(function() TweenService:Create(obj, TweenInfo.new(0.45), { TextTransparency = 1 }):Play() end)
            elseif obj:IsA("Frame") then pcall(function() TweenService:Create(obj, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play() end)
            elseif obj:IsA("UIStroke") then pcall(function() TweenService:Create(obj, TweenInfo.new(0.45), { Transparency = 1 }):Play() end)
            elseif obj:IsA("ImageLabel") then pcall(function() TweenService:Create(obj, TweenInfo.new(0.45), { ImageTransparency = 1 }):Play() end) end
        end
        local fade = TweenService:Create(splashFrame, TweenInfo.new(0.45), { BackgroundTransparency = 1 })
        fade:Play(); fade.Completed:Wait()
        if splashFrame and splashFrame.Parent then splashFrame:Destroy() end
    end
end)

-- ═══════════ WIND ═══════════
-- Экранные полосы отключены: весь ветер теперь создаётся 3D-объектами в Workspace.
local windOverlay = Instance.new("Frame")
windOverlay.Name = "WindOverlay"; windOverlay.Size = UDim2.new(1, 0, 1, 0)
windOverlay.BackgroundTransparency = 1; windOverlay.ZIndex = 50
windOverlay.Visible = false; windOverlay.Parent = gui
local windTierLabel = Instance.new("TextLabel")
windTierLabel.Size = UDim2.new(0, 140, 0, 22)
windTierLabel.Position = UDim2.new(0.5, -70, 0, 16)
windTierLabel.BackgroundColor3 = THEME.bg; windTierLabel.BackgroundTransparency = 0.45
windTierLabel.TextColor3 = THEME.energy; windTierLabel.Font = Enum.Font.GothamBold
windTierLabel.TextSize = 11; windTierLabel.Text = ""; windTierLabel.Visible = false
windTierLabel.ZIndex = 52; windTierLabel.Parent = gui
Instance.new("UICorner", windTierLabel).CornerRadius = UDim.new(1, 0)

-- ═══════════ TOAST ═══════════
local toast = Instance.new("TextLabel"); toast.Size = UDim2.new(0, 320, 0, 34); toast.Position = UDim2.new(0.5, -160, 0, 46); toast.BackgroundColor3 = THEME.surface; toast.TextColor3 = THEME.energy; toast.Font = Enum.Font.GothamBold; toast.TextSize = 11; toast.TextWrapped = true; toast.Visible = false; toast.ZIndex = 280; toast.Parent = gui; Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)
local function showToast(msg) toast.Text = msg; toast.Visible = true; task.delay(4.5, function() if toast and toast.Parent then toast.Visible = false end end) end

-- ═══════════ SERVER CACHE ═══════════
local ONE_HOUR, MAX_SERVERS = 3600, 100
local sessionStart = os.time()
local autoSaveTargetSec = math.random(20 * 60, 40 * 60)
local twentyMinHintSent = false
local serverHistory, playerStats, memConfigs = {}, {}, {}

local function loadServerHistory()
    if not hasFS() then return end
    local ok, raw = pcall(readfile, "poleznaya_servers.json")
    if ok and type(raw) == "string" then
        local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
        if okD and type(dec) == "table" then serverHistory = dec end
    end
end
local function saveServerHistory()
    local now = os.time(); local list = {}
    for jid, e in pairs(serverHistory) do
        if type(e) == "table" and (now - (e.savedAt or 0)) <= ONE_HOUR then e.jobId = jid; table.insert(list, e) end
    end
    table.sort(list, function(a, b) return (a.savedAt or 0) > (b.savedAt or 0) end)
    local trimmed = {}
    for i = 1, math.min(#list, MAX_SERVERS) do local e = list[i]; trimmed[e.jobId] = e end
    serverHistory = trimmed
    if hasFS() then pcall(function() writefile("poleznaya_servers.json", HttpService:JSONEncode(serverHistory)) end) end
end
loadServerHistory(); saveServerHistory()

local function recordServer(autoSaved)
    local jid = tostring(game.JobId or ""); if jid == "" then return end
    local now = os.time(); local prev = serverHistory[jid]
    serverHistory[jid] = { jobId = jid, placeId = game.PlaceId, savedAt = now, durationSec = math.max(now - sessionStart, (prev and prev.durationSec) or 0), lastCount = #Players:GetPlayers(), autoSaved = autoSaved or (prev and prev.autoSaved) or false }
    saveServerHistory()
end

-- ═══════════ PLAYER PANEL ═══════════
local panel = Instance.new("Frame"); panel.Size = UDim2.new(0, 240, 0, 56); panel.Position = UDim2.new(1, -260, 0, 80); panel.BackgroundColor3 = THEME.bg; panel.BorderSizePixel = 0; panel.Active = true; panel.Parent = gui; Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke"); stroke.Color = THEME.red; stroke.Thickness = 1.5; stroke.Transparency = 0.4; stroke.Parent = panel

local resizeHandle = Instance.new("TextButton"); resizeHandle.Name = "ResizeHandle"; resizeHandle.Size = UDim2.new(0, 18, 0, 18); resizeHandle.Position = UDim2.new(1, -16, 1, -16); resizeHandle.BackgroundColor3 = THEME.surface; resizeHandle.Text = "↘"; resizeHandle.TextColor3 = THEME.red_hi; resizeHandle.Font = Enum.Font.GothamBold; resizeHandle.TextSize = 12; resizeHandle.BorderSizePixel = 0; resizeHandle.AutoButtonColor = false; resizeHandle.Visible = false; resizeHandle.ZIndex = 20; resizeHandle.Parent = panel; Instance.new("UICorner", resizeHandle).CornerRadius = UDim.new(0, 5)
local rhStroke = Instance.new("UIStroke"); rhStroke.Color = THEME.red; rhStroke.Thickness = 1; rhStroke.Parent = resizeHandle

local draggingPanel, resizingPanel = false, false
local dragStart, startPos, startSize
local lastEdgeClick, EDGE_MARGIN = 0, 12
local function isNearEdge(pos)
    local ap, asz = panel.AbsolutePosition, panel.AbsoluteSize
    return math.abs(pos.X - ap.X) <= EDGE_MARGIN or math.abs((ap.X + asz.X) - pos.X) <= EDGE_MARGIN or math.abs(pos.Y - ap.Y) <= EDGE_MARGIN or math.abs((ap.Y + asz.Y) - pos.Y) <= EDGE_MARGIN
end
local function layoutPanel()
    local w, h = panel.AbsoluteSize.X, panel.AbsoluteSize.Y
    local rowY = math.clamp(math.floor(h * 0.21), 8, 22); local btnH = math.clamp(h - rowY - 22, 20, 36)
    local sideW, tpW = 24, math.clamp(math.floor(w * 0.18), 38, 64)
    local toggleW = math.max(52, w - (8 + sideW + 4 + sideW + 4 + tpW + 16))
    local leftBtn, toggleBtn, rightBtn, tpBtn, nameLabel = panel:FindFirstChild("LeftBtn"), panel:FindFirstChild("ToggleBtn"), panel:FindFirstChild("RightBtn"), panel:FindFirstChild("TpBtn"), panel:FindFirstChild("NameLabel")
    if leftBtn then leftBtn.Size = UDim2.new(0, sideW, 0, btnH); leftBtn.Position = UDim2.new(0, 8, 0, rowY) end
    if toggleBtn then toggleBtn.Size = UDim2.new(0, toggleW, 0, btnH); toggleBtn.Position = UDim2.new(0, 36, 0, rowY) end
    if rightBtn then rightBtn.Size = UDim2.new(0, sideW, 0, btnH); rightBtn.Position = UDim2.new(0, 36 + toggleW + 4, 0, rowY) end
    if tpBtn then tpBtn.Size = UDim2.new(0, tpW, 0, btnH); tpBtn.Position = UDim2.new(0, 36 + toggleW + 4 + sideW + 4, 0, rowY) end
    if nameLabel then nameLabel.Position = UDim2.new(0, 8, 1, -18); nameLabel.Size = UDim2.new(1, -28, 0, 14) end
end

resizeHandle.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then resizingPanel = true; draggingPanel = false; dragStart = input.Position; startSize = panel.AbsoluteSize end end)
panel.InputBegan:Connect(function(input)
    if resizingPanel then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if isNearEdge(input.Position) then
            local t = nowClock(); if t - lastEdgeClick <= 0.35 then resizeHandle.Visible = not resizeHandle.Visible; stroke.Color = resizeHandle.Visible and THEME.red_hi or THEME.red; lastEdgeClick = 0; return end
            lastEdgeClick = t
        end
        draggingPanel = true; dragStart = input.Position; startPos = panel.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if resizingPanel and dragStart and startSize then
        local d = input.Position - dragStart
        panel.Size = UDim2.new(0, math.clamp(startSize.X + d.X, 210, 440), 0, math.clamp(startSize.Y + d.Y, 54, 120)); layoutPanel()
    elseif draggingPanel and dragStart and startPos then
        local d = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingPanel = false; resizingPanel = false end end)

local targets, targetIndex = {}, 1
local function refreshTargets() targets = {}; for _, p in ipairs(Players:GetPlayers()) do if p ~= plr then table.insert(targets, p) end end; if #targets == 0 then targetIndex = 0 elseif targetIndex > #targets then targetIndex = 1 end end
refreshTargets()
local function currentTarget() return #targets > 0 and targets[targetIndex] or nil end
local function formatTarget(t) if not t then return "OFF" end local text = (t.DisplayName ~= "" and t.DisplayName ~= t.Name) and (t.DisplayName .. " (@" .. t.Name .. ")") or t.Name; return #text > 16 and (string.sub(text, 1, 14) .. "…") or text end

local spectating, toggleBtn = false, nil
local function setCamera(subject) if cam and subject then pcall(function() cam.CameraSubject = subject end) end end
local function stopSpectate() spectating = false; local own = plr.Character and plr.Character:FindFirstChild("Humanoid"); if own then setCamera(own) end end
local function stopSpectateAndReset() stopSpectate(); if toggleBtn then toggleBtn.Text = "OFF"; toggleBtn.BackgroundColor3 = THEME.surface; toggleBtn.TextSize = 12 end end
local function startSpectate()
    local t = currentTarget(); local hum = t and t.Character and t.Character:FindFirstChild("Humanoid")
    if not t or not hum or hum.Health <= 0 then return false end
    spectating = true; setCamera(hum); if toggleBtn then toggleBtn.Text = formatTarget(t); toggleBtn.BackgroundColor3 = THEME.red; toggleBtn.TextSize = 10 end
    return true
end

local closeBtn = Instance.new("TextButton"); closeBtn.Name = "CloseBtn"; closeBtn.Size = UDim2.new(0, 18, 0, 18); closeBtn.Position = UDim2.new(1, -22, 0, 4); closeBtn.BackgroundColor3 = THEME.red; closeBtn.Text = "×"; closeBtn.TextColor3 = THEME.white; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 14; closeBtn.BorderSizePixel = 0; closeBtn.ZIndex = 10; closeBtn.Parent = panel; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
local leftBtn = Instance.new("TextButton"); leftBtn.Name = "LeftBtn"; leftBtn.Size = UDim2.new(0, 24, 0, 24); leftBtn.Position = UDim2.new(0, 8, 0, 12); leftBtn.BackgroundColor3 = THEME.surface; leftBtn.Text = "◀"; leftBtn.TextColor3 = THEME.text; leftBtn.Font = Enum.Font.GothamBold; leftBtn.TextSize = 12; leftBtn.BorderSizePixel = 0; leftBtn.Parent = panel; Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
toggleBtn = Instance.new("TextButton"); toggleBtn.Name = "ToggleBtn"; toggleBtn.Size = UDim2.new(0, 88, 0, 24); toggleBtn.Position = UDim2.new(0, 36, 0, 12); toggleBtn.BackgroundColor3 = THEME.surface; toggleBtn.Text = "OFF"; toggleBtn.TextColor3 = THEME.text; toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 12; toggleBtn.TextTruncate = Enum.TextTruncate.AtEnd; toggleBtn.BorderSizePixel = 0; toggleBtn.Parent = panel; Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)
local rightBtn = Instance.new("TextButton"); rightBtn.Name = "RightBtn"; rightBtn.Size = UDim2.new(0, 24, 0, 24); rightBtn.Position = UDim2.new(0, 128, 0, 12); rightBtn.BackgroundColor3 = THEME.surface; rightBtn.Text = "▶"; rightBtn.TextColor3 = THEME.text; rightBtn.Font = Enum.Font.GothamBold; rightBtn.TextSize = 12; rightBtn.BorderSizePixel = 0; rightBtn.Parent = panel; Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
local tpBtn = Instance.new("TextButton"); tpBtn.Name = "TpBtn"; tpBtn.Size = UDim2.new(0, 44, 0, 24); tpBtn.Position = UDim2.new(0, 156, 0, 12); tpBtn.BackgroundColor3 = THEME.red; tpBtn.Text = "ТП"; tpBtn.TextColor3 = THEME.white; tpBtn.Font = Enum.Font.GothamBold; tpBtn.TextSize = 12; tpBtn.BorderSizePixel = 0; tpBtn.Parent = panel; Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)
local nameLabel = Instance.new("TextLabel"); nameLabel.Name = "NameLabel"; nameLabel.Size = UDim2.new(1, -28, 0, 14); nameLabel.Position = UDim2.new(0, 8, 0, 38); nameLabel.BackgroundTransparency = 1; nameLabel.Text = "—"; nameLabel.TextColor3 = THEME.muted; nameLabel.TextXAlignment = Enum.TextXAlignment.Left; nameLabel.Font = Enum.Font.Gotham; nameLabel.TextSize = 10; nameLabel.TextTruncate = Enum.TextTruncate.AtEnd; nameLabel.Parent = panel

local function updateName()
    local t = currentTarget()
    nameLabel.Text = t and (t.DisplayName .. " (@" .. t.Name .. ") · " .. targetIndex .. "/" .. #targets .. " · " .. #Players:GetPlayers() .. " игр.") or "нет целей"
end
updateName(); layoutPanel()

local function switchTarget(delta)
    if #targets == 0 then return end
    targetIndex = targetIndex + delta; if targetIndex < 1 then targetIndex = #targets elseif targetIndex > #targets then targetIndex = 1 end
    updateName()
    if spectating then
        local t = currentTarget(); local hum = t and t.Character and t.Character:FindFirstChild("Humanoid")
        if hum and hum.Health > 0 then setCamera(hum); if toggleBtn then toggleBtn.Text = formatTarget(t); toggleBtn.BackgroundColor3 = THEME.red; toggleBtn.TextSize = 10 end end
    end
end

local openSecretPanel
local leftHoldToken, leftHolding, leftDragged = 0, false, false
leftBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        leftHolding = true; leftDragged = false; leftHoldToken = leftHoldToken + 1; local tok = leftHoldToken
        task.delay(3.0, function() if leftHolding and tok == leftHoldToken and not leftDragged and openSecretPanel then leftDragged = true; openSecretPanel() end end)
    end
end)
leftBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if not leftDragged then switchTarget(-1) end; leftHolding = false; leftHoldToken = leftHoldToken + 1
    end
end)
rightBtn.MouseButton1Click:Connect(function() switchTarget(1) end)
toggleBtn.MouseButton1Click:Connect(function() if spectating then stopSpectateAndReset() elseif not startSpectate() then toggleBtn.Text = "OFF"; toggleBtn.BackgroundColor3 = THEME.surface; toggleBtn.TextSize = 12 end end)
tpBtn.MouseButton1Click:Connect(function()
    local t = currentTarget(); local char = plr.Character; local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    local head = t and t.Character and (t.Character:FindFirstChild("Head") or t.Character:FindFirstChild("HumanoidRootPart"))
    if myRoot and head then
        myRoot.CFrame = CFrame.new(head.Position + Vector3.new(0, 15, 0)); myRoot.AssemblyLinearVelocity = Vector3.zero
        if (os.time() - sessionStart) >= 300 and t then
            local st = playerStats[t.UserId] or { name = t.Name, specSec = 0, tpCount = 0 }
            st.tpCount = st.tpCount + 1; st.name = t.Name; playerStats[t.UserId] = st
        end
    end
end)

-- ═══════════ CONFIRM CLOSE ═══════════
local confirmFrame = Instance.new("Frame"); confirmFrame.Size = UDim2.new(0, 240, 0, 110); confirmFrame.Position = UDim2.new(0.5, -120, 0.5, -55); confirmFrame.BackgroundColor3 = THEME.bg; confirmFrame.BorderSizePixel = 0; confirmFrame.Visible = false; confirmFrame.ZIndex = 100; confirmFrame.Parent = gui; Instance.new("UICorner", confirmFrame).CornerRadius = UDim.new(0, 12)
local cfStroke = Instance.new("UIStroke"); cfStroke.Color = THEME.red; cfStroke.Thickness = 1.5; cfStroke.Parent = confirmFrame
local cfText = Instance.new("TextLabel"); cfText.Size = UDim2.new(1, -20, 0, 40); cfText.Position = UDim2.new(0, 10, 0, 14); cfText.BackgroundTransparency = 1; cfText.Text = "Точно убрать панель?"; cfText.TextColor3 = THEME.text; cfText.Font = Enum.Font.GothamBold; cfText.TextSize = 13; cfText.TextWrapped = true; cfText.ZIndex = 101; cfText.Parent = confirmFrame
local cfYes = Instance.new("TextButton"); cfYes.Size = UDim2.new(0, 100, 0, 32); cfYes.Position = UDim2.new(0, 12, 0, 64); cfYes.BackgroundColor3 = THEME.red; cfYes.Text = "ДА"; cfYes.TextColor3 = THEME.white; cfYes.Font = Enum.Font.GothamBold; cfYes.TextSize = 12; cfYes.BorderSizePixel = 0; cfYes.ZIndex = 101; cfYes.Parent = confirmFrame; Instance.new("UICorner", cfYes).CornerRadius = UDim.new(0, 8)
local cfNo = Instance.new("TextButton"); cfNo.Size = UDim2.new(0, 100, 0, 32); cfNo.Position = UDim2.new(1, -112, 0, 64); cfNo.BackgroundColor3 = THEME.surface; cfNo.Text = "НЕТ"; cfNo.TextColor3 = THEME.text; cfNo.Font = Enum.Font.GothamBold; cfNo.TextSize = 12; cfNo.BorderSizePixel = 0; cfNo.ZIndex = 101; cfNo.Parent = confirmFrame; Instance.new("UICorner", cfNo).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() confirmFrame.Visible = true end)
cfYes.MouseButton1Click:Connect(function() recordServer(false); gui:Destroy() end)
cfNo.MouseButton1Click:Connect(function() confirmFrame.Visible = false end)

-- ═══════════ DASH GUI ═══════════
local oldDash = CoreGui:FindFirstChild("DashButtonGui")
if not oldDash and plr:FindFirstChild("PlayerGui") then oldDash = plr.PlayerGui:FindFirstChild("DashButtonGui") end
if oldDash then oldDash:Destroy() end

local dashGui = Instance.new("ScreenGui"); dashGui.Name = "DashButtonGui"; dashGui.ResetOnSpawn = false; dashGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; dashGui.DisplayOrder = 150
local okp2 = pcall(function() dashGui.Parent = CoreGui end); if not okp2 then dashGui.Parent = plr:WaitForChild("PlayerGui") end

local dashBtn = Instance.new("TextButton"); dashBtn.Name = "DashButton"; dashBtn.Size = UDim2.new(0, dashSettings.buttonSize, 0, dashSettings.buttonSize); dashBtn.Position = UDim2.new(1, -dashSettings.buttonSize - 20, 1, -dashSettings.buttonSize - 20); dashBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36); dashBtn.BackgroundTransparency = 0.25; dashBtn.Text = "⚡"; dashBtn.TextColor3 = THEME.energy; dashBtn.TextScaled = true; dashBtn.BorderSizePixel = 0; dashBtn.AutoButtonColor = false; dashBtn.Active = true; dashBtn.ZIndex = 152; dashBtn.Parent = dashGui; Instance.new("UICorner", dashBtn).CornerRadius = UDim.new(1, 0)
local dashStroke = Instance.new("UIStroke"); dashStroke.Color = THEME.red_hi; dashStroke.Thickness = 2; dashStroke.Transparency = 0.15; dashStroke.Parent = dashBtn
local dashTextScale = Instance.new("UIScale"); dashTextScale.Scale = 0.56; dashTextScale.Parent = dashBtn

-- forward-declarations (PATCH A + C): dashShadow и settingsFrame — upvalue для drag / makeRow / reset / loadConfig
local dashShadow
local openFactorySettings, performDash, syncModeVisuals, settingsFrame

local quickGearBtn = Instance.new("TextButton"); quickGearBtn.Name = "QuickSettingsBtn"; quickGearBtn.Size = UDim2.new(0, 32, 0, 32); quickGearBtn.Position = UDim2.new(1, -dashSettings.buttonSize - 58, 1, -dashSettings.buttonSize + 4); quickGearBtn.BackgroundColor3 = THEME.surface; quickGearBtn.BackgroundTransparency = 0.15; quickGearBtn.Text = "⚙"; quickGearBtn.TextColor3 = THEME.ceramic; quickGearBtn.Font = Enum.Font.GothamBold; quickGearBtn.TextSize = 15; quickGearBtn.BorderSizePixel = 0; quickGearBtn.ZIndex = 153; quickGearBtn.Parent = dashGui; Instance.new("UICorner", quickGearBtn).CornerRadius = UDim.new(1, 0)
quickGearBtn.MouseButton1Click:Connect(function() if openFactorySettings then openFactorySettings() end end)

local floatingModeBtn = Instance.new("TextButton"); floatingModeBtn.Name = "FloatingModeBtn"; floatingModeBtn.Size = UDim2.new(0, 88, 0, 34); floatingModeBtn.Position = UDim2.new(1, -116, 1, -dashSettings.buttonSize - 64); floatingModeBtn.BackgroundColor3 = THEME.surface; floatingModeBtn.TextColor3 = THEME.ceramic; floatingModeBtn.Font = Enum.Font.GothamBold; floatingModeBtn.TextSize = 11; floatingModeBtn.BorderSizePixel = 0; floatingModeBtn.AutoButtonColor = false; floatingModeBtn.Visible = false; floatingModeBtn.ZIndex = 165; floatingModeBtn.Parent = dashGui; Instance.new("UICorner", floatingModeBtn).CornerRadius = UDim.new(0, 10)

local fmDrag, fmStart, fmPos, fmMoved = false, nil, nil, false
floatingModeBtn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then fmDrag = true; fmMoved = false; fmStart = input.Position; fmPos = floatingModeBtn.Position end end)
UserInputService.InputChanged:Connect(function(input)
    if fmDrag and fmStart and fmPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - fmStart; if d.Magnitude > 8 then fmMoved = true end
        floatingModeBtn.Position = UDim2.new(fmPos.X.Scale, fmPos.X.Offset + d.X, fmPos.Y.Scale, fmPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if fmDrag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        if not fmMoved then dashSettings.lookDash = not dashSettings.lookDash; saveAutoDash(); if syncModeVisuals then syncModeVisuals() end end
        fmDrag = false
    end
end)

-- ═══════════ CAMERA SNAP ═══════════
local snapToken = 0
local function snapCameraToDirection(root, horizDir, lookLift)
    if not dashSettings.cameraSnap or spectating or not root then return end
    local camera = workspace.CurrentCamera
    if not camera or camera.CameraType == Enum.CameraType.Scriptable then return end

    snapToken = snapToken + 1
    local tok = snapToken
    local aimDir = Vector3.new(horizDir.X, math.clamp(lookLift * 0.45, -0.18, 0.35), horizDir.Z)
    if aimDir.Magnitude < 0.05 then return end
    aimDir = aimDir.Unit

    local elapsed = 0
    local bindName = "PoleznayaDashCamera_" .. tostring(tok)
    RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 1, function(dt)
        local currentCamera = workspace.CurrentCamera
        if tok ~= snapToken or spectating or not currentCamera or not root.Parent then
            RunService:UnbindFromRenderStep(bindName)
            return
        end
        elapsed = elapsed + dt
        local currentCF = currentCamera.CFrame
        local targetCF = CFrame.lookAt(currentCF.Position, currentCF.Position + aimDir)
        local alpha = 1 - math.exp(-dt * 13)
        currentCamera.CFrame = currentCF:Lerp(targetCF, alpha)
        if elapsed >= 0.24 then RunService:UnbindFromRenderStep(bindName) end
    end)
end

-- ═══════════ DASH EFFECTS ═══════════
local activeNonWindEffects = {}
local function trackNonWindEffect(instance)
    for i = #activeNonWindEffects, 1, -1 do
        if not activeNonWindEffects[i] or not activeNonWindEffects[i].Parent then
            table.remove(activeNonWindEffects, i)
        end
    end
    table.insert(activeNonWindEffects, instance)
end
local function clearNonWindEffects()
    for i = #activeNonWindEffects, 1, -1 do
        local instance = activeNonWindEffects[i]
        if instance and instance.Parent then instance:Destroy() end
        activeNonWindEffects[i] = nil
    end
end

local function playDashAnim(char, hum, duration)
    if not char or not hum or hum.Health <= 0 then return end
    -- Процедурная локальная анимация: отдельные наборы Motor6D для R6 и R15.
    -- Не зависит от чужих AnimationId и не требует загрузки ассетов.
    local motors = {}
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("Motor6D") and obj.Part0 and obj.Part1 then
            local n = string.gsub(obj.Name, "%s+", "")
            local isR6 = hum.RigType == Enum.HumanoidRigType.R6
            local wanted = isR6 and ({RightShoulder=true, LeftShoulder=true, RightHip=true, LeftHip=true, Neck=true})
                or ({RightShoulder=true, LeftShoulder=true, RightHip=true, LeftHip=true, RightElbow=true, LeftElbow=true, RightKnee=true, LeftKnee=true, Waist=true, Neck=true})
            if wanted[n] then table.insert(motors, {motor=obj, base=obj.Transform, name=n}) end
        end
    end
    if #motors == 0 then return end
    local key = "PoleznayaDashPose_" .. tostring(nowClock())
    local elapsed = 0
    RunService:BindToRenderStep(key, Enum.RenderPriority.Character.Value + 1, function(dt)
        if not char.Parent or hum.Health <= 0 then
            RunService:UnbindFromRenderStep(key)
            for _, item in ipairs(motors) do if item.motor.Parent then item.motor.Transform = item.base end end
            return
        end
        elapsed = elapsed + dt
        local fade = math.clamp(1 - elapsed / math.max(duration, 0.12), 0, 1)
        local pulse = math.sin(math.min(elapsed / 0.12, 1) * math.pi) * 0.35 + 0.65
        for _, item in ipairs(motors) do
            if item.motor.Parent then
                local a = CFrame.new()
                local n = item.name
                if n == "RightShoulder" then a = CFrame.Angles(math.rad(-68*pulse), 0, math.rad(18*pulse))
                elseif n == "LeftShoulder" then a = CFrame.Angles(math.rad(-68*pulse), 0, math.rad(-18*pulse))
                elseif n == "RightHip" then a = CFrame.Angles(math.rad(34*pulse), 0, math.rad(4*pulse))
                elseif n == "LeftHip" then a = CFrame.Angles(math.rad(-28*pulse), 0, math.rad(-4*pulse))
                elseif n == "RightElbow" then a = CFrame.Angles(math.rad(-35*pulse), 0, 0)
                elseif n == "LeftElbow" then a = CFrame.Angles(math.rad(-35*pulse), 0, 0)
                elseif n == "RightKnee" then a = CFrame.Angles(math.rad(22*pulse), 0, 0)
                elseif n == "LeftKnee" then a = CFrame.Angles(math.rad(-16*pulse), 0, 0)
                elseif n == "Waist" then a = CFrame.Angles(math.rad(-18*pulse), 0, 0)
                elseif n == "Neck" then a = CFrame.Angles(math.rad(8*pulse), 0, 0) end
                item.motor.Transform = item.base:Lerp(item.base * a, fade)
            end
        end
        if elapsed >= duration then
            RunService:UnbindFromRenderStep(key)
            for _, item in ipairs(motors) do if item.motor.Parent then item.motor.Transform = item.base end end
        end
    end)
end

local function spawnEnergySparks()
    if not dashSettings.visualEffectsEnabled then return end
    local center = dashBtn.AbsolutePosition + dashBtn.AbsoluteSize * 0.5
    local count = dashSettings.unlimitedPower and 18 or 10
    for i = 1, count do
        local spark = Instance.new("Frame"); local sz = math.random(4, 9)
        spark.Size = UDim2.new(0, sz, 0, sz); spark.Position = UDim2.new(0, center.X - sz * 0.5, 0, center.Y - sz * 0.5)
        spark.BackgroundColor3 = (i % 2 == 0) and THEME.energy or THEME.red_hi; spark.BorderSizePixel = 0; spark.ZIndex = 160; spark.Parent = dashGui; trackNonWindEffect(spark); Instance.new("UICorner", spark).CornerRadius = UDim.new(1, 0)
        local angle = (math.pi * 2 / count) * i + (math.random(-25, 25) * 0.01)
        local dist = math.random(28, dashSettings.unlimitedPower and 74 or 56)
        local tw = TweenService:Create(spark, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, center.X + math.cos(angle) * dist - sz * 0.5, 0, center.Y + math.sin(angle) * dist - sz * 0.5), BackgroundTransparency = 1, Size = UDim2.new(0, 2, 0, 2) })
        tw:Play(); tw.Completed:Connect(function() if spark and spark.Parent then spark:Destroy() end end)
    end
end

local function spawnBetaEcho(root)
    if not dashSettings.visualEffectsEnabled then return end
    local ghost = Instance.new("Part"); ghost.Name = "KartoshkaEcho"
    ghost.Anchored = true; ghost.CanCollide = false; ghost.CanQuery = false; ghost.CanTouch = false
    ghost.Size = Vector3.new(2, 3, 1); ghost.CFrame = root.CFrame; ghost.Material = Enum.Material.Neon; ghost.Color = THEME.red_hi; ghost.Transparency = 0.55; ghost.Parent = workspace; trackNonWindEffect(ghost)
    local tw = TweenService:Create(ghost, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Size = Vector3.new(2.6, 3.6, 1.4) })
    tw:Play(); tw.Completed:Connect(function() if ghost and ghost.Parent then ghost:Destroy() end end)
end

-- ═══════════ DASH TRIGGER ═══════════
local pressing, pressToken, pressStartPos, isDragging, longPressFired = false, 0, nil, false, false

dashBtn.MouseButton1Down:Connect(function()
    if isDragging then return end
    if performDash then performDash() end
end)

dashBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        pressing = true; pressToken = pressToken + 1; local myToken = pressToken
        pressStartPos = input.Position; isDragging = false; longPressFired = false
        task.delay(4.0, function()
            if pressing and myToken == pressToken and not isDragging and not longPressFired and openFactorySettings then
                longPressFired = true; openFactorySettings()
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if pressing and pressStartPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - pressStartPos
        if d.Magnitude > 14 then isDragging = true end
        if isDragging and not dashSettings.locked then
            dashBtn.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset + d.X, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset + d.Y)
            quickGearBtn.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 38, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset + dashSettings.buttonSize - 28)
            if dashShadow and dashShadow.Parent then
                dashShadow.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 12, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset - 12)
            end
            pressStartPos = input.Position
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if pressing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        pressing = false; pressToken = pressToken + 1; pressStartPos = nil; isDragging = false
    end
end)

-- ═══════════ 3D WIND / DEBRIS / LOCAL RAGDOLL ═══════════
local activeWindEffects = {}
local function clearActiveWindEffects()
    for i = #activeWindEffects, 1, -1 do
        local instance = activeWindEffects[i]
        if instance and instance.Parent then instance:Destroy() end
        activeWindEffects[i] = nil
    end
end
local function spawn3DWind(root, direction, stage, fallMode)
    if not dashSettings.windEnabled or not root or not root.Parent then return end
    stage = math.clamp(stage or 1, 1, 10)
    local folder = Instance.new("Folder")
    folder.Name = fallMode and "PoleznayaFallWind3D" or "PoleznayaDashWind3D"
    folder.Parent = workspace
    local forward = (direction and direction.Magnitude > 0.01) and direction.Unit or root.CFrame.LookVector
    local right = forward:Cross(Vector3.yAxis)
    if right.Magnitude < 0.01 then right = root.CFrame.RightVector else right = right.Unit end
    local up = right:Cross(forward).Unit
    local count = math.clamp(5 + stage * 2, 7, 25)
    local bits = {}
    for i=1,count do
        local part = Instance.new("Part")
        part.Name = "WindRibbon3D"
        part.Anchored = true; part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
        part.Material = Enum.Material.Neon
        part.Color = (i % 4 == 0) and THEME.energy or Color3.fromRGB(205, 232, 255)
        part.Transparency = 0.18 + math.random() * 0.32
        local length = math.random(12, 28) / 10 * (0.7 + stage * 0.07)
        part.Size = Vector3.new(0.035 + stage*0.002, 0.035 + stage*0.002, length)
        part.Parent = folder
        bits[#bits+1] = {part=part, angle=(i/count)*math.pi*2, radius=1.1+math.random()*1.5, height=(math.random()-0.5)*3.2, speed=(fallMode and 2.2 or 3.2)+stage*0.18, length=length}
    end
    local elapsed, life = 0, fallMode and 0.95 or (0.48 + stage*0.035)
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        if not root.Parent or not folder.Parent then conn:Disconnect(); folder:Destroy(); return end
        elapsed = elapsed + dt
        local alpha = math.clamp(elapsed/life, 0, 1)
        local center = root.Position
        for _, b in ipairs(bits) do
            local angle = b.angle + elapsed*b.speed
            local radius = b.radius + alpha*0.65
            local radial = right*math.cos(angle)*radius + up*(math.sin(angle)*0.45 + b.height)
            local pos = center + radial - forward*(1.4 + alpha*4)
            local tangent = (forward*1.6 + right*(-math.sin(angle)) + up*math.cos(angle)*0.25).Unit
            b.part.CFrame = CFrame.lookAt(pos, pos+tangent)
            b.part.Transparency = math.clamp(0.18 + alpha*0.82, 0, 1)
        end
        if elapsed >= life then conn:Disconnect(); folder:Destroy() end
    end)
    table.insert(activeWindEffects, folder)
end

-- ═══════════ ANIME DASH BURST (4 user styles, local rendering) ═══════════
-- Каждый клиент выбирает стиль по UserId: выглядит случайно, но все пользователи
-- скрипта получают одинаковый стиль для одного и того же игрока.
local ANIME_STYLES = {
    {Color3.fromRGB(178, 70, 255), Color3.fromRGB(255, 75, 190), Color3.fromRGB(255, 110, 150)}, -- violet/pink
    {Color3.fromRGB(105, 70, 255), Color3.fromRGB(190, 90, 255), Color3.fromRGB(255, 235, 255)}, -- electric purple
    {Color3.fromRGB(255, 55, 105), Color3.fromRGB(255, 125, 80), Color3.fromRGB(255, 215, 150)}, -- crimson
    {Color3.fromRGB(255, 70, 190), Color3.fromRGB(130, 95, 255), Color3.fromRGB(255, 245, 255)}, -- magenta
}
local function animeStyleFor(userId)
    local n = math.abs(tonumber(userId) or 1)
    local index = ((n * 1103515245 + 12345) % 2147483647) % #ANIME_STYLES + 1
    return ANIME_STYLES[index]
end

local function spawnAnimeDashBurst(char, root, userId, strength)
    if not dashSettings.visualEffectsEnabled or not char or not char.Parent or not root or not root.Parent then return end
    local palette = animeStyleFor(userId)
    local folder = Instance.new("Folder")
    folder.Name = "PoleznayaAnimeDashBurst3D"
    folder.Parent = workspace
    trackNonWindEffect(folder)

    local velocity = root.AssemblyLinearVelocity
    local flat = Vector3.new(velocity.X, 0, velocity.Z)
    local forward = flat.Magnitude > 5 and flat.Unit or root.CFrame.LookVector
    local right = forward:Cross(Vector3.yAxis)
    if right.Magnitude < 0.01 then right = root.CFrame.RightVector else right = right.Unit end
    local origin = root.Position - forward * 1.15 + Vector3.new(0, -1.05, 0)
    local powerScale = math.clamp((tonumber(strength) or flat.Magnitude) / 90, 0.55, 1.65)

    -- Короткое облако дыма позади ног: реальные объекты в мире, растворяются за 0.5 с.
    for i = 1, 7 do
        local puff = Instance.new("Part")
        puff.Name = "DashSmokePuff"
        puff.Shape = Enum.PartType.Ball
        puff.Material = Enum.Material.SmoothPlastic
        puff.Color = (i % 3 == 0) and Color3.fromRGB(205, 190, 220) or Color3.fromRGB(125, 116, 145)
        puff.Transparency = 0.28 + math.random() * 0.18
        puff.Anchored = true
        puff.CanCollide = false; puff.CanTouch = false; puff.CanQuery = false
        puff.CastShadow = false
        local size = (0.42 + math.random() * 0.48) * powerScale
        puff.Size = Vector3.new(size, size, size)
        local side = (math.random() - 0.5) * 1.5
        local lift = math.random() * 0.85
        local start = origin + right * side + Vector3.new(0, lift, 0) - forward * (math.random() * 0.65)
        puff.CFrame = CFrame.new(start)
        puff.Parent = folder
        local finish = start - forward * (1.1 + powerScale) + Vector3.new(0, 0.55 + math.random() * 0.55, 0)
        TweenService:Create(puff, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = finish,
            Size = puff.Size * (1.9 + powerScale * 0.25),
            Transparency = 1,
        }):Play()
    end

    -- Четыре варианта аниме-энергии: цвет и форма зависят от игрока.
    local streakCount = 5 + math.floor(powerScale * 3)
    for i = 1, streakCount do
        local streak = Instance.new("Part")
        streak.Name = "AnimeDashEnergyStreak"
        streak.Material = Enum.Material.Neon
        streak.Color = palette[((i - 1) % #palette) + 1]
        streak.Transparency = 0.08
        streak.Anchored = true
        streak.CanCollide = false; streak.CanTouch = false; streak.CanQuery = false
        streak.CastShadow = false
        local length = (1.3 + math.random() * 2.4) * powerScale
        streak.Size = Vector3.new(0.045 + math.random() * 0.045, 0.045 + math.random() * 0.055, length)
        local side = (math.random() - 0.5) * 1.35
        local height = -1.05 + math.random() * 1.05
        local start = root.Position + right * side + Vector3.new(0, height, 0) - forward * (0.45 + math.random() * 0.5)
        local finish = start - forward * (2.2 + powerScale * 2.2) + right * (side * 0.45) + Vector3.new(0, (math.random() - 0.5) * 0.5, 0)
        streak.CFrame = CFrame.lookAt(start, start - forward) * CFrame.Angles(0, 0, (math.random() - 0.5) * 0.7)
        streak.Parent = folder
        TweenService:Create(streak, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = finish,
            Size = Vector3.new(0.01, 0.01, length * 0.7),
            Transparency = 1,
        }):Play()
    end

    -- Короткий энергетический обод у земли подчёркивает резкий старт.
    local ring = Instance.new("Part")
    ring.Name = "AnimeDashShockRing"
    ring.Shape = Enum.PartType.Cylinder
    ring.Material = Enum.Material.Neon
    ring.Color = palette[1]
    ring.Transparency = 0.2
    ring.Anchored = true
    ring.CanCollide = false; ring.CanTouch = false; ring.CanQuery = false
    ring.CastShadow = false
    ring.Size = Vector3.new(0.055, 1.4 * powerScale, 1.4 * powerScale)
    ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.45, 0)) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder
    TweenService:Create(ring, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = Vector3.new(0.025, 5.2 * powerScale, 5.2 * powerScale), Transparency = 1,
    }):Play()

    task.delay(0.56, function()
        if folder and folder.Parent then folder:Destroy() end
    end)
end

-- На каждом клиенте наблюдаем за всеми аватарами. Если другой игрок тоже запустил
-- этот скрипт, его рывок распознаётся по резкому скачку скорости и эффект рисуется локально.
-- Это не RemoteEvent и не серверная репликация: каждый клиент рисует эффект у себя.
local observedDashSpeed, observedDashAt = {}, {}
local observerAccumulator = 0
Players.PlayerRemoving:Connect(function(player)
    observedDashSpeed[player] = nil
    observedDashAt[player] = nil
end)
RunService.Heartbeat:Connect(function(dt)
    observerAccumulator = observerAccumulator + dt
    if observerAccumulator < 0.06 then return end
    observerAccumulator = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= plr then
            local otherChar = other.Character
            local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
            local otherHum = otherChar and otherChar:FindFirstChildOfClass("Humanoid")
            if otherRoot and otherHum and otherHum.Health > 0 then
                local v = otherRoot.AssemblyLinearVelocity
                local speed = Vector3.new(v.X, 0, v.Z).Magnitude
                local previous = observedDashSpeed[other] or 0
                local now = nowClock()
                local last = observedDashAt[other] or -10
                if (speed >= 48 or (speed >= 30 and speed - previous >= 18)) and now - last > 0.48 then
                    observedDashAt[other] = now
                    spawnAnimeDashBurst(otherChar, otherRoot, other.UserId, speed)
                end
                observedDashSpeed[other] = speed
            else
                observedDashSpeed[other] = 0
            end
        end
    end
end)

-- Пять лёгких локальных декоративных моделей мусора. Они не сталкиваются с игроками.
local function spawnWindDebris(root, direction, stage)
    if not dashSettings.visualEffectsEnabled or not root or not root.Parent or stage < 5 or math.random() > (0.12 + stage*0.025) then return end
    local defs = {
        {name="PaperScrap", shape=Enum.PartType.Block, size=Vector3.new(0.55,0.04,0.38), color=Color3.fromRGB(225,220,202), mat=Enum.Material.SmoothPlastic},
        {name="CrushedCan", shape=Enum.PartType.Cylinder, size=Vector3.new(0.22,0.48,0.22), color=Color3.fromRGB(190,205,214), mat=Enum.Material.Metal},
        {name="DryLeaf", shape=Enum.PartType.Ball, size=Vector3.new(0.28,0.07,0.42), color=Color3.fromRGB(125,154,75), mat=Enum.Material.Grass},
        {name="CardboardPiece", shape=Enum.PartType.Block, size=Vector3.new(0.48,0.12,0.36), color=Color3.fromRGB(155,112,72), mat=Enum.Material.WoodPlanks},
        {name="SmallPebble", shape=Enum.PartType.Ball, size=Vector3.new(0.22,0.18,0.2), color=Color3.fromRGB(115,119,124), mat=Enum.Material.Slate},
    }
    local forward = direction.Unit
    local right = forward:Cross(Vector3.yAxis)
    if right.Magnitude < 0.01 then right = root.CFrame.RightVector else right = right.Unit end
    local amount = math.random(1, math.clamp(math.floor(stage/2), 1, 4))
    for i=1,amount do
        local def = defs[math.random(1,#defs)]
        local model = Instance.new("Model"); model.Name = "WindDebris_" .. def.name
        local part = Instance.new("Part")
        part.Name = def.name; part.Shape = def.shape; part.Size = def.size
        part.Color = def.color; part.Material = def.mat; part.Anchored = true
        part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
        part.Parent = model; model.PrimaryPart = part; model.Parent = workspace
        trackNonWindEffect(model)
        local startPos = root.Position - forward*2 + right*math.random(-3,3) + Vector3.new(0,math.random(0,3),0)
        part.CFrame = CFrame.new(startPos) * CFrame.Angles(math.random(),math.random(),math.random())
        local velocity = forward*(18+stage*2) + right*math.random(-8,8) + Vector3.new(0,math.random(5,13),0)
        local spin = Vector3.new(math.random(-8,8),math.random(-8,8),math.random(-8,8))
        local age, life = 0, math.random(65,105)/100
        local conn
        conn = RunService.Heartbeat:Connect(function(dt)
            if not model.Parent then conn:Disconnect(); return end
            age = age + dt
            local pos = part.Position + velocity*dt + Vector3.new(0,-18*dt*dt,0)
            velocity = velocity + Vector3.new(0,-18*dt,0)
            part.CFrame = CFrame.new(pos) * CFrame.Angles(spin.X*age,spin.Y*age,spin.Z*age)
            part.Transparency = math.clamp((age/life)*0.8,0,0.8)
            if age >= life then conn:Disconnect(); model:Destroy() end
        end)
    end
end

local ragdollBusy = false
local function applyLocalRagdoll(char, root, hum, direction, stage)
    if ragdollBusy or not char or not root or not hum or hum.Health <= 0 then return end
    ragdollBusy = true
    spawn3DWind(root, direction, stage, true) -- отдельный ветер именно для падения
    local oldAutoRotate, oldPlatformStand, oldRequiresNeck = hum.AutoRotate, hum.PlatformStand, hum.RequiresNeck
    local motors, made, collisionStates = {}, {}, {}
    hum.RequiresNeck = false
    for _, bodyPart in ipairs(char:GetChildren()) do
        if bodyPart:IsA("BasePart") and bodyPart.Name ~= "HumanoidRootPart" then
            collisionStates[#collisionStates+1] = {part=bodyPart, canCollide=bodyPart.CanCollide}
            bodyPart.CanCollide = true
        end
    end
    for _, motor in ipairs(char:GetDescendants()) do
        if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 and motor.Name ~= "Root" and motor.Name ~= "RootJoint" then
            local a0 = Instance.new("Attachment"); a0.CFrame = motor.C0; a0.Name = "LocalRagdollA0"; a0.Parent = motor.Part0
            local a1 = Instance.new("Attachment"); a1.CFrame = motor.C1; a1.Name = "LocalRagdollA1"; a1.Parent = motor.Part1
            local socket = Instance.new("BallSocketConstraint")
            socket.Name = "LocalRagdollSocket"; socket.Attachment0 = a0; socket.Attachment1 = a1
            socket.LimitsEnabled = true; socket.UpperAngle = 48
            socket.TwistLimitsEnabled = true; socket.TwistLowerAngle = -35; socket.TwistUpperAngle = 35
            socket.Parent = motor.Parent
            motors[#motors+1] = {motor=motor, wasEnabled=motor.Enabled}
            made[#made+1] = socket; made[#made+1] = a0; made[#made+1] = a1
            motor.Enabled = false
        end
    end
    hum.AutoRotate = false; hum.PlatformStand = true
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
    if direction and direction.Magnitude > 0.01 then
        root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + direction.Unit*math.clamp(stage*1.4,8,22) + Vector3.new(0,math.clamp(stage*0.45,3,9),0)
    end
    task.delay(1.05 + stage*0.035, function()
        for _, obj in ipairs(made) do if obj and obj.Parent then obj:Destroy() end end
        for _, item in ipairs(motors) do if item.motor and item.motor.Parent then item.motor.Enabled = item.wasEnabled end end
        for _, item in ipairs(collisionStates) do
            if item.part and item.part.Parent then item.part.CanCollide = item.canCollide end
        end
        if hum and hum.Parent and hum.Health > 0 then
            hum.RequiresNeck = oldRequiresNeck
            hum.PlatformStand = oldPlatformStand; hum.AutoRotate = oldAutoRotate
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
        ragdollBusy = false
    end)
end

-- ═══════════ PERFORM DASH ═══════════
local lastDash, activeDashes = -10, 0
performDash = function()
    if not dashSettings.enabled then return end
    if not dashSettings.noCooldown and activeDashes > 0 then return end
    local t = nowClock(); if not dashSettings.noCooldown and (t - lastDash < dashSettings.cooldown) then return end
    local char = plr.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end

    activeDashes = activeDashes + 1; lastDash = t
    local horizDir, lookLift
    if dashSettings.lookDash and cam then
        local lv = cam.CFrame.LookVector; local flat = Vector3.new(lv.X, 0, lv.Z)
        horizDir = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0, 0, -1); lookLift = math.clamp(lv.Y, -0.25, 0.55)
    else
        local md = hum.MoveDirection; local fm = Vector3.new(md.X, 0, md.Z)
        if fm.Magnitude > 0.15 then horizDir, lookLift = fm.Unit, 0
        else
            local v = root.AssemblyLinearVelocity; local fv = Vector3.new(v.X, 0, v.Z)
            if fv.Magnitude > 4 then
                horizDir, lookLift = fv.Unit, 0
            else
                -- нет ввода и скорости: рывок «вперёд» = куда смотрит камера (горизонталь)
                local c = workspace.CurrentCamera
                local lv = c and c.CFrame.LookVector or root.CFrame.LookVector
                local flat = Vector3.new(lv.X, 0, lv.Z)
                horizDir, lookLift = (flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0, 0, -1)), 0
            end
        end
    end

    snapCameraToDirection(root, horizDir, lookLift)

    -- Плавный поворот корпуса в сторону фактического направления рывка.
    local previousAutoRotate = hum.AutoRotate
    hum.AutoRotate = false
    local dashAttachment = Instance.new("Attachment")
    dashAttachment.Name = "PoleznayaDashTurnAttachment"
    dashAttachment.Parent = root
    local dashAlign = Instance.new("AlignOrientation")
    dashAlign.Name = "PoleznayaDashTurn"
    dashAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
    dashAlign.Attachment0 = dashAttachment
    dashAlign.RigidityEnabled = false
    dashAlign.Responsiveness = 24
    dashAlign.MaxTorque = 100000000
    dashAlign.CFrame = CFrame.lookAt(Vector3.zero, horizDir)
    dashAlign.Parent = root

    local cruiseSpeed, power = math.max(hum.WalkSpeed, 16), dashSettings.power
    local totalDur = dashSettings.windupTime + dashSettings.spoolTime + dashSettings.thrustTime + dashSettings.brakeTime
    playDashAnim(char, hum, totalDur)
    local windStage = math.clamp(math.floor((power - 20) / 16) + 1, 1, 10)
    spawn3DWind(root, horizDir, windStage, false)
    spawnAnimeDashBurst(char, root, plr.UserId, power)
    spawnWindDebris(root, horizDir, windStage)
    if dashSettings.betaEcho then spawnBetaEcho(root) end
    dashBtn.BackgroundColor3 = THEME.red; dashStroke.Color = THEME.energy; spawnEnergySparks()

    local liftApplied, elapsed, conn = false, 0, nil
    local shakeKey = "PoleznayaDashShake_" .. tostring(nowClock()) .. "_" .. tostring(activeDashes)
    local function finishDash()
        if conn then conn:Disconnect(); conn = nil end
        RunService:UnbindFromRenderStep(shakeKey)
        if dashAlign then dashAlign:Destroy(); dashAlign = nil end
        if dashAttachment then dashAttachment:Destroy(); dashAttachment = nil end
        if hum and hum.Parent then hum.AutoRotate = previousAutoRotate end
        -- Небольшой риск потери равновесия: вероятность растёт с силой рывка.
        local fallChance = math.clamp(0.035 + (power / 180) * 0.095, 0.035, 0.13)
        if root and root.Parent and hum and hum.Health > 0 and not ragdollBusy and math.random() < fallChance then
            task.defer(function() applyLocalRagdoll(char, root, hum, horizDir, windStage) end)
        end
        activeDashes = math.max(0, activeDashes - 1)
        if activeDashes == 0 and dashBtn.Parent then
            dashBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
            dashStroke.Color = THEME.red_hi
        end
    end

    -- Небольшая вибрация камеры только во время ускорения.
    RunService:BindToRenderStep(shakeKey, Enum.RenderPriority.Camera.Value + 2, function()
        local camera = workspace.CurrentCamera
        if not camera or elapsed >= totalDur or not root.Parent then
            RunService:UnbindFromRenderStep(shakeKey)
            return
        end
        local intensity = math.clamp((power / 180) * (1 - elapsed / totalDur), 0.015, 0.075)
        local t = elapsed * 42
        local offset = Vector3.new(math.sin(t * 1.7) * intensity, math.cos(t * 2.3) * intensity * 0.65, 0)
        camera.CFrame = camera.CFrame * CFrame.new(offset) * CFrame.Angles(math.sin(t) * intensity * 0.16, 0, math.cos(t * 0.8) * intensity * 0.12)
    end)

    conn = RunService.Heartbeat:Connect(function(dt)
        if not root or not root.Parent or not hum or hum.Health <= 0 then finishDash(); return end
        elapsed = elapsed + dt
        local t1, t2, t3, t4 = dashSettings.windupTime, dashSettings.windupTime + dashSettings.spoolTime, dashSettings.windupTime + dashSettings.spoolTime + dashSettings.thrustTime, totalDur
        local targetSpeed
        if elapsed < t1 then targetSpeed = -math.min(power * 0.3, 28)
        elseif elapsed < t2 then local p = (elapsed - t1) / math.max(dashSettings.spoolTime, 0.001); targetSpeed = power * (p * p)
        elseif elapsed < t3 then local p = (elapsed - t2) / math.max(dashSettings.thrustTime, 0.001); targetSpeed = power * (1 - 0.1 * p)
        elseif elapsed < t4 then local p = (elapsed - t3) / math.max(dashSettings.brakeTime, 0.001); local eo = 1 - (1 - p) * (1 - p); local pe = power * 0.9; targetSpeed = pe + (cruiseSpeed - pe) * eo
        else finishDash(); return end

        local curVel = root.AssemblyLinearVelocity; local desired = horizDir * targetSpeed; local blend = math.clamp(dt * 18, 0, 1); local nextY = curVel.Y
        if elapsed >= t1 and elapsed < t3 and not liftApplied and lookLift > 0.05 then liftApplied = true; nextY = math.max(nextY, math.clamp(power * 0.32 * lookLift, 10, 68)) end
        root.AssemblyLinearVelocity = Vector3.new(curVel.X + (desired.X - curVel.X) * blend, nextY, curVel.Z + (desired.Z - curVel.Z) * blend)
    end)
end
-- Постоянный локальный 3D-ветер: виден вокруг персонажа при любой активности,
-- включая стояние на месте. Это реальные Parts в Workspace, не экранный оверлей.
local AMBIENT_WIND_COUNT = 18
local ambientWindFolder, ambientWindParts, ambientWindCharacter = nil, {}, nil
local ambientWindClock, ambientDebrisClock = 0, 0
local function clearAmbientWind()
    if ambientWindFolder then ambientWindFolder:Destroy() end
    ambientWindFolder, ambientWindCharacter, ambientWindParts = nil, nil, {}
end
local function ensureAmbientWind(char)
    if ambientWindCharacter == char and ambientWindFolder and ambientWindFolder.Parent then return end
    clearAmbientWind()
    ambientWindCharacter = char
    ambientWindFolder = Instance.new("Folder")
    ambientWindFolder.Name = "PoleznayaAmbientWind3D"
    ambientWindFolder.Parent = workspace
    for i = 1, AMBIENT_WIND_COUNT do
        local part = Instance.new("Part")
        part.Name = "AmbientWindRibbon3D"
        part.Anchored = true
        part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = (i % 5 == 0) and THEME.energy or Color3.fromRGB(205, 232, 255)
        part.Transparency = 1
        part.Size = Vector3.new(0.035, 0.035, 1.5)
        part.Parent = ambientWindFolder
        ambientWindParts[i] = part
    end
end

local statAcc, lastPeriodicSave = 0, os.time()
RunService.Heartbeat:Connect(function(dt)
    local now = os.time(); local elapsedSession = now - sessionStart

    if spectating then
        local t = currentTarget(); local hum = t and t.Character and t.Character:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then stopSpectateAndReset()
        elseif elapsedSession >= 300 and t then
            statAcc = statAcc + dt
            if statAcc >= 1 then statAcc = statAcc - 1; local st = playerStats[t.UserId] or { name = t.Name, specSec = 0, tpCount = 0 }; st.specSec = st.specSec + 1; st.name = t.Name; playerStats[t.UserId] = st end
        end
    end

    if not twentyMinHintSent and elapsedSession >= 1200 then twentyMinHintSent = true; recordServer(false); showToast("20 мин: JobId в кеш на 1 час") end
    if elapsedSession >= autoSaveTargetSec then autoSaveTargetSec = elapsedSession + math.random(20 * 60, 40 * 60); recordServer(true) end
    if now - lastPeriodicSave >= 60 then lastPeriodicSave = now; recordServer(false) end

    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not root.Parent or not hum or hum.Health <= 0 then
        windTierLabel.Visible = false
        clearAmbientWind()
        return
    end

    if not dashSettings.windEnabled then
        windTierLabel.Visible = false
        clearAmbientWind()
        clearActiveWindEffects()
        return
    end

    ensureAmbientWind(char)
    local velocity = root.AssemblyLinearVelocity
    local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
    local speed = horizontalVelocity.Magnitude
    local tier = math.clamp(math.floor(speed / 12) + 1, 1, 10)
    local moveDir = speed > 1.25 and horizontalVelocity.Unit or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
    if moveDir.Magnitude < 0.05 then moveDir = Vector3.new(0, 0, -1) end
    local right = moveDir:Cross(Vector3.yAxis)
    if right.Magnitude < 0.01 then right = root.CFrame.RightVector else right = right.Unit end

    -- Ветер слабый даже в покое; с ростом скорости становится плотнее и быстрее.
    local intensity = math.clamp(0.12 + speed / 115, 0.12, 1)
    local activeCount = math.clamp(4 + tier * 1.4, 4, AMBIENT_WIND_COUNT)
    ambientWindClock = ambientWindClock + dt * (0.65 + tier * 0.32)
    windTierLabel.Visible = speed > 2
    windTierLabel.Text = "ВЕТЕР · УРОВЕНЬ " .. tier .. "/10"

    for i, part in ipairs(ambientWindParts) do
        if i <= activeCount then
            local phase = (ambientWindClock * (0.32 + tier * 0.045) + i / AMBIENT_WIND_COUNT) % 1
            local angle = (i * 2.399963) + ambientWindClock * (0.45 + tier * 0.035)
            local radius = 1.15 + phase * (0.45 + tier * 0.045)
            local height = math.sin(angle * 1.35 + phase * 5) * (0.55 + tier * 0.035) + ((i % 4) - 1.5) * 0.48
            local around = right * (math.cos(angle) * radius)
            local vertical = Vector3.yAxis * height
            local trailBack = moveDir * (0.35 + phase * (1.8 + tier * 0.32))
            local pos = root.Position + around + vertical - trailBack
            local tangent = (moveDir * 1.5 + right * (-math.sin(angle) * 0.8) + Vector3.yAxis * (math.cos(angle) * 0.35)).Unit
            local length = (1.2 + phase * 2.2) * (0.65 + intensity * 0.7)
            part.Size = Vector3.new(0.025 + intensity * 0.025, 0.025 + intensity * 0.025, length)
            part.CFrame = CFrame.lookAt(pos, pos + tangent)
            part.Transparency = math.clamp(0.84 - intensity * 0.42 + phase * 0.12, 0.22, 0.92)
        else
            part.Transparency = 1
        end
    end

    -- На высокой скорости ветер иногда подхватывает один из пяти декоративных предметов.
    ambientDebrisClock = ambientDebrisClock + dt
    if speed >= 38 and ambientDebrisClock >= 1.35 then
        ambientDebrisClock = 0
        spawnWindDebris(root, moveDir, tier)
    elseif speed < 38 then
        ambientDebrisClock = math.min(ambientDebrisClock, 1.2)
    end
end)

plr.CharacterAdded:Connect(function()
    clearAmbientWind()
end)

task.spawn(function() while gui.Parent do task.wait(1); refreshTargets(); updateName() end end)

-- ═══════════ SECRET PANEL ═══════════
local secretFrame
openSecretPanel = function()
    if secretFrame and secretFrame.Parent then secretFrame:Destroy(); secretFrame = nil; return end
    saveServerHistory()
    secretFrame = Instance.new("Frame"); secretFrame.Size = UDim2.new(0, 340, 0, 390); secretFrame.Position = UDim2.new(0.5, -170, 0.5, -195); secretFrame.BackgroundColor3 = THEME.bg; secretFrame.BorderSizePixel = 0; secretFrame.Active = true; secretFrame.ZIndex = 240; secretFrame.Parent = gui; Instance.new("UICorner", secretFrame).CornerRadius = UDim.new(0, 14)
    local ss = Instance.new("UIStroke"); ss.Color = THEME.energy; ss.Thickness = 1.5; ss.Parent = secretFrame
    local hdr = Instance.new("TextLabel"); hdr.Size = UDim2.new(1, -44, 0, 34); hdr.Position = UDim2.new(0, 12, 0, 4); hdr.BackgroundTransparency = 1; hdr.Text = "СЕКРЕТНАЯ ПАНЕЛЬ · КЕШ 1Ч (МАКС 100)"; hdr.TextColor3 = THEME.energy; hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 11; hdr.ZIndex = 241; hdr.Parent = secretFrame
    local x = Instance.new("TextButton"); x.Size = UDim2.new(0, 26, 0, 26); x.Position = UDim2.new(1, -34, 0, 8); x.BackgroundColor3 = THEME.red; x.Text = "×"; x.TextColor3 = THEME.white; x.Font = Enum.Font.GothamBold; x.TextSize = 15; x.BorderSizePixel = 0; x.ZIndex = 242; x.Parent = secretFrame; Instance.new("UICorner", x).CornerRadius = UDim.new(0, 7); x.MouseButton1Click:Connect(function() secretFrame:Destroy(); secretFrame = nil end)

    local sliderBg = Instance.new("Frame"); sliderBg.Size = UDim2.new(1, -24, 0, 28); sliderBg.Position = UDim2.new(0, 12, 0, 44); sliderBg.BackgroundColor3 = THEME.surface; sliderBg.BorderSizePixel = 0; sliderBg.ZIndex = 241; sliderBg.Parent = secretFrame; Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(0, 8)
    local sLbl = Instance.new("TextLabel"); sLbl.Size = UDim2.new(0.45, 0, 1, 0); sLbl.Position = UDim2.new(0, 8, 0, 0); sLbl.BackgroundTransparency = 1; sLbl.Text = "Ширина панели"; sLbl.TextColor3 = THEME.text; sLbl.TextXAlignment = Enum.TextXAlignment.Left; sLbl.Font = Enum.Font.Gotham; sLbl.TextSize = 11; sLbl.ZIndex = 242; sLbl.Parent = sliderBg
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(0.48, 0, 0, 6); bar.Position = UDim2.new(0.48, 0, 0.5, -3); bar.BackgroundColor3 = THEME.bg; bar.BorderSizePixel = 0; bar.ZIndex = 242; bar.Parent = sliderBg; Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("TextButton"); knob.Size = UDim2.new(0, 16, 0, 16); knob.Position = UDim2.new(0.15, -8, 0.5, -8); knob.BackgroundColor3 = THEME.red_hi; knob.Text = ""; knob.BorderSizePixel = 0; knob.ZIndex = 243; knob.Parent = bar; Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local sDrag = false
    knob.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sDrag = true end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sDrag = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if sDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local alpha = math.clamp((i.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            knob.Position = UDim2.new(alpha, -8, 0.5, -8)
            panel.Size = UDim2.new(0, math.floor(210 + alpha * 230), 0, 56); layoutPanel()
        end
    end)

    local box = Instance.new("TextBox"); box.Size = UDim2.new(1, -104, 0, 30); box.Position = UDim2.new(0, 12, 0, 80); box.BackgroundColor3 = THEME.surface; box.TextColor3 = THEME.ceramic; box.PlaceholderText = "Вставь JobId..."; box.Text = tostring(game.JobId or ""); box.Font = Enum.Font.Code; box.TextSize = 11; box.ClearTextOnFocus = false; box.ZIndex = 241; box.Parent = secretFrame; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    local goBtn = Instance.new("TextButton"); goBtn.Size = UDim2.new(0, 74, 0, 30); goBtn.Position = UDim2.new(1, -86, 0, 80); goBtn.BackgroundColor3 = THEME.red; goBtn.Text = "ТП"; goBtn.TextColor3 = THEME.white; goBtn.Font = Enum.Font.GothamBold; goBtn.TextSize = 11; goBtn.BorderSizePixel = 0; goBtn.ZIndex = 241; goBtn.Parent = secretFrame; Instance.new("UICorner", goBtn).CornerRadius = UDim.new(0, 8)
    goBtn.MouseButton1Click:Connect(function()
        local jid = string.gsub(box.Text or "", "%s+", ""); if jid == "" then return end
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jid, plr) end)
    end)

    local list = Instance.new("ScrollingFrame"); list.Size = UDim2.new(1, -24, 1, -130); list.Position = UDim2.new(0, 12, 0, 118); list.BackgroundColor3 = THEME.surface; list.BorderSizePixel = 0; list.ScrollBarThickness = 4; list.ZIndex = 241; list.Parent = secretFrame; Instance.new("UICorner", list).CornerRadius = UDim.new(0, 10)
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 4); layout.Parent = list

    local function addLine(txt, col, onClick)
        local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -8, 0, 28); b.BackgroundColor3 = THEME.bg; b.Text = txt; b.TextColor3 = col; b.TextXAlignment = Enum.TextXAlignment.Left; b.Font = Enum.Font.Code; b.TextSize = 10; b.BorderSizePixel = 0; b.ZIndex = 242; b.Parent = list; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        if onClick then b.MouseButton1Click:Connect(onClick) end
    end
    local rowCount = 0

    local pList = {}
    for _, st in pairs(playerStats) do table.insert(pList, st) end
    table.sort(pList, function(a, b) return (a.specSec + a.tpCount * 20) > (b.specSec + b.tpCount * 20) end)
    addLine("── Топ игроков (учёт с 5-й мин) ──", THEME.energy); rowCount = rowCount + 1
    if #pList == 0 then addLine("Пока пусто (нужно ≥5 мин)", THEME.muted); rowCount = rowCount + 1
    else for i = 1, math.min(#pList, 5) do local st = pList[i]; addLine(string.format("%d. %s · %ds · ТП:%d", i, st.name, st.specSec, st.tpCount), THEME.ceramic); rowCount = rowCount + 1 end end

    addLine("── Серверы (TTL 1ч) ──", THEME.red_hi); rowCount = rowCount + 1
    local sList = {}
    for _, e in pairs(serverHistory) do table.insert(sList, e) end
    table.sort(sList, function(a, b) return (a.durationSec or 0) > (b.durationSec or 0) end)
    for i = 1, math.min(#sList, 12) do
        local e = sList[i]; rowCount = rowCount + 1
        addLine(string.format("%s · %dм · ~%d игр.", string.sub(e.jobId, 1, 12), math.floor((e.durationSec or 0)/60), e.lastCount or 0), THEME.text, function()
            box.Text = e.jobId
            pcall(function() TeleportService:TeleportToPlaceInstance(e.placeId or game.PlaceId, e.jobId, plr) end)
        end)
    end
    list.CanvasSize = UDim2.new(0, 0, 0, rowCount * 32 + 8)
end

-- ═══════════ CONFIG SLOTS + 3-STEP WARNINGS ═══════════
local function saveConfigSlot(slot)
    local copy = {
        power = dashSettings.power, cooldown = dashSettings.cooldown, buttonSize = dashSettings.buttonSize,
        enabled = dashSettings.enabled, locked = dashSettings.locked, lookDash = dashSettings.lookDash,
        cameraSnap = dashSettings.cameraSnap, betaEcho = dashSettings.betaEcho, noCooldown = dashSettings.noCooldown,
        unlimitedPower = dashSettings.unlimitedPower, modeDetached = dashSettings.modeDetached,
        visualEffectsEnabled = dashSettings.visualEffectsEnabled, windEnabled = dashSettings.windEnabled,
    }
    memConfigs[slot] = copy
    if hasFS() then pcall(function() writefile("poleznaya_cfg_" .. tostring(slot) .. ".json", HttpService:JSONEncode(copy)) end) end
    showToast("Конфиг #" .. slot .. " сохранён")
end
local function loadConfigSlot(slot)
    local data = memConfigs[slot]
    if not data and hasFS() then
        local ok, raw = pcall(readfile, "poleznaya_cfg_" .. tostring(slot) .. ".json")
        if ok and type(raw) == "string" then
            local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if okD and type(dec) == "table" then data = dec end
        end
    end
    if not data then showToast("Конфиг #" .. slot .. " пуст"); return end
    for k, v in pairs(data) do dashSettings[k] = v end
    dashBtn.Size = UDim2.new(0, dashSettings.buttonSize, 0, dashSettings.buttonSize)
    quickGearBtn.Position = UDim2.new(1, -dashSettings.buttonSize - 58, 1, -dashSettings.buttonSize + 4)
    if dashShadow and dashShadow.Parent then
        dashShadow.Size = UDim2.new(0, dashSettings.buttonSize + 24, 0, dashSettings.buttonSize + 24)
        dashShadow.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 12, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset - 12)
    end
    if syncModeVisuals then syncModeVisuals() end
    -- переоткрыть панель настроек если открыта, чтобы UI подтянул новые значения
    if settingsFrame and settingsFrame.Parent then
        settingsFrame:Destroy(); settingsFrame = nil
        if openFactorySettings then openFactorySettings() end
    end
    showToast("Конфиг #" .. slot .. " загружен")
end

local warnModal
local function showThreeWarnings(titleText, warnings, onConfirmed, onCancel)
    if warnModal and warnModal.Parent then warnModal:Destroy() end
    local step = 1
    warnModal = Instance.new("Frame"); warnModal.Size = UDim2.new(0, 310, 0, 190); warnModal.Position = UDim2.new(0.5, -155, 0.5, -95)
    warnModal.BackgroundColor3 = THEME.bg; warnModal.BorderSizePixel = 0; warnModal.ZIndex = 260; warnModal.Parent = dashGui; Instance.new("UICorner", warnModal).CornerRadius = UDim.new(0, 14)
    local ws = Instance.new("UIStroke"); ws.Color = THEME.warn; ws.Thickness = 2; ws.Parent = warnModal
    local wTitle = Instance.new("TextLabel"); wTitle.Size = UDim2.new(1, -24, 0, 32); wTitle.Position = UDim2.new(0, 12, 0, 10); wTitle.BackgroundTransparency = 1; wTitle.TextColor3 = THEME.warn; wTitle.Font = Enum.Font.GothamBold; wTitle.TextSize = 13; wTitle.ZIndex = 261; wTitle.Parent = warnModal
    local wBody = Instance.new("TextLabel"); wBody.Size = UDim2.new(1, -24, 0, 76); wBody.Position = UDim2.new(0, 12, 0, 46); wBody.BackgroundTransparency = 1; wBody.TextColor3 = THEME.text; wBody.Font = Enum.Font.Gotham; wBody.TextSize = 12; wBody.TextWrapped = true; wBody.ZIndex = 261; wBody.Parent = warnModal
    local function renderStep() wTitle.Text = titleText .. " (" .. step .. "/3)"; wBody.Text = warnings[step] end
    renderStep()
    local okBtn = Instance.new("TextButton"); okBtn.Size = UDim2.new(0.5, -18, 0, 38); okBtn.Position = UDim2.new(0, 12, 1, -50); okBtn.BackgroundColor3 = THEME.red; okBtn.Text = "ПОНЯЛ"; okBtn.TextColor3 = THEME.white; okBtn.Font = Enum.Font.GothamBold; okBtn.TextSize = 12; okBtn.BorderSizePixel = 0; okBtn.ZIndex = 261; okBtn.Parent = warnModal; Instance.new("UICorner", okBtn).CornerRadius = UDim.new(0, 9)
    local noBtn = Instance.new("TextButton"); noBtn.Size = UDim2.new(0.5, -18, 0, 38); noBtn.Position = UDim2.new(0.5, 6, 1, -50); noBtn.BackgroundColor3 = THEME.surface; noBtn.Text = "ОТМЕНА"; noBtn.TextColor3 = THEME.text; noBtn.Font = Enum.Font.GothamBold; noBtn.TextSize = 12; noBtn.BorderSizePixel = 0; noBtn.ZIndex = 261; noBtn.Parent = warnModal; Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 9)
    okBtn.MouseButton1Click:Connect(function() if step < 3 then step = step + 1; renderStep() else warnModal:Destroy(); warnModal = nil; if onConfirmed then onConfirmed() end end end)
    noBtn.MouseButton1Click:Connect(function() warnModal:Destroy(); warnModal = nil; if onCancel then onCancel() end end)
end

-- ═══════════ SETTINGS ═══════════
-- settingsFrame forward-declared в Part 1 (PATCH C) — нужен в loadConfigSlot для reopen
openFactorySettings = function()
    if settingsFrame and settingsFrame.Parent then settingsFrame:Destroy(); settingsFrame = nil; return end

    settingsFrame = Instance.new("Frame"); settingsFrame.Size = UDim2.new(0, 310, 0, 520); settingsFrame.Position = UDim2.new(0.5, -155, 0.5, -260)
    settingsFrame.BackgroundColor3 = THEME.bg; settingsFrame.BorderSizePixel = 0; settingsFrame.Active = true; settingsFrame.ZIndex = 200; settingsFrame.Parent = dashGui; Instance.new("UICorner", settingsFrame).CornerRadius = UDim.new(0, 14)
    local fstroke = Instance.new("UIStroke"); fstroke.Color = THEME.red; fstroke.Thickness = 1.5; fstroke.Parent = settingsFrame

    local hdr = Instance.new("Frame"); hdr.Size = UDim2.new(1, 0, 0, 42); hdr.BackgroundColor3 = THEME.surface; hdr.BorderSizePixel = 0; hdr.ZIndex = 201; hdr.Parent = settingsFrame; Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 14)
    local title = Instance.new("TextLabel"); title.Size = UDim2.new(1, -54, 1, 0); title.Position = UDim2.new(0, 14, 0, 0); title.BackgroundTransparency = 1; title.Text = "РЫВКИ · НАСТРОЙКИ"; title.TextColor3 = THEME.ceramic; title.TextXAlignment = Enum.TextXAlignment.Left; title.Font = Enum.Font.GothamBold; title.TextSize = 12; title.ZIndex = 202; title.Parent = hdr
    local xBtn = Instance.new("TextButton"); xBtn.Size = UDim2.new(0, 26, 0, 26); xBtn.Position = UDim2.new(1, -34, 0.5, -13); xBtn.BackgroundColor3 = THEME.red; xBtn.Text = "×"; xBtn.TextColor3 = THEME.white; xBtn.Font = Enum.Font.GothamBold; xBtn.TextSize = 15; xBtn.BorderSizePixel = 0; xBtn.ZIndex = 202; xBtn.Parent = hdr; Instance.new("UICorner", xBtn).CornerRadius = UDim.new(0, 7)
    xBtn.MouseButton1Click:Connect(function() settingsFrame:Destroy(); settingsFrame = nil end)

    local mDrag, mStart, mPos = false, nil, nil
    hdr.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then mDrag = true; mStart = input.Position; mPos = settingsFrame.Position end end)
    UserInputService.InputChanged:Connect(function(input) if mDrag and mStart and mPos and settingsFrame and settingsFrame.Parent and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then local d = input.Position - mStart; settingsFrame.Position = UDim2.new(mPos.X.Scale, mPos.X.Offset + d.X, mPos.Y.Scale, mPos.Y.Offset + d.Y) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then mDrag = false end end)

    local scroll = Instance.new("ScrollingFrame"); scroll.Size = UDim2.new(1, -12, 1, -104); scroll.Position = UDim2.new(0, 6, 0, 48); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 4; scroll.CanvasSize = UDim2.new(0, 0, 0, 660); scroll.ZIndex = 201; scroll.Parent = settingsFrame

    for slot = 1, 3 do
        local sBtn = Instance.new("TextButton"); sBtn.Size = UDim2.new(0, 84, 0, 28); sBtn.Position = UDim2.new(0, 6 + (slot - 1) * 92, 0, 4); sBtn.BackgroundColor3 = THEME.surface; sBtn.Text = "Сохр " .. slot; sBtn.TextColor3 = THEME.energy; sBtn.Font = Enum.Font.GothamBold; sBtn.TextSize = 10; sBtn.BorderSizePixel = 0; sBtn.ZIndex = 202; sBtn.Parent = scroll; Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 7)
        sBtn.MouseButton1Click:Connect(function() saveConfigSlot(slot) end)
        local lBtn = Instance.new("TextButton"); lBtn.Size = UDim2.new(0, 84, 0, 28); lBtn.Position = UDim2.new(0, 6 + (slot - 1) * 92, 0, 36); lBtn.BackgroundColor3 = THEME.surface; lBtn.Text = "Загр " .. slot; lBtn.TextColor3 = THEME.ceramic; lBtn.Font = Enum.Font.GothamBold; lBtn.TextSize = 10; lBtn.BorderSizePixel = 0; lBtn.ZIndex = 202; lBtn.Parent = scroll; Instance.new("UICorner", lBtn).CornerRadius = UDim.new(0, 7)
        lBtn.MouseButton1Click:Connect(function() loadConfigSlot(slot) end)
    end

    local valueSyncers = {}
    local function makeRow(y, label, getter, setter, step, minV, maxV, fmt)
        local card = Instance.new("Frame"); card.Size = UDim2.new(1, -12, 0, 38); card.Position = UDim2.new(0, 6, 0, y); card.BackgroundColor3 = THEME.surface; card.BorderSizePixel = 0; card.ZIndex = 202; card.Parent = scroll; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
        local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -138, 1, 0); lbl.Position = UDim2.new(0, 10, 0, 0); lbl.BackgroundTransparency = 1; lbl.Text = label; lbl.TextColor3 = THEME.text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.ZIndex = 203; lbl.Parent = card
        local val = Instance.new("TextLabel"); val.Size = UDim2.new(0, 56, 1, 0); val.Position = UDim2.new(1, -126, 0, 0); val.BackgroundTransparency = 1; val.Text = fmt and fmt(getter()) or tostring(getter()); val.TextColor3 = THEME.energy; val.Font = Enum.Font.GothamBold; val.TextSize = 12; val.ZIndex = 203; val.Parent = card
        local m = Instance.new("TextButton"); m.Size = UDim2.new(0, 28, 0, 28); m.Position = UDim2.new(1, -66, 0.5, -14); m.BackgroundColor3 = THEME.bg; m.Text = "−"; m.TextColor3 = THEME.white; m.Font = Enum.Font.GothamBold; m.TextSize = 14; m.BorderSizePixel = 0; m.ZIndex = 203; m.Parent = card; Instance.new("UICorner", m).CornerRadius = UDim.new(0, 7)
        local p = Instance.new("TextButton"); p.Size = UDim2.new(0, 28, 0, 28); p.Position = UDim2.new(1, -34, 0.5, -14); p.BackgroundColor3 = THEME.bg; p.Text = "+"; p.TextColor3 = THEME.white; p.Font = Enum.Font.GothamBold; p.TextSize = 14; p.BorderSizePixel = 0; p.ZIndex = 203; p.Parent = card; Instance.new("UICorner", p).CornerRadius = UDim.new(0, 7)
        local function resolveMax()
            if type(maxV) == "function" then return maxV() end
            return maxV
        end
        local function apply(d)
            local v = math.floor(math.clamp(getter() + d, minV, resolveMax()) * 100 + 0.5) / 100
            setter(v); val.Text = fmt and fmt(v) or tostring(v); saveAutoDash()
        end
        m.MouseButton1Click:Connect(function() apply(-step) end); p.MouseButton1Click:Connect(function() apply(step) end)
        table.insert(valueSyncers, function() val.Text = fmt and fmt(getter()) or tostring(getter()) end)
    end

    makeRow(74, "Сила рывка", function() return dashSettings.power end, function(v) dashSettings.power = v end, 15, 20, function() return dashSettings.unlimitedPower and 9999 or 200 end)
    makeRow(122, "Кулдаун", function() return dashSettings.cooldown end, function(v) dashSettings.cooldown = v end, 0.1, 0.1, 5, function(v) return string.format("%.1f", v) end)
    makeRow(170, "Размер кнопки", function() return dashSettings.buttonSize end, function(v)
        dashSettings.buttonSize = v; dashBtn.Size = UDim2.new(0, v, 0, v); quickGearBtn.Position = UDim2.new(1, -v - 58, 1, -v + 4)
        if dashShadow and dashShadow.Parent then
            dashShadow.Size = UDim2.new(0, v + 24, 0, v + 24)
            dashShadow.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 12, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset - 12)
        end
    end, 4, 36, 120)

    local toggleSyncers = {}
    local function mkTgl(y, lbl, get, set)
        local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -12, 0, 32); b.Position = UDim2.new(0, 6, 0, y); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.ZIndex = 202; b.Parent = scroll; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
        local function paint() local on = get(); b.BackgroundColor3 = on and THEME.red or THEME.surface; b.TextColor3 = THEME.white; b.Text = lbl .. ": " .. (on and "ON" or "OFF") end
        paint(); b.MouseButton1Click:Connect(function() set(not get()); paint(); saveAutoDash() end)
        table.insert(toggleSyncers, paint)
    end

    mkTgl(218, "Dash", function() return dashSettings.enabled end, function(v) dashSettings.enabled = v end)
    mkTgl(256, "Lock position", function() return dashSettings.locked end, function(v) dashSettings.locked = v end)
    mkTgl(294, "По взгляду", function() return dashSettings.lookDash end, function(v) dashSettings.lookDash = v end)
    mkTgl(332, "Камера за рывком", function() return dashSettings.cameraSnap end, function(v) dashSettings.cameraSnap = v end)
    mkTgl(370, "Отдельная кнопка режима", function() return dashSettings.modeDetached end, function(v) dashSettings.modeDetached = v; if syncModeVisuals then syncModeVisuals() end end)
    mkTgl(410, "Все эффекты (кроме ветра)", function() return dashSettings.visualEffectsEnabled end, function(v)
        dashSettings.visualEffectsEnabled = v
        if not v then clearNonWindEffects() end
    end)
    mkTgl(448, "3D-ветер", function() return dashSettings.windEnabled end, function(v)
        dashSettings.windEnabled = v
        if not v then
            windTierLabel.Visible = false
            clearAmbientWind()
            clearActiveWindEffects()
        end
    end)

    local betaBtn = Instance.new("TextButton"); betaBtn.Size = UDim2.new(1, -12, 0, 32); betaBtn.Position = UDim2.new(0, 6, 0, 488); betaBtn.Font = Enum.Font.GothamBold; betaBtn.TextSize = 12; betaBtn.BorderSizePixel = 0; betaBtn.AutoButtonColor = false; betaBtn.ZIndex = 202; betaBtn.Parent = scroll; Instance.new("UICorner", betaBtn).CornerRadius = UDim.new(0, 9)
    local function paintBeta() local on = dashSettings.betaEcho; betaBtn.BackgroundColor3 = on and THEME.energy or THEME.surface; betaBtn.TextColor3 = on and THEME.bg or THEME.energy; betaBtn.Text = "(бета) Эхо-шаг: " .. (on and "ON" or "OFF") end
    paintBeta(); betaBtn.MouseButton1Click:Connect(function() dashSettings.betaEcho = not dashSettings.betaEcho; paintBeta(); saveAutoDash() end)

    local ncCard = Instance.new("Frame"); ncCard.Size = UDim2.new(1, -12, 0, 40); ncCard.Position = UDim2.new(0, 6, 0, 528); ncCard.BackgroundColor3 = THEME.surface; ncCard.BorderSizePixel = 0; ncCard.ZIndex = 202; ncCard.Parent = scroll; Instance.new("UICorner", ncCard).CornerRadius = UDim.new(0, 10)
    local ncLbl = Instance.new("TextLabel"); ncLbl.Size = UDim2.new(1, -80, 1, 0); ncLbl.Position = UDim2.new(0, 12, 0, 0); ncLbl.BackgroundTransparency = 1; ncLbl.Text = "Без перезарядки"; ncLbl.TextColor3 = THEME.ceramic; ncLbl.TextXAlignment = Enum.TextXAlignment.Left; ncLbl.Font = Enum.Font.GothamBold; ncLbl.TextSize = 12; ncLbl.ZIndex = 203; ncLbl.Parent = ncCard
    local track = Instance.new("TextButton"); track.Size = UDim2.new(0, 52, 0, 26); track.Position = UDim2.new(1, -64, 0.5, -13); track.BorderSizePixel = 0; track.Text = ""; track.AutoButtonColor = false; track.ZIndex = 203; track.Parent = ncCard; Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame"); knob.Size = UDim2.new(0, 20, 0, 20); knob.Position = UDim2.new(0, 3, 0.5, -10); knob.BackgroundColor3 = THEME.white; knob.BorderSizePixel = 0; knob.ZIndex = 204; knob.Parent = track; Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local function syncTrack() local on = dashSettings.noCooldown; TweenService:Create(track, TweenInfo.new(0.18), { BackgroundColor3 = on and THEME.red or THEME.bg }):Play(); TweenService:Create(knob, TweenInfo.new(0.18), { Position = on and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10) }):Play() end
    syncTrack()
    track.MouseButton1Click:Connect(function()
        if dashSettings.noCooldown then dashSettings.noCooldown = false; syncTrack(); saveAutoDash(); return end
        showThreeWarnings("БЕЗ ПЕРЕЗАРЯДКИ", {
            "1/3: Убирает кулдаун — античит может заметить спам рывков.",
            "2/3: На некоторых серверах за это выдают кик или временный бан.",
            "3/3: Подтверждаешь бесконечный клик без перезарядки?",
        }, function() dashSettings.noCooldown = true; syncTrack(); saveAutoDash() end, syncTrack)
    end)

    local unlimBtn = Instance.new("TextButton"); unlimBtn.Size = UDim2.new(1, -12, 0, 38); unlimBtn.Position = UDim2.new(0, 6, 0, 574); unlimBtn.Font = Enum.Font.GothamBold; unlimBtn.TextSize = 12; unlimBtn.BorderSizePixel = 0; unlimBtn.AutoButtonColor = false; unlimBtn.ZIndex = 202; unlimBtn.Parent = scroll; Instance.new("UICorner", unlimBtn).CornerRadius = UDim.new(0, 9)
    local function paintUnlim()
        local on = dashSettings.unlimitedPower
        unlimBtn.BackgroundColor3 = on and THEME.warn or THEME.surface
        unlimBtn.TextColor3 = on and THEME.bg or THEME.warn
        unlimBtn.Text = "Без лимитов: " .. (on and "ON (до 9999)" or "OFF")
    end
    paintUnlim()
    unlimBtn.MouseButton1Click:Connect(function()
        if dashSettings.unlimitedPower then
            dashSettings.unlimitedPower = false
            if dashSettings.power > 200 then dashSettings.power = 200 end
            for _, fn in ipairs(valueSyncers) do fn() end
            paintUnlim(); saveAutoDash(); return
        end
        showThreeWarnings("БЕЗ ЛИМИТОВ", {
            "1/3: Снимает потолок силы — при большом значении унесёт за карту.",
            "2/3: Физика и античит на такой скорости почти наверняка сорвутся.",
            "3/3: Точно открыть безлимитную настройку силы?",
        }, function() dashSettings.unlimitedPower = true; paintUnlim(); saveAutoDash() end)
    end)

    local resetBtn = Instance.new("TextButton"); resetBtn.Size = UDim2.new(0.5, -16, 0, 34); resetBtn.Position = UDim2.new(0, 12, 1, -44); resetBtn.BackgroundColor3 = THEME.surface; resetBtn.Text = "Сброс"; resetBtn.TextColor3 = THEME.ceramic; resetBtn.Font = Enum.Font.GothamBold; resetBtn.TextSize = 12; resetBtn.BorderSizePixel = 0; resetBtn.AutoButtonColor = false; resetBtn.ZIndex = 201; resetBtn.Parent = settingsFrame; Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 9)
    resetBtn.MouseButton1Click:Connect(function()
        dashSettings.power = 72; dashSettings.cooldown = 0.9; dashSettings.buttonSize = 56
        dashSettings.enabled = true; dashSettings.locked = false; dashSettings.noCooldown = false
        dashSettings.unlimitedPower = false; dashSettings.betaEcho = false; dashSettings.lookDash = false
        dashSettings.cameraSnap = true; dashSettings.modeDetached = false
        dashSettings.visualEffectsEnabled = true; dashSettings.windEnabled = true
        dashBtn.Size = UDim2.new(0, 56, 0, 56)
        quickGearBtn.Position = UDim2.new(1, -56 - 58, 1, -56 + 4)
        if dashShadow and dashShadow.Parent then
            dashShadow.Size = UDim2.new(0, 80, 0, 80)
            dashShadow.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 12, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset - 12)
        end
        syncTrack(); paintUnlim(); paintBeta(); if syncModeVisuals then syncModeVisuals() end
        clearNonWindEffects()
        for _, fn in ipairs(valueSyncers) do fn() end
        for _, fn in ipairs(toggleSyncers) do fn() end
        saveAutoDash()
    end)

    local hideBtn = Instance.new("TextButton"); hideBtn.Size = UDim2.new(0.5, -16, 0, 34); hideBtn.Position = UDim2.new(0.5, 4, 1, -44); hideBtn.BackgroundColor3 = THEME.surface; hideBtn.Text = dashBtn.Visible and "Скрыть ⚡" or "Показать ⚡"; hideBtn.TextColor3 = THEME.red_hi; hideBtn.Font = Enum.Font.GothamBold; hideBtn.TextSize = 12; hideBtn.BorderSizePixel = 0; hideBtn.AutoButtonColor = false; hideBtn.ZIndex = 201; hideBtn.Parent = settingsFrame; Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 9)
    hideBtn.MouseButton1Click:Connect(function()
        dashBtn.Visible = not dashBtn.Visible
        hideBtn.Text = dashBtn.Visible and "Скрыть ⚡" or "Показать ⚡"
    end)
end

syncModeVisuals = function()
    floatingModeBtn.Text = dashSettings.lookDash and "👁 По взгляду: ON" or "🕹 По стику"
    floatingModeBtn.BackgroundColor3 = dashSettings.lookDash and THEME.red or THEME.surface
    floatingModeBtn.Visible = dashSettings.modeDetached
end

-- ═══════════ UI POLISH ═══════════
local function addShadow(frame, color, transparency)
    local sh = Instance.new("ImageLabel")
    sh.Name = "DropShadow"
    sh.Size = UDim2.new(1, 40, 1, 40); sh.Position = UDim2.new(0, -20, 0, -14)
    sh.BackgroundTransparency = 1; sh.Image = "rbxassetid://5028857084"
    sh.ImageColor3 = color or Color3.fromRGB(0, 0, 0); sh.ImageTransparency = transparency or 0.55
    sh.ScaleType = Enum.ScaleType.Slice; sh.SliceCenter = Rect.new(24, 24, 276, 276)
    sh.ZIndex = frame.ZIndex - 1; sh.Parent = frame
    return sh
end

-- PATCH B: addHover уважает существующий baseScale (для dashBtn, где UIScale=0.56)
local function addHover(btn, hoverColor, normalColor, hoverScale)
    normalColor = normalColor or btn.BackgroundColor3
    hoverColor = hoverColor or Color3.fromRGB(
        math.min(255, math.floor(normalColor.R * 255 * 1.2)),
        math.min(255, math.floor(normalColor.G * 255 * 1.2)),
        math.min(255, math.floor(normalColor.B * 255 * 1.2))
    )
    local mult = hoverScale or 1.04
    local us = btn:FindFirstChildOfClass("UIScale")
    local baseScale = 1
    if us then
        baseScale = us.Scale
    else
        us = Instance.new("UIScale"); us.Scale = 1; us.Parent = btn
    end
    btn.MouseEnter:Connect(function()
        pcall(function()
            TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = hoverColor }):Play()
            TweenService:Create(us, TweenInfo.new(0.18), { Scale = baseScale * mult }):Play()
        end)
    end)
    btn.MouseLeave:Connect(function()
        pcall(function()
            TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = normalColor }):Play()
            TweenService:Create(us, TweenInfo.new(0.18), { Scale = baseScale }):Play()
        end)
    end)
end

local function addBtnGradient(btn, c1, c2)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1 or THEME.red_hi),
        ColorSequenceKeypoint.new(1, c2 or THEME.red),
    })
    g.Rotation = 90; g.Parent = btn
end

-- тени
addShadow(panel, Color3.fromRGB(0, 0, 0), 0.6)

dashShadow = Instance.new("ImageLabel")
dashShadow.Name = "DashShadow"
dashShadow.Size = UDim2.new(0, dashSettings.buttonSize + 24, 0, dashSettings.buttonSize + 24)
dashShadow.Position = UDim2.new(1, -dashSettings.buttonSize - 20 - 12, 1, -dashSettings.buttonSize - 20 - 12)
dashShadow.BackgroundTransparency = 1; dashShadow.Image = "rbxassetid://5028857084"
dashShadow.ImageColor3 = THEME.red; dashShadow.ImageTransparency = 0.7
dashShadow.ScaleType = Enum.ScaleType.Slice; dashShadow.SliceCenter = Rect.new(24, 24, 276, 276)
dashShadow.ZIndex = 151; dashShadow.Parent = dashGui

-- hover на кнопках
addHover(leftBtn, THEME.red_hi, THEME.surface)
addHover(rightBtn, THEME.red_hi, THEME.surface)
addHover(toggleBtn, THEME.red_hi, THEME.surface)
addHover(tpBtn, THEME.red_hi, THEME.red)
addHover(closeBtn, THEME.red_hi, THEME.red)
addHover(dashBtn, Color3.fromRGB(45, 45, 55), Color3.fromRGB(28, 28, 36))
addHover(quickGearBtn, THEME.red, THEME.surface)

addBtnGradient(tpBtn, THEME.red_hi, THEME.red)

local function styleBtn(btn, bg, strokeColor)
    btn.BackgroundColor3 = bg or THEME.surface
    local st = Instance.new("UIStroke")
    st.Color = strokeColor or THEME.red
    st.Thickness = 1.2
    st.Transparency = 0.4
    st.Parent = btn
end
styleBtn(leftBtn, THEME.surface, THEME.red)
styleBtn(rightBtn, THEME.surface, THEME.red)
styleBtn(toggleBtn, THEME.surface, THEME.red)
styleBtn(tpBtn, THEME.red, THEME.red_hi)
styleBtn(closeBtn, THEME.red, THEME.red_hi)

-- финальный sync при загрузке
if syncModeVisuals then syncModeVisuals() end

-- ═══════════ ОБХОД ПРИНУДИТЕЛЬНОГО ПЕРВОГО ЛИЦА ═══════════
-- Каждый кадр после камеры игры возвращаем Classic и нормальный зум.
-- Клиентский способ: серверные проверки камеры он не обойдёт.
do
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not plr or not plr.Parent then
            if conn then conn:Disconnect() end
            return
        end
        pcall(function()
            if plr.CameraMode == Enum.CameraMode.LockFirstPerson then
                plr.CameraMode = Enum.CameraMode.Classic
            end
            if plr.CameraMaxZoomDistance < 20 then plr.CameraMaxZoomDistance = 128 end
            if plr.CameraMinZoomDistance > 12 then plr.CameraMinZoomDistance = 0.5 end
        end)
    end)
end

print("[PoleznayaPanel] v3.3 ready")
