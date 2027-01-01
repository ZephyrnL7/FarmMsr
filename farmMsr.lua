-- script auto farm msr by RoizzTzy | Delta
-- v53: titik teleport tetap -669.05, 3.61, -12523.71 dari load.
-- Tambah slider ukuran UI pakai UIScale di frame utama Rayfield.

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local CONFIG = {
    enabled = false,
    startGear = 2,
    boostEnabled = true,
    lowPerf = false,
    ukuranUI = 85,
    spawnHeight = 2.5,
    titikTetap = Vector3.new(-669.05, 3.61, -12523.71),
    tpCheckDelay = 0.5,
    tpCheckMaxDriftY = 10,
    tpCheckMaxDriftXZ = 20,
    maxTpRecoveryAttempts = 3,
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
    logMax = 60,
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
    defaultBikeId = "y15nosrestroe",
    ridingTimeout = 8,
}

local MotorSpawnFolder = ReplicatedStorage:FindFirstChild("MotorSpawn")
local MotorSpawnReq = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("Request")
local MotorSpawnRide = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("Ride")
local MotorSpawnListFolder = MotorSpawnFolder and MotorSpawnFolder:FindFirstChild("List")
local MeterGear = ReplicatedStorage:FindFirstChild("MSR_MeterGear", true)

local safePos = CONFIG.titikTetap
local findMyBike
local tryShiftKey
local teleportToSafe
local aturUkuranUI

local logs = {}
local function addLog(msg)
    local t = os.date("%H:%M:%S")
    table.insert(logs, string.format("[%s] %s", t, msg))
    if #logs > CONFIG.logMax then table.remove(logs, 1) end
    print("[RoizzTzy] " .. msg)
end

-- ============ UI ============
local window = Rayfield:CreateWindow({
    name = "script auto farm msr by RoizzTzy",
    subtitle = "v53 · ukuran UI bisa diatur",
    sidebarLayout = true,
    configuration = {
        autoSave = true,
        autoLoad = true,
        fileName = "MSR_AutoFarm_RoizzTzy",
    },
})

local home = window:CreateTab({ name = "Home", icon = 93364949241311 })
local stats = window:CreateTab({ name = "Statistik", icon = 85925158736685 })
local fields = window:CreateTab({ name = "Pengaturan", icon = 100604009889706 })

home:CreateSection({ name = "Farm" })
home:CreateToggle({
    name = "Auto Farm NYALA/MATI",
    value = false,
    callback = function(enabled)
        CONFIG.enabled = enabled
        addLog("Auto farm = " .. tostring(enabled))
    end,
})
home:CreateSlider({
    name = "Gear Awal",
    range = { 1, 5 },
    increment = 1,
    value = CONFIG.startGear,
    callback = function(value)
        CONFIG.startGear = math.floor(value)
        addLog("Gear awal = " .. CONFIG.startGear)
    end,
})
home:CreateSlider({
    name = "Batas RPM Shift",
    range = { 8000, 14000 },
    increment = 200,
    value = CONFIG.shiftRPM,
    suffix = " rpm",
    callback = function(value)
        CONFIG.shiftRPM = math.floor(value)
    end,
})
home:CreateButton({
    name = "Dump MSR_Tune",
    callback = function()
        local bike = findMyBike and findMyBike()
        if not bike then addLog("motor gak ketemu") return end
        local raw = bike:GetAttribute("MSR_Tune")
        if type(raw) ~= "string" then addLog("MSR_Tune kosong") return end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and decoded then
            for k, v in pairs(decoded) do
                if type(v) == "table" then
                    print(k .. "=", table.concat(v, ","))
                else
                    print(k .. "=", tostring(v))
                end
            end
            addLog("MSR_Tune dumped ke console")
        end
    end,
})

