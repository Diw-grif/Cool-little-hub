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
local windOverlay = Instance.new("Frame"); windOverlay.Name = "WindOverlay"; windOverlay.Size = UDim2.new(1, 0, 1, 0); windOverlay.BackgroundTransparency = 1; windOverlay.ZIndex = 50; windOverlay.Parent = gui
local windStreaks = {}
for i = 1, 18 do
    local s = Instance.new("Frame"); local fromLeft = (i % 2 == 1)
    s.Size = UDim2.new(0, math.random(70, 190), 0, 2); s.Position = UDim2.new(fromLeft and -0.25 or 1.05, 0, math.random(4, 94) * 0.01, 0)
    s.BackgroundColor3 = (i % 5 == 0) and THEME.energy or THEME.ceramic; s.BackgroundTransparency = 1; s.BorderSizePixel = 0; s.ZIndex = 51; s.Parent = windOverlay
    Instance.new("UICorner", s).CornerRadius = UDim.new(1, 0)
    table.insert(windStreaks, { frame = s, dir = fromLeft and 1 or -1, speed = math.random(1.8, 3.6) })
end
local windTierLabel = Instance.new("TextLabel"); windTierLabel.Size = UDim2.new(0, 140, 0, 22); windTierLabel.Position = UDim2.new(0.5, -70, 0, 16); windTierLabel.BackgroundColor3 = THEME.bg; windTierLabel.BackgroundTransparency = 0.45; windTierLabel.TextColor3 = THEME.energy; windTierLabel.Font = Enum.Font.GothamBold; windTierLabel.TextSize = 11; windTierLabel.Text = ""; windTierLabel.Visible = false; windTierLabel.ZIndex = 52; windTierLabel.Parent = windOverlay; Instance.new("UICorner", windTierLabel).CornerRadius = UDim.new(1, 0)
local function getWindTier(speed)
    if speed < 26 then return 0 elseif speed < 42 then return 1 elseif speed < 62 then return 2 elseif speed < 88 then return 3 elseif speed < 125 then return 4 elseif speed < 180 then return 5 else return 6 end
end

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
    if not dashSettings.cameraSnap or spectating or not cam or not root then return end
    if cam.CameraType == Enum.CameraType.Scriptable then return end
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not dashSettings.lookDash then return end
    snapToken = snapToken + 1; local tok = snapToken
    local aimDir = Vector3.new(horizDir.X, math.clamp(lookLift * 0.45, -0.18, 0.35), horizDir.Z)
    if aimDir.Magnitude < 0.05 then return end; aimDir = aimDir.Unit
    local elapsed, conn = 0, nil
    conn = RunService.RenderStepped:Connect(function(dt)
        if tok ~= snapToken or spectating or not cam or not root or not root.Parent then conn:Disconnect(); return end
        elapsed = elapsed + dt
        local curCF = cam.CFrame
        cam.CFrame = curCF:Lerp(CFrame.lookAt(curCF.Position, curCF.Position + aimDir), math.clamp(dt / math.max(0.18 - elapsed + dt, 0.03), 0.18, 0.55))
        if elapsed >= 0.18 then conn:Disconnect() end
    end)
end

-- ═══════════ DASH EFFECTS ═══════════
local function playDashAnim(char, hum, duration)
    if not char or not hum or hum.Health <= 0 then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then local okA, c = pcall(function() return Instance.new("Animator") end); if okA and c then c.Parent = hum; animator = c end end
    if not animator then return end
    local anim = Instance.new("Animation"); anim.AnimationId = (hum.RigType == Enum.HumanoidRigType.R6) and "rbxassetid://180426354" or "rbxassetid://913402848"
    local okL, track = pcall(function() return animator:LoadAnimation(anim) end)
    if okL and track then
        pcall(function() track.Priority = Enum.AnimationPriority.Action; track.Looped = true; track:Play(0.06, 1, 1.45) end)
        task.delay(math.max(duration, 0.15), function() pcall(function() track:Stop(0.12); track:Destroy() end) end)
    end
end

