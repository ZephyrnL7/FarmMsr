-- script auto farm msr by RoizzTzy | Delta
-- Fix: kalau onBike=false tapi landedOnce=true (char kluar motor), reset loop.
-- Timeout 8s di state "riding motor" -> force spawn ulang + despawn sisa.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local CONFIG = {
    enabled = false,
    minFieldSize = 300,
    flatnessTolerance = 0.1,
    spawnHeight = 3,
    checkSlopeRadius = 80,
    maxSlopeHeightDiff = 8,
    gasMode = "all",
    gasInterval = 0.08,
    lowSpeedKmh = 10,
    lowSpeedDuration = 3,
    noPosMoveStud = 5,
    maxTPBeforeDespawn = 2,
    warmupTime = 2,
    settleAfterTP = 0.8,
    autoShift = true,
    shiftRPM = 13000,
    shiftCooldown = 0.3,
    targetGear = 5,
    forceGear = true,
    forceGearRetry = 0.5,
    logMax = 30,
    respawnWait = 3,
    motorSpawnCooldown = 3.5,
    rideCooldown = 1.5,
    holdBuffer = 0.25,
    maxRideAttempts = 12,
    despawnWait = 1.5,
    spawnSettleTime = 2.5,
    protectSpawnTime = 5,
    speedX = 1.5,
    shiftKey = "LeftShift",
    defaultBikeId = "",
    ridingTimeout = 8,          -- detik sebelum reset kalau stuck di "riding motor..."
}

local MotorSpawnFolder = ReplicatedStorage:FindFirstChild("MotorSpawn")
local MotorSpawnReq = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("Request")
local MotorSpawnRide = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("Ride")
local MotorSpawnListFolder = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("List")
local MeterGear = ReplicatedStorage:FindFirstChild("MSR_MeterGear", true)
local VirtualInputManager = game:GetService("VirtualInputManager")

local THEME = {
    bg = Color3.fromRGB(18, 18, 22),
    accent = Color3.fromRGB(0, 200, 120),
    accentDim = Color3.fromRGB(0, 140, 85),
    accentOff = Color3.fromRGB(80, 40, 48),
    text = Color3.fromRGB(240, 240, 245),
    subtext = Color3.fromRGB(140, 145, 160),
    divider = Color3.fromRGB(45, 45, 55),
    good = Color3.fromRGB(0, 220, 130),
    paused = Color3.fromRGB(200, 80, 90),
}

local gui = Instance.new("ScreenGui")
gui.Name = "RoizzTzy_AutoFarm"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = game:GetService("CoreGui")

local card = Instance.new("Frame")
card.Size = UDim2.new(0, 300, 0, 82)
card.Position = UDim2.new(0, 14, 0, 14)
card.BackgroundColor3 = THEME.bg
card.BackgroundTransparency = 0.04
card.BorderSizePixel = 0
card.Parent = gui
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 14)
cc.Parent = card
local cs = Instance.new("UIStroke")
cs.Color = THEME.divider
cs.Thickness = 1
cs.Transparency = 0.4
cs.Parent = card

local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(0, 4, 0, 46)
accentBar.Position = UDim2.new(0, 12, 0, 18)
accentBar.BackgroundColor3 = THEME.accentOff
accentBar.BorderSizePixel = 0
accentBar.Parent = card
local abc = Instance.new("UICorner")
abc.CornerRadius = UDim.new(0, 2)
abc.Parent = accentBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -110, 0, 20)
title.Position = UDim2.new(0, 26, 0, 10)
title.BackgroundTransparency = 1
title.Text = "script auto farm msr by RoizzTzy"
title.TextColor3 = THEME.text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Parent = card

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -110, 0, 16)
sub.Position = UDim2.new(0, 26, 0, 30)
sub.BackgroundTransparency = 1
sub.Text = "Paused · tap ON untuk mulai"
sub.TextColor3 = THEME.subtext
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Font = Enum.Font.GothamMedium
sub.TextSize = 10
sub.Parent = card

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 7, 0, 7)
dot.Position = UDim2.new(0, 26, 0, 56)
dot.BackgroundColor3 = THEME.paused
dot.BorderSizePixel = 0
dot.Parent = card
local dc = Instance.new("UICorner")
dc.CornerRadius = UDim.new(1, 0)
dc.Parent = dot