home:CreateSection({ name = "Tampilan" })
home:CreateSlider({
    name = "Ukuran UI (%)",
    range = { 60, 120 },
    increment = 5,
    value = CONFIG.ukuranUI,
    suffix = " %",
    callback = function(value)
        CONFIG.ukuranUI = math.floor(value)
        if aturUkuranUI then
            aturUkuranUI(CONFIG.ukuranUI)
        end
    end,
})
home:CreateDropdown({
    name = "Mode Performa",
    options = { "Tinggi", "Sedang", "Rendah", "Sangat Rendah" },
    value = "Tinggi",
    callback = function(option)
        CONFIG.lowPerf = option ~= "Tinggi"
        if option == "Sangat Rendah" then
            pcall(function()
                Lighting.GlobalShadows = false
                Lighting.FogEnd = 9e9
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic end
                end
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
        elseif option == "Rendah" then
            pcall(function()
                Lighting.GlobalShadows = false
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
            end)
        elseif option == "Sedang" then
            pcall(function()
                Lighting.GlobalShadows = true
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level06
            end)
        else
            pcall(function()
                Lighting.GlobalShadows = true
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
            end)
        end
        addLog("Performa: " .. option)
    end,
})

stats:CreateSection({ name = "Sesi" })
local gearStat = stats:CreateStat({ name = "Gear Sekarang", value = 0 })
local speedStat = stats:CreateStat({ name = "Kecepatan km/jam", value = 0 })
local tpStat = stats:CreateStat({ name = "Jumlah TP", value = 0 })
local spawnStat = stats:CreateStat({ name = "Jumlah Spawn", value = 0 })

fields:CreateSection({ name = "Persiapan" })
fields:CreateToggle({
    name = "Mode Boost (MSR_SpeedX x 1.4)",
    value = CONFIG.boostEnabled,
    callback = function(enabled)
        CONFIG.boostEnabled = enabled
        addLog("Boost = " .. tostring(enabled))
    end,
})
fields:CreateInput({
    name = "ID Motor Default",
    placeholder = "y15nosrestroe",
    callback = function(text)
        if text and text ~= "" then
            CONFIG.defaultBikeId = text
            addLog("Motor default = " .. text)
        end
    end,
})
fields:CreateKeybind({
    name = "Shift Manual",
    value = Enum.KeyCode.LeftShift,
    callback = function()
        if tryShiftKey then tryShiftKey() end
    end,
})
fields:CreateSection({ name = "Info" })
fields:CreateButton({
    name = "Lihat Kredit",
    callback = function()
        window:Notify({
            title = "script auto farm msr by RoizzTzy",
            content = "v53 · ukuran UI bisa diatur",
            icon = 125823673784681,
        })
    end,
})

-- ============ UKURAN UI ============
local function cariScreenRayfield()
    local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetChildren()) do
                if d:IsA("ScreenGui") and d.Name:lower():find("rayfield") then
                    return d
                end
            end
        end
    end
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("ScreenGui") and d.Name:lower():find("rayfield") then
                    return d
                end
            end
        end
    end
    return nil
end

local function cariFrameUtama(sg)
    local kandidat = {}
    for _, v in ipairs(sg:GetDescendants()) do
        if v:IsA("Frame") and v.Visible then
            local p = v.Parent
            local dekatRoot = false
            if p == sg then
                dekatRoot = true
            elseif p and p:IsA("Frame") and p.Parent == sg then
                dekatRoot = true
            elseif p and p:IsA("Folder") then
                dekatRoot = true
            end
            if dekatRoot then
                local sz = v.AbsoluteSize
                if sz.X > 200 and sz.Y > 150 then
                    table.insert(kandidat, v)
                end
            end
        end
    end
    table.sort(kandidat, function(a, b)
        return (a.AbsoluteSize.X * a.AbsoluteSize.Y) > (b.AbsoluteSize.X * b.AbsoluteSize.Y)
    end)
    return kandidat[1]
end

aturUkuranUI = function(persen)
    local sg = cariScreenRayfield()
    if not sg then
        addLog("UI Rayfield belum ketemu")
        return false
    end
    local frame = cariFrameUtama(sg)
    if not frame then
        addLog("frame utama UI belum ketemu")
        return false
    end
    local skala = frame:FindFirstChildOfClass("UIScale")
    if not _G.RayfieldDasarSkala then
        _G.RayfieldDasarSkala = skala and skala.Scale or 1
    end
    if not skala then
        skala = Instance.new("UIScale")
        skala.Parent = frame
    end
    skala.Scale = _G.RayfieldDasarSkala * (persen / 100)
    return true
end

-- ============ HELPER ============
findMyBike = function()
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

local function cariTombolNama(names)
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

local gasBtn, gasHeld, lastGasPress = nil, false, 0
local lastGasScan = 0
local function scanGasButton()
    local b = cariTombolNama({"gas", "throttle", "accelerate", "cepat"})
    if b then gasBtn = b end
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

local lastDespawn, lastSpawnAt, spawnCount = 0, 0, 0
local function despawnBike()
    if lastSpawnAt > 0 and os.clock() - lastSpawnAt < CONFIG.protectSpawnTime then return end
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
    if not MotorSpawnReq then return end
    local bikeId = CONFIG.defaultBikeId
    if bikeId == "" and MotorSpawnListFolder then
        local first = MotorSpawnListFolder:GetChildren()[1]
        if first then bikeId = first.Name end
    end
    pcall(function() MotorSpawnReq:FireServer("spawn", bikeId) end)
    spawnCount = spawnCount + 1
    if spawnStat then spawnStat:Set(spawnCount) end
    addLog('spawn "' .. bikeId .. '"')