local function spawnEnergySparks()
    local center = dashBtn.AbsolutePosition + dashBtn.AbsoluteSize * 0.5
    local count = dashSettings.unlimitedPower and 18 or 10
    for i = 1, count do
        local spark = Instance.new("Frame"); local sz = math.random(4, 9)
        spark.Size = UDim2.new(0, sz, 0, sz); spark.Position = UDim2.new(0, center.X - sz * 0.5, 0, center.Y - sz * 0.5)
        spark.BackgroundColor3 = (i % 2 == 0) and THEME.energy or THEME.red_hi; spark.BorderSizePixel = 0; spark.ZIndex = 160; spark.Parent = dashGui; Instance.new("UICorner", spark).CornerRadius = UDim.new(1, 0)
        local angle = (math.pi * 2 / count) * i + (math.random(-25, 25) * 0.01)
        local dist = math.random(28, dashSettings.unlimitedPower and 74 or 56)
        local tw = TweenService:Create(spark, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, center.X + math.cos(angle) * dist - sz * 0.5, 0, center.Y + math.sin(angle) * dist - sz * 0.5), BackgroundTransparency = 1, Size = UDim2.new(0, 2, 0, 2) })
        tw:Play(); tw.Completed:Connect(function() if spark and spark.Parent then spark:Destroy() end end)
    end
end

local function spawnBetaEcho(root)
    local ghost = Instance.new("Part"); ghost.Name = "KartoshkaEcho"
    ghost.Anchored = true; ghost.CanCollide = false; ghost.CanQuery = false; ghost.CanTouch = false
    ghost.Size = Vector3.new(2, 3, 1); ghost.CFrame = root.CFrame; ghost.Material = Enum.Material.Neon; ghost.Color = THEME.red_hi; ghost.Transparency = 0.55; ghost.Parent = workspace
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
    local cruiseSpeed, power = math.max(hum.WalkSpeed, 16), dashSettings.power
    local totalDur = dashSettings.windupTime + dashSettings.spoolTime + dashSettings.thrustTime + dashSettings.brakeTime
    playDashAnim(char, hum, totalDur)
    if dashSettings.betaEcho then spawnBetaEcho(root) end
    dashBtn.BackgroundColor3 = THEME.red; dashStroke.Color = THEME.energy; spawnEnergySparks()

    local liftApplied, elapsed, conn = false, 0, nil
    conn = RunService.Heartbeat:Connect(function(dt)
        if not root or not root.Parent or not hum or hum.Health <= 0 then conn:Disconnect(); activeDashes = math.max(0, activeDashes - 1); return end
        elapsed = elapsed + dt
        local t1, t2, t3, t4 = dashSettings.windupTime, dashSettings.windupTime + dashSettings.spoolTime, dashSettings.windupTime + dashSettings.spoolTime + dashSettings.thrustTime, totalDur
        local targetSpeed
        if elapsed < t1 then targetSpeed = -math.min(power * 0.3, 28)
        elseif elapsed < t2 then local p = (elapsed - t1) / math.max(dashSettings.spoolTime, 0.001); targetSpeed = power * (p * p)
        elseif elapsed < t3 then local p = (elapsed - t2) / math.max(dashSettings.thrustTime, 0.001); targetSpeed = power * (1 - 0.1 * p)
        elseif elapsed < t4 then local p = (elapsed - t3) / math.max(dashSettings.brakeTime, 0.001); local eo = 1 - (1 - p) * (1 - p); local pe = power * 0.9; targetSpeed = pe + (cruiseSpeed - pe) * eo
        else conn:Disconnect(); activeDashes = math.max(0, activeDashes - 1); if activeDashes == 0 and dashBtn.Parent then dashBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36); dashStroke.Color = THEME.red_hi end; return end

        local curVel = root.AssemblyLinearVelocity; local desired = horizDir * targetSpeed; local blend = math.clamp(dt * 18, 0, 1); local nextY = curVel.Y
        if elapsed >= t1 and elapsed < t3 and not liftApplied and lookLift > 0.05 then liftApplied = true; nextY = math.max(nextY, math.clamp(power * 0.32 * lookLift, 10, 68)) end
        root.AssemblyLinearVelocity = Vector3.new(curVel.X + (desired.X - curVel.X) * blend, nextY, curVel.Z + (desired.Z - curVel.Z) * blend)
    end)