local stateLabel = Instance.new("TextLabel")
stateLabel.Size = UDim2.new(0, 140, 0, 14)
stateLabel.Position = UDim2.new(0, 38, 0, 52)
stateLabel.BackgroundTransparency = 1
stateLabel.Text = "PAUSED"
stateLabel.TextColor3 = THEME.paused
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Font = Enum.Font.GothamBold
stateLabel.TextSize = 10
stateLabel.Parent = card

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 68, 0, 30)
toggleBtn.Position = UDim2.new(1, -80, 0, 26)
toggleBtn.BackgroundColor3 = THEME.accentOff
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = THEME.text
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = card
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 8)
tc.Parent = toggleBtn

local moreBtn = Instance.new("TextButton")
moreBtn.Size = UDim2.new(0, 22, 0, 22)
moreBtn.Position = UDim2.new(1, -26, 0, 6)
moreBtn.BackgroundTransparency = 1
moreBtn.Text = "⋯"
moreBtn.TextColor3 = THEME.subtext
moreBtn.Font = Enum.Font.GothamBold
moreBtn.TextSize = 14
moreBtn.AutoButtonColor = false
moreBtn.Parent = card

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 74)
divider.BackgroundColor3 = THEME.divider
divider.BorderSizePixel = 0
divider.Parent = card

local logPanel = Instance.new("Frame")
logPanel.Size = UDim2.new(0, 320, 0, 210)
logPanel.Position = UDim2.new(0, 14, 0, 104)
logPanel.BackgroundColor3 = THEME.bg
logPanel.BackgroundTransparency = 0.04
logPanel.BorderSizePixel = 0
logPanel.Visible = false
logPanel.Parent = gui
local lpc = Instance.new("UICorner")
lpc.CornerRadius = UDim.new(0, 14)
lpc.Parent = logPanel
local lps = Instance.new("UIStroke")
lps.Color = THEME.divider
lps.Thickness = 1
lps.Transparency = 0.4
lps.Parent = logPanel

local logHeader = Instance.new("TextLabel")
logHeader.Size = UDim2.new(1, -20, 0, 22)
logHeader.Position = UDim2.new(0, 12, 0, 8)
logHeader.BackgroundTransparency = 1
logHeader.Text = "Logs"
logHeader.TextColor3 = THEME.subtext
logHeader.TextXAlignment = Enum.TextXAlignment.Left
logHeader.Font = Enum.Font.GothamBold
logHeader.TextSize = 11
logHeader.Parent = logPanel

local logDivider = Instance.new("Frame")
logDivider.Size = UDim2.new(1, -20, 0, 1)
logDivider.Position = UDim2.new(0, 10, 0, 32)
logDivider.BackgroundColor3 = THEME.divider
logDivider.BorderSizePixel = 0
logDivider.Parent = logPanel

local logScroll = Instance.new("ScrollingFrame")
logScroll.Size = UDim2.new(1, -20, 1, -46)
logScroll.Position = UDim2.new(0, 10, 0, 38)
logScroll.BackgroundTransparency = 1
logScroll.BorderSizePixel = 0
logScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
logScroll.ScrollBarThickness = 3
logScroll.ScrollBarImageColor3 = THEME.accentDim
logScroll.Parent = logPanel

local logList = Instance.new("UIListLayout")
logList.SortOrder = Enum.SortOrder.LayoutOrder
logList.Padding = UDim.new(0, 3)
logList.Parent = logScroll

local logCount = 0
local function addLog(msg)
    local t = os.date("%H:%M:%S")
    logCount = logCount + 1
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -4, 0, 14)
    line.BackgroundTransparency = 1
    line.Text = string.format("[%s] %s", t, msg)
    line.TextColor3 = Color3.fromRGB(175, 195, 180)
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.Font = Enum.Font.Code
    line.TextSize = 10
    line.TextTruncate = Enum.TextTruncate.AtEnd
    line.LayoutOrder = logCount
    line.Parent = logScroll
    local labels = {}
    for _, c in ipairs(logScroll:GetChildren()) do
        if c:IsA("TextLabel") then table.insert(labels, c) end
    end
    if #labels > 60 then labels[1]:Destroy() end
    print("[RoizzTzy] " .. msg)