end

local lastRide, promptLogged, rideAttempts = 0, false, 0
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
    if not bike then addLog("motor gak ada") return end
    if lastSpawnAt > 0 and os.clock() - lastSpawnAt < CONFIG.spawnSettleTime then return end
    local driveSeat = bike:FindFirstChild("DriveSeat", true)
    if not driveSeat then return end
    if bike:GetAttribute("MSR_Fallen") == true then
        addLog("MSR_Fallen -> despawn + spawn")
        despawnBike()
        task.wait(CONFIG.despawnWait)
        lastMotorSpawn = 0
        tryMotorSpawn()
        return
    end
    local prompt = findDriverPrompt(bike)
    if not prompt then rideAttempts = rideAttempts + 1 return end
    if not promptLogged then
        promptLogged = true
        addLog("Prompt nyetir ketemu")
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
        if humanoid.SeatPart then rideAttempts = 0 end
    end)
    if rideAttempts >= CONFIG.maxRideAttempts then
        rideAttempts = 0
        promptLogged = false
        addLog("naik motor macet -> despawn + spawn")
        despawnBike()
        task.wait(CONFIG.despawnWait)
        lastMotorSpawn = 0
        tryMotorSpawn()
    end
end

-- ============ TELEPORT ============
local settleUntil = 0
local landedOnce = false
local tpRecoveryAttempts = 0
local pendingTpCheck = nil
local posCheckRef, posCheckAt = nil, 0
local lowSpeedSince = 0

teleportToSafe = function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not safePos then return false end
    releaseGas()
    local bike = findMyBike()
    local yaw = 0
    if bike and bike.PrimaryPart then
        local look = bike.PrimaryPart.CFrame.LookVector
        yaw = math.atan2(look.X, look.Z)
    else
        local look = hrp.CFrame.LookVector
        yaw = math.atan2(look.X, look.Z)
    end
    local uprightCF = CFrame.new(safePos) * CFrame.Angles(0, yaw, 0)
    if bike then pcall(function() bike:PivotTo(uprightCF) end) end
    pcall(function() hrp.CFrame = uprightCF end)
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
    pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)
    settleUntil = os.clock() + CONFIG.settleAfterTP
    posCheckRef = nil
    lowSpeedSince = 0
    pendingTpCheck = {
        expected = safePos,
        at = os.clock() + CONFIG.tpCheckDelay,
    }
    return true
end

local function handleTpCheck()
    if not pendingTpCheck then return end
    if os.clock() < pendingTpCheck.at then return end
    local check = pendingTpCheck
    pendingTpCheck = nil
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not check.expected then return end
    local driftY = hrp.Position.Y - check.expected.Y
    local dxz = Vector3.new(hrp.Position.X - check.expected.X, 0, hrp.Position.Z - check.expected.Z).Magnitude
    if math.abs(driftY) > CONFIG.tpCheckMaxDriftY or dxz > CONFIG.tpCheckMaxDriftXZ then
        tpRecoveryAttempts = tpRecoveryAttempts + 1
        addLog(string.format("TP meleset y=%.1f xz=%.1f percobaan=%d", driftY, dxz, tpRecoveryAttempts))
        if tpRecoveryAttempts >= CONFIG.maxTpRecoveryAttempts then
            tpRecoveryAttempts = 0
            addLog("TP recovery habis -> pakai titik yang sama")
            return
        end
        if safePos then teleportToSafe() end
    else
        tpRecoveryAttempts = 0
    end
end

local lastShift = 0
tryShiftKey = function()
    if os.clock() - lastShift < CONFIG.shiftCooldown then return end
    lastShift = os.clock()
    pcall(function() VirtualInputManager:SendKeyEvent(true, CONFIG.shiftKey, false, game) end)
    task.delay(0.08, function()
        pcall(function() VirtualInputManager:SendKeyEvent(false, CONFIG.shiftKey, false, game) end)
    end)
end

local lastForceGear = 0
local function forceGearOne(bike, gear)
    if not CONFIG.forceGear then return end
    if gear >= CONFIG.startGear then return end
    if os.clock() - lastForceGear < CONFIG.forceGearRetry then return end
    lastForceGear = os.clock()
    if MeterGear then
        pcall(function() MeterGear:FireServer(bike, CONFIG.startGear) end)
    end
    local shiftsNeeded = CONFIG.startGear - math.floor(gear or 0)
    for i = 1, math.min(shiftsNeeded, 4) do
        task.delay(i * 0.15, function() tryShiftKey() end)
    end