end
local windPhase, statAcc, lastPeriodicSave = 0, 0, os.time()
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

    local char = plr.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
    local speed = root and Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude or 0
    local tier = getWindTier(speed)
    if tier == 0 then windTierLabel.Visible = false; for _, item in ipairs(windStreaks) do item.frame.BackgroundTransparency = 1 end; return end
    windTierLabel.Visible = true; windTierLabel.Text = "ВЕТЕР · УРОВЕНЬ " .. tier .. "/6"
    windPhase = windPhase + dt * (1.2 + tier * 0.75)
    local activeCount = tier * 3; local alpha = math.clamp(0.88 - tier * 0.11, 0.22, 0.85)
    for i, item in ipairs(windStreaks) do
        local f = item.frame
        if i <= activeCount then
            local prog = ((windPhase * item.speed * 0.25 + i * 0.17) % 1)
            local x = item.dir == 1 and (-0.25 + prog * 1.45) or (1.15 - prog * 1.45)
            f.Size = UDim2.new(0, 65 + tier * 32, 0, 1 + math.floor(tier / 2)); f.Position = UDim2.new(x, 0, f.Position.Y.Scale, 0); f.BackgroundTransparency = alpha
        else f.BackgroundTransparency = 1 end
    end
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

    local scroll = Instance.new("ScrollingFrame"); scroll.Size = UDim2.new(1, -12, 1, -104); scroll.Position = UDim2.new(0, 6, 0, 48); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 4; scroll.CanvasSize = UDim2.new(0, 0, 0, 720); scroll.ZIndex = 201; scroll.Parent = settingsFrame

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

    local betaBtn = Instance.new("TextButton"); betaBtn.Size = UDim2.new(1, -12, 0, 32); betaBtn.Position = UDim2.new(0, 6, 0, 410); betaBtn.Font = Enum.Font.GothamBold; betaBtn.TextSize = 12; betaBtn.BorderSizePixel = 0; betaBtn.AutoButtonColor = false; betaBtn.ZIndex = 202; betaBtn.Parent = scroll; Instance.new("UICorner", betaBtn).CornerRadius = UDim.new(0, 9)
    local function paintBeta() local on = dashSettings.betaEcho; betaBtn.BackgroundColor3 = on and THEME.energy or THEME.surface; betaBtn.TextColor3 = on and THEME.bg or THEME.energy; betaBtn.Text = "(бета) Эхо-шаг: " .. (on and "ON" or "OFF") end
    paintBeta(); betaBtn.MouseButton1Click:Connect(function() dashSettings.betaEcho = not dashSettings.betaEcho; paintBeta(); saveAutoDash() end)

    local ncCard = Instance.new("Frame"); ncCard.Size = UDim2.new(1, -12, 0, 40); ncCard.Position = UDim2.new(0, 6, 0, 450); ncCard.BackgroundColor3 = THEME.surface; ncCard.BorderSizePixel = 0; ncCard.ZIndex = 202; ncCard.Parent = scroll; Instance.new("UICorner", ncCard).CornerRadius = UDim.new(0, 10)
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

    local unlimBtn = Instance.new("TextButton"); unlimBtn.Size = UDim2.new(1, -12, 0, 38); unlimBtn.Position = UDim2.new(0, 6, 0, 496); unlimBtn.Font = Enum.Font.GothamBold; unlimBtn.TextSize = 12; unlimBtn.BorderSizePixel = 0; unlimBtn.AutoButtonColor = false; unlimBtn.ZIndex = 202; unlimBtn.Parent = scroll; Instance.new("UICorner", unlimBtn).CornerRadius = UDim.new(0, 9)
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
        dashBtn.Size = UDim2.new(0, 56, 0, 56)
        quickGearBtn.Position = UDim2.new(1, -56 - 58, 1, -56 + 4)
        if dashShadow and dashShadow.Parent then
            dashShadow.Size = UDim2.new(0, 80, 0, 80)
            dashShadow.Position = UDim2.new(dashBtn.Position.X.Scale, dashBtn.Position.X.Offset - 12, dashBtn.Position.Y.Scale, dashBtn.Position.Y.Offset - 12)
        end
        syncTrack(); paintUnlim(); paintBeta(); if syncModeVisuals then syncModeVisuals() end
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