end

local logOpen = false
local function updateUI()
    if CONFIG.enabled then
        toggleBtn.Text = "ON"
        toggleBtn.BackgroundColor3 = THEME.accent
        accentBar.BackgroundColor3 = THEME.accent
        dot.BackgroundColor3 = THEME.good
        stateLabel.Text = "ACTIVE"
        stateLabel.TextColor3 = THEME.good
        sub.Text = "starting..."
    else
        toggleBtn.Text = "OFF"
        toggleBtn.BackgroundColor3 = THEME.accentOff
        accentBar.BackgroundColor3 = THEME.accentOff
        dot.BackgroundColor3 = THEME.paused
        stateLabel.Text = "PAUSED"
        stateLabel.TextColor3 = THEME.paused
        sub.Text = "Paused · tap ON untuk mulai"
    end
    logPanel.Visible = logOpen
    moreBtn.Text = logOpen and "×" or "⋯"
end

local function setSub(t) if CONFIG.enabled then sub.Text = t end end

local gasBtn, gasHeld, lastGasPress = nil, false, 0
local lastGasScan = 0
local gasBtnLogged = false

local function findButtonByNames(names)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("GuiButton") and v.Visible then
            local n = v.Name:lower()
            for _, match in ipairs(names) do
                if n:find(match) then return v end
            end
        end
    end
    return nil
end

local function scanGasButton()
    local b = findButtonByNames({"gas", "throttle", "accelerate", "cepat"})
    if b then
        if not gasBtnLogged then gasBtnLogged = true addLog("Gas: " .. b.Name) end
        gasBtn = b
    end
    return gasBtn
end

local function pressGas()
    if CONFIG.gasMode == "keyboard" or CONFIG.gasMode == "all" then
        pcall(function() VirtualInputManager:SendKeyEvent(true, "W", false, game) end)
    end
    if gasBtn and (CONFIG.gasMode == "mouse" or CONFIG.gasMode == "all") then
        local pos = gasBtn.AbsolutePosition + gasBtn.AbsoluteSize / 2
        pcall(function() VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0) end)
    end
end

local function releaseGas()
    pcall(function() VirtualInputManager:SendKeyEvent(false, "W", false, game) end)
    if gasBtn then
        local pos = gasBtn.AbsolutePosition + gasBtn.AbsoluteSize / 2
        pcall(function() VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0) end)
    end
    gasHeld = false
end

toggleBtn.MouseButton1Click:Connect(function()
    CONFIG.enabled = not CONFIG.enabled
    if CONFIG.enabled then
        startTime = os.clock()
        lastTeleportAt = 0
        lowSpeedSince = 0
        tpCount = 0
        posCheckRef = nil
        ridingSince = 0
    end
    updateUI()
    addLog(CONFIG.enabled and "ON" or "OFF")
    if not CONFIG.enabled then releaseGas() end
end)

moreBtn.MouseButton1Click:Connect(function()
    logOpen = not logOpen
    updateUI()
end)

local dragging, dragInput, dragStart, startPos
card.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = card.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
card.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        logPanel.Position = UDim2.new(0, card.Position.X.Offset, 0, card.Position.Y.Offset + 90)
    end
end)

local BLACKLIST_FIELD = {
    slope = true, hill = true, ramp = true, road = true, track = true,
    wall = true, building = true, house = true, bridge = true, mount = true,
    stair = true, cliff = true, rock = true, mountain = true, sidewalk = true,
    street = true, curb = true, pavement = true, lane = true,
}

local function isBlacklistedField(name)
    local n = name:lower()
    for k in pairs(BLACKLIST_FIELD) do
        if n:find(k) then return true end
    end
    return false
end