end

local function readRpSpeedKmh(bike)
    if not bike then return nil end
    local rp = bike:GetAttribute("MSR_RpSpeed")
    if rp then return rp * 0.9144 * CONFIG.speedX end
    return nil
end

local lastStatus, initDone, startTime = 0, false, 0
local deadSince = 0
local wasDead = false
local gearForcedLog = false
local tpCount = 0
local ridingSince = 0

task.spawn(function()
    task.wait(1.5)
    safePos = CONFIG.titikTetap
    scanGasButton()
    initDone = true
    startTime = os.clock()
    addLog("v53 siap. titik tetap dipakai, tap Auto Farm NYALA")
    task.delay(0.5, function()
        aturUkuranUI(CONFIG.ukuranUI)
    end)
    task.delay(2.0, function()
        aturUkuranUI(CONFIG.ukuranUI)
    end)
end)

RunService.Heartbeat:Connect(function()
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
            releaseGas()
            return
        end

        handleTpCheck()

        if humanoid.Health <= 0 then
            if not wasDead then
                wasDead = true
                deadSince = os.clock()
                addLog("mati -> despawn")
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
            pendingTpCheck = nil
            tpRecoveryAttempts = 0
            if os.clock() - deadSince > CONFIG.respawnWait then
                if char:FindFirstChild("HumanoidRootPart") and humanoid.Health > 0 then
                    wasDead = false
                    deadSince = 0
                    startTime = os.clock()
                    lastMotorSpawn = 0
                    addLog("respawn")
                end
            end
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
            pendingTpCheck = nil
            tpRecoveryAttempts = 0
            addLog("hidup lagi -> spawn baru")
        end

        local onBike = humanoid.SeatPart ~= nil
        if not onBike then
            releaseGas()
            if landedOnce then
                addLog("keluar dari motor -> reset")
                landedOnce = false
                lastMotorSpawn = 0
                ridingSince = 0
            end
            ridingSince = ridingSince == 0 and os.clock() or ridingSince
            if os.clock() - ridingSince > CONFIG.ridingTimeout then
                addLog("timeout naik motor -> reset")
                ridingSince = 0
                lastMotorSpawn = 0
                despawnBike()
                task.wait(CONFIG.despawnWait)
                tryMotorSpawn()
                return
            end
            local bike = findMyBike()
            if not bike then
                tryMotorSpawn()
                return
            else
                tryRide()
                return
            end
        end

        ridingSince = 0
        local bike = findMyBike()
        if not bike then return end

        if bike:GetAttribute("MSR_Fallen") == true then
            addLog("MSR_Fallen -> despawn + spawn")
            releaseGas()
            despawnBike()
            task.wait(CONFIG.despawnWait)
            lastMotorSpawn = 0
            tryMotorSpawn()
            return
        end

        if onBike and not landedOnce then
            landedOnce = true
            task.wait(0.3)
            teleportToSafe()
            return
        end

        local gear = bike:GetAttribute("MSR_Gear") or bike:GetAttribute("Gear") or 0
        local gv = findGearValue(bike)
        if gv then gear = gv.Value end

        if gear < CONFIG.startGear then
            forceGearOne(bike, gear)
            if not gearForcedLog then
                gearForcedLog = true
                addLog("paksa gear " .. CONFIG.startGear)
            end
        elseif gear >= CONFIG.startGear then
            gearForcedLog = false
        end

        if CONFIG.autoShift and gear >= CONFIG.startGear and gear < CONFIG.targetGear then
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
        local hrpKmh = flat.Magnitude * 3.6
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
                        addLog("macet -> despawn + spawn")
                        releaseGas()
                        despawnBike()
                        task.wait(CONFIG.despawnWait)
                        lastMotorSpawn = 0
                        landedOnce = false
                        tryMotorSpawn()
                    else
                        addLog("kecepatan " .. string.format("%.0f", kmh) .. " -> TP #" .. tpCount)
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
            if gearStat then gearStat:Set(gear) end
            if speedStat then speedStat:Set(math.floor(kmh)) end
            if tpStat then tpStat:Set(tpCount) end
        end
    end)
end)

addLog("v53 loaded. ukuran UI bisa digeser lewat slider.")
_G.RoizzTzy_AutoFarm = CONFIG
