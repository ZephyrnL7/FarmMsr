-- script auto farm msr by RoizzTzy | Delta
-- v72: Status Gear dihapus dari Home. Logika gear tetap E dulu lalu MeterGear.

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local MarketplaceService = game:GetService("MarketplaceService")
local ContentProvider = game:GetService("ContentProvider")
local LP = Players.LocalPlayer

-- ============ PING ANONIM ============
local PING_URL = "https://msr-counter.clap3xxxx.workers.dev/ping"
local COUNT_URL = "https://msr-counter.clap3xxxx.workers.dev/count"
local ID_FILE = "MSR_InstallId.txt"

local reqFn = request or http_request or (syn and syn.request)

local function ambilInstallId()
    local ok, id = pcall(function()
        if isfile and isfile(ID_FILE) then return readfile(ID_FILE) end
    end)
    if ok and type(id) == "string" and #id == 36 then return id end
    local baru = HttpService:GenerateGUID(false)
    pcall(function()
        if writefile then writefile(ID_FILE, baru) end
    end)
    return baru
end

local INSTALL_ID = ambilInstallId()

local function kirimPing()
    if not reqFn then return end
    pcall(function()
        reqFn({
            Url = PING_URL,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ id = INSTALL_ID }),
        })
    end)
end

local CONFIG = {
    enabled = false,
    startGear = 2,
    boostEnabled = true,
    lowPerf = false,
    ukuranUI = 100,
    spawnHeight = 2.5,
    titikTetap = Vector3.new(-669.05, 3.61, -12523.71),
    backgroundSheets = {
        "rbxassetid://129950976527795",
        "rbxassetid://113154599496672",
        "rbxassetid://102078524644350",
        "rbxassetid://79194136655386",
    },
    backgroundKolom = 4,
    backgroundBaris = 7,
    backgroundFps = 15,
    backgroundTransparansi = 0.2,
    backgroundLebar = 1024,
    backgroundTinggi = 1008,
    linkDiscord = "https://discord.gg/qPQpNFARf",
    linkTiktok = "https://tiktok.com/@frzvz",
    linkWhatsapp = "",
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
    forceGearRetry = 0.35,
    logMax = 100,
    respawnWait = 3,
    motorSpawnCooldown = 3.5,
    rideCooldown = 1.5,
    holdBuffer = 0.25,
    maxRideAttempts = 12,
    despawnWait = 1.5,
    spawnSettleTime = 2.5,
    protectSpawnTime = 5,
    speedX = 1.5,
    shiftKey = "E",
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
local bacaGear

local lastGearValue = 0
local lastSpeedValue = 0
local lastTpValue = 0
local lastGearSend = 0
local heartbeatErrorShown = false

local logs = {}
local function addLog(msg)
    local t = os.date("%H:%M:%S")
    table.insert(logs, string.format("[%s] %s", t, msg))
    if #logs > CONFIG.logMax then table.remove(logs, 1) end
    print("[RoizzTzy] " .. msg)
end

local function notif(judul, isi)
    pcall(function()
        WindUI:Notify({
            Title = judul,
            Content = isi,
            Duration = 4,
            Icon = "info",
        })
    end)
end

-- ============ WINDUI ============
pcall(function()
    WindUI:SetFont("rbxasset://fonts/families/PressStart2P.json")
end)

local Window = WindUI:CreateWindow({
    Title = "Auto Farm MSR [BETA]",
    Icon = "bike",
    Author = "ZephyrnL7",
    Folder = "MSR_AutoFarm",
    Size = UDim2.fromOffset(520, 420),
    Transparent = true,
    Theme = "Dark",
    SideBarWidth = 170,
    Background = "flow",
    KeySystem = false,
    OpenButton = { Title = "Open Menu", Enabled = true, Draggable = true, OnlyMobile = false },
    Topbar = { Height = 44, ButtonsType = "Mac" },
})

-- ============ TAB INFO ============
local Info = Window:Tab({ Title = "Info", Icon = "user", Desc = "halaman awal" })

local avatar = ""
pcall(function()
    avatar = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)

Info:Paragraph({
    Title = "Halo, " .. LP.DisplayName,
    Desc = string.format("@%s\nID: %d\nUmur akun: %d hari", LP.Name, LP.UserId, LP.AccountAge),
    Image = avatar,
    ImageSize = 48,
})

local statusServer = Info:Paragraph({ Title = "Status", Desc = "memuat..." })

local jumlahAktif = Info:Paragraph({ Title = "Pengguna aktif", Desc = "memuat..." })
Info:Paragraph({
    Title = "Info privasi",
    Desc = "Script ini mengirim ping anonim (ID acak per perangkat, tanpa nama atau UserId) untuk menghitung pengguna.",
})

local function ambilJumlah()
    if not reqFn then return end
    local ok, hasil = pcall(function()
        local r = reqFn({ Url = COUNT_URL, Method = "GET" })
        return HttpService:JSONDecode(r.Body)
    end)
    pcall(function()
        if ok and hasil and hasil.aktif then
            jumlahAktif:SetDesc("Aktif sekarang: " .. hasil.aktif)
        else
            jumlahAktif:SetDesc("gagal memuat")
        end
    end)
end

task.spawn(function()
    task.wait(2)
    kirimPing()
    ambilJumlah()
    while task.wait(300) do
        kirimPing()
        ambilJumlah()
    end
end)

do
    local frame, mulai = 0, os.clock()
    RunService.RenderStepped:Connect(function()
        frame = frame + 1
        local lewat = os.clock() - mulai
        if lewat < 1 then return end
        local fps = math.floor(frame / lewat + 0.5)
        frame, mulai = 0, os.clock()
        local ping = 0
        pcall(function()
            ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        pcall(function()
            statusServer:SetDesc(string.format("FPS: %d\nPing: %d ms\nPlayer: %d/%d",
                fps, ping, #Players:GetPlayers(), Players.MaxPlayers))
        end)
    end)
end

Info:Section({ Title = "Join Sosmed" })
for _, sosmed in ipairs({
    { "Discord", CONFIG.linkDiscord },
    { "TikTok", CONFIG.linkTiktok },
    { "WhatsApp", CONFIG.linkWhatsapp },
}) do
    local nama, link = sosmed[1], sosmed[2]
    if link ~= "" then
        Info:Button({
            Title = "Join " .. nama,
            Desc = "salin link",
            Callback = function()
                if setclipboard then
                    setclipboard(link)
                    notif(nama, "link disalin, paste di browser")
                else
                    notif(nama, link)
                end
            end,
        })
    end
end
task.defer(function() pcall(function() Info:Select() end) end)

local Home = Window:Tab({ Title = "Home", Icon = "house", Desc = "kontrol utama" })
local Pengaturan = Window:Tab({ Title = "Pengaturan", Icon = "settings", Desc = "setelan motor dan tampilan" })

Home:Section({ Title = "Farm" })
Home:Toggle({
    Title = "Auto Farm",
    Desc = "jalankan atau hentikan auto farm",
    Default = false,
    Callback = function(state)
        CONFIG.enabled = state
        addLog("Auto farm = " .. tostring(state))
        if state then
            local bike = findMyBike()
            if bike then
                tryShiftKey()
                lastGearSend = os.clock()
                addLog("tekan E saat toggle ON")
            end
        end
    end,
})
Home:Slider({
    Title = "Gear Awal",
    Desc = "gear yang dipaksa setelah naik motor",
    Value = { Min = 1, Max = 5, Default = CONFIG.startGear },
    Callback = function(value)
        CONFIG.startGear = math.floor(value)
        addLog("Gear awal = " .. CONFIG.startGear)
    end,
})
Home:Slider({
    Title = "Batas RPM Shift",
    Desc = "RPM untuk pindah gear otomatis",
    Value = { Min = 8000, Max = 14000, Default = CONFIG.shiftRPM },
    Callback = function(value)
        CONFIG.shiftRPM = math.floor(value)
    end,
})
Home:Button({
    Title = "Tes Tekan E",
    Desc = "kirim tombol E sekali",
    Callback = function()
        local bike = findMyBike()
        if not bike then addLog("motor gak ketemu") return end
        local sebelum = bacaGear(bike)
        addLog("tes E, sebelum=" .. tostring(sebelum))
        tryShiftKey()
        task.delay(0.4, function()
            local b2 = findMyBike()
            local sesudah = b2 and bacaGear(b2) or -1
            addLog("tes E, sesudah=" .. tostring(sesudah))
        end)
    end,
})
Home:Button({
    Title = "Dump MSR_Tune",
    Desc = "cetak isi tune motor ke console",
    Callback = function()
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
Home:Button({
    Title = "Lihat Status",
    Desc = "tampilkan gear, kecepatan, dan jumlah TP",
    Callback = function()
        local isi = string.format("gear=%d | speed=%.0f km/jam | TP=%d", lastGearValue, lastSpeedValue, lastTpValue)
        notif("Status", isi)
        addLog("Status: " .. isi)
    end,
})

Pengaturan:Section({ Title = "Persiapan" })
Pengaturan:Toggle({
    Title = "Mode Boost (MSR_SpeedX x 1.4)",
    Desc = "pengali kecepatan RPM",
    Default = CONFIG.boostEnabled,
    Callback = function(state)
        CONFIG.boostEnabled = state
        addLog("Boost = " .. tostring(state))
    end,
})
Pengaturan:Input({
    Title = "ID Motor Default",
    Desc = "nama motor yang dipakai saat spawn",
    Value = "",
    Placeholder = "y15nosrestroe",
    Callback = function(text)
        if text and text ~= "" then
            CONFIG.defaultBikeId = text
            addLog("Motor default = " .. text)
        end
    end,
})
Pengaturan:Keybind({
    Title = "Shift Manual",
    Desc = "tombol pindah gear manual",
    Value = "E",
    Callback = function()
        if tryShiftKey then tryShiftKey() end
    end,
})
Pengaturan:Section({ Title = "Tampilan" })
local function aturTransparansi(nilai)
    CONFIG.backgroundTransparansi = nilai
    WindUI.TransparencyValue = nilai
    local wadah = _G.MSR_BackgroundLabel
    if wadah then
        for _, label in ipairs(wadah:GetChildren()) do
            if label:IsA("ImageLabel") and label.ImageTransparency < 1 then
                label.ImageTransparency = nilai
            end
        end
    end
    local main = Window.UIElements and Window.UIElements.Main
    local latar = main and main:FindFirstChild("Background")
    if latar then latar.ImageTransparency = nilai end
end
Pengaturan:Slider({
    Title = "Transparansi (%)",
    Desc = "makin besar makin tembus pandang",
    Value = { Min = 0, Max = 90, Default = math.floor(CONFIG.backgroundTransparansi * 100) },
    Callback = function(value)
        aturTransparansi(math.floor(value) / 100)
    end,
})
Pengaturan:Slider({
    Title = "Ukuran UI (%)",
    Desc = "geser buat kecilin atau besarin jendela",
    Value = { Min = 60, Max = 120, Default = CONFIG.ukuranUI },
    Callback = function(value)
        CONFIG.ukuranUI = math.floor(value)
        if aturUkuranUI then aturUkuranUI(CONFIG.ukuranUI) end
    end,
})
Pengaturan:Dropdown({
    Title = "Mode Performa",
    Desc = "atur kualitas grafis game",
    Values = { "Tinggi", "Sedang", "Rendah", "Sangat Rendah" },
    Value = "Tinggi",
    Callback = function(option)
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

Pengaturan:Section({ Title = "Info" })
Pengaturan:Button({
    Title = "Lihat Kredit",
    Desc = "info script",
    Callback = function()
        notif("auto farm msr by ZephyrnL7", "v72 WindUI")
    end,
})

-- ============ BACKGROUND ANIMASI ============
local function pasangBackground()
    local main = Window.UIElements and Window.UIElements.Main
    local latar = main and main:WaitForChild("Background", 10)
    if not latar then
        addLog("lapisan background WindUI tidak ketemu")
        return
    end

    if _G.MSR_BackgroundLabel then
        pcall(function() _G.MSR_BackgroundLabel:Destroy() end)
    end

    local kolom, baris = CONFIG.backgroundKolom, CONFIG.backgroundBaris
    local perSheet = kolom * baris
    local total = perSheet * #CONFIG.backgroundSheets
    local fw = math.floor(CONFIG.backgroundLebar / kolom)
    local fh = math.floor(CONFIG.backgroundTinggi / baris)

    local wadah = Instance.new("Frame")
    wadah.Name = "BackgroundAnimasiCustom"
    wadah.Size = UDim2.new(1, 0, 1, 0)
    wadah.BackgroundTransparency = 1

    local labels = {}
    for n, id in ipairs(CONFIG.backgroundSheets) do
        local label = Instance.new("ImageLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Image = id
        label.ImageTransparency = n == 1 and CONFIG.backgroundTransparansi or 1
        label.ScaleType = Enum.ScaleType.Crop
        label.ImageRectSize = Vector2.new(fw, fh)

        local sudut = Instance.new("UICorner")
        sudut.CornerRadius = UDim.new(0, 16)
        sudut.Parent = label

        label.Parent = wadah
        labels[n] = label
    end

    wadah.Parent = latar
    _G.MSR_BackgroundLabel = wadah
    WindUI.TransparencyValue = CONFIG.backgroundTransparansi
    latar.ImageTransparency = CONFIG.backgroundTransparansi

    task.spawn(function()
        pcall(function() ContentProvider:PreloadAsync(labels) end)
        local aktif = labels[1]
        local mulai = os.clock()
        while _G.MSR_BackgroundLabel == wadah and wadah.Parent do
            local idx = math.floor((os.clock() - mulai) * CONFIG.backgroundFps) % total
            local label = labels[math.floor(idx / perSheet) + 1]
            local f = idx % perSheet
            label.ImageRectOffset = Vector2.new((f % kolom) * fw, math.floor(f / kolom) * fh)
            if label ~= aktif then
                label.ImageTransparency = CONFIG.backgroundTransparansi
                aktif.ImageTransparency = 1
                aktif = label
            end
            task.wait()
        end
    end)
    addLog("background animasi dipasang")
end

-- ============ UKURAN UI ============
aturUkuranUI = function(persen)
    local w = math.floor(520 * persen / 100)
    local h = math.floor(420 * persen / 100)
    local ok = pcall(function()
        if Window.SetSize then
            Window:SetSize(UDim2.fromOffset(w, h))
        elseif Window.Resize then
            Window:Resize(UDim2.fromOffset(w, h))
        elseif Window.SetWindowSize then
            Window:SetWindowSize(UDim2.fromOffset(w, h))
        end
    end)
    if not ok then
        addLog("ukuran UI gagal diubah")
    end
    return ok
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

bacaGear = function(bike)
    if not bike then return 0 end
    local attr = bike:GetAttribute("MSR_Gear")
    if attr ~= nil then return tonumber(attr) or 0 end
    local attr2 = bike:GetAttribute("Gear")
    if attr2 ~= nil then return tonumber(attr2) or 0 end
    local values = bike:FindFirstChild("Values")
    if values then
        local gv = values:FindFirstChild("Gear")
        if gv and (gv:IsA("IntValue") or gv:IsA("NumberValue")) then
            return tonumber(gv.Value) or 0
        end
    end
    return 0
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
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    end)
    task.delay(0.06, function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        end)
    end)
end

local lastForceGear = 0
local function paksaGear(bike, gearSekarang)
    if not CONFIG.forceGear then return end
    if not bike then return end
    if gearSekarang >= CONFIG.startGear then return end
    if os.clock() - lastForceGear < CONFIG.forceGearRetry then return end
    lastForceGear = os.clock()

    if gearSekarang <= 0 then
        tryShiftKey()
        lastGearSend = os.clock()
        return
    end

    if MeterGear then
        pcall(function()
            MeterGear:FireServer(bike, CONFIG.startGear)
        end)
        lastGearSend = os.clock()
    end

    local kurang = CONFIG.startGear - math.floor(gearSekarang or 0)
    if kurang > 0 then
        for i = 1, math.min(kurang, 3) do
            task.delay(i * 0.15, function()
                tryShiftKey()
            end)
        end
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
    addLog("v72 WindUI siap")
    task.delay(0.5, function()
        aturUkuranUI(CONFIG.ukuranUI)
    end)
    task.delay(0.5, pasangBackground)
end)

task.spawn(function()
    while task.wait(0.35) do
        local ok, err = pcall(function()
            local bike = findMyBike()
            local char = LP.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            local onBike = humanoid and humanoid.SeatPart ~= nil
            local gear = bike and bacaGear(bike) or -1
            if CONFIG.enabled and onBike and bike then
                if gear < CONFIG.startGear then
                    paksaGear(bike, gear)
                end
            end
        end)
        if not ok then
            if not heartbeatErrorShown then
                heartbeatErrorShown = true
                addLog("loop gear error: " .. tostring(err))
            end
        end
    end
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
            task.delay(0.4, function()
                local b2 = findMyBike()
                if b2 then paksaGear(b2, bacaGear(b2)) end
            end)
            return
        end

        local gear = bacaGear(bike)
        lastGearValue = gear

        if gear < CONFIG.startGear then
            paksaGear(bike, gear)
            if not gearForcedLog then
                gearForcedLog = true
                addLog("paksa gear ke " .. tostring(CONFIG.startGear) .. " dari " .. tostring(gear))
            end
        else
            gearForcedLog = false
        end

        if CONFIG.autoShift and gear >= CONFIG.startGear and gear < CONFIG.targetGear then
            local rpm = bike:GetAttribute("MSR_Rpm") or bike:GetAttribute("Rpm") or 0
            if rpm >= CONFIG.shiftRPM then
                tryShiftKey()
            end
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
        lastSpeedValue = kmh
        lastTpValue = tpCount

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
    end)
    if not ok and not heartbeatErrorShown then
        heartbeatErrorShown = true
        addLog("Heartbeat error: " .. tostring(err))
    end
end)

addLog("v72 loaded")
_G.RoizzTzy_AutoFarm = CONFIG