local function checkFlatness(part)
    local origin = part.Position + Vector3.new(0, part.Size.Y / 2 + 2, 0)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}

    local points = {
        origin,
        origin + Vector3.new(CONFIG.checkSlopeRadius, 0, 0),
        origin + Vector3.new(-CONFIG.checkSlopeRadius, 0, 0),
        origin + Vector3.new(0, 0, CONFIG.checkSlopeRadius),
        origin + Vector3.new(0, 0, -CONFIG.checkSlopeRadius),
    }

    local heights = {}
    for _, p in ipairs(points) do
        local ray = workspace:Raycast(p, Vector3.new(0, -100, 0), params)
        if ray and ray.Instance and ray.Instance:IsA("BasePart") then
            table.insert(heights, ray.Position.Y)
        else
            return false
        end
    end
    if #heights < 5 then return false end

    local minH, maxH = heights[1], heights[1]
    for _, h in ipairs(heights) do
        if h < minH then minH = h end
        if h > maxH then maxH = h end
    end
    local diff = maxH - minH
    return diff <= CONFIG.maxSlopeHeightDiff, diff
end

local function findSafeField()
    local msrGround = workspace:FindFirstChild("MSR_Ground")
    if msrGround then
        local g = msrGround:FindFirstChild("Grass")
        if g and g:IsA("BasePart") then
            local ok, diff = checkFlatness(g)
            if ok then
                addLog("Flat field (priority): " .. g:GetFullName() .. " diff=" .. string.format("%.1f", diff))
                return g
            else
                addLog("MSR_Ground.Grass ada tapi slope diff=" .. string.format("%.1f", diff or -1))
            end
        end
    end

    local namedCandidates = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local n = v.Name:lower()
            if (n:find("grass") or n:find("field") or n:find("ground") or n:find("flat"))
                and v.Size.X >= CONFIG.minFieldSize and v.Size.Z >= CONFIG.minFieldSize then
                table.insert(namedCandidates, v)
            end
        end
    end
    for _, c in ipairs(namedCandidates) do
        local ok, diff = checkFlatness(c)
        if ok then
            addLog("Flat field: " .. c:GetFullName() .. " diff=" .. string.format("%.1f", diff))
            return c
        else
            addLog("Skip " .. c.Name .. " (slope diff=" .. string.format("%.1f", diff or -1) .. ")")
        end
    end

    local candidates = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local size = v.Size
            if size.X >= CONFIG.minFieldSize and size.Z >= CONFIG.minFieldSize and size.Y < 15 then
                if not isBlacklistedField(v.Name) then
                    local up = v.CFrame.UpVector
                    if up.Y >= (1 - CONFIG.flatnessTolerance) then
                        table.insert(candidates, v)
                    end
                end
            end
        end
    end
    if #candidates == 0 then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Size.X >= CONFIG.minFieldSize and v.Size.Z >= CONFIG.minFieldSize then
                table.insert(candidates, v)
            end
        end
    end
    if #candidates == 0 then
        addLog("no candidate field found")
        return nil
    end

    local scored = {}
    for _, c in ipairs(candidates) do
        local n = c.Name:lower()
        local score = 0
        if n:find("grass") then score = score + 100 end
        if n:find("ground") then score = score + 80 end
        if n:find("field") then score = score + 60 end
        if n:find("flat") then score = score + 40 end
        if n:find("base") then score = score + 20 end
        table.insert(scored, {part = c, score = score, size = c.Size.X * c.Size.Z})
    end
    table.sort(scored, function(a, b) return a.score > b.score end)

    for i = 1, math.min(#scored, 10) do
        local p = scored[i].part
        local ok, diff = checkFlatness(p)
        if ok then
            addLog("Flat field (fallback): " .. p:GetFullName() .. " diff=" .. string.format("%.1f", diff))
            return p
        else
            addLog("Skip " .. p.Name .. " (slope diff=" .. string.format("%.1f", diff or -1) .. ")")
        end
    end

    addLog("No flat field found, using best candidate")
    return scored[1].part
end

local safeField, safePos = nil, nil
local function initSafeField()
    safeField = findSafeField()
    if safeField then
        local surfaceY = safeField.Position.Y + safeField.Size.Y / 2
        safePos = Vector3.new(safeField.Position.X, surfaceY + CONFIG.spawnHeight, safeField.Position.Z)
        addLog("Safe: " .. safeField:GetFullName())
        addLog(string.format("SafePos: %.0f,%.0f,%.0f", safePos.X, safePos.Y, safePos.Z))
        addLog(string.format("FieldSize: %dx%dx%d", safeField.Size.X, safeField.Size.Y, safeField.Size.Z))
    end
end

local bikeIds = {}
local listScanned = false
local function scanBikeList()
    if listScanned then return end
    listScanned = true
    if not MotorSpawnListFolder then return end
    for _, child in ipairs(MotorSpawnListFolder:GetChildren()) do
        if child.Name and child.Name ~= "" then table.insert(bikeIds, child.Name) end
    end
    addLog("Bikes: " .. #bikeIds .. " -> " .. table.concat(bikeIds, ", "):sub(1, 80))
end

local function findMyBike()
    local char = LP.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    local spawned = workspace:FindFirstChild("SpawnedMotors")
    local pool = spawned and spawned:GetDescendants() or workspace:GetDescendants()
    if seat then
        local m = seat:FindFirstAncestorOfClass("Model")
        if m and (m:GetAttribute("Owner") == LP.UserId or m:GetAttribute("MSR_Tune")) then return m end
    end
    for _, v in ipairs(pool) do
        if v:IsA("Model") and v:GetAttribute("Owner") == LP.UserId then return v end
    end
    return nil
end

local function findGearValue(bike)
    if not bike then return nil end
    local values = bike:FindFirstChild("Values")
    if values then
        local gv = values:FindFirstChild("Gear")
        if gv and (gv:IsA("IntValue") or gv:IsA("NumberValue")) then return gv end
    end
    for _, v in ipairs(bike:GetDescendants()) do
        if (v:IsA("IntValue") or v:IsA("NumberValue")) and v.Name == "Gear" then return v end
    end
    return nil
end

local function getBikePivotCF(bike)
    if not bike then return nil end
    local ok, cf = pcall(function() return bike:GetPivot() end)
    if ok and cf then return cf end
    if bike.PrimaryPart then return bike.PrimaryPart.CFrame end
    return nil
end

local lastDespawn = 0
local lastSpawnAt = 0
local function despawnBike()
    if lastSpawnAt > 0 and os.clock() - lastSpawnAt < CONFIG.protectSpawnTime then
        addLog("skip despawn (baru spawn <5s)")
        return
    end
    if os.clock() - lastDespawn < CONFIG.despawnWait then return end
    lastDespawn = os.clock()
    if MotorSpawnReq then
        pcall(function() MotorSpawnReq:FireServer("despawn") end)
        addLog("despawn motor")
    end
end

local lastMotorSpawn = 0
local function tryMotorSpawn()
    if os.clock() - lastMotorSpawn < CONFIG.motorSpawnCooldown then return end
    lastMotorSpawn = os.clock()
    lastSpawnAt = os.clock()
    if not MotorSpawnReq then addLog("Request nil") return end
    scanBikeList()
    local bikeId = CONFIG.defaultBikeId
    if bikeId == "" and #bikeIds > 0 then bikeId = bikeIds[1] end
    pcall(function() MotorSpawnReq:FireServer("spawn", bikeId) end)
    addLog('spawn "' .. bikeId .. '"')
end

local lastRide = 0
local promptLogged = false
local rideAttempts = 0

local function isDriverPrompt(p)
    local name = p.Name:lower()
    local act = (p.ActionText or ""):lower()
    if name:find("passenger") or act:find("passenger") or act:find("penumpang") then return false end
    if name:find("driver") or name:find("drive") then return true end
    if act:find("drive") or act:find("ride as driver") then return true end
    return false
end

local function findDriverPrompt(bike)
    for _, v in ipairs(bike:GetDescendants()) do
        if v:IsA("ProximityPrompt") and isDriverPrompt(v) then return v end
    end
    local driveSeat = bike:FindFirstChild("DriveSeat", true)
    if driveSeat then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") and v.Enabled and v.Parent and v.Parent:IsA("BasePart") and isDriverPrompt(v) then
                local d = (v.Parent.Position - driveSeat.Position).Magnitude
                if d < 5 then return v end
            end
        end
    end
    return nil
end

local function tryRide()
    if os.clock() - lastRide < CONFIG.rideCooldown then return end
    lastRide = os.clock()
    local char = LP.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not humanoid or not hrp then return end
    local bike = findMyBike()
    if not bike then addLog("no bike") return end

    if lastSpawnAt > 0 and os.clock() - lastSpawnAt < CONFIG.spawnSettleTime then
        return
    end

    local driveSeat = bike:FindFirstChild("DriveSeat", true)
    if not driveSeat then addLog("no DriveSeat") return end

    if bike:GetAttribute("MSR_Fallen") == true then
        addLog("MSR_Fallen -> despawn + spawn")
        despawnBike()
        task.wait(CONFIG.despawnWait)
        lastMotorSpawn = 0
        tryMotorSpawn()
        return
    end

    local prompt = findDriverPrompt(bike)
    if not prompt then
        rideAttempts = rideAttempts + 1
        if rideAttempts % 4 == 0 then addLog("no driver prompt (#" .. rideAttempts .. ")") end
        return
    end
    if not promptLogged then
        promptLogged = true
        addLog("DriverPrompt: " .. prompt:GetFullName() .. " hold=" .. tostring(prompt.HoldDuration))
    end
    pcall(function()
        hrp.CFrame = CFrame.new(driveSeat.Position)
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
    local holdDur = prompt.HoldDuration or 0
    pcall(function() prompt:InputHoldBegin() end)
    task.delay(holdDur + CONFIG.holdBuffer, function()
        pcall(function() prompt:InputHoldEnd() end)
    end)
    if MotorSpawnRide then pcall(function() MotorSpawnRide:FireServer() end) end
    rideAttempts = rideAttempts + 1

    task.delay(holdDur + CONFIG.holdBuffer + 0.3, function()
        if humanoid.SeatPart then
            rideAttempts = 0
        end
    end)

    if rideAttempts >= CONFIG.maxRideAttempts then
        rideAttempts = 0
        promptLogged = false
        addLog("ride stuck " .. CONFIG.maxRideAttempts .. "x -> despawn + spawn")
        despawnBike()
        task.wait(CONFIG.despawnWait)
        lastMotorSpawn = 0
        tryMotorSpawn()
    end
end

local settleUntil = 0
local landedOnce = false

local function teleportToSafe()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not safePos then return false end
    releaseGas()
    local bike = findMyBike()
    local yaw = 0
    local bikeCF = getBikePivotCF(bike)
    if bikeCF then
        local look = bikeCF.LookVector
        yaw = math.atan2(look.X, look.Z)
    else
        local look = hrp.CFrame.LookVector
        yaw = math.atan2(look.X, look.Z)
    end
    local uprightCF = CFrame.new(safePos) * CFrame.Angles(0, yaw, 0)

    if bike then
        local ok = pcall(function() bike:PivotTo(uprightCF) end)
        if not ok then
            pcall(function()
                local root = bike.PrimaryPart or bike:FindFirstChildWhichIsA("BasePart", true)
                if root then
                    local offset = root.CFrame
                    for _, part in ipairs(bike:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CFrame = uprightCF * (offset:ToObjectSpace(part.CFrame))
                        end
                    end
                end
            end)
        end
    end

    if bike then
        local driveSeat = bike:FindFirstChild("DriveSeat", true)
        if driveSeat then
            pcall(function()
                hrp.CFrame = driveSeat.CFrame + Vector3.new(0, 2, 0)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end)
        else
            pcall(function()
                hrp.CFrame = uprightCF
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end

    settleUntil = os.clock() + CONFIG.settleAfterTP
    posCheckRef = nil
    lowSpeedSince = 0
    addLog(string.format("TP safe target: %.0f,%.0f,%.0f", safePos.X, safePos.Y, safePos.Z))
    return true
end

local lastShift = 0
local shiftLogged = false

local function tryShiftKey()
    if os.clock() - lastShift < CONFIG.shiftCooldown then return end
    lastShift = os.clock()
    if not shiftLogged then
        shiftLogged = true
        addLog("Shift via " .. CONFIG.shiftKey)
    end
    pcall(function() VirtualInputManager:SendKeyEvent(true, CONFIG.shiftKey, false, game) end)
    task.delay(0.08, function()
        pcall(function() VirtualInputManager:SendKeyEvent(false, CONFIG.shiftKey, false, game) end)
    end)
end

local lastForceGear = 0
local function forceGearOne(bike, gear)
    if not CONFIG.forceGear then return end
    if gear ~= 0 then return end
    if os.clock() - lastForceGear < CONFIG.forceGearRetry then return end
    lastForceGear = os.clock()
    tryShiftKey()
end

local function readRpSpeedKmh(bike)
    if not bike then return nil end
    local rp = bike:GetAttribute("MSR_RpSpeed")
    if rp then return rp * 0.9144 * CONFIG.speedX end
    return nil
end

local lastPos, lastPosCheck, noMoveSince = nil, 0, 0
local posCheckRef, posCheckAt = nil, 0
local lastStatus, initDone, startTime = 0, false, 0
local lastTeleportAt = 0
local deadSince = 0
local wasDead = false
local gearForcedLog = false
local lowSpeedSince = 0
local tpCount = 0
local ridingSince = 0

task.spawn(function()
    task.wait(1.5)
    initSafeField()
    scanGasButton()
    scanBikeList()
    initDone = true
    startTime = os.clock()
    updateUI()
end)

RunService.Heartbeat:Connect(function(dt)
    local ok, err = pcall(function()
        if not CONFIG.enabled then
            releaseGas()
            return
        end
        if not initDone then return end
        if os.clock() - lastGasScan > 2 then
            lastGasScan = os.clock()
            scanGasButton()
        end
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hrp or not humanoid then
            setSub("no char")
            releaseGas()
            return
        end

        if humanoid.Health <= 0 then
            if not wasDead then
                wasDead = true
                deadSince = os.clock()
                addLog("Mati -> despawn")
                despawnBike()
            end
            releaseGas()
            landedOnce = false
            rideAttempts = 0
            promptLogged = false
            lowSpeedSince = 0
            tpCount = 0
            posCheckRef = nil
            ridingSince = 0
            if os.clock() - deadSince > CONFIG.respawnWait then
                if char:FindFirstChild("HumanoidRootPart") and humanoid.Health > 0 then
                    wasDead = false
                    deadSince = 0
                    startTime = os.clock()
                    lastMotorSpawn = 0
                    addLog("Respawned")
                end
            end
            setSub("waiting respawn...")
            return
        elseif wasDead then
            wasDead = false
            deadSince = 0
            startTime = os.clock()
            landedOnce = false
            rideAttempts = 0
            promptLogged = false
            lowSpeedSince = 0
            tpCount = 0
            lastRide = 0
            lastMotorSpawn = 0
            posCheckRef = nil
            ridingSince = 0
            addLog("Hidup lagi — spawn baru")
        end

        local onBike = humanoid.SeatPart ~= nil
        if not onBike then
            releaseGas()

            -- FIX: kalau landedOnce=true tapi onBike=false (kluar dari motor)
            if landedOnce then
                addLog("kluar dari motor -> reset loop")
                landedOnce = false
                lastMotorSpawn = 0
                ridingSince = 0
            end

            ridingSince = ridingSince == 0 and os.clock() or ridingSince

            -- FIX: timeout stuck di "riding motor..."
            if os.clock() - ridingSince > CONFIG.ridingTimeout then
                addLog("timeout " .. CONFIG.ridingTimeout .. "s riding -> reset")
                ridingSince = 0
                lastMotorSpawn = 0
                despawnBike()
                task.wait(CONFIG.despawnWait)
                tryMotorSpawn()
                return
            end

            local bike = findMyBike()
            if not bike then
                setSub("spawning motor...")
                tryMotorSpawn()
                return
            else
                setSub("riding motor...")
                tryRide()
                return
            end
        end

        ridingSince = 0

        local bike = findMyBike()
        if not bike then setSub("no bike") return end

        if bike:GetAttribute("MSR_Fallen") == true then
            addLog("MSR_Fallen -> despawn + spawn")
            releaseGas()
            despawnBike()
            task.wait(CONFIG.despawnWait)
            lastMotorSpawn = 0
            tryMotorSpawn()
            return
        end

        if onBike and not landedOnce and safePos then
            landedOnce = true
            task.wait(0.3)
            teleportToSafe()
            return
        end

        local engineOn = bike:GetAttribute("MSR_EngineOn") == true
        local gear = bike:GetAttribute("MSR_Gear") or bike:GetAttribute("Gear") or 0
        local gv = findGearValue(bike)
        if gv then gear = gv.Value end

        if gear == 0 then
            forceGearOne(bike, gear)
            if not gearForcedLog then gearForcedLog = true addLog("Force gear 1") end
        elseif gear >= 1 then
            gearForcedLog = false
        end

        if CONFIG.autoShift and gear >= 1 and gear < CONFIG.targetGear then
            local rpm = bike:GetAttribute("MSR_Rpm") or bike:GetAttribute("Rpm") or 0
            if rpm >= CONFIG.shiftRPM then tryShiftKey() end
        end

        if os.clock() > settleUntil then
            if not gasHeld then
                pressGas()
                gasHeld = true
                lastGasPress = os.clock()
            elseif os.clock() - lastGasPress > CONFIG.gasInterval then
                pressGas()
                lastGasPress = os.clock()
            end
        end

        local vel = hrp.AssemblyLinearVelocity
        local flat = Vector3.new(vel.X, 0, vel.Z)
        local speed = flat.Magnitude
        local hrpKmh = speed * 3.6
        local rpKmh = readRpSpeedKmh(bike)
        local kmh = hrpKmh
        if rpKmh and rpKmh < kmh then kmh = rpKmh end

        local up = hrp.CFrame.UpVector
        if up.Y < 0.5 then
            local look = hrp.CFrame.LookVector
            local yaw = math.atan2(look.X, look.Z)
            local fixCF = CFrame.new(hrp.Position + Vector3.new(0, 2, 0)) * CFrame.Angles(0, yaw, 0)
            pcall(function()
                bike:PivotTo(fixCF)
                hrp.CFrame = fixCF
            end)
        end

        local isWarmup = os.clock() - startTime < CONFIG.warmupTime
        local isSettling = os.clock() < settleUntil

        if os.clock() - posCheckAt > CONFIG.lowSpeedDuration then
            posCheckAt = os.clock()
            if not posCheckRef then
                posCheckRef = hrp.Position
            else
                local moved = (hrp.Position - posCheckRef).Magnitude
                if moved < CONFIG.noPosMoveStud then
                    lowSpeedSince = os.clock() - CONFIG.lowSpeedDuration
                end
                posCheckRef = hrp.Position
            end
        end

        if not isWarmup and not isSettling then
            if kmh < CONFIG.lowSpeedKmh then
                if lowSpeedSince == 0 then lowSpeedSince = os.clock() end
                local lowDur = os.clock() - lowSpeedSince
                if lowDur > CONFIG.lowSpeedDuration then
                    lowSpeedSince = 0
                    tpCount = tpCount + 1
                    if tpCount > CONFIG.maxTPBeforeDespawn then
                        tpCount = 0
                        addLog("stuck " .. CONFIG.maxTPBeforeDespawn .. "x -> despawn+spawn")
                        releaseGas()
                        despawnBike()
                        task.wait(CONFIG.despawnWait)
                        lastMotorSpawn = 0
                        landedOnce = false
                        tryMotorSpawn()
                    else
                        addLog("speed " .. string.format("%.0f", kmh) .. " km/j -> TP #" .. tpCount)
                        lastTeleportAt = 0
                        teleportToSafe()
                    end
                end
            else
                lowSpeedSince = 0
                if kmh > 30 then tpCount = 0 end
            end
        end

        if os.clock() - lastStatus > 0.4 then
            lastStatus = os.clock()
            setSub(string.format("%.0f km/h · gear %s · %s", kmh, tostring(gear), engineOn and "engine on" or "engine off"))
        end
    end)
    if not ok then setSub("err: " .. tostring(err):sub(1, 24)) end
end)

updateUI()
addLog("script auto farm msr by RoizzTzy siap")
_G.RoizzTzy_AutoFarm = CONFIG
print("[RoizzTzy] siap")
