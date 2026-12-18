-- ==============================================================================
-- Title: ICLAL CODE v3.5 (Xeno & Urban Reload Edition) — By Natox
-- Architecture:
--   - Zero-Lag Drawing/Fallback 2D Box ESP + Separated Chams (Diamond/Galaxy/Self)
--   - Vehicle ESP & Chams (Cached Workspace Vehicle Scanner)
--   - Camera+1 Bound Aimbot (True 0-Smooth Rage Lock + 1..10 Legit + All Mouse Keys)
--   - Dedicated Anti-Aim Tab (Backward / Right / Left / Mevlana 360 / Jitter)
--   - Urban Reload Movement & Instant Teleport Bypasses (Zero BodyMovers)
--   - Opaque Black/White Minimalist UI with Collapsible Sections & Settings
-- ==============================================================================

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local cloneref = (type(cloneref) == "function") and cloneref or function(obj) return obj end
local function SafeService(name)
    local ok, svc = pcall(function() return cloneref(game:GetService(name)) end)
    if ok and svc then return svc end
    return nil
end

local Players = SafeService("Players") or game:GetService("Players")
local RunService = SafeService("RunService") or game:GetService("RunService")
local UserInputService = SafeService("UserInputService") or game:GetService("UserInputService")
local Workspace = SafeService("Workspace") or game:GetService("Workspace")
local CoreGui = SafeService("CoreGui")
local HttpService = SafeService("HttpService") or game:GetService("HttpService")

local function GetExecutorName()
    local fn = identifyexecutor or getexecutorname
    if type(fn) == "function" then
        local ok, name = pcall(fn)
        if ok and type(name) == "string" then
            return name
        end
    end
    return "Standard"
end
local ExecutorName = GetExecutorName()
local IsXeno = ExecutorName:lower():find("xeno") ~= nil

local LocalPlayer = Players.LocalPlayer
local lpWait = 0
while not LocalPlayer and lpWait < 100 do
    task.wait(0.1)
    lpWait = lpWait + 1
    LocalPlayer = Players.LocalPlayer
end
if not LocalPlayer then
    warn("[ICLAL CODE] LocalPlayer bulunamadı.")
    return
end

local Camera = Workspace.CurrentCamera or Workspace:FindFirstChildOfClass("Camera")

-- -----------------------------------------------------------------------------
-- LIFECYCLE & CONNECTIONS
-- -----------------------------------------------------------------------------
local ScriptActive = true
local Connections = {}
local function TrackConn(conn)
    if conn then
        table.insert(Connections, conn)
    end
    return conn
end

-- -----------------------------------------------------------------------------
-- ENGINE ADDONS — MUST BE DEFINED BEFORE HOOKS (CRITICAL FIX)
-- -----------------------------------------------------------------------------
local EngineAddons = {
    OrigFOV = nil,
    OrigCamMode = nil,
    OrigMinZoom = nil,
    OrigMaxZoom = nil,
    WallQuerySaved = {},
    WallPassActive = false,
    FpsSavedParts = {},
    FpsSavedEffects = {},
    FpsSavedLighting = nil,
    FpsSavedDecoration = nil,
    FpsSavedQuality = nil,
    FpsTaskGen = 0,
    FpsAddedConn = nil,
    SavedToolValues = {},
    SavedToolAttrs = {},
    SavedGcWeaponFields = {},
    GcWeaponLookup = setmetatable({}, { __mode = "k" }),
    SavedStaminaValues = {},
    StaminaValueTargets = {},
    SavedStaminaAttrs = {},
    SavedGcStaminaFields = {},
    GcStaminaLookup = setmetatable({}, { __mode = "k" }),
    GcStaminaLive = {},
    StaminaConns = {},
    GcScanGen = 0,
    LastGcScan = 0,
    LastStaminaTick = 0,
    LastGunTick = 0,
    LastWallTick = 0,
    PrevCamPitch = nil,
    PrevCamYaw = nil,
    PrevCamRot = nil,
    FireAnimConns = {},
    SavedShakeGc = {},
    ShakeScanGen = 0,
    SetFireShake = nil,
    StreamWarned = false,
    WorldSaved = nil,
    WorldCC = nil,
    WorldAtmo = nil,
    WorldSkyDome = nil,
    WorldSkyFlag = nil,
    WorldSkyWalls = {},
    WorldFogConns = {},
    WallTaskGen = 0,
    WallAddedConn = nil,
    WorldSnowTaskGen = 0,
    WorldSnowConn = nil,
    WorldCloudConn = nil,
    LearnedDrinkWalkSpeed = nil,
    OrigWalkSpeed = nil,
    LastMovePos = nil,
    RadarPauseUntil = 0,
    AntiAimRandDeg = 0,
    AntiAimRandTick = 0,
    ApplyAntiAim = nil,
    LastHbSize = nil,
    LastHbVec = nil,
    SetWatermarkVisible = nil,
    AfkScanGen = 0,
    AfkFireGen = 0,
    AfkRmbGen = 0,
    AfkEGen = 0,
    AfkNpcList = {},
    AfkNpcConn = nil,
    AfkTargetPart = nil,
    AfkTargetHum = nil,
    AfkTargetModel = nil,
    AfkTriggerFiring = false,
    AfkForceMouse1 = false,
    AfkForceMouse2 = false,
    AfkMouseHeld = false,
    AfkMouse2Held = false,
    AfkKeyEHeld = false,
    AfkFarmStatus = "NPC Aimbot: Kapalı",
    AfkFireStatus = "Oto Sıkma: Kapalı",
    AfkEStatus = "E Durumu: Kapalı",
    AfkStatusLabel = nil,
    AfkFireStatusLabel = nil,
    AfkEStatusLabel = nil,
    SyncAfkScanner = nil,
    SetAfkTrigger = nil,
    SetAfkAutoRightClick = nil,
    SetAfkAutoE = nil,
    ProcessAfkAim = nil,
    StopAfkAll = nil
}

-- -----------------------------------------------------------------------------
-- CONFIGURATION REGISTRY
-- -----------------------------------------------------------------------------
local DefaultConfig = {
    Aimbot = {
        Enabled = false,
        Mode = "Camera",
        AimPart = "Head",
        KeyType = "Mouse",
        MouseBtn = "RMB",
        KeyCodeName = "E",
        KeyName = "RMB",
        FOV = 180,
        DrawFOV = false,
        Smoothness = 0,
        WallCheck = false,
        TeamCheck = false
    },
    MagicBullet = {
        Enabled = false,
        Wallbang = true,
        FOV = 260,
        SnapFallback = true,
        HitboxExpander = false,
        HitboxSize = 8
    },
    ESP = {
        Enabled = false,
        BoxMode = "3D Sabit",
        Boxes = true,
        HealthBar = true,
        Names = true,
        Tracers = false,
        TeamCheck = false,
        BoxColor = {255, 255, 255},
        Chams = true,
        ChamsMode = "Highlight",
        DiamondShine = true,
        GalaxyMode = "Kapalı",
        ChamsR = 0,
        ChamsG = 225,
        ChamsB = 255,
        SelfChams = false,
        SelfGalaxySync = true,
        SelfMaterial = "ForceField",
        SelfR = 0,
        SelfG = 225,
        SelfB = 255,
        VehicleESP = false,
        VehicleChams = false,
        VehicleGalaxySync = false,
        VehicleColor = {255, 195, 65}
    },
    Movement = {
        SpeedEnabled = false,
        SpeedValue = 28,
        SpeedMode = "Hybrid",
        AntiRadar = true,
        SuperJump = false,
        JumpPower = 72,
        AirJump = false,
        FlyEnabled = false,
        FlySpeed = 42,
        FlyKeyName = "X",
        NoClip = false
    },
    Teleport = {
        SelectedPlayer = nil,
        TpMode = "Anında",
        StepSpeed = 240,
        RoofFollow = false,
        HoverHeight = 2.0,
        HoverBack = 5.5
    },
    AntiAim = {
        Enabled = false,
        Mode = "Ters Durma",
        CustomYaw = 180,
        SpinSpeed = 35,
        JitterAngle = 75
    },
    Misc = {
        Invisible = false,
        InvisKeyName = "V",
        Godmode = false,
        GodmodeKeyName = "G"
    },
    View = {
        FovEnabled = false,
        FOV = 75,
        AspectEnabled = false,
        AspectRatio = 1.0,
        Perspective = "Varsayılan",
        ThirdPersonDist = 14
    },
    Extras = {
        StreamProof = false,
        FpsBoost = false,
        NoRecoil = false,
        NoSpread = false,
        NoFireShake = false,
        NoStamina = false,
        NoStaminaSpeed = 1.25,
        Watermark = true
    },
    World = {
        RemoveClouds = false,
        DisableSnow = false,
        SkyTheme = "Normal",
        SkyColor = {115, 185, 255},
        CustomTimeEnabled = false,
        ClockTime = 14.0,
        DisableFog = false,
        Fullbright = false,
        Brightness = 2.0,
        Saturation = 0.0
    },
    AFK = {
        Enabled = false,
        KeyType = "Mouse",
        MouseBtn = "RMB",
        KeyCodeName = "E",
        KeyName = "RMB",
        Mode = "Camera",
        AimPart = "Head",
        Smoothness = 0,
        FOV = 180,
        DrawFOV = false,
        WallCheck = false,
        MaxDistance = 600,
        TriggerEnabled = false,
        TriggerMode = "Tuşa Basınca",
        TriggerKeyType = "Mouse",
        TriggerMouseBtn = "RMB",
        TriggerKeyCodeName = "E",
        TriggerKeyName = "RMB",
        FireStyle = "Seri Tık (Her Silah)",
        AutoRightClickEnabled = false,
        AutoEEnabled = false
    },
    Theme = {
        MainBg = {9, 9, 11},
        SidebarBg = {13, 13, 16},
        Accent = {255, 255, 255},
        Text = {255, 255, 255}
    }
}

local function DeepCopy(tbl)
    local out = {}
    for k, v in pairs(tbl) do
        out[k] = (type(v) == "table") and DeepCopy(v) or v
    end
    return out
end
local Config = DeepCopy(DefaultConfig)

local MouseVirtualKeys = {
    LMB = 0x01,
    RMB = 0x02,
    MMB = 0x04,
    MB4 = 0x05,
    MB5 = 0x06
}

local function SafeMouseEnum(name)
    if name == "LMB" then return Enum.UserInputType.MouseButton1 end
    if name == "RMB" then return Enum.UserInputType.MouseButton2 end
    if name == "MMB" then return Enum.UserInputType.MouseButton3 end
    if name == "MB4" then
        local ok, val = pcall(function() return Enum.UserInputType.MouseButton4 end)
        return ok and val or nil
    end
    if name == "MB5" then
        local ok, val = pcall(function() return Enum.UserInputType.MouseButton5 end)
        return ok and val or nil
    end
    return nil
end

local function SafeKeyEnum(name, fallback)
    if type(name) ~= "string" then return fallback end
    local ok, kc = pcall(function() return Enum.KeyCode[name] end)
    if ok and kc then return kc end
    return fallback
end

-- -----------------------------------------------------------------------------
-- SAFE GUI PARENTING
-- -----------------------------------------------------------------------------
local function CleanupOldGui(container, keepGui)
    if typeof(container) ~= "Instance" then return end
    pcall(function()
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("ScreenGui") and (child.Name == "ICLAL_Code_Noir" or child.Name == "Cilveli_Hub_Noir" or child.Name == "Allah_Hub_Noir") and child ~= keepGui then
                child:Destroy()
            end
        end
    end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ICLAL_Code_Noir"
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = true
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999

local function TryParentGui(gui, candidate)
    if typeof(candidate) ~= "Instance" then return false end
    local ok = pcall(function()
        CleanupOldGui(candidate, gui)
        gui.Parent = candidate
    end)
    return ok and gui.Parent == candidate
end

local function SafeParent(gui)
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" and hui ~= game then
            local renderable = (not IsXeno)
                or (CoreGui and (hui == CoreGui or hui:IsDescendantOf(CoreGui)))
                or hui:IsDescendantOf(LocalPlayer)
                or hui:IsA("BasePlayerGui")
            if renderable and TryParentGui(gui, hui) then
                return true
            end
        end
    end
    if CoreGui and TryParentGui(gui, CoreGui) then return true end
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        local ok, pg = pcall(function() return LocalPlayer:WaitForChild("PlayerGui", 10) end)
        if ok then playerGui = pg end
    end
    if playerGui and TryParentGui(gui, playerGui) then return true end
    return false
end

if not SafeParent(ScreenGui) then
    warn("[ICLAL CODE] ScreenGui konteynere eklenemedi.")
end

-- -----------------------------------------------------------------------------
-- KARAKTER BYPASS & MAGIC BULLET
-- -----------------------------------------------------------------------------
local function ApplyCharacterBypasses(_char)
end

local MetamethodHookActive = false

local function GetBestMagicTarget(cam)
    if not cam then return nil end
    local aimOrigin = (UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
        and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
        or UserInputService:GetMouseLocation()
    local maxFov = Config.MagicBullet.FOV or Config.Aimbot.FOV
    local bestPart = nil
    local bestDist = maxFov

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character.Parent then
            local teamOk = (not Config.Aimbot.TeamCheck) or (p.Team ~= LocalPlayer.Team)
            if teamOk then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if (not hum) or (hum.Health > 0) then
                    local partName = Config.Aimbot.AimPart
                    local part = p.Character:FindFirstChild(partName)
                        or p.Character:FindFirstChild("Head")
                        or p.Character:FindFirstChild("HumanoidRootPart")
                        or p.Character:FindFirstChild("Torso")
                    if part and part:IsA("BasePart") then
                        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen and sp.Z > 0 then
                            local dist = (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude
                            if dist <= bestDist then
                                bestDist = dist
                                bestPart = part
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

pcall(function()
    local hasCheckcaller = (type(checkcaller) == "function")
    local hasNamecallMethod = (type(getnamecallmethod) == "function")
    local hasHookMeta = (type(hookmetamethod) == "function")
    local hasRawMeta = (type(getrawmetatable) == "function" and type(setreadonly) == "function" and type(newcclosure) == "function")
    if not (hasCheckcaller and hasNamecallMethod and (hasHookMeta or hasRawMeta)) then
        return
    end

    local wrap = (type(newcclosure) == "function") and newcclosure or function(f) return f end
    local rawMetatable = hasRawMeta and getrawmetatable(game) or nil

    local oldIndex, oldNamecall
    local function IndexHook(self, key)
        if ScriptActive and typeof(self) == "Instance" and not checkcaller() then
            if Config.Misc.Godmode then
                local okHum, isHum = pcall(game.IsA, self, "Humanoid")
                if okHum and isHum then
                    if key == "Health" or key == "health" then
                        local maxH = oldIndex(self, "MaxHealth")
                        return (type(maxH) == "number" and maxH > 0) and maxH or 100
                    end
                    if key == "TakeDamage" or key == "BreakJoints" then
                        return function() end
                    end
                end
            end
            if Config.MagicBullet.Enabled and (key == "Hit" or key == "Target") then
                local cam = Workspace.CurrentCamera or Camera
                local targetPart = GetBestMagicTarget(cam)
                if targetPart then
                    if key == "Hit" then return targetPart.CFrame end
                    if key == "Target" then return targetPart end
                end
            end
        end
        return oldIndex(self, key)
    end

    local function NamecallHook(self, ...)
        local method = getnamecallmethod() or ""
        if ScriptActive and typeof(self) == "Instance" and not checkcaller() then
            if Config.Misc.Godmode and (method == "TakeDamage" or method == "BreakJoints") then
                return nil
            end
            if (EngineAddons.AfkForceMouse1 or EngineAddons.AfkForceMouse2) and method == "IsMouseButtonPressed" then
                local okIsUis, isUis = pcall(game.IsA, self, "UserInputService")
                if okIsUis and isUis then
                    local args = {...}
                    if EngineAddons.AfkForceMouse1 and args[1] == Enum.UserInputType.MouseButton1 then
                        return true
                    end
                    if EngineAddons.AfkForceMouse2 and args[1] == Enum.UserInputType.MouseButton2 then
                        return true
                    end
                end
            end
            if method == "FireServer" or method == "InvokeServer" then
                local name = tostring(oldIndex and oldIndex(self, "Name") or ""):lower()
                if name:find("ban") or name:find("kick") or name:find("anticheat") or name:find("exploit") or name:find("telemetry") then
                    return nil
                end
            end
            -- CRITICAL FIX: Only hijack raycasts when firing (LMB pressed) to not break camera
            if (Config.MagicBullet.Enabled or Config.Extras.NoSpread)
                and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                local cam = Workspace.CurrentCamera or Camera
                local okIsWs, isWs = pcall(game.IsA, self, "Workspace")
                local isWorkspace = (self == workspace) or (okIsWs and isWs)
                if isWorkspace and method == "Raycast" then
                    local args = {...}
                    local origin, direction, params = args[1], args[2], args[3]
                    if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                        if Config.MagicBullet.Enabled then
                            local targetPart = GetBestMagicTarget(cam)
                            if targetPart then
                                local toTarget = targetPart.Position - origin
                                if toTarget.Magnitude > 0.1 then
                                    local dirUnit = toTarget.Unit
                                    if Config.MagicBullet.Wallbang then
                                        local fakeOrigin = targetPart.Position - (dirUnit * 2)
                                        local fakeDir = dirUnit * 8
                                        local safeParams = RaycastParams.new()
                                        safeParams.FilterType = Enum.RaycastFilterType.Exclude
                                        safeParams.FilterDescendantsInstances = LocalPlayer.Character and {LocalPlayer.Character} or {}
                                        return oldNamecall(self, fakeOrigin, fakeDir, safeParams)
                                    else
                                        return oldNamecall(self, origin, dirUnit * direction.Magnitude, params)
                                    end
                                end
                            end
                        elseif Config.Extras.NoSpread and cam and direction.Magnitude > 5 then
                            local aimPt = cam.CFrame.Position + (cam.CFrame.LookVector * 500)
                            local toAim = (aimPt - origin)
                            if toAim.Magnitude > 1 and direction.Unit:Dot(toAim.Unit) > 0.92 then
                                return oldNamecall(self, origin, toAim.Unit * direction.Magnitude, params)
                            end
                        end
                    end
                elseif isWorkspace and (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist") then
                    local args = {...}
                    local ray = args[1]
                    if typeof(ray) == "Ray" then
                        if Config.MagicBullet.Enabled then
                            local targetPart = GetBestMagicTarget(cam)
                            if targetPart then
                                local toTarget = targetPart.Position - ray.Origin
                                if toTarget.Magnitude > 0.1 then
                                    local dirUnit = toTarget.Unit
                                    if Config.MagicBullet.Wallbang then
                                        args[1] = Ray.new(targetPart.Position - (dirUnit * 2), dirUnit * 8)
                                        if method == "FindPartOnRayWithWhitelist" then
                                            return oldNamecall(workspace, args[1], {targetPart.Parent})
                                        end
                                        return oldNamecall(self, table.unpack(args))
                                    else
                                        args[1] = Ray.new(ray.Origin, dirUnit * ray.Direction.Magnitude)
                                        return oldNamecall(self, table.unpack(args))
                                    end
                                end
                            end
                        elseif Config.Extras.NoSpread and cam and ray.Direction.Magnitude > 5 then
                            local aimPt = cam.CFrame.Position + (cam.CFrame.LookVector * 500)
                            local toAim = (aimPt - ray.Origin)
                            if toAim.Magnitude > 1 and ray.Direction.Unit:Dot(toAim.Unit) > 0.92 then
                                args[1] = Ray.new(ray.Origin, toAim.Unit * ray.Direction.Magnitude)
                                return oldNamecall(self, table.unpack(args))
                            end
                        end
                    end
                elseif Config.MagicBullet.Enabled and cam and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
                    local okIsCam, isCam = pcall(game.IsA, self, "Camera")
                    if okIsCam and isCam then
                        local targetPart = GetBestMagicTarget(cam)
                        if targetPart then
                            local camPos = cam.CFrame.Position
                            local toTarget = targetPart.Position - camPos
                            if toTarget.Magnitude > 0.1 then
                                return Ray.new(camPos, toTarget.Unit)
                            end
                        end
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end

    if hasHookMeta then
        oldIndex = hookmetamethod(game, "__index", wrap(IndexHook))
        oldNamecall = hookmetamethod(game, "__namecall", wrap(NamecallHook))
        if oldIndex and oldNamecall then
            MetamethodHookActive = true
            return
        end
    end

    if rawMetatable and type(rawMetatable.__index) == "function" and type(rawMetatable.__namecall) == "function" then
        oldIndex = rawMetatable.__index
        oldNamecall = rawMetatable.__namecall
        if pcall(setreadonly, rawMetatable, false) then
            rawMetatable.__index = wrap(IndexHook)
            rawMetatable.__namecall = wrap(NamecallHook)
            pcall(setreadonly, rawMetatable, true)
            MetamethodHookActive = true
        end
    end
end)

-- -----------------------------------------------------------------------------
-- SIFIR GECİKMELİ CACHE
-- -----------------------------------------------------------------------------
local EntityCache = {}
local LocalPartsCache = {}
local OriginalCollideCache = {}
local VehicleCache = {}

local function RebuildLocalParts(char)
    table.clear(LocalPartsCache)
    table.clear(OriginalCollideCache)
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") and not inst:FindFirstAncestorOfClass("Tool") then
            table.insert(LocalPartsCache, inst)
            OriginalCollideCache[inst] = inst.CanCollide
        end
    end
end

local function BindCharacterCache(player, char)
    local entry = EntityCache[player]
    if not entry then
        entry = {}
        EntityCache[player] = entry
    end
    entry.Character = char
    entry.Root = nil
    entry.Head = nil
    entry.Torso = nil
    entry.Humanoid = nil
    if not char then return end

    local function RefreshRefs()
        if not char.Parent then return end
        entry.Root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        entry.Head = char:FindFirstChild("Head") or char:FindFirstChild("HeadHB") or char:FindFirstChild("Hitbox")
        entry.Torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or entry.Root
        entry.Humanoid = char:FindFirstChildOfClass("Humanoid")
    end
    RefreshRefs()

    if entry.ChildConn then entry.ChildConn:Disconnect() end
    entry.ChildConn = TrackConn(char.ChildAdded:Connect(RefreshRefs))
end

local function RegisterPlayer(player)
    if player == LocalPlayer then return end
    if player.Character then
        BindCharacterCache(player, player.Character)
    else
        EntityCache[player] = {}
    end
    TrackConn(player.CharacterAdded:Connect(function(char)
        task.defer(function()
            if ScriptActive then BindCharacterCache(player, char) end
        end)
    end))
    TrackConn(player.CharacterRemoving:Connect(function()
        local entry = EntityCache[player]
        if entry then
            if entry.ChildConn then entry.ChildConn:Disconnect() end
            entry.Character = nil
            entry.Root = nil
            entry.Head = nil
            entry.Torso = nil
            entry.Humanoid = nil
        end
    end))
end

for _, p in ipairs(Players:GetPlayers()) do RegisterPlayer(p) end
TrackConn(Players.PlayerAdded:Connect(RegisterPlayer))

if LocalPlayer.Character then
    RebuildLocalParts(LocalPlayer.Character)
    ApplyCharacterBypasses(LocalPlayer.Character)
end
TrackConn(LocalPlayer.CharacterAdded:Connect(function(char)
    task.defer(function()
        if ScriptActive then
            RebuildLocalParts(char)
            ApplyCharacterBypasses(char)
        end
    end)
    TrackConn(char.DescendantAdded:Connect(function(inst)
        if ScriptActive and inst:IsA("BasePart") and not inst:FindFirstAncestorOfClass("Tool") then
            table.insert(LocalPartsCache, inst)
            OriginalCollideCache[inst] = inst.CanCollide
        end
    end))
end))

local function GetCachedEntity(player)
    local entry = EntityCache[player]
    if not entry or not entry.Character or not entry.Character.Parent then return nil end
    if not entry.Root or not entry.Root.Parent then
        entry.Root = entry.Character:FindFirstChild("HumanoidRootPart")
            or entry.Character:FindFirstChild("Torso")
            or entry.Character:FindFirstChild("UpperTorso")
            or entry.Character.PrimaryPart
            or entry.Character:FindFirstChildWhichIsA("BasePart")
    end
    if not entry.Head or not entry.Head.Parent then
        entry.Head = entry.Character:FindFirstChild("Head")
            or entry.Character:FindFirstChild("HeadHB")
            or entry.Character:FindFirstChild("Hitbox")
            or entry.Root
    end
    if not entry.Humanoid or not entry.Humanoid.Parent then
        entry.Humanoid = entry.Character:FindFirstChildOfClass("Humanoid")
    end
    if entry.Humanoid and entry.Humanoid.Health <= 0 and entry.Humanoid.MaxHealth > 0 then
        return nil
    end
    if entry.Root then return entry end
    return nil
end

local function IsPlayerCharacterModel(model)
    if not model then return false end
    return Players:GetPlayerFromCharacter(model) ~= nil
end

local function ResolveVehicleRoot(inst)
    local model = inst:FindFirstAncestorOfClass("Model")
    if model and not IsPlayerCharacterModel(model) and model ~= Workspace then
        return model
    end
    return nil
end

local function ScanVehicles()
    for mdl, _ in pairs(VehicleCache) do
        if not mdl or not mdl.Parent then
            VehicleCache[mdl] = nil
        end
    end
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("VehicleSeat") then
            local mdl = ResolveVehicleRoot(desc)
            if mdl and not VehicleCache[mdl] then
                local primary = mdl.PrimaryPart or desc
                VehicleCache[mdl] = { Primary = primary, Name = mdl.Name }
            end
        end
    end
end

local DrawingAvailable = false
pcall(function()
    if Drawing and type(Drawing.new) == "function" then
        local testSq = Drawing.new("Square")
        testSq.Visible = false
        testSq:Remove()
        DrawingAvailable = true
    end
end)

local GalaxyModes = {"Kapalı", "Nebula", "Supernova", "VoidStar", "Aurora", "Prizma"}

local function SampleGalaxyColors(t, mode)
    local s = (math.sin(t * 2.1) + 1) * 0.5
    local s2 = (math.cos(t * 1.4) + 1) * 0.5
    if mode == "Nebula" then
        return Color3.fromRGB(115, 35, 255):Lerp(Color3.fromRGB(0, 210, 255), s),
               Color3.fromRGB(220, 170, 255):Lerp(Color3.fromRGB(180, 250, 255), s2)
    elseif mode == "Supernova" then
        return Color3.fromRGB(255, 50, 160):Lerp(Color3.fromRGB(255, 195, 55), s),
               Color3.fromRGB(255, 240, 190):Lerp(Color3.fromRGB(255, 130, 230), s2)
    elseif mode == "VoidStar" then
        return Color3.fromRGB(10, 12, 24):Lerp(Color3.fromRGB(45, 25, 90), s),
               Color3.fromRGB(210, 245, 255):Lerp(Color3.fromRGB(255, 255, 255), s2)
    elseif mode == "Aurora" then
        return Color3.fromRGB(20, 245, 165):Lerp(Color3.fromRGB(105, 85, 255), s),
               Color3.fromRGB(180, 255, 235):Lerp(Color3.fromRGB(200, 190, 255), s2)
    elseif mode == "Prizma" then
        local h1 = (t * 0.18) % 1
        local h2 = (h1 + 0.15) % 1
        return Color3.fromHSV(h1, 0.9, 1), Color3.fromHSV(h2, 0.45, 1)
    end
    local base = Color3.fromRGB(Config.ESP.ChamsR, Config.ESP.ChamsG, Config.ESP.ChamsB)
    return base, Color3.fromRGB(255, 255, 255)
end

local EspVisuals = {}
local VehicleVisuals = {}
local SelfChamsState = { Highlight = nil, SavedParts = {}, LastAppliedMaterial = nil }

local function HideDrawing(d)
    if d then pcall(function() d.Visible = false end) end
end

local function RemoveDrawing(d)
    if d then pcall(function() d:Remove() end) end
end

local ChamsAdornContainer = Instance.new("Folder")
ChamsAdornContainer.Name = "ICLAL_ChamsAdornments"
ChamsAdornContainer.Parent = ScreenGui

local EspGuiContainer = Instance.new("Folder")
EspGuiContainer.Name = "ICLAL_EspGuis"
EspGuiContainer.Parent = ScreenGui

local function DestroyPlayerEsp(player)
    local vis = EspVisuals[player]
    if not vis then return end
    if vis.Highlight then pcall(function() vis.Highlight:Destroy() end) end
    if vis.AdornFolder then pcall(function() vis.AdornFolder:Destroy() end) end
    if vis.Billboard then pcall(function() vis.Billboard:Destroy() end) end
    if vis.ScreenRoot then pcall(function() vis.ScreenRoot:Destroy() end) end
    RemoveDrawing(vis.BoxOutline)
    RemoveDrawing(vis.Box)
    RemoveDrawing(vis.HpBack)
    RemoveDrawing(vis.HpFill)
    RemoveDrawing(vis.NameText)
    RemoveDrawing(vis.TracerLine)
    EspVisuals[player] = nil
end

local function DestroyVehicleEsp(mdl)
    local vis = VehicleVisuals[mdl]
    if not vis then return end
    if vis.Highlight then pcall(function() vis.Highlight:Destroy() end) end
    RemoveDrawing(vis.NameText)
    RemoveDrawing(vis.Box)
    if vis.Billboard then pcall(function() vis.Billboard:Destroy() end) end
    VehicleVisuals[mdl] = nil
end

TrackConn(Players.PlayerRemoving:Connect(function(p)
    DestroyPlayerEsp(p)
    if EntityCache[p] then
        if EntityCache[p].ChildConn then EntityCache[p].ChildConn:Disconnect() end
        EntityCache[p] = nil
    end
end))

local function RestoreSelfChams()
    if SelfChamsState.Highlight then
        pcall(function() SelfChamsState.Highlight:Destroy() end)
        SelfChamsState.Highlight = nil
    end
    for part, orig in pairs(SelfChamsState.SavedParts) do
        if part and part.Parent then
            pcall(function()
                part.Material = orig.Material
                part.Color = orig.Color
                part.Reflectance = orig.Reflectance
            end)
        end
    end
    table.clear(SelfChamsState.SavedParts)
    SelfChamsState.LastAppliedMaterial = nil
end

local LastSelfTick = 0
local function UpdateSelfChams(now)
    local char = LocalPlayer.Character
    if not Config.ESP.SelfChams or not char then
        if SelfChamsState.Highlight or next(SelfChamsState.SavedParts) ~= nil then
            RestoreSelfChams()
        end
        return
    end
    if (now - LastSelfTick) < 0.033 and SelfChamsState.Highlight and SelfChamsState.Highlight.Parent == char then
        return
    end
    LastSelfTick = now

    local fillColor, outColor
    if Config.ESP.SelfGalaxySync and Config.ESP.GalaxyMode ~= "Kapalı" then
        fillColor, outColor = SampleGalaxyColors(now, Config.ESP.GalaxyMode)
    else
        fillColor = Color3.fromRGB(Config.ESP.SelfR, Config.ESP.SelfG, Config.ESP.SelfB)
        outColor = Color3.fromRGB(255, 255, 255)
    end
    local diamondPulse = Config.ESP.DiamondShine and (0.08 + 0.10 * ((math.sin(now * 4.2) + 1) * 0.5)) or 0.40

    if not SelfChamsState.Highlight or SelfChamsState.Highlight.Parent ~= char then
        if SelfChamsState.Highlight then pcall(function() SelfChamsState.Highlight:Destroy() end) end
        local hl = Instance.new("Highlight")
        hl.Name = "ICLAL_SelfChams"
        hl.Adornee = char
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        pcall(function() hl.Parent = char end)
        SelfChamsState.Highlight = hl
    end

    local hl = SelfChamsState.Highlight
    if hl then
        hl.Enabled = true
        hl.FillColor = fillColor
        hl.OutlineColor = Config.ESP.DiamondShine and Color3.fromRGB(255, 255, 255) or outColor
        hl.FillTransparency = diamondPulse
        hl.OutlineTransparency = 0
    end

    local matName = Config.ESP.SelfMaterial
    if matName ~= "Highlight" then
        local targetMat = Enum.Material.ForceField
        if matName == "Neon" then targetMat = Enum.Material.Neon
        elseif matName == "Glass" then targetMat = Enum.Material.Glass end

        for _, part in ipairs(LocalPartsCache) do
            if part and part.Parent and part.Name ~= "HumanoidRootPart" then
                if not SelfChamsState.SavedParts[part] then
                    SelfChamsState.SavedParts[part] = {
                        Material = part.Material,
                        Color = part.Color,
                        Reflectance = part.Reflectance
                    }
                end
                if part.Material ~= targetMat then part.Material = targetMat end
                part.Color = fillColor
                part.Reflectance = Config.ESP.DiamondShine and 0.9 or 0.25
            end
        end
        SelfChamsState.LastAppliedMaterial = matName
    elseif SelfChamsState.LastAppliedMaterial ~= nil then
        for part, orig in pairs(SelfChamsState.SavedParts) do
            if part and part.Parent then
                pcall(function()
                    part.Material = orig.Material
                    part.Color = orig.Color
                    part.Reflectance = orig.Reflectance
                end)
            end
        end
        table.clear(SelfChamsState.SavedParts)
        SelfChamsState.LastAppliedMaterial = nil
    end
end

local function CreateBorderEdges(parentFrame)
    local edges = {}
    local specs = {
        {UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 0)},
        {UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, -1)},
        {UDim2.new(0, 1, 1, 0), UDim2.new(0, 0, 0, 0)},
        {UDim2.new(0, 1, 1, 0), UDim2.new(1, -1, 0, 0)}
    }
    for _, sp in ipairs(specs) do
        local f = Instance.new("Frame")
        f.Size = sp[1]
        f.Position = sp[2]
        f.BorderSizePixel = 0
        f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        f.Parent = parentFrame
        table.insert(edges, f)
    end
    return edges
end

local ChamsPartNames = {
    "Head", "UpperTorso", "LowerTorso", "Torso",
    "LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm",
    "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg"
}

local function SyncPlayerAdornChams(vis, char, root, enabled, fillColor, fillAlpha, now)
    now = now or os.clock()
    if not enabled then
        if vis.AdornList then
            for _, ad in ipairs(vis.AdornList) do
                if ad and ad.Parent then ad.Visible = false end
            end
        end
        return
    end

    local charChildCount = vis.LastChildCount or 0
    if (now - (vis._AdornCheckTick or 0)) >= 0.45 or not vis.AdornFolder then
        vis._AdornCheckTick = now
        charChildCount = #char:GetChildren()
    end
    local needRebuild = (not vis.AdornFolder)
        or (vis.AdornFolder.Parent ~= ChamsAdornContainer)
        or (vis.AdornChar ~= char)
        or (vis.LastChildCount ~= charChildCount)

    if needRebuild then
        if vis.AdornFolder then pcall(function() vis.AdornFolder:Destroy() end) end
        local folder = Instance.new("Folder")
        folder.Name = "P_" .. tostring(math.random(10000, 99999))
        folder.Parent = ChamsAdornContainer
        vis.AdornFolder = folder
        vis.AdornChar = char
        vis.LastChildCount = charChildCount
        vis.AdornList = {}

        local added = 0
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
                local box = Instance.new("BoxHandleAdornment")
                box.Name = child.Name
                box.Adornee = child
                box.AlwaysOnTop = true
                box.ZIndex = 10
                box.Size = child.Size + Vector3.new(0.05, 0.05, 0.05)
                box.Transparency = 0.45
                box.Color3 = fillColor
                box.Visible = true
                box.Parent = folder
                table.insert(vis.AdornList, box)
                added = added + 1
            end
        end

        if added == 0 and root and root:IsA("BasePart") then
            local box = Instance.new("BoxHandleAdornment")
            box.Name = "FallbackBody"
            box.Adornee = root
            box.AlwaysOnTop = true
            box.ZIndex = 10
            box.Size = Vector3.new(2.2, 4.8, 1.4)
            box.Transparency = 0.45
            box.Color3 = fillColor
            box.Visible = true
            box.Parent = folder
            table.insert(vis.AdornList, box)
        end
    end

    if not vis.AdornTick then vis.AdornTick = 0 end
    if needRebuild or (now - vis.AdornTick) >= 0.033 then
        vis.AdornTick = now
        local adAlpha = math.clamp(fillAlpha + 0.30, 0.22, 0.62)
        for _, ad in ipairs(vis.AdornList) do
            if ad and ad.Parent then
                local part = ad.Adornee
                if part and part.Parent then
                    if not ad.Visible then ad.Visible = true end
                    ad.Color3 = fillColor
                    ad.Transparency = adAlpha
                elseif ad.Visible then
                    ad.Visible = false
                end
            end
        end
    end
end

local HighlightParent = CoreGui or EspGuiContainer

local function EnsurePlayerEsp(player, char, root)
    local vis = EspVisuals[player]
    if not vis then
        vis = { LastTextTick = 0, LastChamsTick = 0, LastText = "" }
        EspVisuals[player] = vis
    end

    local wantHighlight = Config.ESP.Chams and (Config.ESP.ChamsMode == "Hibrit" or Config.ESP.ChamsMode == "Highlight")
    if wantHighlight and (not vis.Highlight or vis.Highlight.Adornee ~= char or not vis.Highlight.Parent) then
        if vis.Highlight then pcall(function() vis.Highlight:Destroy() end) end
        local hl = Instance.new("Highlight")
        hl.Name = "ICLAL_Chams_" .. player.Name
        hl.Adornee = char
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        local ok = pcall(function() hl.Parent = HighlightParent end)
        if not ok or not hl.Parent then
            pcall(function() hl.Parent = char end)
        end
        vis.Highlight = hl
    end

    if not vis.Billboard or vis.Billboard.Parent ~= EspGuiContainer or vis.Billboard.Adornee ~= root then
        if vis.Billboard then pcall(function() vis.Billboard:Destroy() end) end
        local bg = Instance.new("BillboardGui")
        bg.Name = "ICLAL_BB_" .. player.Name
        bg.Adornee = root
        bg.AlwaysOnTop = true
        bg.Size = UDim2.new(4.0, 0, 5.4, 0)
        bg.StudsOffsetWorldSpace = Vector3.zero
        bg.LightInfluence = 0
        bg.MaxDistance = 0
        pcall(function() bg.Parent = EspGuiContainer end)

        local box = Instance.new("Frame")
        box.Name = "BoxBorder"
        box.Size = UDim2.new(1, 0, 1, 0)
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Parent = bg

        local boxStroke = Instance.new("UIStroke")
        boxStroke.Thickness = 1.6
        boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        boxStroke.LineJoinMode = Enum.LineJoinMode.Miter
        boxStroke.Color = Color3.fromRGB(255, 255, 255)
        boxStroke.Parent = box

        local hpBack = Instance.new("Frame")
        hpBack.Size = UDim2.new(0, 3, 1, 0)
        hpBack.Position = UDim2.new(0, -6, 0, 0)
        hpBack.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
        hpBack.BorderSizePixel = 0
        hpBack.Parent = bg

        local hpFill = Instance.new("Frame")
        hpFill.Size = UDim2.new(1, 0, 1, 0)
        hpFill.AnchorPoint = Vector2.new(0, 1)
        hpFill.Position = UDim2.new(0, 0, 1, 0)
        hpFill.BackgroundColor3 = Color3.fromRGB(70, 255, 130)
        hpFill.BorderSizePixel = 0
        hpFill.Parent = hpBack

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 150, 0, 16)
        label.AnchorPoint = Vector2.new(0.5, 1)
        label.Position = UDim2.new(0.5, 0, 0, -4)
        label.BackgroundTransparency = 1
        label.TextStrokeTransparency = 0.25
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.TextScaled = false
        label.Parent = bg

        vis.Billboard = bg
        vis.BoxFrame = box
        vis.BoxStroke = boxStroke
        vis.HealthBack = hpBack
        vis.HealthFill = hpFill
        vis.InfoLabel = label
    end

    if not vis.ScreenRoot or vis.ScreenRoot.Parent ~= EspGuiContainer then
        if vis.ScreenRoot then pcall(function() vis.ScreenRoot:Destroy() end) end
        local sr = Instance.new("Frame")
        sr.Name = "ICLAL_2D_" .. player.Name
        sr.Size = UDim2.new(1, 0, 1, 0)
        sr.BackgroundTransparency = 1
        sr.Visible = false
        sr.Parent = EspGuiContainer

        local sb = Instance.new("Frame")
        sb.BackgroundTransparency = 1
        sb.BorderSizePixel = 0
        sb.Parent = sr

        local sbOut = Instance.new("UIStroke")
        sbOut.Thickness = 2.6
        sbOut.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        sbOut.LineJoinMode = Enum.LineJoinMode.Miter
        sbOut.Color = Color3.fromRGB(0, 0, 0)
        sbOut.Transparency = 0.35
        sbOut.Parent = sb

        local sbIn = Instance.new("Frame")
        sbIn.Size = UDim2.new(1, 0, 1, 0)
        sbIn.BackgroundTransparency = 1
        sbIn.BorderSizePixel = 0
        sbIn.ZIndex = 2
        sbIn.Parent = sb

        local sbStroke = Instance.new("UIStroke")
        sbStroke.Thickness = 1.4
        sbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        sbStroke.LineJoinMode = Enum.LineJoinMode.Miter
        sbStroke.Color = Color3.fromRGB(255, 255, 255)
        sbStroke.Parent = sbIn

        local shBack = Instance.new("Frame")
        shBack.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
        shBack.BorderSizePixel = 0
        shBack.Parent = sr

        local shFill = Instance.new("Frame")
        shFill.AnchorPoint = Vector2.new(0, 1)
        shFill.Position = UDim2.new(0, 0, 1, 0)
        shFill.BackgroundColor3 = Color3.fromRGB(70, 255, 130)
        shFill.BorderSizePixel = 0
        shFill.Parent = shBack

        local sn = Instance.new("TextLabel")
        sn.Size = UDim2.new(0, 180, 0, 16)
        sn.AnchorPoint = Vector2.new(0.5, 1)
        sn.BackgroundTransparency = 1
        sn.TextStrokeTransparency = 0.2
        sn.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        sn.Font = Enum.Font.GothamBold
        sn.TextSize = 12
        sn.Parent = sr

        vis.ScreenRoot = sr
        vis.ScreenBox = sb
        vis.ScreenBoxStroke = sbStroke
        vis.ScreenHpBack = shBack
        vis.ScreenHpFill = shFill
        vis.ScreenName = sn
    end

    if DrawingAvailable and not vis.Box then
        pcall(function()
            local bo = Drawing.new("Square")
            bo.Thickness = 3; bo.Filled = false; bo.Color = Color3.fromRGB(0, 0, 0); bo.Transparency = 0.75; bo.Visible = false
            local b = Drawing.new("Square")
            b.Thickness = 1.4; b.Filled = false; b.Color = Color3.fromRGB(255, 255, 255); b.Transparency = 1; b.Visible = false
            local hb = Drawing.new("Square")
            hb.Thickness = 1; hb.Filled = true; hb.Color = Color3.fromRGB(15, 15, 18); hb.Transparency = 0.85; hb.Visible = false
            local hf = Drawing.new("Square")
            hf.Thickness = 1; hf.Filled = true; hf.Color = Color3.fromRGB(70, 255, 120); hf.Transparency = 1; hf.Visible = false
            local nt = Drawing.new("Text")
            nt.Size = 13; nt.Center = true; nt.Outline = true; nt.Color = Color3.fromRGB(255, 255, 255); nt.Visible = false
            local tr = Drawing.new("Line")
            tr.Thickness = 1.2; tr.Transparency = 0.85; tr.Visible = false

            vis.BoxOutline = bo; vis.Box = b; vis.HpBack = hb; vis.HpFill = hf; vis.NameText = nt; vis.TracerLine = tr
        end)
    end

    return vis
end

local LastChamsGlobalTick = 0
local CachedFillColor = Color3.fromRGB(0, 225, 255)
local CachedOutColor = Color3.fromRGB(255, 255, 255)
local CachedDiamondAlpha = 0.14
local LastVehicleScan = 0

local CoreLimbLookup = {
    Head = true, UpperTorso = true, LowerTorso = true, Torso = true, HumanoidRootPart = true,
    LeftUpperArm = true, RightUpperArm = true, ["Left Arm"] = true, ["Right Arm"] = true,
    LeftLowerArm = true, RightLowerArm = true, LeftHand = true, RightHand = true,
    LeftUpperLeg = true, RightUpperLeg = true, LeftLowerLeg = true, RightLowerLeg = true,
    LeftFoot = true, RightFoot = true, ["Left Leg"] = true, ["Right Leg"] = true
}

local function ComputeCharWorldBox(entity, now)
    local root = entity.Root
    local rootPos = root.Position
    if entity._BoxOffset and entity._BoxHalf and (now - (entity._BoxTick or 0)) < 0.14 then
        return rootPos + entity._BoxOffset, entity._BoxHalf
    end

    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local count = 0

    for _, part in ipairs(entity.Character:GetChildren()) do
        if part:IsA("BasePart") and CoreLimbLookup[part.Name] then
            local pos = part.Position
            if (pos - rootPos).Magnitude <= 6.5 then
                local cf = part.CFrame
                local hs = part.Size * 0.5
                local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
                local ex = math.abs(r00) * hs.X + math.abs(r01) * hs.Y + math.abs(r02) * hs.Z
                local ey = math.abs(r10) * hs.X + math.abs(r11) * hs.Y + math.abs(r12) * hs.Z
                local ez = math.abs(r20) * hs.X + math.abs(r21) * hs.Y + math.abs(r22) * hs.Z
                if pos.X - ex < minX then minX = pos.X - ex end
                if pos.Y - ey < minY then minY = pos.Y - ey end
                if pos.Z - ez < minZ then minZ = pos.Z - ez end
                if pos.X + ex > maxX then maxX = pos.X + ex end
                if pos.Y + ey > maxY then maxY = pos.Y + ey end
                if pos.Z + ez > maxZ then maxZ = pos.Z + ez end
                count = count + 1
            end
        end
    end

    local center, half
    if count > 0 then
        center = Vector3.new((minX + maxX) * 0.5, (minY + maxY) * 0.5, (minZ + maxZ) * 0.5)
        half = Vector3.new(
            math.clamp((maxX - minX) * 0.5, 1.3, 3.0),
            math.clamp((maxY - minY) * 0.5, 1.4, 4.0),
            math.clamp((maxZ - minZ) * 0.5, 1.3, 3.0)
        )
    else
        center = rootPos
        half = Vector3.new(1.6, 2.75, 1.5)
    end

    entity._BoxOffset = center - rootPos
    entity._BoxHalf = half
    entity._BoxTick = now
    return center, half
end

local function ProjectChar2DBox(cam, center, half, vpSize, aspectSy)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local frontCount = 0
    local halfY = vpSize.Y * 0.5
    local invSy = (aspectSy and math.abs(aspectSy - 1.0) > 0.005) and (1.0 / aspectSy) or 1.0

    for sx = -1, 1, 2 do
        for sy = -1, 1, 2 do
            for sz = -1, 1, 2 do
                local corner = Vector3.new(center.X + half.X * sx, center.Y + half.Y * sy, center.Z + half.Z * sz)
                local sp = cam:WorldToViewportPoint(corner)
                if sp.Z > 0.1 then
                    local py = (invSy ~= 1.0) and (halfY + (sp.Y - halfY) * invSy) or sp.Y
                    frontCount = frontCount + 1
                    if sp.X < minX then minX = sp.X end
                    if py < minY then minY = py end
                    if sp.X > maxX then maxX = sp.X end
                    if py > maxY then maxY = py end
                end
            end
        end
    end

    if frontCount < 2 then return nil end
    local w = maxX - minX
    local h = maxY - minY
    if w <= 1 or h <= 1 or w > vpSize.X * 1.5 or h > vpSize.Y * 1.5 then return nil end
    if maxX < 0 or minX > vpSize.X or maxY < 0 or minY > vpSize.Y then return nil end
    return minX, minY, math.max(w, 6), math.max(h, 8)
end

local function UpdateAllESP(now, cam, aspectSy)
    local updateChamsNow = (now - LastChamsGlobalTick) >= 0.033
    if updateChamsNow then
        LastChamsGlobalTick = now
        local fCol, oCol = SampleGalaxyColors(now, Config.ESP.GalaxyMode)
        CachedFillColor = fCol
        CachedDiamondAlpha = Config.ESP.DiamondShine and (0.08 + 0.10 * ((math.sin(now * 4.5) + 1) * 0.5)) or 0.42
        CachedOutColor = Config.ESP.DiamondShine and (Config.ESP.GalaxyMode == "Kapalı" and Color3.fromRGB(255, 255, 255) or oCol) or fCol
    end

    local boxColor = Color3.fromRGB(Config.ESP.BoxColor[1], Config.ESP.BoxColor[2], Config.ESP.BoxColor[3])
    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso"))
    local vpSize = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local tracerOrigin = Vector2.new(vpSize.X * 0.5, vpSize.Y)

    local wantAnyPlayerEsp = Config.ESP.Enabled or Config.ESP.Chams
    local activeHighlightCount = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local entity = wantAnyPlayerEsp and GetCachedEntity(player) or nil
            local teamOk = (not Config.ESP.TeamCheck) or (player.Team ~= LocalPlayer.Team)

            if wantAnyPlayerEsp and entity and teamOk then
                local vis = EnsurePlayerEsp(player, entity.Character, entity.Root)

                local useHighlight = Config.ESP.Chams and (Config.ESP.ChamsMode == "Hibrit" or Config.ESP.ChamsMode == "Highlight") and (activeHighlightCount < 26)
                local useAdorn = Config.ESP.Chams and (Config.ESP.ChamsMode == "Hibrit" or Config.ESP.ChamsMode == "Kutu Chams")

                if vis.Highlight then
                    if useHighlight then activeHighlightCount = activeHighlightCount + 1 end
                    if vis.Highlight.Enabled ~= useHighlight then
                        vis.Highlight.Enabled = useHighlight
                    end
                    if useHighlight and (updateChamsNow or (now - vis.LastChamsTick) >= 0.033) then
                        vis.LastChamsTick = now
                        vis.Highlight.FillColor = CachedFillColor
                        vis.Highlight.OutlineColor = CachedOutColor
                        vis.Highlight.FillTransparency = Config.ESP.DiamondShine and CachedDiamondAlpha or 0.35
                        vis.Highlight.OutlineTransparency = 0
                    end
                end
                SyncPlayerAdornChams(vis, entity.Character, entity.Root, useAdorn, CachedFillColor, CachedDiamondAlpha, now)

                local wantBoxData = Config.ESP.Enabled and (Config.ESP.Boxes or Config.ESP.Names or Config.ESP.HealthBar)
                local charCenter, charHalf
                if wantBoxData or (Config.ESP.Enabled and Config.ESP.Tracers) then
                    charCenter, charHalf = wantBoxData and ComputeCharWorldBox(entity, now) or entity.Root.Position, nil
                end
                local useOverlay = (Config.ESP.BoxMode == "Overlay")

                if vis.Box and not vis._DrawingCleared then
                    vis._DrawingCleared = true
                    HideDrawing(vis.BoxOutline)
                    HideDrawing(vis.Box)
                    HideDrawing(vis.HpBack)
                    HideDrawing(vis.HpFill)
                    HideDrawing(vis.NameText)
                end

                if useOverlay then
                    if vis.Billboard and vis.Billboard.Enabled then vis.Billboard.Enabled = false end
                    if Config.ESP.Enabled and cam and vis.ScreenRoot and charCenter then
                        local x, y, w, h = ProjectChar2DBox(cam, charCenter, charHalf or Vector3.new(1.6, 2.75, 1.5), vpSize, aspectSy)
                        if x then
                            local ix, iy, iw, ih = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
                            local cx = x + w * 0.5
                            local icx = math.floor(cx)
                            if not vis.ScreenRoot.Visible then vis.ScreenRoot.Visible = true end

                            if vis.ScreenBox then
                                if vis.ScreenBox.Visible ~= Config.ESP.Boxes then vis.ScreenBox.Visible = Config.ESP.Boxes end
                                if Config.ESP.Boxes then
                                    if vis._sx ~= ix or vis._sy ~= iy then
                                        vis._sx, vis._sy = ix, iy
                                        vis.ScreenBox.Position = UDim2.fromOffset(ix, iy)
                                    end
                                    if vis._sw ~= iw or vis._sh ~= ih then
                                        vis._sw, vis._sh = iw, ih
                                        vis.ScreenBox.Size = UDim2.fromOffset(iw, ih)
                                    end
                                    if vis.ScreenBoxStroke and vis._sCol ~= boxColor then
                                        vis._sCol = boxColor
                                        vis.ScreenBoxStroke.Color = boxColor
                                    end
                                end
                            end

                            if vis.ScreenHpBack and vis.ScreenHpFill then
                                local showHp = Config.ESP.HealthBar and entity.Humanoid and entity.Humanoid.MaxHealth > 0
                                if vis.ScreenHpBack.Visible ~= showHp then vis.ScreenHpBack.Visible = showHp end
                                if showHp then
                                    local pct = math.clamp(entity.Humanoid.Health / entity.Humanoid.MaxHealth, 0, 1)
                                    local pctQ = math.floor(pct * 100)
                                    if vis._hx ~= ix or vis._hy ~= iy or vis._hh ~= ih then
                                        vis._hx, vis._hy, vis._hh = ix, iy, ih
                                        vis.ScreenHpBack.Position = UDim2.fromOffset(ix - 6, iy)
                                        vis.ScreenHpBack.Size = UDim2.fromOffset(3, ih)
                                    end
                                    if vis._hpPct ~= pctQ then
                                        vis._hpPct = pctQ
                                        vis.ScreenHpFill.Size = UDim2.new(1, 0, pct, 0)
                                        vis.ScreenHpFill.BackgroundColor3 = Color3.fromRGB(255, 65, 65):Lerp(Color3.fromRGB(70, 255, 130), pct)
                                    end
                                end
                            end

                            if vis.ScreenName then
                                if vis.ScreenName.Visible ~= Config.ESP.Names then vis.ScreenName.Visible = Config.ESP.Names end
                                if Config.ESP.Names then
                                    if (now - vis.LastTextTick) >= 0.22 then
                                        vis.LastTextTick = now
                                        local newTxt = myRoot and (player.DisplayName .. " [" .. tostring(math.floor((myRoot.Position - entity.Root.Position).Magnitude)) .. "m]") or player.DisplayName
                                        if vis.LastText ~= newTxt then
                                            vis.LastText = newTxt
                                            vis.ScreenName.Text = newTxt
                                        end
                                    end
                                    if vis._nx ~= icx or vis._ny ~= iy then
                                        vis._nx, vis._ny = icx, iy
                                        vis.ScreenName.Position = UDim2.fromOffset(icx, iy - 4)
                                    end
                                    if vis._nCol ~= boxColor then
                                        vis._nCol = boxColor
                                        vis.ScreenName.TextColor3 = boxColor
                                    end
                                end
                            end

                            if vis.TracerLine then
                                if Config.ESP.Tracers then
                                    vis.TracerLine.From = tracerOrigin
                                    vis.TracerLine.To = Vector2.new(cx, y + h)
                                    vis.TracerLine.Color = boxColor
                                    vis.TracerLine.Visible = true
                                elseif vis.TracerLine.Visible then
                                    vis.TracerLine.Visible = false
                                end
                            end
                        else
                            if vis.ScreenRoot.Visible then vis.ScreenRoot.Visible = false end
                            HideDrawing(vis.TracerLine)
                        end
                    else
                        if vis.ScreenRoot and vis.ScreenRoot.Visible then vis.ScreenRoot.Visible = false end
                        HideDrawing(vis.TracerLine)
                    end
                else
                    if vis.ScreenRoot and vis.ScreenRoot.Visible then vis.ScreenRoot.Visible = false end
                    if vis.TracerLine then
                        if Config.ESP.Enabled and Config.ESP.Tracers and cam and charCenter then
                            local sp, onScreen = cam:WorldToViewportPoint(charCenter)
                            if onScreen and sp.Z > 0 then
                                vis.TracerLine.From = tracerOrigin
                                vis.TracerLine.To = Vector2.new(sp.X, sp.Y)
                                vis.TracerLine.Color = boxColor
                                vis.TracerLine.Visible = true
                            elseif vis.TracerLine.Visible then
                                vis.TracerLine.Visible = false
                            end
                        elseif vis.TracerLine.Visible then
                            vis.TracerLine.Visible = false
                        end
                    end
                    if vis.Billboard then
                        local showBg = Config.ESP.Enabled and (Config.ESP.Boxes or Config.ESP.Names or Config.ESP.HealthBar)
                        if vis.Billboard.Enabled ~= showBg then vis.Billboard.Enabled = showBg end
                        if showBg and charCenter then
                            local off = charCenter - entity.Root.Position
                            local half = charHalf or Vector3.new(1.6, 2.75, 1.5)
                            local bw = math.floor(math.max(half.X, half.Z) * 20.5) * 0.1
                            local bh = math.floor(half.Y * 20.5) * 0.1
                            vis.Billboard.StudsOffsetWorldSpace = off
                            if vis._bw ~= bw or vis._bh ~= bh then
                                vis._bw, vis._bh = bw, bh
                                vis.Billboard.Size = UDim2.new(bw, 0, bh, 0)
                            end
                            if vis.BoxFrame then
                                if vis.BoxFrame.Visible ~= Config.ESP.Boxes then vis.BoxFrame.Visible = Config.ESP.Boxes end
                                if Config.ESP.Boxes and vis.BoxStroke and vis._bCol ~= boxColor then
                                    vis._bCol = boxColor
                                    vis.BoxStroke.Color = boxColor
                                end
                            end
                            if vis.HealthBack and vis.HealthFill then
                                if vis.HealthBack.Visible ~= Config.ESP.HealthBar then vis.HealthBack.Visible = Config.ESP.HealthBar end
                                if Config.ESP.HealthBar and entity.Humanoid and entity.Humanoid.MaxHealth > 0 then
                                    local pct = math.clamp(entity.Humanoid.Health / entity.Humanoid.MaxHealth, 0, 1)
                                    local pctQ = math.floor(pct * 100)
                                    if vis._bbHpPct ~= pctQ then
                                        vis._bbHpPct = pctQ
                                        vis.HealthFill.Size = UDim2.new(1, 0, pct, 0)
                                        vis.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 65, 65):Lerp(Color3.fromRGB(70, 255, 130), pct)
                                    end
                                end
                            end
                            if vis.InfoLabel then
                                if vis.InfoLabel.Visible ~= Config.ESP.Names then vis.InfoLabel.Visible = Config.ESP.Names end
                                if Config.ESP.Names then
                                    if vis._bbNCol ~= boxColor then
                                        vis._bbNCol = boxColor
                                        vis.InfoLabel.TextColor3 = boxColor
                                    end
                                    if (now - vis.LastTextTick) >= 0.22 then
                                        vis.LastTextTick = now
                                        local newTxt = myRoot and (player.DisplayName .. " [" .. tostring(math.floor((myRoot.Position - entity.Root.Position).Magnitude)) .. "m]") or player.DisplayName
                                        if vis.LastText ~= newTxt then
                                            vis.LastText = newTxt
                                            vis.InfoLabel.Text = newTxt
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            else
                local vis = EspVisuals[player]
                if vis then
                    if vis.Highlight then vis.Highlight.Enabled = false end
                    if vis.AdornList then
                        for _, ad in ipairs(vis.AdornList) do
                            if ad and ad.Parent then ad.Visible = false end
                        end
                    end
                    if vis.Billboard then vis.Billboard.Enabled = false end
                    if vis.ScreenRoot then vis.ScreenRoot.Visible = false end
                    HideDrawing(vis.BoxOutline)
                    HideDrawing(vis.Box)
                    HideDrawing(vis.HpBack)
                    HideDrawing(vis.HpFill)
                    HideDrawing(vis.NameText)
                    HideDrawing(vis.TracerLine)
                end
            end
        end
    end

    local wantVeh = Config.ESP.VehicleESP or Config.ESP.VehicleChams
    if wantVeh then
        if (now - LastVehicleScan) >= 1.8 then
            LastVehicleScan = now
            ScanVehicles()
        end
        local vCol = Config.ESP.VehicleGalaxySync and CachedFillColor or Color3.fromRGB(Config.ESP.VehicleColor[1], Config.ESP.VehicleColor[2], Config.ESP.VehicleColor[3])

        for mdl, vInfo in pairs(VehicleCache) do
            if not mdl or not mdl.Parent or not vInfo.Primary or not vInfo.Primary.Parent then
                DestroyVehicleEsp(mdl)
                VehicleCache[mdl] = nil
            else
                local vis = VehicleVisuals[mdl]
                if not vis then
                    vis = { LastTextTick = 0 }
                    VehicleVisuals[mdl] = vis
                end

                if Config.ESP.VehicleChams then
                    if not vis.Highlight or vis.Highlight.Parent ~= mdl then
                        if vis.Highlight then pcall(function() vis.Highlight:Destroy() end) end
                        local hl = Instance.new("Highlight")
                        hl.Name = "ICLAL_VehChams"
                        hl.Adornee = mdl
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        pcall(function() hl.Parent = mdl end)
                        vis.Highlight = hl
                    end
                    if vis.Highlight then
                        vis.Highlight.Enabled = true
                        if updateChamsNow then
                            vis.Highlight.FillColor = vCol
                            vis.Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                            vis.Highlight.FillTransparency = 0.28
                        end
                    end
                elseif vis.Highlight then
                    vis.Highlight.Enabled = false
                end

                if Config.ESP.VehicleESP and cam then
                    if DrawingAvailable then
                        if not vis.NameText then
                            pcall(function()
                                local nt = Drawing.new("Text")
                                nt.Size = 13
                                nt.Center = true
                                nt.Outline = true
                                nt.Visible = false
                                vis.NameText = nt
                            end)
                        end
                        if vis.NameText then
                            local sp, onScreen = cam:WorldToViewportPoint(vInfo.Primary.Position + Vector3.new(0, 2.5, 0))
                            if onScreen and sp.Z > 0 then
                                if (now - vis.LastTextTick) >= 0.25 or not vis._VehTxt then
                                    vis.LastTextTick = now
                                    local dist = myRoot and math.floor((myRoot.Position - vInfo.Primary.Position).Magnitude) or 0
                                    vis._VehTxt = "🚗 " .. vInfo.Name .. " [" .. tostring(dist) .. "m]"
                                end
                                vis.NameText.Text = vis._VehTxt
                                vis.NameText.Position = Vector2.new(sp.X, sp.Y)
                                vis.NameText.Color = vCol
                                vis.NameText.Visible = true
                            elseif vis.NameText.Visible then
                                vis.NameText.Visible = false
                            end
                        end
                    else
                        if not vis.Billboard or vis.Billboard.Parent ~= mdl then
                            if vis.Billboard then pcall(function() vis.Billboard:Destroy() end) end
                            local bg = Instance.new("BillboardGui")
                            bg.Name = "ICLAL_VehTag"
                            bg.Adornee = vInfo.Primary
                            bg.AlwaysOnTop = true
                            bg.Size = UDim2.new(0, 140, 0, 22)
                            bg.StudsOffset = Vector3.new(0, 3, 0)
                            bg.MaxDistance = 8000
                            pcall(function() bg.Parent = mdl end)
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 12
                            lbl.TextStrokeTransparency = 0.2
                            lbl.Parent = bg
                            vis.Billboard = bg
                            vis.BillboardLabel = lbl
                        end
                        if vis.Billboard and vis.BillboardLabel then
                            if not vis.Billboard.Enabled then vis.Billboard.Enabled = true end
                            if (now - vis.LastTextTick) >= 0.25 or not vis._VehTxt then
                                vis.LastTextTick = now
                                local dist = myRoot and math.floor((myRoot.Position - vInfo.Primary.Position).Magnitude) or 0
                                vis._VehTxt = "🚗 " .. vInfo.Name .. " [" .. tostring(dist) .. "m]"
                                vis.BillboardLabel.Text = vis._VehTxt
                            end
                            if vis._vCol ~= vCol then
                                vis._vCol = vCol
                                vis.BillboardLabel.TextColor3 = vCol
                            end
                        end
                    end
                else
                    HideDrawing(vis.NameText)
                    if vis.Billboard then vis.Billboard.Enabled = false end
                end
            end
        end
    else
        for mdl, vis in pairs(VehicleVisuals) do
            if vis.Highlight then vis.Highlight.Enabled = false end
            if vis.Billboard then vis.Billboard.Enabled = false end
            HideDrawing(vis.NameText)
        end
    end
end

-- -----------------------------------------------------------------------------
-- FOV CIRCLE
-- -----------------------------------------------------------------------------
local FOVCircleDrawing = nil
pcall(function()
    if DrawingAvailable then
        FOVCircleDrawing = Drawing.new("Circle")
        FOVCircleDrawing.Thickness = 1.5
        FOVCircleDrawing.NumSides = 64
        FOVCircleDrawing.Filled = false
        FOVCircleDrawing.Transparency = 0.9
        FOVCircleDrawing.Color = Color3.fromRGB(255, 255, 255)
        FOVCircleDrawing.Visible = false
    end
end)

local BackupFOVCircle = Instance.new("Frame")
BackupFOVCircle.Name = "BackupFOVCircle"
BackupFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
BackupFOVCircle.BackgroundTransparency = 1
BackupFOVCircle.Visible = false
BackupFOVCircle.Parent = ScreenGui

local BackupFOVStroke = Instance.new("UIStroke")
BackupFOVStroke.Color = Color3.fromRGB(255, 255, 255)
BackupFOVStroke.Thickness = 1.5
BackupFOVStroke.Parent = BackupFOVCircle

local BackupFOVCorner = Instance.new("UICorner")
BackupFOVCorner.CornerRadius = UDim.new(1, 0)
BackupFOVCorner.Parent = BackupFOVCircle

-- -----------------------------------------------------------------------------
-- AIMBOT
-- -----------------------------------------------------------------------------
local LockedTargetPart = nil
local AimKeyHeld = false

local function GetAimOrigin(cam)
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and cam then
        local vp = cam.ViewportSize
        return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    end
    return UserInputService:GetMouseLocation()
end

local function ResolveAimPart(entity)
    if not entity then return nil end
    if Config.Aimbot.AimPart == "Head" then
        return entity.Head or entity.Root
    elseif Config.Aimbot.AimPart == "HumanoidRootPart" then
        return entity.Root or entity.Head
    else
        return entity.Torso or entity.Root or entity.Head
    end
end

local function CheckWall(targetPart, cam)
    if not Config.Aimbot.WallCheck then return true end
    local myChar = LocalPlayer.Character
    if not myChar or not cam then return false end

    local origin = cam.CFrame.Position
    local direction = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {myChar, cam}
    params.IgnoreWater = true

    local result = Workspace:Raycast(origin, direction, params)
    if result then
        return result.Instance:IsDescendantOf(targetPart.Parent)
    end
    return true
end

local function GetTargetPart(cam, aimOrigin)
    if not cam then return nil end

    if LockedTargetPart and LockedTargetPart.Parent and LockedTargetPart:IsDescendantOf(Workspace) then
        local hum = LockedTargetPart.Parent:FindFirstChildOfClass("Humanoid")
        if (not hum) or (hum.Health > 0) then
            return LockedTargetPart
        else
            LockedTargetPart = nil
        end
    else
        LockedTargetPart = nil
    end

    local bestPart = nil
    local shortestDist = Config.Aimbot.FOV

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local teamOk = (not Config.Aimbot.TeamCheck) or (p.Team ~= LocalPlayer.Team)
            if teamOk then
                local entity = GetCachedEntity(p)
                local part = ResolveAimPart(entity)
                if part and CheckWall(part, cam) then
                    local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and sp.Z > 0 then
                        local dist = (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude
                        if dist <= shortestDist then
                            shortestDist = dist
                            bestPart = part
                        end
                    end
                end
            end
        end
    end

    LockedTargetPart = bestPart
    return bestPart
end

local function IsAimActive()
    if not Config.Aimbot.Enabled then return false end
    if Config.Aimbot.KeyType == "Mouse" then
        local btnName = Config.Aimbot.MouseBtn
        if type(iskeydown) == "function" then
            local vk = MouseVirtualKeys[btnName]
            if vk then
                local ok, down = pcall(iskeydown, vk)
                if ok and down then return true end
            end
        end
        local enumBtn = SafeMouseEnum(btnName)
        if enumBtn then
            local ok, pressed = pcall(function() return UserInputService:IsMouseButtonPressed(enumBtn) end)
            if ok and pressed then return true end
        end
        return AimKeyHeld
    else
        local kc = SafeKeyEnum(Config.Aimbot.KeyCodeName, Enum.KeyCode.E)
        local ok, down = pcall(function() return UserInputService:IsKeyDown(kc) end)
        if ok and down then return true end
        return AimKeyHeld
    end
end

local function ProcessAimbotLock(dt, cam)
    if not IsAimActive() or not cam then
        LockedTargetPart = nil
        return
    end

    local aimOrigin = GetAimOrigin(cam)
    local targetPart = GetTargetPart(cam, aimOrigin)
    if not targetPart then return end

    local targetPos = targetPart.Position
    local camPos = cam.CFrame.Position
    if (targetPos - camPos).Magnitude < 0.05 then return end

    local smooth = math.clamp(Config.Aimbot.Smoothness, 0, 10)

    if Config.Aimbot.Mode == "Mouse" and type(mousemoverel) == "function" then
        local sp, onScreen = cam:WorldToViewportPoint(targetPos)
        if onScreen and sp.Z > 0 then
            local dx = sp.X - aimOrigin.X
            local dy = sp.Y - aimOrigin.Y
            local factor = (smooth <= 0.05) and 1 or math.clamp(1 - math.exp(-(dt or 0.016) / ((smooth * 18) / 1000)), 0.04, 1)
            pcall(mousemoverel, dx * factor, dy * factor)
        end
        return
    end

    local targetCF = CFrame.lookAt(camPos, targetPos)
    if smooth <= 0.05 then
        cam.CFrame = targetCF
        cam.Focus = CFrame.new(targetPos)
    else
        local tau = (smooth * 18) / 1000
        local alpha = math.clamp(1 - math.exp(-(dt or 0.016) / tau), 0.03, 1)
        cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
        cam.Focus = CFrame.new(targetPos)
    end
end

-- -----------------------------------------------------------------------------
-- GHOST, GODMODE, MOVEMENT
-- -----------------------------------------------------------------------------
local GhostInvisActive = false
local SavedRootC0 = nil
local SavedRootJoint = nil
local AutoRotateSaved = nil

local function ToggleFEGhostInvis(enable)
    local char = LocalPlayer.Character
    if not char then return end

    if enable and not GhostInvisActive then
        GhostInvisActive = true
        Config.Misc.Invisible = true
        for _, v in ipairs(LocalPartsCache) do
            if v and v.Parent and v.Name ~= "HumanoidRootPart" then
                v.Transparency = 0.65
                pcall(function() v.CanTouch = false end)
            end
        end
    elseif not enable and GhostInvisActive then
        GhostInvisActive = false
        Config.Misc.Invisible = false
        for _, v in ipairs(LocalPartsCache) do
            if v and v.Parent and v.Name ~= "HumanoidRootPart" then
                v.Transparency = 0
                pcall(function() v.CanTouch = true end)
            end
        end
    end
end

TrackConn(LocalPlayer.CharacterAdded:Connect(function()
    GhostInvisActive = false
    SavedRootJoint = nil
    SavedRootC0 = nil
    Config.Misc.Invisible = false
    if AutoRotateSaved ~= nil then
        local ch = LocalPlayer.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.AutoRotate = AutoRotateSaved end) end
        AutoRotateSaved = nil
    end
end))

local GodmodeActive = false
local GodmodeHealthConn = nil
local GodForceField = nil

local function ToggleGodmode(enable)
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")

    if enable then
        GodmodeActive = true
        Config.Misc.Godmode = true
        if not char:FindFirstChild("ICLAL_GodShield") then
            GodForceField = Instance.new("ForceField")
            GodForceField.Name = "ICLAL_GodShield"
            GodForceField.Visible = false
            pcall(function() GodForceField.Parent = char end)
        end
        for _, v in ipairs(LocalPartsCache) do
            if v and v.Parent then pcall(function() v.CanTouch = false end) end
        end
        if hum then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                if hum.MaxHealth > 0 then hum.Health = hum.MaxHealth end
            end)
            if GodmodeHealthConn then GodmodeHealthConn:Disconnect() end
            GodmodeHealthConn = TrackConn(hum.HealthChanged:Connect(function(newHealth)
                if GodmodeActive and hum.MaxHealth > 0 and newHealth < hum.MaxHealth then
                    pcall(function() hum.Health = hum.MaxHealth end)
                end
            end))
        end
    else
        GodmodeActive = false
        Config.Misc.Godmode = false
        if GodForceField then pcall(function() GodForceField:Destroy() end); GodForceField = nil end
        if GodmodeHealthConn then GodmodeHealthConn:Disconnect(); GodmodeHealthConn = nil end
        if not GhostInvisActive then
            for _, v in ipairs(LocalPartsCache) do
                if v and v.Parent then pcall(function() v.CanTouch = true end) end
            end
        end
        if hum then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            end)
        end
    end
end

TrackConn(LocalPlayer.CharacterAdded:Connect(function()
    if ScriptActive and Config.Misc.Godmode then
        task.wait(0.5)
        ToggleGodmode(true)
    end
end))

local lastJumpTime = 0
local function TriggerSuperJump(fromAir)
    if not Config.Movement.SuperJump then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end

    local grounded = (hum.FloorMaterial ~= Enum.Material.Air)
    if not grounded and not (fromAir and Config.Movement.AirJump) then return end

    local now = os.clock()
    if (now - lastJumpTime) < 0.18 then return end
    lastJumpTime = now

    if fromAir and not grounded then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    task.defer(function()
        if ScriptActive and root and root.Parent then
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(v.X, Config.Movement.JumpPower, v.Z)
        end
    end)
end

TrackConn(UserInputService.JumpRequest:Connect(function()
    TriggerSuperJump(true)
end))

local function RestoreCollisions()
    for _, part in ipairs(LocalPartsCache) do
        if part and part.Parent then
            local orig = OriginalCollideCache[part]
            if orig ~= nil then pcall(function() part.CanCollide = orig end) end
        end
    end
end

local function CleanupFlyPhysics()
    local char = LocalPlayer.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        if root then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.PlatformStand = false
                hum:ChangeState(Enum.HumanoidStateType.Freefall)
            end)
        end
    end
end

TrackConn(UserInputService.InputBegan:Connect(function(input, processed)
    if not ScriptActive then return end

    if Config.Aimbot.KeyType == "Mouse" then
        local enumBtn = SafeMouseEnum(Config.Aimbot.MouseBtn)
        if enumBtn and input.UserInputType == enumBtn then AimKeyHeld = true end
    elseif input.KeyCode == SafeKeyEnum(Config.Aimbot.KeyCodeName, Enum.KeyCode.E) then
        AimKeyHeld = true
    end

    if not processed then
        if Config.MagicBullet.Enabled and Config.MagicBullet.SnapFallback and not MetamethodHookActive
            and input.UserInputType == Enum.UserInputType.MouseButton1 then
            local cam = Workspace.CurrentCamera or Camera
            local targetPart = GetBestMagicTarget(cam)
            if cam and targetPart then
                local savedCF = cam.CFrame
                cam.CFrame = CFrame.lookAt(savedCF.Position, targetPart.Position)
                task.defer(function()
                    if cam and not IsAimActive() then cam.CFrame = savedCF end
                end)
            end
        end

        if input.KeyCode == SafeKeyEnum(Config.Movement.FlyKeyName, Enum.KeyCode.X) then
            Config.Movement.FlyEnabled = not Config.Movement.FlyEnabled
            if not Config.Movement.FlyEnabled then CleanupFlyPhysics() end
        elseif input.KeyCode == SafeKeyEnum(Config.Misc.InvisKeyName, Enum.KeyCode.V) then
            Config.Misc.Invisible = not Config.Misc.Invisible
            ToggleFEGhostInvis(Config.Misc.Invisible)
        elseif input.KeyCode == SafeKeyEnum(Config.Misc.GodmodeKeyName, Enum.KeyCode.G) then
            Config.Misc.Godmode = not Config.Misc.Godmode
            ToggleGodmode(Config.Misc.Godmode)
        elseif input.KeyCode == Enum.KeyCode.Space and Config.Movement.SuperJump then
            TriggerSuperJump(true)
        end
    end
end))

TrackConn(UserInputService.InputEnded:Connect(function(input)
    if Config.Aimbot.KeyType == "Mouse" then
        local enumBtn = SafeMouseEnum(Config.Aimbot.MouseBtn)
        if enumBtn and input.UserInputType == enumBtn then
            AimKeyHeld = false
            LockedTargetPart = nil
        end
    elseif input.KeyCode == SafeKeyEnum(Config.Aimbot.KeyCodeName, Enum.KeyCode.E) then
        AimKeyHeld = false
        LockedTargetPart = nil
    end
end))

local NoClipWasActive = false
TrackConn(RunService.Stepped:Connect(function()
    if not ScriptActive then return end
    local char = LocalPlayer.Character
    if Config.Movement.FlyEnabled and char then
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if hum then
            hum.PlatformStand = false
            if hum:GetState() ~= Enum.HumanoidStateType.Freefall then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
            end
        end
    end

    local wantNoClip = Config.Movement.NoClip or Config.Movement.FlyEnabled or Config.Teleport.RoofFollow
    if wantNoClip then
        NoClipWasActive = true
        for _, part in ipairs(LocalPartsCache) do
            if part and part.Parent and part.CanCollide then part.CanCollide = false end
        end
    elseif NoClipWasActive then
        NoClipWasActive = false
        RestoreCollisions()
    end

    if Config.AntiAim.Enabled and not Config.Teleport.RoofFollow and char and EngineAddons.ApplyAntiAim then
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        local hum = char:FindFirstChildOfClass("Humanoid")
        local cam = Workspace.CurrentCamera or Camera
        if root and hum and cam then EngineAddons.ApplyAntiAim(root, hum, cam, false) end
    end
end))

-- -----------------------------------------------------------------------------
-- TELEPORT
-- -----------------------------------------------------------------------------
local SelectedPlayerLabel = nil
local RoofFollowBtn = nil

local function GetSelectedTargetEntity()
    local target = Config.Teleport.SelectedPlayer
    if not target or not target.Parent then
        target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                target = p
                Config.Teleport.SelectedPlayer = p
                if SelectedPlayerLabel then SelectedPlayerLabel.Text = "Seçilen Hedef: " .. p.Name end
                break
            end
        end
    end
    if target and target.Character then
        local root = target.Character:FindFirstChild("HumanoidRootPart") or target.Character:FindFirstChild("Torso") or target.Character:FindFirstChild("UpperTorso")
        local head = target.Character:FindFirstChild("Head")
        local hum = target.Character:FindFirstChildOfClass("Humanoid")
        if root then
            return {Player = target, Character = target.Character, Root = root, Head = head, Humanoid = hum}
        end
    end
    return nil
end

local function SetFollowState(enabled)
    Config.Teleport.RoofFollow = enabled
    if RoofFollowBtn then
        if enabled then
            RoofFollowBtn.Text = "🎯 Tepesinde Takip: AÇIK (Durdur)"
            RoofFollowBtn.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
            RoofFollowBtn.TextColor3 = Color3.fromRGB(10, 10, 12)
        else
            RoofFollowBtn.Text = "🎯 Tepesine Işınlan & Takip Et"
            RoofFollowBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
            RoofFollowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    if not enabled then CleanupFlyPhysics() end
end

local TeleportInProgress = false
local function UprightLookAt(fromPos, toPos)
    local flat = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
    if flat.Magnitude < 0.01 then return CFrame.new(fromPos) end
    return CFrame.lookAt(fromPos, fromPos + flat)
end

local function BypassTeleport(getDestCF, onArrived)
    if TeleportInProgress then return end
    local myChar = LocalPlayer.Character
    if not myChar then return end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso")
    local myHum = myChar:FindFirstChildOfClass("Humanoid")
    if not myRoot then return end

    TeleportInProgress = true
    task.spawn(function()
        ApplyCharacterBypasses(myChar)
        if myHum and myHum.SeatPart then
            myHum.Sit = false
            task.wait(0.03)
        end

        local destCF = getDestCF()
        if not destCF then TeleportInProgress = false; return end

        if Workspace.StreamingEnabled then
            pcall(function() LocalPlayer:RequestStreamAroundAsync(destCF.Position, 2) end)
        end

        if Config.Teleport.TpMode == "Bypass Adım" then
            local maxTime = os.clock() + 5.0
            local lastClock = os.clock()
            while ScriptActive and os.clock() < maxTime do
                local dt = RunService.Heartbeat:Wait()
                if not myRoot or not myRoot.Parent then break end
                local curDest = getDestCF()
                if not curDest then break end

                for _, part in ipairs(LocalPartsCache) do
                    if part and part.Parent then part.CanCollide = false end
                end
                if myHum then
                    myHum.PlatformStand = false
                    pcall(function() myHum:ChangeState(Enum.HumanoidStateType.Running) end)
                end

                local pos = myRoot.Position
                local delta = curDest.Position - pos
                local dist = delta.Magnitude
                local spd = math.clamp(Config.Teleport.StepSpeed, 40, 450)
                local step = spd * math.clamp(dt, 0.004, 0.05)

                myRoot.AssemblyAngularVelocity = Vector3.zero
                if dist <= step then
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.CFrame = UprightLookAt(curDest.Position, curDest.Position + curDest.LookVector)
                    break
                else
                    local dir = delta.Unit
                    myRoot.AssemblyLinearVelocity = dir * spd
                    myRoot.CFrame = UprightLookAt(pos + dir * step, curDest.Position)
                end
                if (os.clock() - lastClock) > 0.35 then
                    lastClock = os.clock()
                    if Workspace.StreamingEnabled then
                        pcall(function() LocalPlayer:RequestStreamAroundAsync(curDest.Position, 2) end)
                    end
                end
            end
        else
            pcall(function() myRoot.Anchored = false end)
            if myHum then myHum.PlatformStand = false end
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.CFrame = UprightLookAt(destCF.Position, destCF.Position + destCF.LookVector)
        end

        if not Config.Movement.NoClip and not Config.Movement.FlyEnabled and not Config.Teleport.RoofFollow then
            RestoreCollisions()
        end
        TeleportInProgress = false
        if onArrived then pcall(onArrived) end
    end)
end

-- -----------------------------------------------------------------------------
-- HEARTBEAT
-- -----------------------------------------------------------------------------
local antiAimSpin = 0
local jitterFlip = 1
local lastJitterTick = 0

TrackConn(RunService.Heartbeat:Connect(function(deltaTime)
    if not ScriptActive then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    local hum = char:FindFirstChildOfClass("Humanoid")
    local cam = Workspace.CurrentCamera or Camera
    if not root then return end

    local dt = math.clamp(deltaTime, 0.001, 0.05)

    if Config.Teleport.RoofFollow and not TeleportInProgress then
        local te = GetSelectedTargetEntity()
        if not te or (te.Humanoid and te.Humanoid.Health <= 0) then
            SetFollowState(false)
        else
            local hoverPos = (te.Root.CFrame * CFrame.new(0, Config.Teleport.HoverHeight, Config.Teleport.HoverBack)).Position
            local lookAt = (te.Head and te.Head.Position) or te.Root.Position
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if hum then hum.PlatformStand = false end
            if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and cam then
                root.CFrame = UprightLookAt(hoverPos, hoverPos + cam.CFrame.LookVector)
            else
                root.CFrame = UprightLookAt(hoverPos, lookAt)
            end
        end
    elseif Config.Movement.FlyEnabled and hum and hum.Health > 0 and cam then
        local now = os.clock()
        local moveVector = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector = moveVector + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector = moveVector - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector = moveVector - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector = moveVector + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector = moveVector + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveVector = moveVector - Vector3.new(0, 1, 0)
        end

        if Config.Movement.AntiRadar and EngineAddons.LastMovePos and (root.Position - EngineAddons.LastMovePos).Magnitude > 11 then
            EngineAddons.RadarPauseUntil = now + 0.28
        end
        root.AssemblyLinearVelocity = Vector3.new(0, 0.4, 0)
        root.AssemblyAngularVelocity = Vector3.zero
        if now >= (EngineAddons.RadarPauseUntil or 0) and moveVector.Magnitude > 0.01 then
            local maxStep = Config.Movement.AntiRadar and 0.65 or 4.0
            local step = moveVector.Unit * math.min(Config.Movement.FlySpeed * dt, maxStep)
            local rotOnly = root.CFrame - root.CFrame.Position
            local nextPos = root.Position + step
            root.CFrame = CFrame.new(nextPos) * rotOnly
            EngineAddons.LastMovePos = nextPos
        else
            EngineAddons.LastMovePos = root.Position
        end
    elseif Config.Movement.SpeedEnabled and hum and hum.Health > 0 then
        local now = os.clock()
        if Config.Movement.AntiRadar and EngineAddons.LastMovePos and (root.Position - EngineAddons.LastMovePos).Magnitude > 10 then
            EngineAddons.RadarPauseUntil = now + 0.28
        end
        local moveDir = hum.MoveDirection
        if now >= (EngineAddons.RadarPauseUntil or 0) and moveDir.Magnitude > 0.05 then
            local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
            if flatDir.Magnitude > 0.01 then
                flatDir = flatDir.Unit
                if Config.Movement.SpeedMode == "Velocity" then
                    local spd = Config.Movement.AntiRadar and math.min(Config.Movement.SpeedValue, 34) or Config.Movement.SpeedValue
                    local curY = root.AssemblyLinearVelocity.Y
                    root.AssemblyLinearVelocity = Vector3.new(flatDir.X * spd, curY, flatDir.Z * spd)
                    EngineAddons.LastMovePos = root.Position
                else
                    local extra = math.max(Config.Movement.SpeedValue - 16, 0)
                    if extra > 0 then
                        local stepDist = extra * dt
                        if Config.Movement.AntiRadar then stepDist = math.min(stepDist, 0.50) end
                        local hit = false
                        if not Config.Movement.NoClip then
                            local params = RaycastParams.new()
                            params.FilterType = RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = {char}
                            local res = Workspace:Raycast(root.Position, flatDir * (stepDist + 1.8), params)
                            if res and res.Instance and res.Instance.CanCollide then hit = true end
                        end
                        if not hit then
                            local nextPos = root.Position + (flatDir * stepDist)
                            root.CFrame = CFrame.new(nextPos) * (root.CFrame - root.CFrame.Position)
                            EngineAddons.LastMovePos = nextPos
                        end
                    end
                end
            end
        else
            EngineAddons.LastMovePos = root.Position
        end
    else
        EngineAddons.LastMovePos = nil
    end

    if Config.AntiAim.Enabled and not Config.Teleport.RoofFollow and cam then
        if hum and EngineAddons.ApplyAntiAim then
            EngineAddons.ApplyAntiAim(root, hum, cam, false)
        end
    elseif AutoRotateSaved ~= nil then
        if hum then pcall(function() hum.AutoRotate = AutoRotateSaved end) end
        AutoRotateSaved = nil
    end

    if hum and hum.Health > 0 and not Config.Movement.SpeedEnabled then
        if hum.WalkSpeed > 17.5 and hum.WalkSpeed <= 44 then
            if not EngineAddons.LearnedDrinkWalkSpeed or hum.WalkSpeed > EngineAddons.LearnedDrinkWalkSpeed then
                EngineAddons.LearnedDrinkWalkSpeed = hum.WalkSpeed
            end
        end
    end
    if Config.Misc.Godmode and hum then
        if hum.MaxHealth > 0 and hum.Health < hum.MaxHealth then
            pcall(function() hum.Health = hum.MaxHealth end)
        end
        local voidLevel = Workspace.FallenPartsDestroyHeight
        if type(voidLevel) == "number" and voidLevel == voidLevel and root.Position.Y < (voidLevel + 30) then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(root.Position.X, 120, root.Position.Z)
        end
    end
end))

function EngineAddons.ApplyAntiAim(root, hum, cam, preserveCam)
    if not (root and root.Parent and hum and hum.Health > 0 and cam) then return end
    if AutoRotateSaved == nil then AutoRotateSaved = hum.AutoRotate end
    if hum.AutoRotate then pcall(function() hum.AutoRotate = false end) end

    local camLook = cam.CFrame.LookVector
    local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
    if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) end
    local baseYaw = math.atan2(-flatLook.X, -flatLook.Z)

    local now = os.clock()
    local offsetDeg = 0
    local mode = Config.AntiAim.Mode
    if mode == "Ters Durma" then offsetDeg = 180
    elseif mode == "Sağa Bak" then offsetDeg = -90
    elseif mode == "Sola Bak" then offsetDeg = 90
    elseif mode == "Mevlana (360°)" then offsetDeg = (now * Config.AntiAim.SpinSpeed * 14) % 360
    elseif mode == "Jitter" then
        if (now - lastJitterTick) >= 0.06 then lastJitterTick = now; jitterFlip = -jitterFlip end
        offsetDeg = 180 + (jitterFlip * Config.AntiAim.JitterAngle)
    elseif mode == "Rastgele" then
        if (now - (EngineAddons.AntiAimRandTick or 0)) >= 0.08 then
            EngineAddons.AntiAimRandTick = now
            EngineAddons.AntiAimRandDeg = math.random(-180, 180)
        end
        offsetDeg = EngineAddons.AntiAimRandDeg
    elseif mode == "Özel Açı" then offsetDeg = Config.AntiAim.CustomYaw end

    local finalYaw = baseYaw + math.rad(offsetDeg)
    local savedCamCF = preserveCam and cam.CFrame or nil
    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, finalYaw, 0)
    if savedCamCF then cam.CFrame = savedCamCF end
end

local function ApplyStreamProof(enable)
    if not ScreenGui or not ScreenGui.Parent then SafeParent(ScreenGui) end
    ScreenGui.Enabled = true
    local spFn = setstreamproof or SetStreamProof or set_stream_proof
    if type(spFn) == "function" then pcall(spFn, enable) end
    if enable then
        if type(protect_gui) == "function" then pcall(protect_gui, ScreenGui)
        elseif type(protectgui) == "function" then pcall(protectgui, ScreenGui)
        elseif syn and type(syn.protect_gui) == "function" then pcall(syn.protect_gui, ScreenGui) end
        if type(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and typeof(hui) == "Instance" and hui ~= game then
                local renderable = (not IsXeno)
                    or (CoreGui and (hui == CoreGui or hui:IsDescendantOf(CoreGui)))
                    or hui:IsDescendantOf(LocalPlayer)
                    or hui:IsA("BasePlayerGui")
                if renderable then pcall(function() ScreenGui.Parent = hui end) end
            end
        end
        if type(spFn) ~= "function" and not EngineAddons.StreamWarned then
            EngineAddons.StreamWarned = true
            warn("[ICLAL CODE] StreamProof: Xeno'da setstreamproof yok.")
        end
    else
        SafeParent(ScreenGui)
    end
end

local function RestoreWallPass()
    EngineAddons.WallTaskGen = EngineAddons.WallTaskGen + 1
    if EngineAddons.WallAddedConn then
        pcall(function() EngineAddons.WallAddedConn:Disconnect() end)
        EngineAddons.WallAddedConn = nil
    end
    local saved = EngineAddons.WallQuerySaved
    EngineAddons.WallQuerySaved = {}
    EngineAddons.WallPassActive = false
    task.spawn(function()
        local n = 0
        for part, orig in pairs(saved) do
            if part and part.Parent then pcall(function() part.CanQuery = orig end) end
            n = n + 1
            if (n % 250) == 0 then task.wait() end
        end
    end)
end

local function UpdateWallPass(now)
    local wantWallPass = Config.MagicBullet.Wallbang
    if not wantWallPass then
        if EngineAddons.WallPassActive then RestoreWallPass() end
        return
    end
    if EngineAddons.WallPassActive and (now - EngineAddons.LastWallTick) < 3.0 then return end
    EngineAddons.LastWallTick = now
    local firstRun = not EngineAddons.WallPassActive
    EngineAddons.WallPassActive = true

    local cam = Workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso"))
    local floorCutY = myRoot and (myRoot.Position.Y - 2.3) or -99999

    local function ShouldDisableWallQuery(desc)
        if not desc or not desc.Parent or not desc:IsA("BasePart") then return false end
        if cam and desc:IsDescendantOf(cam) then return false end
        local mdl = desc:FindFirstAncestorOfClass("Model")
        if mdl and (Players:GetPlayerFromCharacter(mdl) ~= nil or VehicleCache[mdl] ~= nil) then return false end
        local topY = desc.Position.Y + (desc.Size.Y * 0.5)
        if topY <= floorCutY then return false end
        if desc.Size.Y <= 2.8 and desc.Position.Y <= floorCutY + 0.5 then return false end
        return true
    end

    if firstRun and not EngineAddons.WallAddedConn then
        EngineAddons.WallAddedConn = Workspace.DescendantAdded:Connect(function(desc)
            if ScriptActive and Config.MagicBullet.Wallbang and ShouldDisableWallQuery(desc) then
                if EngineAddons.WallQuerySaved[desc] == nil then
                    EngineAddons.WallQuerySaved[desc] = desc.CanQuery
                end
                if desc.CanQuery then pcall(function() desc.CanQuery = false end) end
            end
        end)
    end

    EngineAddons.WallTaskGen = EngineAddons.WallTaskGen + 1
    local myGen = EngineAddons.WallTaskGen
    task.spawn(function()
        local all = Workspace:GetDescendants()
        for i = 1, #all do
            if not ScriptActive or not Config.MagicBullet.Wallbang or EngineAddons.WallTaskGen ~= myGen then return end
            local desc = all[i]
            if ShouldDisableWallQuery(desc) then
                if EngineAddons.WallQuerySaved[desc] == nil then
                    EngineAddons.WallQuerySaved[desc] = desc.CanQuery
                end
                if desc.CanQuery then pcall(function() desc.CanQuery = false end) end
            end
            if (i % 250) == 0 then task.wait() end
        end
    end)
end

local function ToggleFpsBoost(enable)
    local Lighting = SafeService("Lighting") or game:GetService("Lighting")
    local Terrain = Workspace:FindFirstChildOfClass("Terrain")
    EngineAddons.FpsTaskGen = EngineAddons.FpsTaskGen + 1
    local myGen = EngineAddons.FpsTaskGen

    if EngineAddons.FpsAddedConn then
        pcall(function() EngineAddons.FpsAddedConn:Disconnect() end)
        EngineAddons.FpsAddedConn = nil
    end

    if enable then
        if EngineAddons.FpsSavedQuality == nil then
            pcall(function()
                EngineAddons.FpsSavedQuality = settings().Rendering.QualityLevel
            end)
        end
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)

        if not EngineAddons.FpsSavedLighting then
            EngineAddons.FpsSavedLighting = {
                GlobalShadows = Lighting.GlobalShadows,
                FogEnd = Lighting.FogEnd,
                Brightness = Lighting.Brightness,
                ShadowSoftness = Lighting.ShadowSoftness,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
            }
        end
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.ShadowSoftness = 0
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.FogEnd = 9e9
        end)
        if Terrain then
            if EngineAddons.FpsSavedDecoration == nil then
                EngineAddons.FpsSavedDecoration = {
                    WaterWaveSize = Terrain.WaterWaveSize,
                    WaterReflectance = Terrain.WaterReflectance
                }
            end
            pcall(function()
                if sethiddenproperty then
                    sethiddenproperty(Terrain, "Decoration", false)
                else
                    Terrain.Decoration = false
                end
                Terrain.WaterWaveSize = 0
                Terrain.WaterReflectance = 0
            end)
        end
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj.Name ~= "ICLALWorldCC" and obj.Name ~= "ICLALWorldAtmo" then
                if obj:IsA("PostEffect") or (obj:IsA("Atmosphere") and Config.World.SkyTheme == "Normal") or obj:IsA("Clouds") then
                    if EngineAddons.FpsSavedEffects[obj] == nil then
                        local ok, en = pcall(function() return obj.Enabled end)
                        EngineAddons.FpsSavedEffects[obj] = ok and en or true
                    end
                    pcall(function() obj.Enabled = false end)
                end
            end
        end

        local function OptimizeInstance(desc)
            if not desc or not desc.Parent then return end
            local cam = Workspace.CurrentCamera
            if cam and desc:IsDescendantOf(cam) then return end
            local mdl = desc:FindFirstAncestorOfClass("Model")
            if mdl and Players:GetPlayerFromCharacter(mdl) ~= nil then return end

            if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke")
                or desc:IsA("Fire") or desc:IsA("Sparkles") or desc:IsA("PointLight") or desc:IsA("SpotLight") or desc:IsA("SurfaceLight") then
                if EngineAddons.FpsSavedEffects[desc] == nil then
                    local ok, en = pcall(function() return desc.Enabled end)
                    EngineAddons.FpsSavedEffects[desc] = ok and en or true
                end
                pcall(function() desc.Enabled = false end)
            elseif desc:IsA("Explosion") then
                pcall(function() desc.Visible = false end)
            elseif desc:IsA("Decal") or desc:IsA("Texture") then
                if EngineAddons.FpsSavedParts[desc] == nil then
                    EngineAddons.FpsSavedParts[desc] = { Transp = desc.Transparency }
                end
                pcall(function() desc.Transparency = 1 end)
            elseif desc:IsA("BasePart") then
                local lname = desc.Name:lower()
                local mname = mdl and mdl.Name:lower() or ""
                local isFoliage = lname:find("bush") or lname:find("grass") or lname:find("leaf") or lname:find("leaves")
                    or lname:find("foliage") or lname:find("tree") or lname:find("shrub") or lname:find("plant") or lname:find("weed") or lname:find("fern")
                    or mname:find("bush") or mname:find("grass") or mname:find("tree") or mname:find("foliage")
                if EngineAddons.FpsSavedParts[desc] == nil then
                    EngineAddons.FpsSavedParts[desc] = {
                        CastShadow = desc.CastShadow,
                        Transparency = isFoliage and desc.Transparency or nil
                    }
                end
                pcall(function()
                    desc.CastShadow = false
                    if isFoliage then desc.Transparency = 1 end
                end)
            end
        end

        EngineAddons.FpsAddedConn = Workspace.DescendantAdded:Connect(function(desc)
            if not ScriptActive or not Config.Extras.FpsBoost or EngineAddons.FpsTaskGen ~= myGen then return end
            OptimizeInstance(desc)
        end)

        task.spawn(function()
            local all = Workspace:GetDescendants()
            for i = 1, #all do
                if not ScriptActive or not Config.Extras.FpsBoost or EngineAddons.FpsTaskGen ~= myGen then return end
                OptimizeInstance(all[i])
                if (i % 250) == 0 then task.wait() end
            end
        end)
    else
        if EngineAddons.FpsSavedQuality ~= nil then
            local q = EngineAddons.FpsSavedQuality
            pcall(function() settings().Rendering.QualityLevel = q end)
            EngineAddons.FpsSavedQuality = nil
        end
        if EngineAddons.FpsSavedLighting then
            local sl = EngineAddons.FpsSavedLighting
            pcall(function()
                Lighting.GlobalShadows = sl.GlobalShadows
                Lighting.FogEnd = sl.FogEnd
                Lighting.ShadowSoftness = sl.ShadowSoftness
                Lighting.EnvironmentDiffuseScale = sl.EnvironmentDiffuseScale
                Lighting.EnvironmentSpecularScale = sl.EnvironmentSpecularScale
            end)
            EngineAddons.FpsSavedLighting = nil
        end
        if Terrain then
            local sd = EngineAddons.FpsSavedDecoration
            pcall(function()
                if sethiddenproperty then sethiddenproperty(Terrain, "Decoration", true)
                else Terrain.Decoration = true end
                if type(sd) == "table" then
                    Terrain.WaterWaveSize = sd.WaterWaveSize
                    Terrain.WaterReflectance = sd.WaterReflectance
                end
            end)
            EngineAddons.FpsSavedDecoration = nil
        end

        local savedEffects = EngineAddons.FpsSavedEffects
        local savedParts = EngineAddons.FpsSavedParts
        EngineAddons.FpsSavedEffects = {}
        EngineAddons.FpsSavedParts = {}

        task.spawn(function()
            local n = 0
            for obj, origEn in pairs(savedEffects) do
                if EngineAddons.FpsTaskGen ~= myGen then return end
                if obj and obj.Parent then pcall(function() obj.Enabled = origEn end) end
                n = n + 1
                if (n % 250) == 0 then task.wait() end
            end
            for obj, orig in pairs(savedParts) do
                if EngineAddons.FpsTaskGen ~= myGen then return end
                if obj and obj.Parent then
                    pcall(function()
                        if orig.Transp ~= nil then obj.Transparency = orig.Transp end
                        if orig.CastShadow ~= nil then obj.CastShadow = orig.CastShadow end
                        if orig.Transparency ~= nil then obj.Transparency = orig.Transparency end
                    end)
                end
                n = n + 1
                if (n % 250) == 0 then task.wait() end
            end
            if EngineAddons.ApplyWorld and EngineAddons.FpsTaskGen == myGen then
                EngineAddons.ApplyWorld()
            end
        end)
    end
end

-- -----------------------------------------------------------------------------
-- WEAPON MODS
-- -----------------------------------------------------------------------------
local function RestoreWeaponMods()
    for inst, val in pairs(EngineAddons.SavedToolValues) do
        if inst and inst.Parent then pcall(function() inst.Value = val end) end
    end
    table.clear(EngineAddons.SavedToolValues)
    for _, rec in pairs(EngineAddons.SavedToolAttrs) do
        if rec.Inst and rec.Inst.Parent then pcall(function() rec.Inst:SetAttribute(rec.Name, rec.Val) end) end
    end
    table.clear(EngineAddons.SavedToolAttrs)
    for _, rec in ipairs(EngineAddons.SavedGcWeaponFields) do
        if type(rec.Tbl) == "table" then
            pcall(rawset, rec.Tbl, rec.Key, rec.Val)
        end
    end
    table.clear(EngineAddons.SavedGcWeaponFields)
    EngineAddons.GcWeaponLookup = setmetatable({}, { __mode = "k" })
end

function EngineAddons.RestoreStaminaMods()
    for _, c in ipairs(EngineAddons.StaminaConns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(EngineAddons.StaminaConns)
    for inst, val in pairs(EngineAddons.SavedStaminaValues) do
        if inst and inst.Parent then pcall(function() inst.Value = val end) end
    end
    table.clear(EngineAddons.SavedStaminaValues)
    table.clear(EngineAddons.StaminaValueTargets)
    for _, rec in pairs(EngineAddons.SavedStaminaAttrs) do
        if rec.Inst and rec.Inst.Parent then pcall(function() rec.Inst:SetAttribute(rec.Name, rec.Val) end) end
    end
    table.clear(EngineAddons.SavedStaminaAttrs)
    for _, rec in ipairs(EngineAddons.SavedGcStaminaFields) do
        if type(rec.Tbl) == "table" then
            pcall(rawset, rec.Tbl, rec.Key, rec.Val)
        end
    end
    table.clear(EngineAddons.SavedGcStaminaFields)
    table.clear(EngineAddons.GcStaminaLive)
    EngineAddons.GcStaminaLookup = setmetatable({}, { __mode = "k" })
    if EngineAddons.OrigWalkSpeed ~= nil then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.WalkSpeed = EngineAddons.OrigWalkSpeed end) end
        EngineAddons.OrigWalkSpeed = nil
    end
end

do
    local function IsExcludedTable(tbl)
        return tbl == Config or tbl == DefaultConfig or tbl == EngineAddons
            or tbl == Colors or tbl == Pages or tbl == TabButtons
            or tbl == EspVisuals or tbl == VehicleVisuals or tbl == SyncControls or tbl == ThemeListeners
    end

    local function SafeInstKey(inst, suffix)
        local ok, id = pcall(function() return inst:GetDebugId() end)
        return (ok and id or tostring(inst)) .. ":" .. suffix
    end

    local function RecordGcWeapon(tbl, key, origVal)
        local seen = EngineAddons.GcWeaponLookup[tbl]
        if not seen then
            seen = {}
            EngineAddons.GcWeaponLookup[tbl] = seen
        end
        if not seen[key] then
            seen[key] = true
            table.insert(EngineAddons.SavedGcWeaponFields, { Tbl = tbl, Key = key, Val = origVal })
        end
    end

    local function RecordGcStamina(tbl, key, origVal, targetVal)
        local seen = EngineAddons.GcStaminaLookup[tbl]
        if not seen then
            seen = {}
            EngineAddons.GcStaminaLookup[tbl] = seen
        end
        if not seen[key] then
            seen[key] = true
            table.insert(EngineAddons.SavedGcStaminaFields, { Tbl = tbl, Key = key, Val = origVal })
            if targetVal ~= nil then
                table.insert(EngineAddons.GcStaminaLive, { Tbl = tbl, Key = key, Target = targetVal })
            end
        end
    end

    local function ZeroWeaponValue(v)
        local tv = typeof(v)
        if tv == "number" then return 0 end
        if tv == "Vector2" then return Vector2.zero end
        if tv == "Vector3" then return Vector3.zero end
        return nil
    end

    local function IsRecoilKey(lk)
        if lk:find("norecoil") or lk:find("antirecoil") or lk:find("recover") or lk:find("restore") or lk:find("cooldown") or lk:find("damp") then
            return false
        end
        return lk:find("recoil") or lk:find("kick") or lk:find("camshake") or lk:find("shake")
            or lk:find("climb") or lk:find("punch") or lk:find("viewkick") or lk:find("sway") or lk:find("gunbob")
    end

    local function IsSpreadKey(lk)
        if lk:find("nospread") or lk:find("antispread") or lk:find("reload") or lk:find("damage") or lk:find("range") then
            return false
        end
        return lk:find("spread") or lk:find("bloom") or lk:find("deviation") or lk:find("inaccuracy")
            or lk:find("dispersion") or lk:find("pellet") or lk:find("cone")
    end

    local function PatchWeaponInstance(inst)
        if not (Config.Extras.NoRecoil or Config.Extras.NoSpread) or not inst or not inst.Parent then return end
        local lname = inst.Name:lower()
        if inst:IsA("NumberValue") or inst:IsA("IntValue") or inst:IsA("Vector3Value") then
            local wantRec = Config.Extras.NoRecoil and IsRecoilKey(lname)
            local wantSpr = Config.Extras.NoSpread and IsSpreadKey(lname)
            if wantRec or wantSpr then
                if EngineAddons.SavedToolValues[inst] == nil then EngineAddons.SavedToolValues[inst] = inst.Value end
                local z = inst:IsA("Vector3Value") and Vector3.zero or 0
                if inst.Value ~= z then pcall(function() inst.Value = z end) end
            end
        end
        local attrsOk, attrs = pcall(function() return inst:GetAttributes() end)
        if attrsOk and type(attrs) == "table" then
            for attrName, attrVal in pairs(attrs) do
                local z = ZeroWeaponValue(attrVal)
                if z ~= nil then
                    local la = attrName:lower()
                    local wantRec = Config.Extras.NoRecoil and IsRecoilKey(la)
                    local wantSpr = Config.Extras.NoSpread and IsSpreadKey(la)
                    if wantRec or wantSpr then
                        local key = SafeInstKey(inst, attrName)
                        if EngineAddons.SavedToolAttrs[key] == nil then
                            EngineAddons.SavedToolAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal }
                        end
                        if attrVal ~= z then pcall(function() inst:SetAttribute(attrName, z) end) end
                    end
                end
            end
        end
    end

    local function FindSiblingMaxStamina(inst, baseVal)
        local parent = inst.Parent
        if parent then
            for _, sib in ipairs(parent:GetChildren()) do
                if (sib:IsA("NumberValue") or sib:IsA("IntValue")) then
                    local sn = sib.Name:lower()
                    if (sn:find("maxstamina") or sn:find("maxenergy") or sn:find("maxendurance") or sn == "max") and sib.Value > 0 then
                        return sib.Value
                    end
                end
            end
        end
        if type(baseVal) == "number" and baseVal >= 10 then return math.max(baseVal, 100) end
        return 100
    end

    local function PatchStaminaInstance(inst)
        if not Config.Extras.NoStamina or not inst or not inst.Parent then return end
        local lname = inst.Name:lower()
        if inst:IsA("NumberValue") or inst:IsA("IntValue") then
            if lname:find("staminadrain") or lname:find("drainrate") or lname:find("sprintcost") or lname:find("staminacost")
                or lname:find("energycost") or lname:find("energydrain") or lname:find("fatigue") or lname:find("exhaust") then
                if EngineAddons.SavedStaminaValues[inst] == nil then EngineAddons.SavedStaminaValues[inst] = inst.Value end
                EngineAddons.StaminaValueTargets[inst] = 0
                if inst.Value ~= 0 then pcall(function() inst.Value = 0 end) end
            elseif (lname == "stamina" or lname == "energy" or lname == "endurance" or lname:find("currentstamina") or lname:find("sprintenergy"))
                and not lname:find("max") and not lname:find("regen") and not lname:find("recover") and not lname:find("cooldown") then
                local targetVal = FindSiblingMaxStamina(inst, inst.Value)
                if EngineAddons.SavedStaminaValues[inst] == nil then
                    EngineAddons.SavedStaminaValues[inst] = inst.Value
                    local c = inst.Changed:Connect(function(nv)
                        if Config.Extras.NoStamina and ScriptActive and nv < targetVal then
                            pcall(function() inst.Value = targetVal end)
                        end
                    end)
                    table.insert(EngineAddons.StaminaConns, c)
                end
                EngineAddons.StaminaValueTargets[inst] = targetVal
                if inst.Value < targetVal then pcall(function() inst.Value = targetVal end) end
            end
        elseif inst:IsA("BoolValue") then
            if lname:find("exhaust") or lname:find("tired") or lname:find("outofstamina") or lname:find("fatigued") then
                if EngineAddons.SavedStaminaValues[inst] == nil then EngineAddons.SavedStaminaValues[inst] = inst.Value end
                EngineAddons.StaminaValueTargets[inst] = false
                if inst.Value ~= false then pcall(function() inst.Value = false end) end
            elseif lname:find("cansprint") or lname:find("canrun") or lname:find("infinitestamina") or lname:find("infstamina")
                or lname:find("drinkboost") or lname:find("speedboost") or lname:find("energydrink") or lname:find("sugar") then
                if EngineAddons.SavedStaminaValues[inst] == nil then EngineAddons.SavedStaminaValues[inst] = inst.Value end
                EngineAddons.StaminaValueTargets[inst] = true
                if inst.Value ~= true then pcall(function() inst.Value = true end) end
            end
        end
        if (inst:IsA("NumberValue") or inst:IsA("IntValue")) and (lname:find("drink") or lname:find("purple") or lname:find("boost") or lname:find("juice") or lname:find("speedbuff"))
            and (lname:find("time") or lname:find("dur") or lname:find("timer") or lname:find("left")) then
            if EngineAddons.SavedStaminaValues[inst] == nil then EngineAddons.SavedStaminaValues[inst] = inst.Value end
            EngineAddons.StaminaValueTargets[inst] = 15
            if inst.Value < 15 then pcall(function() inst.Value = 15 end) end
        end

        local attrsOk, attrs = pcall(function() return inst:GetAttributes() end)
        if attrsOk and type(attrs) == "table" then
            local maxAttr = nil
            for an, av in pairs(attrs) do
                if type(av) == "number" then
                    local la = an:lower()
                    if la:find("maxstamina") or la:find("maxenergy") or la:find("maxendurance") then maxAttr = av end
                end
            end
            for attrName, attrVal in pairs(attrs) do
                local la = attrName:lower()
                if type(attrVal) == "number" then
                    if la:find("staminadrain") or la:find("drainrate") or la:find("sprintcost") or la:find("staminacost")
                        or la:find("fatigue") or la:find("exhaust") then
                        local key = SafeInstKey(inst, attrName)
                        if EngineAddons.SavedStaminaAttrs[key] == nil then
                            EngineAddons.SavedStaminaAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal, Target = 0 }
                        end
                        if attrVal ~= 0 then pcall(function() inst:SetAttribute(attrName, 0) end) end
                    elseif (la == "stamina" or la == "energy" or la == "endurance" or la:find("currentstamina") or la:find("sprintenergy"))
                        and not la:find("max") and not la:find("regen") and not la:find("recover") then
                        local target = (maxAttr and maxAttr > 0) and maxAttr or math.max(attrVal, 100)
                        local key = SafeInstKey(inst, attrName)
                        if EngineAddons.SavedStaminaAttrs[key] == nil then
                            EngineAddons.SavedStaminaAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal, Target = target }
                            local c = inst:GetAttributeChangedSignal(attrName):Connect(function()
                                if Config.Extras.NoStamina and ScriptActive then
                                    local cur = inst:GetAttribute(attrName)
                                    if type(cur) == "number" and cur < target then
                                        pcall(function() inst:SetAttribute(attrName, target) end)
                                    end
                                end
                            end)
                            table.insert(EngineAddons.StaminaConns, c)
                        end
                        if attrVal < target then pcall(function() inst:SetAttribute(attrName, target) end) end
                    end
                elseif type(attrVal) == "boolean" then
                    if la:find("exhaust") or la:find("tired") or la:find("outofstamina") then
                        local key = SafeInstKey(inst, attrName)
                        if EngineAddons.SavedStaminaAttrs[key] == nil then
                            EngineAddons.SavedStaminaAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal, Target = false }
                        end
                        if attrVal ~= false then pcall(function() inst:SetAttribute(attrName, false) end) end
                    elseif la:find("cansprint") or la:find("canrun") or la:find("infinitestamina") or la:find("infstamina")
                        or la:find("drinkboost") or la:find("speedboost") or la:find("energydrink") then
                        local key = SafeInstKey(inst, attrName)
                        if EngineAddons.SavedStaminaAttrs[key] == nil then
                            EngineAddons.SavedStaminaAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal, Target = true }
                        end
                        if attrVal ~= true then pcall(function() inst:SetAttribute(attrName, true) end) end
                    end
                end
                if type(attrVal) == "number" and (la:find("drink") or la:find("purple") or la:find("boost") or la:find("juice"))
                    and (la:find("time") or la:find("dur") or la:find("timer") or la:find("left")) then
                    local key = SafeInstKey(inst, attrName)
                    if EngineAddons.SavedStaminaAttrs[key] == nil then
                        EngineAddons.SavedStaminaAttrs[key] = { Inst = inst, Name = attrName, Val = attrVal, Target = 15 }
                    end
                    if attrVal < 15 then pcall(function() inst:SetAttribute(attrName, 15) end) end
                end
            end
        end
    end

    local function ScanContainerChunked(container, gen, mode)
        if not container then return end
        local list = container:GetDescendants()
        for i = 1, #list do
            if not ScriptActive or EngineAddons.GcScanGen ~= gen then return end
            local inst = list[i]
            if mode == "weapon" then PatchWeaponInstance(inst)
            elseif mode == "stamina" then PatchStaminaInstance(inst) end
            if (i % 350) == 0 then task.wait() end
        end
    end

    function EngineAddons.ScheduleGcScan(force)
        if not ScriptActive then return end
        local wantWeapon = Config.Extras.NoRecoil or Config.Extras.NoSpread
        local wantStamina = Config.Extras.NoStamina
        if not wantWeapon and not wantStamina then return end

        local now = os.clock()
        if not force and (now - EngineAddons.LastGcScan) < 2.2 then return end
        EngineAddons.LastGcScan = now
        EngineAddons.GcScanGen = EngineAddons.GcScanGen + 1
        local myGen = EngineAddons.GcScanGen

        task.spawn(function()
            if wantWeapon then
                ScanContainerChunked(LocalPlayer.Character, myGen, "weapon")
                ScanContainerChunked(LocalPlayer:FindFirstChild("Backpack"), myGen, "weapon")
                ScanContainerChunked(SafeService("ReplicatedStorage"), myGen, "weapon")
                ScanContainerChunked(SafeService("StarterPack"), myGen, "weapon")
            end
            if wantStamina then
                PatchStaminaInstance(LocalPlayer)
                ScanContainerChunked(LocalPlayer.Character, myGen, "stamina")
                ScanContainerChunked(LocalPlayer:FindFirstChild("PlayerGui"), myGen, "stamina")
                ScanContainerChunked(LocalPlayer:FindFirstChild("PlayerScripts"), myGen, "stamina")
            end

            if type(getgc) ~= "function" then return end
            local ok, gcList = pcall(getgc, true)
            if not ok or type(gcList) ~= "table" then return end

            local subRecoilKeys = { "X", "Y", "Z", "x", "y", "z", "Min", "Max", "min", "max", "Vertical", "Horizontal", "Up", "Down", "Left", "Right", "Power", "Intensity", "Amount", "Scale", "Hip", "Ads", "ADS" }
            local getupvals = (debug and type(debug.getupvalues) == "function" and debug.getupvalues) or (type(getupvalues) == "function" and getupvalues) or nil
            local isL = (type(islclosure) == "function" and islclosure) or nil

            local function ScanWeaponTable(tbl)
                if type(tbl) ~= "table" or IsExcludedTable(tbl) then return end
                for k, v in pairs(tbl) do
                    if type(k) == "string" then
                        local lk = k:lower()
                        local matchRec = Config.Extras.NoRecoil and IsRecoilKey(lk)
                        local matchSpr = Config.Extras.NoSpread and IsSpreadKey(lk)
                        if matchRec or matchSpr then
                            local z = ZeroWeaponValue(v)
                            if z ~= nil then
                                RecordGcWeapon(tbl, k, v)
                                if v ~= z then pcall(rawset, tbl, k, z) end
                            elseif type(v) == "table" and not IsExcludedTable(v) then
                                for _, sk in ipairs(subRecoilKeys) do
                                    local sv = rawget(v, sk)
                                    local sz = ZeroWeaponValue(sv)
                                    if sz ~= nil then
                                        RecordGcWeapon(v, sk, sv)
                                        if sv ~= sz then pcall(rawset, v, sk, sz) end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            for idx = 1, #gcList do
                if not ScriptActive or EngineAddons.GcScanGen ~= myGen then return end
                local obj = gcList[idx]
                if type(obj) == "table" and not IsExcludedTable(obj) then
                    if wantWeapon then ScanWeaponTable(obj) end

                    if wantStamina then
                        local maxS = rawget(obj, "MaxStamina") or rawget(obj, "maxStamina") or rawget(obj, "MaxEnergy") or rawget(obj, "maxEnergy")
                        for k, v in pairs(obj) do
                            if type(k) == "string" then
                                local lk = k:lower()
                                if type(v) == "number" then
                                    if lk == "stamina" or lk == "currentstamina" or lk == "energy" or lk == "endurance" or lk == "sprintenergy" then
                                        if v >= 0 and v <= 500 then
                                            local tgt = (type(maxS) == "number" and maxS > 0) and maxS or math.max(v, 100)
                                            RecordGcStamina(obj, k, v, tgt)
                                            if v < tgt then pcall(rawset, obj, k, tgt) end
                                        end
                                    elseif lk == "staminadrain" or lk == "sprintdrain" or lk == "drainrate" or lk == "staminacost" or lk == "sprintcost" or lk == "energycost" then
                                        RecordGcStamina(obj, k, v, 0)
                                        if v ~= 0 then pcall(rawset, obj, k, 0) end
                                    elseif (lk:find("drink") or lk:find("purple") or lk:find("boost")) and (lk:find("time") or lk:find("dur") or lk:find("left")) and v > 0 and v <= 60 then
                                        RecordGcStamina(obj, k, v, 15)
                                        if v < 15 then pcall(rawset, obj, k, 15) end
                                    end
                                elseif type(v) == "boolean" then
                                    if lk == "exhausted" or lk == "tired" or lk == "outofstamina" or lk == "fatigued" then
                                        RecordGcStamina(obj, k, v, false)
                                        if v ~= false then pcall(rawset, obj, k, false) end
                                    elseif lk == "cansprint" or lk == "canrun" or lk == "infinitestamina" or lk == "infstamina" then
                                        RecordGcStamina(obj, k, v, true)
                                        if v ~= true then pcall(rawset, obj, k, true) end
                                    end
                                end
                            end
                        end
                    end
                elseif wantWeapon and getupvals and type(obj) == "function" and (not isL or isL(obj)) then
                    local okUp, ups = pcall(getupvals, obj)
                    if okUp and type(ups) == "table" then
                        for _, uv in pairs(ups) do
                            if type(uv) == "table" then ScanWeaponTable(uv) end
                        end
                    end
                end
                if (idx % 2000) == 0 then task.wait() end
            end
        end)
    end

    local function BindCharacterEvents(char)
        if not char then return end
        TrackConn(char.ChildAdded:Connect(function(child)
            if not ScriptActive then return end
            if child:IsA("Tool") then
                if Config.Extras.NoRecoil or Config.Extras.NoSpread or Config.Extras.NoStamina then
                    task.delay(0.1, function()
                        if ScriptActive then EngineAddons.ScheduleGcScan(true) end
                    end)
                end
            end
        end))
        if Config.Extras.NoRecoil or Config.Extras.NoSpread or Config.Extras.NoStamina then
            task.delay(0.4, function()
                if ScriptActive then EngineAddons.ScheduleGcScan(true) end
            end)
        end
    end

    if LocalPlayer.Character then BindCharacterEvents(LocalPlayer.Character) end
    TrackConn(LocalPlayer.CharacterAdded:Connect(BindCharacterEvents))

    TrackConn(RunService.Heartbeat:Connect(function(dt)
        if not ScriptActive or not Config.Extras.NoStamina then return end
        local now = os.clock()
        if (now - EngineAddons.LastStaminaTick) >= 0.08 then
            EngineAddons.LastStaminaTick = now
            for inst, tgt in pairs(EngineAddons.StaminaValueTargets) do
                if inst and inst.Parent then
                    if inst.Value ~= tgt and (type(tgt) ~= "number" or tgt == 0 or inst.Value < tgt) then
                        pcall(function() inst.Value = tgt end)
                    end
                end
            end
            for _, rec in pairs(EngineAddons.SavedStaminaAttrs) do
                if rec.Inst and rec.Inst.Parent then
                    local cur = rec.Inst:GetAttribute(rec.Name)
                    if cur ~= rec.Target and (type(rec.Target) ~= "number" or rec.Target == 0 or (type(cur) == "number" and cur < rec.Target)) then
                        pcall(function() rec.Inst:SetAttribute(rec.Name, rec.Target) end)
                    end
                end
            end
            for _, rec in ipairs(EngineAddons.GcStaminaLive) do
                if type(rec.Tbl) == "table" then
                    local cur = rawget(rec.Tbl, rec.Key)
                    if cur ~= rec.Target and (type(rec.Target) ~= "number" or rec.Target == 0 or (type(cur) == "number" and cur < rec.Target)) then
                        pcall(rawset, rec.Tbl, rec.Key, rec.Target)
                    end
                end
            end
        end

        local mult = Config.Extras.NoStaminaSpeed or 1.0
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and (char:FindFirstChild("HumanoidRootPart") or hum and hum.RootPart)
        if hum and hum.Health > 0 and not Config.Movement.SpeedEnabled then
            if EngineAddons.OrigWalkSpeed == nil then
                EngineAddons.OrigWalkSpeed = hum.WalkSpeed
            end
            local desiredWS = EngineAddons.LearnedDrinkWalkSpeed or (16 * mult)
            desiredWS = math.clamp(desiredWS, 16, 32)
            if desiredWS > 16.2 and hum.WalkSpeed < desiredWS then
                pcall(function() hum.WalkSpeed = desiredWS end)
            end
            if root and not hum.Sit and hum.MoveDirection.Magnitude > 0.05 and desiredWS > hum.WalkSpeed + 0.5 then
                local extra = math.min((desiredWS - hum.WalkSpeed) * math.min(dt, 0.05), 0.42)
                local dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
                if dir.Magnitude > 0.01 then
                    root.CFrame = root.CFrame + dir.Unit * extra
                end
            end
        end
    end))
end

local function ApplyWeaponMods(now)
    if not (Config.Extras.NoRecoil or Config.Extras.NoSpread) then return end
    if (now - EngineAddons.LastGunTick) < 0.15 then return end
    EngineAddons.LastGunTick = now

    for inst, _ in pairs(EngineAddons.SavedToolValues) do
        if inst and inst.Parent then
            local z = inst:IsA("Vector3Value") and Vector3.zero or 0
            if inst.Value ~= z then pcall(function() inst.Value = z end) end
        end
    end
    for _, rec in pairs(EngineAddons.SavedToolAttrs) do
        if rec.Inst and rec.Inst.Parent then
            local cur = rec.Inst:GetAttribute(rec.Name)
            local tv = typeof(rec.Val)
            local z = (tv == "Vector2" and Vector2.zero) or (tv == "Vector3" and Vector3.zero) or 0
            if cur ~= z then pcall(function() rec.Inst:SetAttribute(rec.Name, z) end) end
        end
    end
end

-- -----------------------------------------------------------------------------
-- DÜNYA SİSTEMİ
-- -----------------------------------------------------------------------------
do
    local Lighting = SafeService("Lighting") or game:GetService("Lighting")

    local function EnsureWorldSnapshot()
        if EngineAddons.WorldSaved then return end
        local snap = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ColorShift_Top = Lighting.ColorShift_Top,
            ColorShift_Bottom = Lighting.ColorShift_Bottom,
            FogColor = Lighting.FogColor,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart,
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            GlobalShadows = Lighting.GlobalShadows,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
            HiddenSkies = {},
            OrigAtmos = {},
            OrigBlooms = {},
            SavedClouds = {},
            SavedSnowEffects = {},
            SavedSnowParts = {},
            SavedSnowGuis = {},
            OrigTerrainSnowColor = nil
        }
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") and child.Name ~= "ICLALWorldSky" then
                table.insert(snap.HiddenSkies, child)
            elseif child:IsA("Atmosphere") and child.Name ~= "ICLALWorldAtmo" then
                snap.OrigAtmos[child] = {
                    Density = child.Density,
                    Offset = child.Offset,
                    Color = child.Color,
                    Decay = child.Decay,
                    Glare = child.Glare,
                    Haze = child.Haze
                }
            elseif child:IsA("BloomEffect") then
                snap.OrigBlooms[child] = {
                    Enabled = child.Enabled,
                    Intensity = child.Intensity
                }
            end
        end
        EngineAddons.WorldSaved = snap
    end

    local function GetSkyDomeSpec(themeName)
        if themeName == "Pembe" then return { Color = Color3.fromRGB(255, 118, 200), IsFlag = false }
        elseif themeName == "Mavi" then return { Color = Color3.fromRGB(65, 162, 255), IsFlag = false }
        elseif themeName == "Mor" then return { Color = Color3.fromRGB(135, 70, 240), IsFlag = false }
        elseif themeName == "Gece" then return { Color = Color3.fromRGB(12, 16, 38), IsFlag = false, Clock = 0.0 }
        elseif themeName == "İsrail Bayrağı" then return { Color = Color3.fromRGB(245, 248, 255), IsFlag = true }
        elseif themeName == "Özel Renk" then
            local c = Config.World.SkyColor or {115, 185, 255}
            return {
                Color = Color3.fromRGB(math.clamp(c[1] or 115, 0, 255), math.clamp(c[2] or 185, 0, 255), math.clamp(c[3] or 255, 0, 255)),
                IsFlag = false
            }
        end
        return nil
    end

    local function DestroySkyDome()
        if EngineAddons.WorldSkyDome then pcall(function() EngineAddons.WorldSkyDome:Destroy() end); EngineAddons.WorldSkyDome = nil end
        table.clear(EngineAddons.WorldSkyWalls)
        if EngineAddons.WorldSkyFlag then pcall(function() EngineAddons.WorldSkyFlag:Destroy() end); EngineAddons.WorldSkyFlag = nil end
    end

    local function UpdateSkyCubePositions(camPos)
        for _, rec in ipairs(EngineAddons.WorldSkyWalls) do
            if rec.Part and rec.Part.Parent then
                local wp = camPos + rec.Offset
                rec.Part.CFrame = CFrame.lookAt(wp, camPos, rec.Up)
            end
        end
    end

    local function EnsureSkyDome(spec)
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local needRebuild = (not EngineAddons.WorldSkyDome) or (not EngineAddons.WorldSkyDome.Parent)
            or (EngineAddons.WorldSkyDome:GetAttribute("IsFlag") ~= (spec.IsFlag == true))
        if needRebuild then
            DestroySkyDome()
            local mdl = Instance.new("Model")
            mdl.Name = "ICLALWorldSkyCube"
            mdl:SetAttribute("IsFlag", spec.IsFlag == true)
            mdl.Parent = cam
            EngineAddons.WorldSkyDome = mdl

            local d = 1020
            local faceDefs = {
                { Offset = Vector3.new(0, 0, -d), Up = Vector3.new(0, 1, 0), Side = true },
                { Offset = Vector3.new(0, 0,  d), Up = Vector3.new(0, 1, 0), Side = true },
                { Offset = Vector3.new(-d, 0, 0), Up = Vector3.new(0, 1, 0), Side = true },
                { Offset = Vector3.new( d, 0, 0), Up = Vector3.new(0, 1, 0), Side = true },
                { Offset = Vector3.new(0,  d, 0), Up = Vector3.new(0, 0, -1), Side = true },
                { Offset = Vector3.new(0, -d, 0), Up = Vector3.new(0, 0,  1), Side = false }
            }
            for _, fd in ipairs(faceDefs) do
                local p = Instance.new("Part")
                p.Name = "SkyWall"
                p.Anchored = true
                p.CanCollide = false
                p.CanQuery = false
                p.CanTouch = false
                p.CastShadow = false
                p.Massless = true
                p.Locked = true
                p.Transparency = 1
                p.Size = Vector3.new(2048, 2048, 1)
                p.Parent = mdl

                local sg = Instance.new("SurfaceGui")
                sg.Face = Enum.NormalId.Front
                sg.LightInfluence = 0
                sg.AlwaysOnTop = false
                sg.MaxDistance = 0
                sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
                sg.CanvasSize = Vector2.new(256, 256)
                sg.Parent = p

                local bg = Instance.new("Frame")
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = spec.Color
                bg.BorderSizePixel = 0
                bg.Parent = sg

                if spec.IsFlag and fd.Side then
                    local s1 = Instance.new("Frame")
                    s1.Size = UDim2.new(1, 0, 0.14, 0)
                    s1.Position = UDim2.new(0, 0, 0.16, 0)
                    s1.BackgroundColor3 = Color3.fromRGB(0, 56, 184)
                    s1.BorderSizePixel = 0
                    s1.Parent = bg

                    local s2 = Instance.new("Frame")
                    s2.Size = UDim2.new(1, 0, 0.14, 0)
                    s2.Position = UDim2.new(0, 0, 0.70, 0)
                    s2.BackgroundColor3 = Color3.fromRGB(0, 56, 184)
                    s2.BorderSizePixel = 0
                    s2.Parent = bg

                    local star = Instance.new("TextLabel")
                    star.Size = UDim2.new(0.36, 0, 0.36, 0)
                    star.Position = UDim2.new(0.32, 0, 0.32, 0)
                    star.BackgroundTransparency = 1
                    star.TextScaled = true
                    star.Font = Enum.Font.GothamBold
                    star.Text = "✡"
                    star.TextColor3 = Color3.fromRGB(0, 56, 184)
                    star.Parent = bg
                end

                table.insert(EngineAddons.WorldSkyWalls, {
                    Part = p, Offset = fd.Offset, Up = fd.Up, Bg = bg
                })
            end
            UpdateSkyCubePositions(cam.CFrame.Position)
        else
            for _, rec in ipairs(EngineAddons.WorldSkyWalls) do
                if rec.Bg then rec.Bg.BackgroundColor3 = spec.Color end
            end
        end
    end

    local function IsSnowName(nameLower)
        return nameLower:find("snow") or nameLower:find("kar") or nameLower:find("flake")
            or nameLower:find("blizzard") or nameLower:find("sleet") or nameLower:find("frost")
    end

    local function ApplyCloudsState(remove)
        EnsureWorldSnapshot()
        local snap = EngineAddons.WorldSaved
        if EngineAddons.WorldCloudConn then
            pcall(function() EngineAddons.WorldCloudConn:Disconnect() end)
            EngineAddons.WorldCloudConn = nil
        end

        local function HideCloudObj(obj)
            if obj:IsA("Clouds") then
                if snap.SavedClouds[obj] == nil then snap.SavedClouds[obj] = obj.Enabled end
                pcall(function() obj.Enabled = false end)
            end
        end

        if remove then
            local terrain = Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                for _, d in ipairs(terrain:GetDescendants()) do HideCloudObj(d) end
            end
            for _, d in ipairs(Lighting:GetChildren()) do HideCloudObj(d) end
            for _, sky in ipairs(snap.HiddenSkies) do
                if sky then HideCloudObj(sky) end
            end
            EngineAddons.WorldCloudConn = Workspace.DescendantAdded:Connect(function(d)
                if ScriptActive and Config.World.RemoveClouds then HideCloudObj(d) end
            end)
        else
            for obj, origEn in pairs(snap.SavedClouds) do
                if obj and obj.Parent then pcall(function() obj.Enabled = origEn end) end
            end
            table.clear(snap.SavedClouds)
        end
    end

    local function ApplySnowState(disableSnow)
        EnsureWorldSnapshot()
        local snap = EngineAddons.WorldSaved
        EngineAddons.WorldSnowTaskGen = EngineAddons.WorldSnowTaskGen + 1
        local myGen = EngineAddons.WorldSnowTaskGen

        if EngineAddons.WorldSnowConn then
            pcall(function() EngineAddons.WorldSnowConn:Disconnect() end)
            EngineAddons.WorldSnowConn = nil
        end

        local terrain = Workspace:FindFirstChildOfClass("Terrain")

        local function HandleSnowObj(obj)
            if not obj or not obj.Parent then return end
            local ln = obj.Name:lower()
            local pn = obj.Parent and obj.Parent.Name:lower() or ""
            if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then
                local tex = (obj:IsA("ParticleEmitter") and tostring(obj.Texture):lower()) or ""
                if IsSnowName(ln) or IsSnowName(pn) or tex:find("snow") or tex:find("flake") then
                    if snap.SavedSnowEffects[obj] == nil then snap.SavedSnowEffects[obj] = obj.Enabled end
                    pcall(function() obj.Enabled = false end)
                end
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                if IsSnowName(ln) or IsSnowName(pn) then
                    if snap.SavedSnowEffects[obj] == nil then snap.SavedSnowEffects[obj] = obj.Transparency end
                    pcall(function() obj.Transparency = 1 end)
                end
            elseif obj:IsA("GuiObject") then
                if IsSnowName(ln) then
                    if snap.SavedSnowGuis[obj] == nil then snap.SavedSnowGuis[obj] = obj.Visible end
                    pcall(function() obj.Visible = false end)
                end
            elseif obj:IsA("BasePart") then
                local cam = Workspace.CurrentCamera
                if cam and obj:IsDescendantOf(cam) then return end
                local mdl = obj:FindFirstAncestorOfClass("Model")
                if mdl and Players:GetPlayerFromCharacter(mdl) ~= nil then return end
                local isSnowMat = (obj.Material == Enum.Material.Snow or obj.Material == Enum.Material.Glacier)
                local isWhiteSnow = (obj.Color.R > 0.74 and obj.Color.G > 0.76 and obj.Color.B > 0.80)
                    and (IsSnowName(ln) or IsSnowName(pn) or obj.Material == Enum.Material.Sand or obj.Material == Enum.Material.Pebble or obj.Material == Enum.Material.Ice)
                local isSnowLayer = IsSnowName(ln) and (ln:find("layer") or ln:find("pile") or ln:find("flake") or ln:find("drift") or ln:find("cap") or ln:find("overlay"))
                if isSnowMat or isWhiteSnow or isSnowLayer then
                    if snap.SavedSnowParts[obj] == nil then
                        snap.SavedSnowParts[obj] = {
                            Material = obj.Material,
                            Color = obj.Color,
                            Transparency = obj.Transparency
                        }
                    end
                    pcall(function()
                        if isSnowLayer then
                            obj.Transparency = 1
                        else
                            obj.Material = (obj.Size.Y <= 2.5 and obj.Size.X > 6) and Enum.Material.Slate or Enum.Material.Grass
                            obj.Color = (obj.Material == Enum.Material.Slate) and Color3.fromRGB(78, 82, 88) or Color3.fromRGB(92, 128, 78)
                        end
                    end)
                end
            end
        end

        if disableSnow then
            if terrain then
                pcall(function()
                    if snap.OrigTerrainSnowColor == nil then
                        snap.OrigTerrainSnowColor = terrain:GetMaterialColor(Enum.Material.Snow)
                    end
                    terrain:SetMaterialColor(Enum.Material.Snow, Color3.fromRGB(92, 128, 78))
                end)
            end

            EngineAddons.WorldSnowConn = Workspace.DescendantAdded:Connect(function(d)
                if ScriptActive and Config.World.DisableSnow and EngineAddons.WorldSnowTaskGen == myGen then
                    HandleSnowObj(d)
                end
            end)

            task.spawn(function()
                local pgui = LocalPlayer:FindFirstChild("PlayerGui")
                if pgui then
                    for _, g in ipairs(pgui:GetDescendants()) do
                        if EngineAddons.WorldSnowTaskGen ~= myGen then return end
                        HandleSnowObj(g)
                    end
                end
                local cam = Workspace.CurrentCamera
                if cam then
                    for _, c in ipairs(cam:GetDescendants()) do
                        if EngineAddons.WorldSnowTaskGen ~= myGen then return end
                        HandleSnowObj(c)
                    end
                end
                local all = Workspace:GetDescendants()
                for i = 1, #all do
                    if not ScriptActive or not Config.World.DisableSnow or EngineAddons.WorldSnowTaskGen ~= myGen then return end
                    HandleSnowObj(all[i])
                    if (i % 250) == 0 then task.wait() end
                end
            end)
        else
            if terrain and snap.OrigTerrainSnowColor then
                local origC = snap.OrigTerrainSnowColor
                pcall(function() terrain:SetMaterialColor(Enum.Material.Snow, origC) end)
                snap.OrigTerrainSnowColor = nil
            end
            for obj, origVal in pairs(snap.SavedSnowEffects) do
                if obj and obj.Parent then
                    pcall(function()
                        if obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency = origVal
                        else obj.Enabled = origVal end
                    end)
                end
            end
            table.clear(snap.SavedSnowEffects)
            for obj, origVis in pairs(snap.SavedSnowGuis) do
                if obj and obj.Parent then pcall(function() obj.Visible = origVis end) end
            end
            table.clear(snap.SavedSnowGuis)

            local savedParts = snap.SavedSnowParts
            snap.SavedSnowParts = {}
            task.spawn(function()
                local n = 0
                for obj, orig in pairs(savedParts) do
                    if EngineAddons.WorldSnowTaskGen ~= myGen then return end
                    if obj and obj.Parent then
                        pcall(function()
                            obj.Material = orig.Material
                            obj.Color = orig.Color
                            obj.Transparency = orig.Transparency
                        end)
                    end
                    n = n + 1
                    if (n % 250) == 0 then task.wait() end
                end
            end)
        end
    end

    function EngineAddons.ApplyWorld()
        local w = Config.World
        local anySkyOverride = (w.SkyTheme ~= "Normal")
        local anyLightOverride = anySkyOverride or w.CustomTimeEnabled or w.DisableFog or w.Fullbright or (math.abs(w.Saturation or 0) > 0.01)

        if anyLightOverride or w.RemoveClouds or w.DisableSnow then
            EnsureWorldSnapshot()
        end

        local snap = EngineAddons.WorldSaved
        if not snap then return end

        ApplyCloudsState(w.RemoveClouds)
        ApplySnowState(w.DisableSnow)

        local skySpec = GetSkyDomeSpec(w.SkyTheme)
        if skySpec then
            EnsureSkyDome(skySpec)
            pcall(function()
                Lighting.FogStart = 1e6
                Lighting.FogEnd = 9e9
            end)
            for atmo, _ in pairs(snap.OrigAtmos) do
                if atmo and atmo.Parent then
                    pcall(function()
                        atmo.Density = 0
                        atmo.Haze = 0
                        atmo.Glare = 0
                    end)
                end
            end
            for bl, _ in pairs(snap.OrigBlooms) do
                if bl and bl.Parent then pcall(function() bl.Intensity = 0 end) end
            end
        else
            DestroySkyDome()
            for atmo, orig in pairs(snap.OrigAtmos) do
                if atmo and atmo.Parent then
                    pcall(function()
                        atmo.Density = orig.Density
                        atmo.Offset = orig.Offset
                        atmo.Color = orig.Color
                        atmo.Decay = orig.Decay
                        atmo.Glare = orig.Glare
                        atmo.Haze = orig.Haze
                    end)
                end
            end
            for bl, orig in pairs(snap.OrigBlooms) do
                if bl and bl.Parent then pcall(function() bl.Intensity = orig.Intensity end) end
            end
        end

        if w.CustomTimeEnabled then
            pcall(function() Lighting.ClockTime = w.ClockTime end)
        elseif skySpec and skySpec.Clock ~= nil then
            pcall(function() Lighting.ClockTime = skySpec.Clock end)
        else
            pcall(function() Lighting.ClockTime = snap.ClockTime end)
        end

        for _, c in ipairs(EngineAddons.WorldFogConns) do pcall(function() c:Disconnect() end) end
        table.clear(EngineAddons.WorldFogConns)

        if w.DisableFog or skySpec then
            local function EnforceNoFog()
                pcall(function()
                    Lighting.FogStart = 1e6
                    Lighting.FogEnd = 9e9
                end)
                for _, child in ipairs(Lighting:GetChildren()) do
                    if child:IsA("Atmosphere") then
                        pcall(function() child.Haze = 0; child.Density = 0 end)
                    end
                end
            end
            EnforceNoFog()
            table.insert(EngineAddons.WorldFogConns, Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
                if ScriptActive and (Config.World.DisableFog or Config.World.SkyTheme ~= "Normal") and Lighting.FogEnd < 1e6 then
                    EnforceNoFog()
                end
            end))
            table.insert(EngineAddons.WorldFogConns, Lighting:GetPropertyChangedSignal("FogStart"):Connect(function()
                if ScriptActive and (Config.World.DisableFog or Config.World.SkyTheme ~= "Normal") and Lighting.FogStart < 1e5 then
                    EnforceNoFog()
                end
            end))
        elseif not Config.Extras.FpsBoost then
            pcall(function()
                Lighting.FogStart = snap.FogStart
                Lighting.FogEnd = snap.FogEnd
            end)
        end

        if w.Fullbright then
            pcall(function()
                Lighting.Brightness = w.Brightness or 2.0
                Lighting.Ambient = Color3.fromRGB(190, 190, 190)
                Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
                Lighting.GlobalShadows = false
            end)
        else
            pcall(function()
                Lighting.Ambient = snap.Ambient
                Lighting.OutdoorAmbient = snap.OutdoorAmbient
                Lighting.Brightness = snap.Brightness
                if not Config.Extras.FpsBoost then
                    Lighting.GlobalShadows = snap.GlobalShadows
                end
            end)
        end

        local needCC = math.abs(w.Saturation or 0) > 0.01
        if needCC then
            if not EngineAddons.WorldCC or not EngineAddons.WorldCC.Parent then
                local cc = Instance.new("ColorCorrectionEffect")
                cc.Name = "ICLALWorldCC"
                cc.Parent = Lighting
                EngineAddons.WorldCC = cc
            end
            EngineAddons.WorldCC.Enabled = true
            EngineAddons.WorldCC.Saturation = w.Saturation or 0
            EngineAddons.WorldCC.TintColor = Color3.new(1, 1, 1)
        elseif EngineAddons.WorldCC then
            pcall(function() EngineAddons.WorldCC:Destroy() end)
            EngineAddons.WorldCC = nil
        end
    end

    function EngineAddons.RestoreWorld()
        DestroySkyDome()
        for _, fc in ipairs(EngineAddons.WorldFogConns) do pcall(function() fc:Disconnect() end) end
        table.clear(EngineAddons.WorldFogConns)
        local snap = EngineAddons.WorldSaved
        if not snap then return end
        Config.World.RemoveClouds = false
        Config.World.DisableSnow = false
        Config.World.SkyTheme = "Normal"
        Config.World.CustomTimeEnabled = false
        Config.World.DisableFog = false
        Config.World.Fullbright = false
        Config.World.Saturation = 0
        ApplyCloudsState(false)
        ApplySnowState(false)

        for _, sky in ipairs(snap.HiddenSkies) do
            if sky and sky.Parent == nil then pcall(function() sky.Parent = Lighting end) end
        end
        for atmo, orig in pairs(snap.OrigAtmos) do
            if atmo and atmo.Parent then
                pcall(function()
                    atmo.Density = orig.Density
                    atmo.Offset = orig.Offset
                    atmo.Color = orig.Color
                    atmo.Decay = orig.Decay
                    atmo.Glare = orig.Glare
                    atmo.Haze = orig.Haze
                end)
            end
        end
        for bl, orig in pairs(snap.OrigBlooms) do
            if bl and bl.Parent then pcall(function() bl.Intensity = orig.Intensity end) end
        end
        if EngineAddons.WorldCC then
            pcall(function() EngineAddons.WorldCC:Destroy() end)
            EngineAddons.WorldCC = nil
        end
        if EngineAddons.WorldAtmo then
            pcall(function() EngineAddons.WorldAtmo:Destroy() end)
            EngineAddons.WorldAtmo = nil
        end
        pcall(function()
            Lighting.Ambient = snap.Ambient
            Lighting.OutdoorAmbient = snap.OutdoorAmbient
            Lighting.ColorShift_Top = snap.ColorShift_Top
            Lighting.ColorShift_Bottom = snap.ColorShift_Bottom
            Lighting.FogColor = snap.FogColor
            Lighting.FogStart = snap.FogStart
            Lighting.FogEnd = snap.FogEnd
            Lighting.Brightness = snap.Brightness
            Lighting.ClockTime = snap.ClockTime
            Lighting.GlobalShadows = snap.GlobalShadows
            Lighting.EnvironmentDiffuseScale = snap.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = snap.EnvironmentSpecularScale
        end)
        EngineAddons.WorldSaved = nil
    end
end

local function ApplyViewSettings(cam)
    if not cam then return end
    if Config.View.FovEnabled then
        if EngineAddons.OrigFOV == nil then EngineAddons.OrigFOV = cam.FieldOfView end
        if math.abs(cam.FieldOfView - Config.View.FOV) > 0.05 then
            cam.FieldOfView = Config.View.FOV
        end
    elseif EngineAddons.OrigFOV ~= nil then
        cam.FieldOfView = EngineAddons.OrigFOV
        EngineAddons.OrigFOV = nil
    end

    if Config.View.Perspective == "1. Şahıs" then
        if EngineAddons.OrigCamMode == nil then
            EngineAddons.OrigCamMode = LocalPlayer.CameraMode
            EngineAddons.OrigMinZoom = LocalPlayer.CameraMinZoomDistance
            EngineAddons.OrigMaxZoom = LocalPlayer.CameraMaxZoomDistance
        end
        if LocalPlayer.CameraMode ~= Enum.CameraMode.LockFirstPerson then
            LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
        end
    elseif Config.View.Perspective == "3. Şahıs" then
        if EngineAddons.OrigCamMode == nil then
            EngineAddons.OrigCamMode = LocalPlayer.CameraMode
            EngineAddons.OrigMinZoom = LocalPlayer.CameraMinZoomDistance
            EngineAddons.OrigMaxZoom = LocalPlayer.CameraMaxZoomDistance
        end
        if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
            LocalPlayer.CameraMode = Enum.CameraMode.Classic
        end
        if math.abs(LocalPlayer.CameraMinZoomDistance - Config.View.ThirdPersonDist) > 0.05 then
            LocalPlayer.CameraMinZoomDistance = Config.View.ThirdPersonDist
        end
        local maxZ = math.max(Config.View.ThirdPersonDist, 45)
        if math.abs(LocalPlayer.CameraMaxZoomDistance - maxZ) > 0.05 then
            LocalPlayer.CameraMaxZoomDistance = maxZ
        end
        for _, part in ipairs(LocalPartsCache) do
            if part and part.Parent and part.Name ~= "HumanoidRootPart" and part.LocalTransparencyModifier > 0.1 then
                part.LocalTransparencyModifier = 0
            end
        end
    elseif EngineAddons.OrigCamMode ~= nil then
        pcall(function()
            LocalPlayer.CameraMode = EngineAddons.OrigCamMode
            LocalPlayer.CameraMinZoomDistance = EngineAddons.OrigMinZoom or 0.5
            LocalPlayer.CameraMaxZoomDistance = EngineAddons.OrigMaxZoom or 400
        end)
        EngineAddons.OrigCamMode = nil
    end
end

local AimbotRenderBound = false
local function RunRenderFrame(dt)
    if not ScriptActive then return end
    local now = os.clock()
    local cam = Workspace.CurrentCamera or Camera

    ProcessAimbotLock(dt, cam)
    if EngineAddons.ProcessAfkAim then
        EngineAddons.ProcessAfkAim(cam, dt, false)
    end
    ApplyViewSettings(cam)
    ApplyWeaponMods(now)
    UpdateWallPass(now)

    if Config.MagicBullet.HitboxExpander then
        local sz = Config.MagicBullet.HitboxSize
        if EngineAddons.LastHbSize ~= sz or not EngineAddons.LastHbVec then
            EngineAddons.LastHbSize = sz
            EngineAddons.LastHbVec = Vector3.new(sz, sz, sz)
        end
        local targetVec = EngineAddons.LastHbVec
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local entity = GetCachedEntity(p)
                if entity and entity.Head and entity.Head.Size ~= targetVec then
                    entity.Head.Size = targetVec
                    entity.Head.Transparency = 0.65
                    entity.Head.CanCollide = false
                end
            end
        end
    end

    local aimOrigin = GetAimOrigin(cam)
    if Config.Aimbot.DrawFOV and Config.Aimbot.Enabled then
        local drawingOk = false
        if FOVCircleDrawing then
            drawingOk = pcall(function()
                FOVCircleDrawing.Visible = true
                FOVCircleDrawing.Radius = Config.Aimbot.FOV
                FOVCircleDrawing.Position = aimOrigin
                FOVCircleDrawing.Color = Color3.fromRGB(255, 255, 255)
            end)
            if not drawingOk then FOVCircleDrawing = nil end
        end
        if drawingOk then
            BackupFOVCircle.Visible = false
        else
            BackupFOVCircle.Visible = true
            BackupFOVCircle.Size = UDim2.new(0, Config.Aimbot.FOV * 2, 0, Config.Aimbot.FOV * 2)
            BackupFOVCircle.Position = UDim2.new(0, aimOrigin.X, 0, aimOrigin.Y)
        end
    else
        if FOVCircleDrawing then pcall(function() FOVCircleDrawing.Visible = false end) end
        BackupFOVCircle.Visible = false
    end
end

local bindOk = pcall(function()
    RunService:BindToRenderStep("ICLALAimbotRender", Enum.RenderPriority.Camera.Value + 1, RunRenderFrame)
    AimbotRenderBound = true
end)
if not bindOk then
    TrackConn(RunService.RenderStepped:Connect(RunRenderFrame))
end

TrackConn(RunService.RenderStepped:Connect(function(dt)
    if not ScriptActive then return end
    local now = os.clock()
    local cam = Workspace.CurrentCamera or Camera
    if not cam then return end

    if (Config.Extras.NoRecoil or Config.Extras.NoFireShake) and not IsAimActive() then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            if Config.Extras.NoFireShake then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local co = hum.CameraOffset
                    if math.abs(co.X) > 0.001 or math.abs(co.Z) > 0.001 or co.Y > 0.01 then
                        pcall(function() hum.CameraOffset = Vector3.new(0, math.min(co.Y, 0), 0) end)
                    end
                end
            end

            local curLook = cam.CFrame.LookVector.Unit
            local prevLook = EngineAddons.PrevCamRot
            if typeof(prevLook) == "Vector3" then
                local md = UserInputService:GetMouseDelta()
                local curPitch = math.asin(math.clamp(curLook.Y, -0.998, 0.998))
                local prevPitch = math.asin(math.clamp(prevLook.Y, -0.998, 0.998))
                local dp = curPitch - prevPitch

                local fixPitch = 0
                if Config.Extras.NoFireShake and math.abs(md.Y) < 0.25 and math.abs(dp) > 0.0004 and math.abs(dp) < 0.22 then
                    fixPitch = -dp
                elseif math.abs(md.Y) < 1.5 and dp > 0.0015 and dp < 0.22 then
                    fixPitch = -dp
                end

                local fixYaw = 0
                if Config.Extras.NoFireShake and math.abs(md.X) < 0.20 then
                    local curYaw = math.atan2(-curLook.X, -curLook.Z)
                    local prevYaw = math.atan2(-prevLook.X, -prevLook.Z)
                    local dy = ((curYaw - prevYaw + math.pi) % (2 * math.pi)) - math.pi
                    if math.abs(dy) > 0.0004 and math.abs(dy) < 0.14 then
                        fixYaw = -dy
                    end
                end

                if fixPitch ~= 0 or fixYaw ~= 0 then
                    local pos = cam.CFrame.Position
                    local rot = cam.CFrame - pos
                    if fixYaw ~= 0 then
                        rot = CFrame.Angles(0, fixYaw, 0) * rot
                    end
                    if fixPitch ~= 0 then
                        local rAxis = rot.RightVector
                        if rAxis.Magnitude > 0.001 then
                            rot = CFrame.fromAxisAngle(rAxis.Unit, fixPitch) * rot
                        end
                    end
                    cam.CFrame = CFrame.new(pos) * rot
                    curLook = cam.CFrame.LookVector.Unit
                end
            end
            EngineAddons.PrevCamRot = curLook
        else
            EngineAddons.PrevCamRot = nil
        end
    else
        EngineAddons.PrevCamRot = nil
    end

    if EngineAddons.ProcessAfkAim then
        EngineAddons.ProcessAfkAim(cam, dt, true)
    end

    if #EngineAddons.WorldSkyWalls > 0 then
        local camPos = cam.CFrame.Position
        for _, rec in ipairs(EngineAddons.WorldSkyWalls) do
            if rec.Part and rec.Part.Parent then
                rec.Part.CFrame = CFrame.lookAt(camPos + rec.Offset, camPos, rec.Up)
            end
        end
    end

    if Config.AntiAim.Enabled and not Config.Teleport.RoofFollow then
        local char = LocalPlayer.Character
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and EngineAddons.ApplyAntiAim then
            EngineAddons.ApplyAntiAim(root, hum, cam, true)
        end
    end

    local aspectSy = Config.View.AspectEnabled and math.clamp(Config.View.AspectRatio, 0.5, 1.4) or 1.0
    UpdateAllESP(now, cam, aspectSy)
    UpdateSelfChams(now)

    if Config.View.AspectEnabled and math.abs(aspectSy - 1.0) > 0.005 then
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cam.CFrame:GetComponents()
        cam.CFrame = CFrame.new(x, y, z, r00, r01 * aspectSy, r02, r10, r11 * aspectSy, r12, r20, r21 * aspectSy, r22)
    end
end))

-- -----------------------------------------------------------------------------
-- UI (ICLAL CODE — By Natox)
-- -----------------------------------------------------------------------------
local Colors = {
    MainBg = Color3.fromRGB(Config.Theme.MainBg[1], Config.Theme.MainBg[2], Config.Theme.MainBg[3]),
    SidebarBg = Color3.fromRGB(Config.Theme.SidebarBg[1], Config.Theme.SidebarBg[2], Config.Theme.SidebarBg[3]),
    RowHover = Color3.fromRGB(18, 18, 22),
    ButtonBg = Color3.fromRGB(22, 22, 28),
    CheckboxOff = Color3.fromRGB(18, 18, 23),
    Border = Color3.fromRGB(38, 38, 46),
    Accent = Color3.fromRGB(Config.Theme.Accent[1], Config.Theme.Accent[2], Config.Theme.Accent[3]),
    TextPrimary = Color3.fromRGB(Config.Theme.Text[1], Config.Theme.Text[2], Config.Theme.Text[3]),
    TextSecondary = Color3.fromRGB(165, 165, 175),
    Danger = Color3.fromRGB(165, 32, 32)
}

local ThemeListeners = {}
local function RegisterTheme(fn) table.insert(ThemeListeners, fn) end
local function ApplyMenuTheme()
    Colors.MainBg = Color3.fromRGB(Config.Theme.MainBg[1], Config.Theme.MainBg[2], Config.Theme.MainBg[3])
    Colors.SidebarBg = Color3.fromRGB(Config.Theme.SidebarBg[1], Config.Theme.SidebarBg[2], Config.Theme.SidebarBg[3])
    Colors.Accent = Color3.fromRGB(Config.Theme.Accent[1], Config.Theme.Accent[2], Config.Theme.Accent[3])
    Colors.TextPrimary = Color3.fromRGB(Config.Theme.Text[1], Config.Theme.Text[2], Config.Theme.Text[3])
    for _, fn in ipairs(ThemeListeners) do pcall(fn) end
end

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 720, 0, 610)
MainFrame.Position = UDim2.new(0.5, -360, 0.5, -305)
MainFrame.BackgroundColor3 = Colors.MainBg
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1
MainStroke.Color = Colors.Border
MainStroke.Parent = MainFrame

local TabBar = Instance.new("Frame")
TabBar.Name = "Sidebar"
TabBar.Size = UDim2.new(0, 96, 1, 0)
TabBar.BackgroundColor3 = Colors.SidebarBg
TabBar.BackgroundTransparency = 0
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
SidebarDivider.Position = UDim2.new(0, 96, 0, 0)
SidebarDivider.BackgroundColor3 = Colors.Border
SidebarDivider.BorderSizePixel = 0
SidebarDivider.Parent = MainFrame

local BrandBox = Instance.new("Frame")
BrandBox.Size = UDim2.new(1, 0, 0, 56)
BrandBox.BackgroundTransparency = 1
BrandBox.Parent = TabBar

local BrandLabel = Instance.new("TextLabel")
BrandLabel.Size = UDim2.new(1, -8, 1, 0)
BrandLabel.Position = UDim2.new(0, 4, 0, 0)
BrandLabel.BackgroundTransparency = 1
BrandLabel.Font = Enum.Font.GothamBlack
BrandLabel.TextSize = 15
BrandLabel.TextColor3 = Colors.TextPrimary
BrandLabel.Text = "ICLAL"
BrandLabel.Parent = BrandBox

local BrandLine = Instance.new("Frame")
BrandLine.Size = UDim2.new(0.65, 0, 0, 1)
BrandLine.Position = UDim2.new(0.175, 0, 1, -1)
BrandLine.BackgroundColor3 = Colors.Border
BrandLine.BorderSizePixel = 0
BrandLine.Parent = BrandBox

MakeDraggable(BrandBox, MainFrame)

local TabListHolder = Instance.new("ScrollingFrame")
TabListHolder.Size = UDim2.new(1, 0, 1, -114)
TabListHolder.Position = UDim2.new(0, 0, 0, 58)
TabListHolder.BackgroundTransparency = 1
TabListHolder.BorderSizePixel = 0
TabListHolder.ScrollBarThickness = 0
TabListHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabListHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
TabListHolder.Parent = TabBar

local TabLayout = Instance.new("UIListLayout")
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 2)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.Parent = TabListHolder

local BottomTabHolder = Instance.new("Frame")
BottomTabHolder.Size = UDim2.new(1, 0, 0, 54)
BottomTabHolder.Position = UDim2.new(0, 0, 1, -56)
BottomTabHolder.BackgroundTransparency = 1
BottomTabHolder.Parent = TabBar

local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentArea"
ContentFrame.Size = UDim2.new(1, -97, 1, 0)
ContentFrame.Position = UDim2.new(0, 97, 0, 0)
ContentFrame.BackgroundColor3 = Colors.MainBg
ContentFrame.BackgroundTransparency = 0
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

local Topbar = Instance.new("Frame")
Topbar.Name = "Header"
Topbar.Size = UDim2.new(1, 0, 0, 44)
Topbar.BackgroundColor3 = Colors.MainBg
Topbar.BackgroundTransparency = 0
Topbar.BorderSizePixel = 0
Topbar.Parent = ContentFrame

local TopbarLine = Instance.new("Frame")
TopbarLine.Size = UDim2.new(1, -32, 0, 1)
TopbarLine.Position = UDim2.new(0, 16, 1, -1)
TopbarLine.BackgroundColor3 = Colors.Border
TopbarLine.BorderSizePixel = 0
TopbarLine.Parent = Topbar

MakeDraggable(Topbar, MainFrame)

local TitleBadge = Instance.new("TextLabel")
TitleBadge.Size = UDim2.new(0, 340, 1, 0)
TitleBadge.Position = UDim2.new(0, 20, 0, 0)
TitleBadge.BackgroundTransparency = 1
TitleBadge.Font = Enum.Font.GothamBold
TitleBadge.TextSize = 13
TitleBadge.TextColor3 = Colors.TextPrimary
TitleBadge.TextXAlignment = Enum.TextXAlignment.Left
TitleBadge.Text = "ICLAL  ·  AIMBOT"
TitleBadge.Parent = Topbar

local InsertHint = Instance.new("TextLabel")
InsertHint.Size = UDim2.new(0, 80, 1, 0)
InsertHint.Position = UDim2.new(1, -118, 0, 0)
InsertHint.BackgroundTransparency = 1
InsertHint.Font = Enum.Font.GothamSemibold
InsertHint.TextSize = 11
InsertHint.TextColor3 = Colors.TextSecondary
InsertHint.TextXAlignment = Enum.TextXAlignment.Right
InsertHint.Text = "[INSERT]"
InsertHint.Parent = Topbar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Colors.ButtonBg
CloseBtn.BackgroundTransparency = 0
CloseBtn.TextColor3 = Colors.TextPrimary
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Text = "✕"
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Topbar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

local QuickOpenBtn = Instance.new("TextButton")
QuickOpenBtn.Name = "ICLAL_QuickToggle"
QuickOpenBtn.Size = UDim2.new(0, 96, 0, 32)
QuickOpenBtn.Position = UDim2.new(0, 20, 0, 20)
QuickOpenBtn.BackgroundColor3 = Colors.MainBg
QuickOpenBtn.BackgroundTransparency = 0
QuickOpenBtn.TextColor3 = Colors.TextPrimary
QuickOpenBtn.Font = Enum.Font.GothamBold
QuickOpenBtn.TextSize = 12
QuickOpenBtn.Text = "● ICLAL"
QuickOpenBtn.AutoButtonColor = false
QuickOpenBtn.Active = true
QuickOpenBtn.Parent = ScreenGui
MakeDraggable(QuickOpenBtn, QuickOpenBtn)

local QuickCorner = Instance.new("UICorner")
QuickCorner.CornerRadius = UDim.new(0, 6)
QuickCorner.Parent = QuickOpenBtn

local QuickStroke = Instance.new("UIStroke")
QuickStroke.Color = Colors.Border
QuickStroke.Thickness = 1
QuickStroke.Parent = QuickOpenBtn

QuickOpenBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

TrackConn(UserInputService.InputBegan:Connect(function(input, processed)
    if ScriptActive and not processed and input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end))

RegisterTheme(function()
    MainFrame.BackgroundColor3 = Colors.MainBg
    TabBar.BackgroundColor3 = Colors.SidebarBg
    ContentFrame.BackgroundColor3 = Colors.MainBg
    Topbar.BackgroundColor3 = Colors.MainBg
    QuickOpenBtn.BackgroundColor3 = Colors.MainBg
    QuickOpenBtn.TextColor3 = Colors.TextPrimary
    BrandLabel.TextColor3 = Colors.TextPrimary
    TitleBadge.TextColor3 = Colors.TextPrimary
    CloseBtn.TextColor3 = Colors.TextPrimary
end)

local Pages = {}
local PageOrderCounter = {}
local TabButtons = {}
local CurrentTab = "Aimbot"

local function NextOrder(parent)
    local cur = (PageOrderCounter[parent] or 0) + 1
    PageOrderCounter[parent] = cur
    return cur
end

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, -12, 1, -54)
    page.Position = UDim2.new(0, 6, 0, 48)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Colors.TextPrimary
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = (name == CurrentTab)
    page.Parent = ContentFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 14)
    pad.PaddingRight = UDim.new(0, 16)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 14)
    pad.Parent = page

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page

    RegisterTheme(function() page.ScrollBarImageColor3 = Colors.Accent end)
    Pages[name] = page
    return page
end

local AimbotPage = CreatePage("Aimbot")
local VisualsPage = CreatePage("Visuals")
local MovementPage = CreatePage("Movement")
local TeleportPage = CreatePage("Teleport")
local AntiAimPage = CreatePage("Anti-Aim")
local MiscPage = CreatePage("Misc")
local ViewPage = CreatePage("Görünüm")
local WorldPage = CreatePage("Dünya")
local ExtrasPage = CreatePage("Extras")
local AfkPage = CreatePage("AFK")
local SettingsPage = CreatePage("Settings")

local function UpdateTabVisuals(activeId)
    TitleBadge.Text = "ICLAL  ·  " .. string.upper(activeId)
    for id, page in pairs(Pages) do page.Visible = (id == activeId) end
    for id, info in pairs(TabButtons) do
        local isAct = (id == activeId)
        info.Button.BackgroundColor3 = isAct and Colors.RowHover or Colors.SidebarBg
        info.Button.BackgroundTransparency = isAct and 0 or 1
        info.Bar.Visible = isAct
        info.Bar.BackgroundColor3 = Colors.Accent
        info.Icon.TextColor3 = isAct and Colors.TextPrimary or Colors.TextSecondary
        info.Label.TextColor3 = isAct and Colors.TextPrimary or Colors.TextSecondary
    end
end
RegisterTheme(function() UpdateTabVisuals(CurrentTab) end)

local function CreateTab(order, tabId, iconGlyph, tabName, parentHolder)
    local btn = Instance.new("TextButton")
    btn.Name = tabId .. "TabBtn"
    btn.LayoutOrder = order
    btn.Size = UDim2.new(1, 0, 0, 44)
    btn.BackgroundColor3 = Colors.RowHover
    btn.BackgroundTransparency = (tabId == CurrentTab) and 0 or 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parentHolder or TabListHolder

    local activeBar = Instance.new("Frame")
    activeBar.Size = UDim2.new(0, 3, 0.72, 0)
    activeBar.Position = UDim2.new(0, 0, 0.14, 0)
    activeBar.BackgroundColor3 = Colors.Accent
    activeBar.BorderSizePixel = 0
    activeBar.Visible = (tabId == CurrentTab)
    activeBar.Parent = btn

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(1, 0, 0, 18)
    icon.Position = UDim2.new(0, 0, 0, 6)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 15
    icon.TextColor3 = (tabId == CurrentTab) and Colors.TextPrimary or Colors.TextSecondary
    icon.Text = iconGlyph
    icon.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -4, 0, 14)
    lbl.Position = UDim2.new(0, 2, 0, 25)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 10
    lbl.TextColor3 = (tabId == CurrentTab) and Colors.TextPrimary or Colors.TextSecondary
    lbl.Text = tabName
    lbl.Parent = btn

    btn.MouseEnter:Connect(function()
        if CurrentTab ~= tabId then
            icon.TextColor3 = Colors.TextPrimary
            lbl.TextColor3 = Colors.TextPrimary
        end
    end)
    btn.MouseLeave:Connect(function()
        if CurrentTab ~= tabId then
            icon.TextColor3 = Colors.TextSecondary
            lbl.TextColor3 = Colors.TextSecondary
        end
    end)
    btn.MouseButton1Click:Connect(function()
        CurrentTab = tabId
        UpdateTabVisuals(tabId)
    end)

    TabButtons[tabId] = { Button = btn, Bar = activeBar, Icon = icon, Label = lbl }
end

CreateTab(1, "Aimbot", "◎", "aimbot", TabListHolder)
CreateTab(2, "Visuals", "◉", "visuals", TabListHolder)
CreateTab(3, "Movement", "⚡", "movement", TabListHolder)
CreateTab(4, "Teleport", "◆", "teleport", TabListHolder)
CreateTab(5, "Anti-Aim", "↔", "anti-aim", TabListHolder)
CreateTab(6, "Misc", "★", "misc", TabListHolder)
CreateTab(7, "Görünüm", "◈", "görünüm", TabListHolder)
CreateTab(8, "Dünya", "☁", "dünya", TabListHolder)
CreateTab(9, "Extras", "❖", "extras", TabListHolder)
CreateTab(10, "AFK", "▶", "afk", TabListHolder)
CreateTab(11, "Settings", "⚙", "settings", BottomTabHolder)
UpdateTabVisuals(CurrentTab)

local SyncControls = {}
local function RefreshAllControls()
    for _, fn in ipairs(SyncControls) do pcall(fn) end
end

local function AddSection(parent, title)
    local row = Instance.new("Frame")
    row.LayoutOrder = NextOrder(parent)
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 5, 0, 5)
    dot.Position = UDim2.new(0, 2, 0.5, -2)
    dot.BackgroundColor3 = Colors.Accent
    dot.BorderSizePixel = 0
    dot.Parent = row

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 1, 0)
    label.Position = UDim2.new(0, 14, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = row

    RegisterTheme(function()
        dot.BackgroundColor3 = Colors.Accent
        label.TextColor3 = Colors.TextPrimary
    end)
end

local function AddCollapsibleSection(parent, title, defaultOpen)
    local isOpen = defaultOpen and true or false

    local header = Instance.new("TextButton")
    header.LayoutOrder = NextOrder(parent)
    header.Size = UDim2.new(1, 0, 0, 32)
    header.BackgroundColor3 = Colors.ButtonBg
    header.BackgroundTransparency = 0
    header.Text = ""
    header.AutoButtonColor = false
    header.Parent = parent

    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 5)
    hc.Parent = header

    local hs = Instance.new("UIStroke")
    hs.Thickness = 1
    hs.Color = Colors.Border
    hs.Parent = header

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(0, 10, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 13
    arrow.TextColor3 = Colors.Accent
    arrow.Text = isOpen and "▾" or "▸"
    arrow.Parent = header

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 30, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextColor3 = Colors.TextPrimary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = title
    lbl.Parent = header

    local body = Instance.new("Frame")
    body.LayoutOrder = NextOrder(parent)
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Visible = isOpen
    body.Parent = parent

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.Parent = body

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = body

    header.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        body.Visible = isOpen
        arrow.Text = isOpen and "▾" or "▸"
    end)

    RegisterTheme(function()
        arrow.TextColor3 = Colors.Accent
        lbl.TextColor3 = Colors.TextPrimary
    end)

    return body
end

local function AddToggle(parent, title, getter, setter)
    local row = Instance.new("TextButton")
    row.LayoutOrder = NextOrder(parent)
    row.Size = UDim2.new(1, 0, 0, 29)
    row.BackgroundColor3 = Colors.RowHover
    row.BackgroundTransparency = 1
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 4)
    rowCorner.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -34, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = row

    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 16, 0, 16)
    box.Position = UDim2.new(1, -24, 0.5, -8)
    box.BorderSizePixel = 0
    box.Parent = row

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 3)
    boxCorner.Parent = box

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Thickness = 1
    boxStroke.Parent = box

    local check = Instance.new("TextLabel")
    check.Size = UDim2.new(1, 0, 1, 0)
    check.BackgroundTransparency = 1
    check.Font = Enum.Font.GothamBold
    check.TextSize = 11
    check.TextColor3 = Color3.fromRGB(10, 10, 12)
    check.Parent = box

    local function Sync()
        local state = getter()
        box.BackgroundColor3 = state and Colors.Accent or Colors.CheckboxOff
        boxStroke.Color = state and Colors.Accent or Colors.Border
        check.Text = state and "✓" or ""
        label.TextColor3 = Colors.TextPrimary
    end
    Sync()
    table.insert(SyncControls, Sync)
    RegisterTheme(Sync)

    row.MouseEnter:Connect(function() row.BackgroundTransparency = 0 end)
    row.MouseLeave:Connect(function() row.BackgroundTransparency = 1 end)
    row.MouseButton1Click:Connect(function()
        setter(not getter())
        Sync()
    end)
end

local function AddCircleToggle(parent, title, getter, setter)
    local row = Instance.new("TextButton")
    row.LayoutOrder = NextOrder(parent)
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Colors.RowHover
    row.BackgroundTransparency = 1
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 4)
    rowCorner.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -42, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = row

    local outerCircle = Instance.new("Frame")
    outerCircle.Size = UDim2.new(0, 18, 0, 18)
    outerCircle.Position = UDim2.new(1, -26, 0.5, -9)
    outerCircle.BackgroundColor3 = Colors.CheckboxOff
    outerCircle.BorderSizePixel = 0
    outerCircle.Parent = row

    local ocCorner = Instance.new("UICorner")
    ocCorner.CornerRadius = UDim.new(1, 0)
    ocCorner.Parent = outerCircle

    local ocStroke = Instance.new("UIStroke")
    ocStroke.Thickness = 1.4
    ocStroke.Parent = outerCircle

    local innerDot = Instance.new("Frame")
    innerDot.Size = UDim2.new(0, 10, 0, 10)
    innerDot.Position = UDim2.new(0.5, -5, 0.5, -5)
    innerDot.BackgroundColor3 = Color3.fromRGB(235, 45, 45)
    innerDot.BorderSizePixel = 0
    innerDot.Parent = outerCircle

    local idCorner = Instance.new("UICorner")
    idCorner.CornerRadius = UDim.new(1, 0)
    idCorner.Parent = innerDot

    local function Sync()
        local state = getter()
        innerDot.Visible = state
        outerCircle.BackgroundColor3 = state and Color3.fromRGB(70, 18, 18) or Colors.CheckboxOff
        ocStroke.Color = state and Color3.fromRGB(235, 45, 45) or Colors.Border
        label.TextColor3 = Colors.TextPrimary
    end
    Sync()
    table.insert(SyncControls, Sync)
    RegisterTheme(Sync)

    row.MouseEnter:Connect(function() row.BackgroundTransparency = 0 end)
    row.MouseLeave:Connect(function() row.BackgroundTransparency = 1 end)
    row.MouseButton1Click:Connect(function()
        setter(not getter())
        Sync()
    end)
end

local function AddKeybind(parent, title, getterName, callback, allowMouseButtons)
    local listening = false

    local frame = Instance.new("Frame")
    frame.LayoutOrder = NextOrder(parent)
    frame.Size = UDim2.new(1, 0, 0, allowMouseButtons and 60 or 30)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -105, 0, 28)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 92, 0, 22)
    btn.Position = UDim2.new(1, -98, 0, 3)
    btn.BackgroundColor3 = Colors.ButtonBg
    btn.BackgroundTransparency = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Colors.TextPrimary
    btn.AutoButtonColor = false
    btn.Parent = frame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn

    local btnStroke = Instance.new("UIStroke")
    btnStroke.Thickness = 1
    btnStroke.Color = Colors.Border
    btnStroke.Parent = btn

    local function Sync()
        if not listening then
            btn.Text = "[" .. getterName() .. "]"
            btn.TextColor3 = Colors.TextPrimary
        end
        label.TextColor3 = Colors.TextPrimary
    end
    Sync()
    table.insert(SyncControls, Sync)
    RegisterTheme(Sync)

    if allowMouseButtons then
        local quickRow = Instance.new("Frame")
        quickRow.Size = UDim2.new(1, -16, 0, 24)
        quickRow.Position = UDim2.new(0, 8, 0, 31)
        quickRow.BackgroundTransparency = 1
        quickRow.Parent = frame

        local ql = Instance.new("UIListLayout")
        ql.FillDirection = Enum.FillDirection.Horizontal
        ql.Padding = UDim.new(0, 5)
        ql.Parent = quickRow

        for _, mName in ipairs({"LMB", "RMB", "MMB", "MB4", "MB5"}) do
            local mb = Instance.new("TextButton")
            mb.Size = UDim2.new(0.19, -2, 1, 0)
            mb.BackgroundColor3 = Colors.ButtonBg
            mb.Font = Enum.Font.GothamBold
            mb.TextSize = 10
            mb.Text = mName
            mb.AutoButtonColor = false
            mb.Parent = quickRow

            local mc = Instance.new("UICorner")
            mc.CornerRadius = UDim.new(0, 4)
            mc.Parent = mb

            local ms = Instance.new("UIStroke")
            ms.Thickness = 1
            ms.Color = Colors.Border
            ms.Parent = mb

            local function SyncPill()
                local active = (getterName() == mName)
                mb.BackgroundColor3 = active and Colors.Accent or Colors.ButtonBg
                mb.TextColor3 = active and Color3.fromRGB(10, 10, 12) or Colors.TextPrimary
            end
            SyncPill()
            table.insert(SyncControls, SyncPill)
            RegisterTheme(SyncPill)

            mb.MouseButton1Click:Connect(function()
                listening = false
                callback("Mouse", mName, mName)
                RefreshAllControls()
            end)
        end
    end

    btn.MouseButton1Click:Connect(function()
        listening = true
        btn.Text = "[TUŞ BAS...]"
        btn.TextColor3 = Colors.Accent
    end)

    if allowMouseButtons then
        TrackConn(RunService.Heartbeat:Connect(function()
            if not ScriptActive or not listening or type(iskeydown) ~= "function" then return end
            for _, mName in ipairs({"MB4", "MB5", "MMB", "RMB"}) do
                local ok, down = pcall(iskeydown, MouseVirtualKeys[mName])
                if ok and down then
                    listening = false
                    callback("Mouse", mName, mName)
                    RefreshAllControls()
                    return
                end
            end
        end))
    end

    TrackConn(UserInputService.InputBegan:Connect(function(input)
        if not ScriptActive or not listening then return end
        if allowMouseButtons then
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                listening = false
                callback("Mouse", "RMB", "RMB")
                RefreshAllControls()
                return
            elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                listening = false
                callback("Mouse", "MMB", "MMB")
                RefreshAllControls()
                return
            end
        end
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            listening = false
            callback("KeyCode", input.KeyCode.Name, input.KeyCode.Name)
            RefreshAllControls()
        end
    end))
end

local function AddSlider(parent, title, minVal, maxVal, step, getter, setter, formatFn)
    local frame = Instance.new("Frame")
    frame.LayoutOrder = NextOrder(parent)
    frame.Size = UDim2.new(1, 0, 0, 40)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -110, 0, 18)
    label.Position = UDim2.new(0, 8, 0, 2)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = frame

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0, 102, 0, 18)
    valLabel.Position = UDim2.new(1, -110, 0, 2)
    valLabel.BackgroundTransparency = 1
    valLabel.Font = Enum.Font.GothamBold
    valLabel.TextSize = 12
    valLabel.TextColor3 = Colors.TextPrimary
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Parent = frame

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -16, 0, 6)
    bar.Position = UDim2.new(0, 8, 0, 26)
    bar.BackgroundColor3 = Colors.ButtonBg
    bar.BackgroundTransparency = 0
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = frame

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Colors.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local function Sync()
        local v = math.clamp(getter(), minVal, maxVal)
        local ratio = (maxVal > minVal) and ((v - minVal) / (maxVal - minVal)) or 0
        fill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
        fill.BackgroundColor3 = Colors.Accent
        label.TextColor3 = Colors.TextPrimary
        valLabel.TextColor3 = Colors.TextPrimary
        valLabel.Text = formatFn and formatFn(v) or tostring(math.floor(v))
    end
    Sync()
    table.insert(SyncControls, Sync)
    RegisterTheme(Sync)

    local dragging = false
    local function Update(input)
        if bar.AbsoluteSize.X <= 0 then return end
        local posX = math.clamp(input.Position.X - bar.AbsolutePosition.X, 0, bar.AbsoluteSize.X)
        local pct = posX / bar.AbsoluteSize.X
        local rawVal = minVal + (maxVal - minVal) * pct
        local val = rawVal
        if step and step > 0 then
            val = math.clamp(math.floor((rawVal / step) + 0.5) * step, minVal, maxVal)
        end
        setter(val)
        Sync()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            Update(input)
        end
    end)
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
    end))
end

local function AddCycleButton(parent, title, options, getter, setter)
    local frame = Instance.new("Frame")
    frame.LayoutOrder = NextOrder(parent)
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -165, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 150, 0, 23)
    btn.Position = UDim2.new(1, -156, 0.5, -11)
    btn.BackgroundColor3 = Colors.ButtonBg
    btn.BackgroundTransparency = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Colors.TextPrimary
    btn.AutoButtonColor = false
    btn.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn

    local s = Instance.new("UIStroke")
    s.Thickness = 1
    s.Color = Colors.Border
    s.Parent = btn

    local function Sync()
        btn.Text = tostring(getter())
        btn.TextColor3 = Colors.TextPrimary
        label.TextColor3 = Colors.TextPrimary
    end
    Sync()
    table.insert(SyncControls, Sync)
    RegisterTheme(Sync)

    btn.MouseButton1Click:Connect(function()
        local cur = getter()
        local idx = 1
        for i, opt in ipairs(options) do
            if opt == cur then idx = i break end
        end
        setter(options[(idx % #options) + 1])
        Sync()
    end)
end

local function AddColorSwatches(parent, title, swatches, onPick)
    local holder = Instance.new("Frame")
    holder.LayoutOrder = NextOrder(parent)
    holder.Size = UDim2.new(1, 0, 0, 32)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 160, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Colors.TextPrimary
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = title
    label.Parent = holder
    RegisterTheme(function() label.TextColor3 = Colors.TextPrimary end)

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -175, 0, 22)
    row.Position = UDim2.new(0, 168, 0.5, -11)
    row.BackgroundTransparency = 1
    row.Parent = holder

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Padding = UDim.new(0, 6)
    layout.Parent = row

    for _, sw in ipairs(swatches) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 22, 0, 22)
        b.BackgroundColor3 = Color3.fromRGB(sw[1], sw[2], sw[3])
        b.Text = ""
        b.AutoButtonColor = false
        b.Parent = row

        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 4)
        bc.Parent = b

        local bs = Instance.new("UIStroke")
        bs.Thickness = 1
        bs.Color = Colors.Border
        bs.Parent = b

        b.MouseButton1Click:Connect(function()
            onPick(sw[1], sw[2], sw[3])
            RefreshAllControls()
        end)
    end
end

local function StyleActionButton(btn, bg)
    btn.BackgroundColor3 = bg or Colors.ButtonBg
    btn.BackgroundTransparency = 0
    btn.TextColor3 = Colors.TextPrimary
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn
    local s = Instance.new("UIStroke")
    s.Color = Colors.Border
    s.Thickness = 1
    s.Parent = btn
end

local function AddActionButton(parent, title, isDanger, callback)
    local btn = Instance.new("TextButton")
    btn.LayoutOrder = NextOrder(parent)
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.Text = title
    btn.Parent = parent
    StyleActionButton(btn, isDanger and Colors.Danger or Colors.ButtonBg)
    btn.MouseButton1Click:Connect(function() callback(btn) end)
    return btn
end

do
    local wm = Instance.new("Frame")
    wm.Name = "ICLAL_Watermark"
    wm.AnchorPoint = Vector2.new(1, 0)
    wm.Position = UDim2.new(1, -14, 0, 12)
    wm.Size = UDim2.new(0, 224, 0, 28)
    wm.BackgroundColor3 = Colors.MainBg
    wm.BackgroundTransparency = 0.08
    wm.BorderSizePixel = 0
    wm.Visible = Config.Extras.Watermark
    wm.Parent = ScreenGui

    local wc = Instance.new("UICorner")
    wc.CornerRadius = UDim.new(0, 6)
    wc.Parent = wm

    local ws = Instance.new("UIStroke")
    ws.Color = Colors.Border
    ws.Thickness = 1
    ws.Parent = wm

    local wAccent = Instance.new("Frame")
    wAccent.Size = UDim2.new(0, 3, 0.65, 0)
    wAccent.Position = UDim2.new(0, 0, 0.175, 0)
    wAccent.BackgroundColor3 = Colors.Accent
    wAccent.BorderSizePixel = 0
    wAccent.Parent = wm

    local wl = Instance.new("TextLabel")
    wl.Size = UDim2.new(1, -14, 1, 0)
    wl.Position = UDim2.new(0, 9, 0, 0)
    wl.BackgroundTransparency = 1
    wl.Font = Enum.Font.GothamBold
    wl.TextSize = 11
    wl.TextColor3 = Colors.TextPrimary
    wl.TextXAlignment = Enum.TextXAlignment.Center
    wl.Text = "ICLAL CODE  ·  By Natox"
    wl.Parent = wm

    RegisterTheme(function()
        wm.BackgroundColor3 = Colors.MainBg
        ws.Color = Colors.Border
        wAccent.BackgroundColor3 = Colors.Accent
        wl.TextColor3 = Colors.TextPrimary
    end)

    function EngineAddons.SetWatermarkVisible(v)
        wm.Visible = (v == true)
    end
end

local function AddPageBanner(parent, glyph, titleText, subtitleText)
    local card = Instance.new("Frame")
    card.LayoutOrder = NextOrder(parent)
    card.Size = UDim2.new(1, 0, 0, 56)
    card.BackgroundColor3 = Colors.SidebarBg
    card.BackgroundTransparency = 0
    card.BorderSizePixel = 0
    card.Parent = parent

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 6)
    cc.Parent = card

    local cs = Instance.new("UIStroke")
    cs.Color = Colors.Border
    cs.Thickness = 1
    cs.Parent = card

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 40, 0, 40)
    badge.Position = UDim2.new(0, 8, 0.5, -20)
    badge.BackgroundColor3 = Colors.RowHover
    badge.BorderSizePixel = 0
    badge.Parent = card

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = badge

    local bIcon = Instance.new("TextLabel")
    bIcon.Size = UDim2.new(1, 0, 1, 0)
    bIcon.BackgroundTransparency = 1
    bIcon.Font = Enum.Font.GothamBold
    bIcon.TextSize = 20
    bIcon.TextColor3 = Colors.Accent
    bIcon.Text = glyph
    bIcon.Parent = badge

    local tLbl = Instance.new("TextLabel")
    tLbl.Size = UDim2.new(1, -64, 0, 20)
    tLbl.Position = UDim2.new(0, 56, 0, 10)
    tLbl.BackgroundTransparency = 1
    tLbl.Font = Enum.Font.GothamBlack
    tLbl.TextSize = 14
    tLbl.TextColor3 = Colors.TextPrimary
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.Text = titleText
    tLbl.Parent = card

    local sLbl = Instance.new("TextLabel")
    sLbl.Size = UDim2.new(1, -64, 0, 16)
    sLbl.Position = UDim2.new(0, 56, 0, 30)
    sLbl.BackgroundTransparency = 1
    sLbl.Font = Enum.Font.GothamMedium
    sLbl.TextSize = 11
    sLbl.TextColor3 = Colors.TextSecondary
    sLbl.TextXAlignment = Enum.TextXAlignment.Left
    sLbl.Text = subtitleText
    sLbl.Parent = card

    RegisterTheme(function()
        card.BackgroundColor3 = Colors.SidebarBg
        cs.Color = Colors.Border
        bIcon.TextColor3 = Colors.Accent
        tLbl.TextColor3 = Colors.TextPrimary
    end)
end

-- -----------------------------------------------------------------------------
-- 1. AIMBOT
-- -----------------------------------------------------------------------------
AddSection(AimbotPage, "Aimbot")
AddToggle(AimbotPage, "Aimbot", function() return Config.Aimbot.Enabled end, function(v)
    Config.Aimbot.Enabled = v
    if not v then LockedTargetPart = nil end
end)
AddKeybind(AimbotPage, "Aimbot Tuşu (Mouse / Klavye)", function() return Config.Aimbot.KeyName end, function(kt, val, kn)
    Config.Aimbot.KeyType = kt
    if kt == "Mouse" then
        Config.Aimbot.MouseBtn = val
    else
        Config.Aimbot.KeyCodeName = val
    end
    Config.Aimbot.KeyName = kn
end, true)
AddCycleButton(AimbotPage, "Kilit Modu", {"Camera", "Mouse"}, function() return Config.Aimbot.Mode end, function(v)
    Config.Aimbot.Mode = v
end)
AddCycleButton(AimbotPage, "Hedef Bölgesi", {"Head", "HumanoidRootPart", "Torso"}, function() return Config.Aimbot.AimPart end, function(v)
    Config.Aimbot.AimPart = v
    LockedTargetPart = nil
end)
AddSlider(AimbotPage, "Aimbot Smooth (0 = Anında Rage)", 0, 10, 0.5, function() return Config.Aimbot.Smoothness end, function(v)
    Config.Aimbot.Smoothness = v
end, function(v)
    if v <= 0.05 then return "0 (RAGE)" end
    return string.format("%.1f (%dms)", v, math.floor(v * 18))
end)
AddSlider(AimbotPage, "Aimbot FOV", 20, 1000, 5, function() return Config.Aimbot.FOV end, function(v)
    Config.Aimbot.FOV = v
end)
AddToggle(AimbotPage, "FOV Çemberini Göster", function() return Config.Aimbot.DrawFOV end, function(v)
    Config.Aimbot.DrawFOV = v
end)
AddToggle(AimbotPage, "Duvar Kontrolü (Wall Check)", function() return Config.Aimbot.WallCheck end, function(v)
    Config.Aimbot.WallCheck = v
end)
AddToggle(AimbotPage, "Takım Kontrolü (Team Check)", function() return Config.Aimbot.TeamCheck end, function(v)
    Config.Aimbot.TeamCheck = v
end)

AddSection(AimbotPage, "Magic Bullet (Wallbang & Silent Aim)")
AddToggle(AimbotPage, "Magic Bullet (Silent Aim)", function() return Config.MagicBullet.Enabled end, function(v)
    Config.MagicBullet.Enabled = v
end)
AddToggle(AimbotPage, "Duvar Arkası Vurma (Wallbang)", function() return Config.MagicBullet.Wallbang end, function(v)
    Config.MagicBullet.Wallbang = v
end)
AddToggle(AimbotPage, "Xeno Snap Yedeği (Hook Yoksa)", function() return Config.MagicBullet.SnapFallback end, function(v)
    Config.MagicBullet.SnapFallback = v
end)
AddSlider(AimbotPage, "Magic Bullet FOV", 20, 1000, 10, function() return Config.MagicBullet.FOV end, function(v)
    Config.MagicBullet.FOV = v
end)
AddToggle(AimbotPage, "Kafa Hitbox Büyütme", function() return Config.MagicBullet.HitboxExpander end, function(v)
    Config.MagicBullet.HitboxExpander = v
    if not v then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                pcall(function()
                    p.Character.Head.Size = Vector3.new(2, 1, 1)
                    p.Character.Head.Transparency = 0
                end)
            end
        end
    end
end)
AddSlider(AimbotPage, "Hitbox Boyutu", 2, 25, 1, function() return Config.MagicBullet.HitboxSize end, function(v)
    Config.MagicBullet.HitboxSize = v
end)

-- -----------------------------------------------------------------------------
-- 2. VISUALS
-- -----------------------------------------------------------------------------
do
    local EspBoxSec = AddCollapsibleSection(VisualsPage, "Oyuncu ESP (0 Kasma)", true)
    AddToggle(EspBoxSec, "ESP Aktif", function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end)
    AddCycleButton(EspBoxSec, "ESP Modu", {"3D Sabit", "Overlay"}, function() return Config.ESP.BoxMode end, function(v) Config.ESP.BoxMode = v end)
    AddToggle(EspBoxSec, "2D Kutu ESP", function() return Config.ESP.Boxes end, function(v) Config.ESP.Boxes = v end)
    AddToggle(EspBoxSec, "Can Barı", function() return Config.ESP.HealthBar end, function(v) Config.ESP.HealthBar = v end)
    AddToggle(EspBoxSec, "İsim & Mesafe", function() return Config.ESP.Names end, function(v) Config.ESP.Names = v end)
    AddToggle(EspBoxSec, "Tracer Çizgisi", function() return Config.ESP.Tracers end, function(v) Config.ESP.Tracers = v end)
    AddToggle(EspBoxSec, "Takım Kontrolü", function() return Config.ESP.TeamCheck end, function(v) Config.ESP.TeamCheck = v end)
    AddColorSwatches(EspBoxSec, "ESP Rengi", {
        {255, 255, 255}, {0, 225, 255}, {255, 75, 75}, {255, 210, 65}, {80, 255, 130}, {190, 95, 255}
    }, function(r, g, b) Config.ESP.BoxColor = {r, g, b} end)

    local ChamsSec = AddCollapsibleSection(VisualsPage, "Oyuncu Chams (Elmas & Galaxy)", false)
    AddToggle(ChamsSec, "Chams Aktif", function() return Config.ESP.Chams end, function(v) Config.ESP.Chams = v end)
    AddCycleButton(ChamsSec, "Chams Görünüm", {"Highlight", "Hibrit", "Kutu Chams"}, function() return Config.ESP.ChamsMode end, function(v) Config.ESP.ChamsMode = v end)
    AddToggle(ChamsSec, "Elmas Parlaklığı", function() return Config.ESP.DiamondShine end, function(v) Config.ESP.DiamondShine = v end)
    AddCycleButton(ChamsSec, "Galaxy Modu", GalaxyModes, function() return Config.ESP.GalaxyMode end, function(v) Config.ESP.GalaxyMode = v end)
    AddColorSwatches(ChamsSec, "Chams Rengi", {
        {0, 225, 255}, {255, 255, 255}, {140, 70, 255}, {255, 65, 165}, {255, 60, 60}, {60, 255, 150}
    }, function(r, g, b) Config.ESP.ChamsR, Config.ESP.ChamsG, Config.ESP.ChamsB = r, g, b end)
    AddSlider(ChamsSec, "Chams R", 0, 255, 5, function() return Config.ESP.ChamsR end, function(v) Config.ESP.ChamsR = v end)
    AddSlider(ChamsSec, "Chams G", 0, 255, 5, function() return Config.ESP.ChamsG end, function(v) Config.ESP.ChamsG = v end)
    AddSlider(ChamsSec, "Chams B", 0, 255, 5, function() return Config.ESP.ChamsB end, function(v) Config.ESP.ChamsB = v end)

    local SelfChamsSec = AddCollapsibleSection(VisualsPage, "Self Chams (Kendi Karakterin)", false)
    AddToggle(SelfChamsSec, "Self Chams Aktif", function() return Config.ESP.SelfChams end, function(v)
        Config.ESP.SelfChams = v
        if not v then RestoreSelfChams() end
    end)
    AddToggle(SelfChamsSec, "Galaxy Senkronu", function() return Config.ESP.SelfGalaxySync end, function(v) Config.ESP.SelfGalaxySync = v end)
    AddCycleButton(SelfChamsSec, "Materyal", {"ForceField", "Neon", "Glass", "Highlight"}, function() return Config.ESP.SelfMaterial end, function(v) Config.ESP.SelfMaterial = v end)
    AddColorSwatches(SelfChamsSec, "Self Rengi", {
        {0, 225, 255}, {255, 255, 255}, {140, 70, 255}, {255, 65, 165}, {255, 210, 65}, {60, 255, 150}
    }, function(r, g, b) Config.ESP.SelfR, Config.ESP.SelfG, Config.ESP.SelfB = r, g, b end)

    local VehSec = AddCollapsibleSection(VisualsPage, "Araç ESP & Chams", false)
    AddToggle(VehSec, "Araç ESP (İsim & Mesafe)", function() return Config.ESP.VehicleESP end, function(v)
        Config.ESP.VehicleESP = v
        if v then ScanVehicles() end
    end)
    AddToggle(VehSec, "Araç Chams", function() return Config.ESP.VehicleChams end, function(v)
        Config.ESP.VehicleChams = v
        if v then ScanVehicles() end
    end)
    AddToggle(VehSec, "Araç Galaxy Senkronu", function() return Config.ESP.VehicleGalaxySync end, function(v)
        Config.ESP.VehicleGalaxySync = v
    end)
    AddColorSwatches(VehSec, "Araç Rengi", {
        {255, 195, 65}, {0, 225, 255}, {255, 255, 255}, {255, 75, 75}, {80, 255, 130}, {190, 95, 255}
    }, function(r, g, b) Config.ESP.VehicleColor = {r, g, b} end)
end

-- -----------------------------------------------------------------------------
-- 3. MOVEMENT
-- -----------------------------------------------------------------------------
AddSection(MovementPage, "Hızlı Koşma & Zıplama (Urban Reload Bypass)")
AddToggle(MovementPage, "Hızlı Koşma", function() return Config.Movement.SpeedEnabled end, function(v) Config.Movement.SpeedEnabled = v end)
AddToggle(MovementPage, "Anti-Radar Koruması (Geri Atma Azaltıcı)", function() return Config.Movement.AntiRadar end, function(v) Config.Movement.AntiRadar = v end)
AddCycleButton(MovementPage, "Hız Modu", {"Hybrid", "Velocity"}, function() return Config.Movement.SpeedMode end, function(v) Config.Movement.SpeedMode = v end)
AddSlider(MovementPage, "Koşma Hızı", 16, 160, 2, function() return Config.Movement.SpeedValue end, function(v) Config.Movement.SpeedValue = v end)
AddToggle(MovementPage, "Süper Zıplama", function() return Config.Movement.SuperJump end, function(v) Config.Movement.SuperJump = v end)
AddToggle(MovementPage, "Havada Zıplama (Air Jump)", function() return Config.Movement.AirJump end, function(v) Config.Movement.AirJump = v end)
AddSlider(MovementPage, "Zıplama Gücü", 50, 260, 5, function() return Config.Movement.JumpPower end, function(v) Config.Movement.JumpPower = v end)

AddSection(MovementPage, "Uçma & Duvar Geçme")
AddToggle(MovementPage, "Uçma Modu (Moverless Fly)", function() return Config.Movement.FlyEnabled end, function(v)
    Config.Movement.FlyEnabled = v
    if not v then CleanupFlyPhysics() end
end)
AddKeybind(MovementPage, "Fly Tuşu", function() return Config.Movement.FlyKeyName end, function(_, val)
    Config.Movement.FlyKeyName = val
end, false)
AddSlider(MovementPage, "Uçuş Hızı", 20, 180, 5, function() return Config.Movement.FlySpeed end, function(v) Config.Movement.FlySpeed = v end)
AddToggle(MovementPage, "NoClip (0 Kasma)", function() return Config.Movement.NoClip end, function(v)
    Config.Movement.NoClip = v
    if not v then RestoreCollisions() end
end)

-- -----------------------------------------------------------------------------
-- 4. TELEPORT
-- -----------------------------------------------------------------------------
local UnfreezeTarget
do
    AddPageBanner(TeleportPage, "◆", "TELEPORT & HEDEF KONTROL", "Anında ışınlanma, omuz-üstü takip ve hedef işlemleri")
    AddSection(TeleportPage, "Işınlanma")

    SelectedPlayerLabel = Instance.new("TextLabel")
    SelectedPlayerLabel.LayoutOrder = NextOrder(TeleportPage)
    SelectedPlayerLabel.Size = UDim2.new(1, 0, 0, 20)
    SelectedPlayerLabel.BackgroundTransparency = 1
    SelectedPlayerLabel.Font = Enum.Font.GothamSemibold
    SelectedPlayerLabel.TextSize = 12
    SelectedPlayerLabel.TextColor3 = Colors.TextPrimary
    SelectedPlayerLabel.TextXAlignment = Enum.TextXAlignment.Left
    SelectedPlayerLabel.Text = "Seçilen Hedef: Yok"
    SelectedPlayerLabel.Parent = TeleportPage
    RegisterTheme(function() SelectedPlayerLabel.TextColor3 = Colors.TextPrimary end)

    local TpRow = Instance.new("Frame")
    TpRow.LayoutOrder = NextOrder(TeleportPage)
    TpRow.Size = UDim2.new(1, 0, 0, 34)
    TpRow.BackgroundTransparency = 1
    TpRow.Parent = TeleportPage

    local TpRowLayout = Instance.new("UIListLayout")
    TpRowLayout.FillDirection = Enum.FillDirection.Horizontal
    TpRowLayout.Padding = UDim.new(0, 6)
    TpRowLayout.Parent = TpRow

    local InstantTpBtn = Instance.new("TextButton")
    InstantTpBtn.Size = UDim2.new(0.49, 0, 1, 0)
    InstantTpBtn.Text = "⚡ Yanına Işınlan"
    InstantTpBtn.Parent = TpRow
    StyleActionButton(InstantTpBtn, Colors.ButtonBg)

    local BehindTpBtn = Instance.new("TextButton")
    BehindTpBtn.Size = UDim2.new(0.49, 0, 1, 0)
    BehindTpBtn.Text = "Arkasına Işınlan"
    BehindTpBtn.Parent = TpRow
    StyleActionButton(BehindTpBtn, Colors.ButtonBg)

    local FollowRow = Instance.new("Frame")
    FollowRow.LayoutOrder = NextOrder(TeleportPage)
    FollowRow.Size = UDim2.new(1, 0, 0, 34)
    FollowRow.BackgroundTransparency = 1
    FollowRow.Parent = TeleportPage

    RoofFollowBtn = Instance.new("TextButton")
    RoofFollowBtn.Size = UDim2.new(1, 0, 1, 0)
    RoofFollowBtn.Text = "🎯 Tepesine Işınlan & Takip Et"
    RoofFollowBtn.Parent = FollowRow
    StyleActionButton(RoofFollowBtn, Colors.ButtonBg)

    local HoverSec = AddCollapsibleSection(TeleportPage, "Işınlanma & Tepe Takip Ayarları", false)
    AddCycleButton(HoverSec, "Işınlanma Modu", {"Anında", "Bypass Adım"}, function() return Config.Teleport.TpMode end, function(v)
        Config.Teleport.TpMode = v
    end)
    AddSlider(HoverSec, "Bypass Adım Hızı", 40, 450, 10, function() return Config.Teleport.StepSpeed end, function(v)
        Config.Teleport.StepSpeed = v
    end, function(v) return tostring(math.floor(v)) .. " st/s" end)
    AddSlider(HoverSec, "Yükseklik (Üst)", 2, 14, 0.5, function() return Config.Teleport.HoverHeight end, function(v)
        Config.Teleport.HoverHeight = v
    end, function(v) return string.format("%.1f m", v) end)
    AddSlider(HoverSec, "Mesafe (Arka)", 1, 10, 0.5, function() return Config.Teleport.HoverBack end, function(v)
        Config.Teleport.HoverBack = v
    end, function(v) return string.format("%.1f m", v) end)

    local CombatSec = AddCollapsibleSection(TeleportPage, "Hedef Aksiyonları (Çek / Öldür / Dondur)", false)
    local KillBtn = AddActionButton(CombatSec, "☠️ Oyuncuyu Öldür (Fling)", true, function() end)
    local BringBtn = AddActionButton(CombatSec, "Kendine Çek (Bring)", false, function() end)
    local FreezeBtn = AddActionButton(CombatSec, "❄️ Kişiyi Dondur (Freeze)", false, function() end)
    local StripBtn = AddActionButton(CombatSec, "⚔️ Envanter Sil (Strip)", false, function() end)

    InstantTpBtn.MouseButton1Click:Connect(function()
        SetFollowState(false)
        BypassTeleport(function()
            local te = GetSelectedTargetEntity()
            return te and (te.Root.CFrame * CFrame.new(0, 0, 3)) or nil
        end)
    end)

    BehindTpBtn.MouseButton1Click:Connect(function()
        SetFollowState(false)
        BypassTeleport(function()
            local te = GetSelectedTargetEntity()
            return te and (te.Root.CFrame * CFrame.new(0, 0, 3.8)) or nil
        end)
    end)

    RoofFollowBtn.MouseButton1Click:Connect(function()
        if Config.Teleport.RoofFollow then
            SetFollowState(false)
            return
        end
        local te = GetSelectedTargetEntity()
        if not te then return end
        SetFollowState(true)
        BypassTeleport(function()
            local t = GetSelectedTargetEntity()
            if not t then return nil end
            local pos = (t.Root.CFrame * CFrame.new(0, Config.Teleport.HoverHeight, Config.Teleport.HoverBack)).Position
            local lookAt = (t.Head and t.Head.Position) or t.Root.Position
            return UprightLookAt(pos, lookAt)
        end)
    end)

    BringBtn.MouseButton1Click:Connect(function()
        local targetEntity = GetSelectedTargetEntity()
        if not targetEntity or not LocalPlayer.Character then return end
        local targetChar, targetRoot = targetEntity.Character, targetEntity.Root
        local myChar = LocalPlayer.Character
        local myRoot = myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso")
        if not (targetRoot and myRoot) then return end
        local homePos = myRoot.CFrame
        task.spawn(function()
            pcall(function()
                if sethiddenproperty then
                    sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                    sethiddenproperty(LocalPlayer, "MaximumSimulationRadius", math.huge)
                end
            end)
            local pullDir = (homePos.Position - targetRoot.Position).Unit
            for _ = 1, 14 do
                if not targetRoot or not targetRoot.Parent then break end
                myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 1.0)
                myRoot.AssemblyLinearVelocity = pullDir * 3500 + Vector3.new(0, 150, 0)
                myRoot.AssemblyAngularVelocity = Vector3.new(100000, 100000, 100000)
                RunService.Heartbeat:Wait()
            end
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.CFrame = homePos
            pcall(function()
                local frontCF = homePos * CFrame.new(0, 0, -3.5) * CFrame.Angles(0, math.pi, 0)
                targetChar:PivotTo(frontCF)
                targetRoot.CFrame = frontCF
            end)
        end)
    end)

    KillBtn.MouseButton1Click:Connect(function()
        local targetEntity = GetSelectedTargetEntity()
        if not targetEntity or not LocalPlayer.Character then return end
        local targetChar, targetRoot, targetHum = targetEntity.Character, targetEntity.Root, targetEntity.Humanoid
        local myChar = LocalPlayer.Character
        local myRoot = myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso")
        if not (targetRoot and myRoot) then return end
        local homePos = myRoot.CFrame
        task.spawn(function()
            pcall(function()
                if sethiddenproperty then
                    sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                    sethiddenproperty(LocalPlayer, "MaximumSimulationRadius", math.huge)
                end
            end)
            local startTime = os.clock()
            while (os.clock() - startTime) < 1.2 do
                if not targetChar or not targetRoot or not targetRoot.Parent then break end
                if targetHum and targetHum.Health <= 0 then break end
                for _, p in ipairs(LocalPartsCache) do
                    if p and p.Parent then p.CanCollide = true end
                end
                myRoot.CFrame = targetRoot.CFrame * CFrame.new(math.random(-2, 2) * 0.1, 0, math.random(-2, 2) * 0.1)
                myRoot.AssemblyAngularVelocity = Vector3.new(2e9, 2e9, 2e9)
                myRoot.AssemblyLinearVelocity = Vector3.new(999999, 999999, 999999)
                RunService.Heartbeat:Wait()
            end
            RestoreCollisions()
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.CFrame = homePos
        end)
    end)

    StripBtn.MouseButton1Click:Connect(function()
        local te = GetSelectedTargetEntity()
        if not te then return end
        for _, item in ipairs(te.Character:GetChildren()) do
            if item:IsA("Tool") then pcall(function() item.Enabled = false; item.Parent = nil end) end
        end
        if te.Player:FindFirstChild("Backpack") then
            for _, t in ipairs(te.Player.Backpack:GetChildren()) do
                if t:IsA("Tool") then pcall(function() t.Enabled = false; t.Parent = nil end) end
            end
        end
    end)

    local FrozenState = { Player = nil, CageModel = nil, Connection = nil, Highlight = nil }
    UnfreezeTarget = function()
        if FrozenState.Connection then FrozenState.Connection:Disconnect(); FrozenState.Connection = nil end
        if FrozenState.CageModel then pcall(function() FrozenState.CageModel:Destroy() end); FrozenState.CageModel = nil end
        if FrozenState.Highlight then pcall(function() FrozenState.Highlight:Destroy() end); FrozenState.Highlight = nil end
        if FrozenState.Player and FrozenState.Player.Character then
            local hum = FrozenState.Player.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = false end
            local root = FrozenState.Player.Character:FindFirstChild("HumanoidRootPart")
            if root then pcall(function() root.Anchored = false end) end
        end
        FrozenState.Player = nil
        FreezeBtn.Text = "❄️ Kişiyi Dondur (Freeze)"
        FreezeBtn.BackgroundColor3 = Colors.ButtonBg
    end

    FreezeBtn.MouseButton1Click:Connect(function()
        local te = GetSelectedTargetEntity()
        if not te then return end
        if FrozenState.Player == te.Player then UnfreezeTarget() return end
        if FrozenState.Player then UnfreezeTarget() end

        local freezePos = te.Root.CFrame
        FrozenState.Player = te.Player
        FreezeBtn.Text = "❄️ DONDURULDU (Çöz)"
        FreezeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 62)

        local cage = Instance.new("Model")
        cage.Name = "ICLAL_IceCage"
        pcall(function() cage.Parent = Workspace end)
        FrozenState.CageModel = cage
        for _, spec in ipairs({
            {Vector3.new(0, -3.2, 0), Vector3.new(6.5, 0.5, 6.5)},
            {Vector3.new(0, 4.2, 0), Vector3.new(6.5, 0.5, 6.5)},
            {Vector3.new(0, 0.5, -3.25), Vector3.new(6.5, 7, 0.5)},
            {Vector3.new(0, 0.5, 3.25), Vector3.new(6.5, 7, 0.5)},
            {Vector3.new(-3.25, 0.5, 0), Vector3.new(0.5, 7, 6.5)},
            {Vector3.new(3.25, 0.5, 0), Vector3.new(0.5, 7, 6.5)}
        }) do
            local p = Instance.new("Part")
            p.Anchored = true; p.CanCollide = true; p.Material = Enum.Material.Ice
            p.Color = Color3.fromRGB(130, 220, 255); p.Transparency = 0.65
            p.CFrame = freezePos * CFrame.new(spec[1]); p.Size = spec[2]; p.Parent = cage
        end

        FrozenState.Connection = TrackConn(RunService.Heartbeat:Connect(function()
            if not te.Character or not te.Root or not te.Root.Parent then UnfreezeTarget() return end
            te.Root.CFrame = freezePos
            te.Root.AssemblyLinearVelocity = Vector3.zero
            pcall(function() te.Root.Anchored = true end)
            if te.Humanoid then te.Humanoid.PlatformStand = true end
        end))
    end)
    TrackConn(Players.PlayerRemoving:Connect(function(p) if FrozenState.Player == p then UnfreezeTarget() end end))

    AddSection(TeleportPage, "Oyuncular")
    local PlayerListContainer = Instance.new("Frame")
    PlayerListContainer.LayoutOrder = NextOrder(TeleportPage)
    PlayerListContainer.Size = UDim2.new(1, 0, 0, 210)
    PlayerListContainer.BackgroundColor3 = Colors.SidebarBg
    PlayerListContainer.BackgroundTransparency = 0
    PlayerListContainer.BorderSizePixel = 0
    PlayerListContainer.Parent = TeleportPage

    local PlistCorner = Instance.new("UICorner")
    PlistCorner.CornerRadius = UDim.new(0, 6)
    PlistCorner.Parent = PlayerListContainer

    local PlistStroke = Instance.new("UIStroke")
    PlistStroke.Color = Colors.Border
    PlistStroke.Thickness = 1
    PlistStroke.Parent = PlayerListContainer

    local PlistScroll = Instance.new("ScrollingFrame")
    PlistScroll.Size = UDim2.new(1, -10, 1, -10)
    PlistScroll.Position = UDim2.new(0, 5, 0, 5)
    PlistScroll.BackgroundTransparency = 1
    PlistScroll.BorderSizePixel = 0
    PlistScroll.ScrollBarThickness = 3
    PlistScroll.ScrollBarImageColor3 = Colors.TextPrimary
    PlistScroll.Parent = PlayerListContainer

    local PlistLayout = Instance.new("UIListLayout")
    PlistLayout.Padding = UDim.new(0, 4)
    PlistLayout.Parent = PlistScroll

    local function RefreshPlayerList()
        for _, child in ipairs(PlistScroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local count = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                count = count + 1
                local pBtn = Instance.new("TextButton")
                pBtn.Size = UDim2.new(1, -6, 0, 28)
                pBtn.BackgroundColor3 = (Config.Teleport.SelectedPlayer == p) and Colors.Accent or Colors.ButtonBg
                pBtn.TextColor3 = (Config.Teleport.SelectedPlayer == p) and Color3.fromRGB(10, 10, 12) or Colors.TextPrimary
                pBtn.Font = Enum.Font.GothamSemibold
                pBtn.TextSize = 12
                pBtn.Text = "  " .. p.Name .. " (" .. p.DisplayName .. ")"
                pBtn.TextXAlignment = Enum.TextXAlignment.Left
                pBtn.AutoButtonColor = false
                pBtn.Parent = PlistScroll

                local pCorner = Instance.new("UICorner")
                pCorner.CornerRadius = UDim.new(0, 4)
                pCorner.Parent = pBtn

                pBtn.MouseButton1Click:Connect(function()
                    Config.Teleport.SelectedPlayer = p
                    SelectedPlayerLabel.Text = "Seçilen Hedef: " .. p.Name
                    for _, ob in ipairs(PlistScroll:GetChildren()) do
                        if ob:IsA("TextButton") then
                            ob.BackgroundColor3 = (ob == pBtn) and Colors.Accent or Colors.ButtonBg
                            ob.TextColor3 = (ob == pBtn) and Color3.fromRGB(10, 10, 12) or Colors.TextPrimary
                        end
                    end
                end)
            end
        end
        PlistScroll.CanvasSize = UDim2.new(0, 0, 0, count * 32)
    end
    TrackConn(Players.PlayerAdded:Connect(function() task.wait(0.5) if ScriptActive then RefreshPlayerList() end end))
    TrackConn(Players.PlayerRemoving:Connect(function() task.wait(0.5) if ScriptActive then RefreshPlayerList() end end))
    RefreshPlayerList()
end

-- -----------------------------------------------------------------------------
-- 5. ANTI-AIM
-- -----------------------------------------------------------------------------
AddPageBanner(AntiAimPage, "↔", "ANTI-AIM MOTORU", "Aimbot ile uyumlu karakter yönlendirme ve spin modları")
AddSection(AntiAimPage, "Anti-Aim (Aimbot ile Uyumlu Duruş)")
AddToggle(AntiAimPage, "Anti-Aim Aktif", function() return Config.AntiAim.Enabled end, function(v)
    Config.AntiAim.Enabled = v
    if not v and AutoRotateSaved ~= nil then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.AutoRotate = AutoRotateSaved end) end
        AutoRotateSaved = nil
    end
end)
AddCycleButton(AntiAimPage, "Duruş / Spin Modu", {
    "Ters Durma", "Sağa Bak", "Sola Bak", "Mevlana (360°)", "Jitter", "Rastgele", "Özel Açı"
}, function() return Config.AntiAim.Mode end, function(v)
    Config.AntiAim.Mode = v
end)
AddSlider(AntiAimPage, "Özel Açı (Yaw Offset)", -180, 180, 5, function() return Config.AntiAim.CustomYaw end, function(v)
    Config.AntiAim.CustomYaw = v
end, function(v) return tostring(math.floor(v)) .. "°" end)
AddSlider(AntiAimPage, "Mevlana 360° Dönüş Hızı", 5, 120, 5, function() return Config.AntiAim.SpinSpeed end, function(v)
    Config.AntiAim.SpinSpeed = v
end)
AddSlider(AntiAimPage, "Jitter Sapma Açısı", 15, 160, 5, function() return Config.AntiAim.JitterAngle end, function(v)
    Config.AntiAim.JitterAngle = v
end, function(v) return "±" .. tostring(math.floor(v)) .. "°" end)

-- -----------------------------------------------------------------------------
-- 6. MISC
-- -----------------------------------------------------------------------------
AddPageBanner(MiscPage, "★", "MISC & KARAKTER KORUMA", "Yerel hasar/tuzak koruması ve silah dostu gizlilik")
AddSection(MiscPage, "Koruma & Görünmezlik")
AddToggle(MiscPage, "Ölümsüzlük Modu (Godmode)", function() return Config.Misc.Godmode end, function(v)
    Config.Misc.Godmode = v
    ToggleGodmode(v)
end)
AddKeybind(MiscPage, "Godmode Tuşu", function() return Config.Misc.GodmodeKeyName end, function(_, val)
    Config.Misc.GodmodeKeyName = val
end, false)
AddToggle(MiscPage, "FE Ghost Görünmezlik (Invis)", function() return Config.Misc.Invisible end, function(v)
    Config.Misc.Invisible = v
    ToggleFEGhostInvis(v)
end)
AddKeybind(MiscPage, "Görünmezlik Tuşu", function() return Config.Misc.InvisKeyName end, function(_, val)
    Config.Misc.InvisKeyName = val
end, false)

-- -----------------------------------------------------------------------------
-- 7. GÖRÜNÜM
-- -----------------------------------------------------------------------------
do
    AddSection(ViewPage, "Kamera & FOV")
    AddToggle(ViewPage, "Özel FOV Aktif", function() return Config.View.FovEnabled end, function(v) Config.View.FovEnabled = v end)
    AddSlider(ViewPage, "Kamera FOV (POV)", 40, 120, 1, function() return Config.View.FOV end, function(v) Config.View.FOV = v end,
        function(v) return tostring(math.floor(v)) .. "°" end)

    AddSection(ViewPage, "Aspect Ratio (Ekran Oranı)")
    AddToggle(ViewPage, "Aspect Ratio Aktif", function() return Config.View.AspectEnabled end, function(v) Config.View.AspectEnabled = v end)
    AddSlider(ViewPage, "Aspect Ratio (4:3 = 0.75 | 16:9 = 1.00)", 0.50, 1.40, 0.05, function() return Config.View.AspectRatio end, function(v) Config.View.AspectRatio = v end,
        function(v) return string.format("%.2f", v) end)
    AddActionButton(ViewPage, "4:3 Stretched (0.75)", false, function()
        Config.View.AspectEnabled = true
        Config.View.AspectRatio = 0.75
        RefreshAllControls()
    end)
    AddActionButton(ViewPage, "16:10 Stretched (0.85)", false, function()
        Config.View.AspectEnabled = true
        Config.View.AspectRatio = 0.85
        RefreshAllControls()
    end)
    AddActionButton(ViewPage, "16:9 Normal (1.00)", false, function()
        Config.View.AspectEnabled = false
        Config.View.AspectRatio = 1.0
        RefreshAllControls()
    end)

    AddSection(ViewPage, "Kamera Perspektifi")
    AddCycleButton(ViewPage, "Bakış Modu", {"Varsayılan", "1. Şahıs", "3. Şahıs"}, function() return Config.View.Perspective end, function(v) Config.View.Perspective = v end)
    AddSlider(ViewPage, "3. Şahıs Mesafesi", 5, 40, 1, function() return Config.View.ThirdPersonDist end, function(v) Config.View.ThirdPersonDist = v end,
        function(v) return tostring(math.floor(v)) .. " st" end)
end

-- -----------------------------------------------------------------------------
-- 8. DÜNYA
-- -----------------------------------------------------------------------------
do
    AddSection(WorldPage, "Gökyüzü & Atmosfer")
    AddToggle(WorldPage, "Bulutları Kaldır (Clouds)", function() return Config.World.RemoveClouds end, function(v)
        Config.World.RemoveClouds = v
        EngineAddons.ApplyWorld()
    end)
    AddCycleButton(WorldPage, "Hava / Gökyüzü Teması", {
        "Normal", "Pembe", "Mavi", "Mor", "Gece", "İsrail Bayrağı", "Özel Renk"
    }, function() return Config.World.SkyTheme end, function(v)
        Config.World.SkyTheme = v
        EngineAddons.ApplyWorld()
    end)
    AddColorSwatches(WorldPage, "Özel Hava Rengi", {
        {255, 115, 200}, {45, 145, 255}, {0, 56, 184}, {125, 65, 240},
        {225, 70, 90}, {85, 225, 175}, {255, 205, 95}, {240, 248, 255}
    }, function(r, g, b)
        Config.World.SkyColor = {r, g, b}
        Config.World.SkyTheme = "Özel Renk"
        EngineAddons.ApplyWorld()
        RefreshAllControls()
    end)

    AddSection(WorldPage, "Harita & Kar Teması")
    AddToggle(WorldPage, "Kar Temasını Kapat (Kar & Tipi Kaldır)", function() return Config.World.DisableSnow end, function(v)
        Config.World.DisableSnow = v
        EngineAddons.ApplyWorld()
    end)
    AddToggle(WorldPage, "Sisi Kaldır (No Fog)", function() return Config.World.DisableFog end, function(v)
        Config.World.DisableFog = v
        EngineAddons.ApplyWorld()
    end)

    AddSection(WorldPage, "Zaman & Aydınlatma")
    AddToggle(WorldPage, "Özel Saat (Zaman Ayarı)", function() return Config.World.CustomTimeEnabled end, function(v)
        Config.World.CustomTimeEnabled = v
        EngineAddons.ApplyWorld()
    end)
    AddSlider(WorldPage, "Günün Saati", 0, 24, 0.5, function() return Config.World.ClockTime end, function(v)
        Config.World.ClockTime = v
        if Config.World.CustomTimeEnabled then EngineAddons.ApplyWorld() end
    end, function(v) return string.format("%.1f:00", v) end)
    AddToggle(WorldPage, "Tam Aydınlık (Fullbright)", function() return Config.World.Fullbright end, function(v)
        Config.World.Fullbright = v
        EngineAddons.ApplyWorld()
    end)
    AddSlider(WorldPage, "Dünya Parlaklığı", 0.5, 5.0, 0.25, function() return Config.World.Brightness end, function(v)
        Config.World.Brightness = v
        if Config.World.Fullbright then EngineAddons.ApplyWorld() end
    end, function(v) return string.format("%.2fx", v) end)
    AddSlider(WorldPage, "Renk Doygunluğu (Saturation)", -1.0, 1.0, 0.1, function() return Config.World.Saturation end, function(v)
        Config.World.Saturation = v
        EngineAddons.ApplyWorld()
    end, function(v) return string.format("%.1f", v) end)

    AddSection(WorldPage, "Dünya Sıfırlama")
    AddActionButton(WorldPage, "Dünya Ayarlarını Orijinale Döndür", false, function()
        EngineAddons.RestoreWorld()
        RefreshAllControls()
    end)
end

-- -----------------------------------------------------------------------------
-- 9. EXTRAS
-- -----------------------------------------------------------------------------
do
    AddSection(ExtrasPage, "Gizlilik & Performans (Daire Butonlar)")
    AddCircleToggle(ExtrasPage, "Stream Proof (Yayın Koruması)", function() return Config.Extras.StreamProof end, function(v)
        Config.Extras.StreamProof = v
        ApplyStreamProof(v)
    end)
    AddCircleToggle(ExtrasPage, "FPS Boost (Roblox İçi / Gölge & Efekt Kaldır)", function() return Config.Extras.FpsBoost end, function(v)
        Config.Extras.FpsBoost = v
        ToggleFpsBoost(v)
    end)

    AddSection(ExtrasPage, "Silah Modları (Sekmeme & Mermi Dağılmama)")
    AddCircleToggle(ExtrasPage, "Sekmeme (No Recoil)", function() return Config.Extras.NoRecoil end, function(v)
        Config.Extras.NoRecoil = v
        if v then
            EngineAddons.ScheduleGcScan(true)
        elseif not Config.Extras.NoSpread then
            RestoreWeaponMods()
        end
    end)
    AddCircleToggle(ExtrasPage, "Mermi Dağılmama (No Spread)", function() return Config.Extras.NoSpread end, function(v)
        Config.Extras.NoSpread = v
        if v then
            EngineAddons.ScheduleGcScan(true)
        elseif not Config.Extras.NoRecoil then
            RestoreWeaponMods()
        end
    end)

    do
        local function IsShootAnimTrack(track)
            if not track then return false end
            local n1 = tostring(track.Name or ""):lower()
            local n2 = (track.Animation and tostring(track.Animation.Name or ""):lower()) or ""
            local s = n1 .. " " .. n2
            if s:find("walk") or s:find("run") or s:find("sprint") or s:find("idle")
                or s:find("jump") or s:find("fall") or s:find("climb") or s:find("swim")
                or s:find("sit") or s:find("crouch") or s:find("prone") or s:find("reload")
                or s:find("equip") or s:find("draw") or s:find("holster") or s:find("inspect")
                or s:find("drink") or s:find("heal") or s:find("aim") or s:find("ads") then
                return false
            end
            if s:find("fire") or s:find("shoot") or s:find("shot") or s:find("recoil")
                or s:find("kick") or s:find("shake") or s:find("muzzle") or s:find("spray")
                or s:find("attack") or s:find("blast") then
                return true
            end
            return false
        end

        local function HookAnimator(obj)
            if not obj or not (obj:IsA("Animator") or obj:IsA("Humanoid") or obj:IsA("AnimationController")) then return end
            pcall(function()
                for _, tr in ipairs(obj:GetPlayingAnimationTracks()) do
                    if IsShootAnimTrack(tr) then tr:Stop(0) end
                end
            end)
            pcall(function()
                local c = obj.AnimationPlayed:Connect(function(tr)
                    if ScriptActive and Config.Extras.NoFireShake and IsShootAnimTrack(tr) then
                        pcall(function() tr:Stop(0) end)
                    end
                end)
                table.insert(EngineAddons.FireAnimConns, c)
            end)
        end

        local function IsShakeKey(lk)
            if lk:find("speed") or lk:find("rate") or lk:find("time") or lk:find("dur")
                or lk:find("damp") or lk:find("freq") or lk:find("smooth") or lk:find("lerp")
                or lk:find("clamp") or lk:find("limit") or lk:find("reset") or lk:find("decay") or lk:find("recover") then
                return false
            end
            return lk:find("camshake") or lk:find("camerashake") or lk:find("screenshake")
                or lk:find("gunshake") or lk:find("headbob") or lk:find("camerabob")
                or lk:find("cambob") or lk:find("viewbob") or lk:find("recoilshake")
                or lk:find("shakeintensity") or lk:find("shakeamount") or lk:find("shakedegrees")
                or lk:find("shakeangle") or lk:find("shakeradius") or lk:find("shakepower")
        end

        local function ZeroShakeValue(v)
            local tv = typeof(v)
            if tv == "number" then return 0 end
            if tv == "Vector2" then return Vector2.zero end
            if tv == "Vector3" then return Vector3.zero end
            return nil
        end

        function EngineAddons.SetFireShake(enable)
            EngineAddons.ShakeScanGen = EngineAddons.ShakeScanGen + 1
            local myGen = EngineAddons.ShakeScanGen
            for _, c in ipairs(EngineAddons.FireAnimConns) do pcall(function() c:Disconnect() end) end
            table.clear(EngineAddons.FireAnimConns)

            if not enable then
                for _, rec in ipairs(EngineAddons.SavedShakeGc) do
                    if type(rec.Tbl) == "table" then
                        pcall(rawset, rec.Tbl, rec.Key, rec.Val)
                    end
                end
                table.clear(EngineAddons.SavedShakeGc)
                return
            end

            local function HookCamAnims()
                local cam = Workspace.CurrentCamera
                if cam then
                    for _, d in ipairs(cam:GetDescendants()) do HookAnimator(d) end
                    table.insert(EngineAddons.FireAnimConns, cam.DescendantAdded:Connect(function(d)
                        if ScriptActive and Config.Extras.NoFireShake then HookAnimator(d) end
                    end))
                end
            end

            if LocalPlayer.Character then
                for _, d in ipairs(LocalPlayer.Character:GetDescendants()) do HookAnimator(d) end
                table.insert(EngineAddons.FireAnimConns, LocalPlayer.Character.DescendantAdded:Connect(function(d)
                    if ScriptActive and Config.Extras.NoFireShake then HookAnimator(d) end
                end))
            end
            HookCamAnims()
            table.insert(EngineAddons.FireAnimConns, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
                task.delay(0.15, function()
                    if ScriptActive and Config.Extras.NoFireShake then HookCamAnims() end
                end)
            end))
            table.insert(EngineAddons.FireAnimConns, LocalPlayer.CharacterAdded:Connect(function()
                task.delay(0.3, function()
                    if ScriptActive and Config.Extras.NoFireShake then EngineAddons.SetFireShake(true) end
                end)
            end))

            if type(getgc) == "function" then
                task.spawn(function()
                    local ok, gcList = pcall(getgc, true)
                    if not ok or type(gcList) ~= "table" then return end
                    local seen = setmetatable({}, { __mode = "k" })
                    for idx = 1, #gcList do
                        if not ScriptActive or not Config.Extras.NoFireShake or EngineAddons.ShakeScanGen ~= myGen then return end
                        local tbl = gcList[idx]
                        if type(tbl) == "table" and tbl ~= Config and tbl ~= DefaultConfig and tbl ~= EngineAddons and tbl ~= Colors and tbl ~= Pages then
                            for k, v in pairs(tbl) do
                                if type(k) == "string" and IsShakeKey(k:lower()) then
                                    local z = ZeroShakeValue(v)
                                    if z ~= nil then
                                        local s = seen[tbl]
                                        if not s then s = {}; seen[tbl] = s end
                                        if not s[k] then
                                            s[k] = true
                                            table.insert(EngineAddons.SavedShakeGc, { Tbl = tbl, Key = k, Val = v })
                                        end
                                        if v ~= z then pcall(rawset, tbl, k, z) end
                                    end
                                end
                            end
                        end
                        if (idx % 2000) == 0 then task.wait() end
                    end
                end)
            end
        end

        AddCircleToggle(ExtrasPage, "Sıkma Emojisini Kaldır (Dikleşme/Animasyon)", function() return Config.Extras.NoFireShake end, function(v)
            Config.Extras.NoFireShake = v
            EngineAddons.SetFireShake(v)
        end)
    end

    AddSection(ExtrasPage, "Stamina & Koşu (Urban Reload)")
    AddCircleToggle(ExtrasPage, "No Stamina (Sınırsız Yorulmadan Koş)", function() return Config.Extras.NoStamina end, function(v)
        Config.Extras.NoStamina = v
        if v then
            EngineAddons.ScheduleGcScan(true)
        else
            EngineAddons.RestoreStaminaMods()
        end
    end)
    AddSlider(ExtrasPage, "Koşu Hızı Desteği (İçecek Etkisi)", 1.00, 1.75, 0.05, function() return Config.Extras.NoStaminaSpeed end, function(v)
        Config.Extras.NoStaminaSpeed = v
    end, function(v) return string.format("%.2fx", v) end)

    AddSection(ExtrasPage, "Watermark")
    AddCircleToggle(ExtrasPage, "Watermark (By Natox)", function() return Config.Extras.Watermark end, function(v)
        Config.Extras.Watermark = v
        if EngineAddons.SetWatermarkVisible then EngineAddons.SetWatermarkVisible(v) end
    end)
end

-- -----------------------------------------------------------------------------
-- 10. AFK
-- -----------------------------------------------------------------------------
do
    local okAfk, errAfk = pcall(function()
    local VIM = SafeService("VirtualInputManager")
    local VU = nil

    local NpcAimKeyHeld = false
    local NpcTriggerKeyHeld = false
    local LastNpcScanAt = 0

    local NpcFovDrawing = nil
    pcall(function()
        if DrawingAvailable then
            NpcFovDrawing = Drawing.new("Circle")
            NpcFovDrawing.Thickness = 1.5
            NpcFovDrawing.NumSides = 64
            NpcFovDrawing.Filled = false
            NpcFovDrawing.Transparency = 0.9
            NpcFovDrawing.Color = Color3.fromRGB(0, 225, 255)
            NpcFovDrawing.Visible = false
        end
    end)

    local BackupNpcFOV = Instance.new("Frame")
    BackupNpcFOV.Name = "BackupNpcFOVCircle"
    BackupNpcFOV.AnchorPoint = Vector2.new(0.5, 0.5)
    BackupNpcFOV.BackgroundTransparency = 1
    BackupNpcFOV.Visible = false
    BackupNpcFOV.Parent = ScreenGui
    local BackupNpcStroke = Instance.new("UIStroke")
    BackupNpcStroke.Color = Color3.fromRGB(0, 225, 255)
    BackupNpcStroke.Thickness = 1.5
    BackupNpcStroke.Parent = BackupNpcFOV
    local BackupNpcCorner = Instance.new("UICorner")
    BackupNpcCorner.CornerRadius = UDim.new(1, 0)
    BackupNpcCorner.Parent = BackupNpcFOV

    local function UpdateAfkLabels()
        if EngineAddons.AfkStatusLabel then
            EngineAddons.AfkStatusLabel.Text = EngineAddons.AfkFarmStatus or "NPC Aimbot: Kapalı"
        end
        if EngineAddons.AfkFireStatusLabel then
            EngineAddons.AfkFireStatusLabel.Text = EngineAddons.AfkFireStatus or "Oto Sıkma: Kapalı"
        end
        if EngineAddons.AfkEStatusLabel then
            EngineAddons.AfkEStatusLabel.Text = EngineAddons.AfkEStatus or "E Durumu: Kapalı"
        end
    end

    local function IsKeySpecActive(keyType, mouseBtn, keyCodeName, heldFlag)
        if keyType == "Mouse" then
            if Config.AFK.AutoRightClickEnabled and mouseBtn == "RMB" then return true end
            if type(iskeydown) == "function" then
                local vk = MouseVirtualKeys[mouseBtn]
                if vk then
                    local ok, down = pcall(iskeydown, vk)
                    if ok and down then return true end
                end
            end
            local enumBtn = SafeMouseEnum(mouseBtn)
            if enumBtn then
                local ok, pressed = pcall(function() return UserInputService:IsMouseButtonPressed(enumBtn) end)
                if ok and pressed then return true end
            end
            return heldFlag
        else
            local kc = SafeKeyEnum(keyCodeName, Enum.KeyCode.E)
            local ok, down = pcall(function() return UserInputService:IsKeyDown(kc) end)
            if ok and down then return true end
            return heldFlag
        end
    end

    local function MatchesKeySpec(input, keyType, mouseBtn, keyCodeName)
        if keyType == "Mouse" then
            local enumBtn = SafeMouseEnum(mouseBtn)
            return enumBtn ~= nil and input.UserInputType == enumBtn
        else
            local kc = SafeKeyEnum(keyCodeName, Enum.KeyCode.E)
            return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == kc
        end
    end

    TrackConn(UserInputService.InputBegan:Connect(function(input, gp)
        if not ScriptActive or gp then return end
        if Config.AFK.Enabled and MatchesKeySpec(input, Config.AFK.KeyType, Config.AFK.MouseBtn, Config.AFK.KeyCodeName) then NpcAimKeyHeld = true end
        if Config.AFK.TriggerEnabled and MatchesKeySpec(input, Config.AFK.TriggerKeyType, Config.AFK.TriggerMouseBtn, Config.AFK.TriggerKeyCodeName) then NpcTriggerKeyHeld = true end
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if MatchesKeySpec(input, Config.AFK.KeyType, Config.AFK.MouseBtn, Config.AFK.KeyCodeName) then NpcAimKeyHeld = false end
        if MatchesKeySpec(input, Config.AFK.TriggerKeyType, Config.AFK.TriggerMouseBtn, Config.AFK.TriggerKeyCodeName) then NpcTriggerKeyHeld = false end
    end))

    local function IsNpcAimActive()
        if not Config.AFK.Enabled then return false end
        return IsKeySpecActive(Config.AFK.KeyType, Config.AFK.MouseBtn, Config.AFK.KeyCodeName, NpcAimKeyHeld)
    end

    local function IsNpcTriggerActive()
        if not Config.AFK.TriggerEnabled then return false end
        if Config.AFK.TriggerMode == "Tuşsuz (Otomatik)" then return true end
        return IsKeySpecActive(Config.AFK.TriggerKeyType, Config.AFK.TriggerMouseBtn, Config.AFK.TriggerKeyCodeName, NpcTriggerKeyHeld)
    end

    local function GetUnobstructedClickPos(cam)
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local cx, cy = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
        local candidates = {
            {cx, cy},
            {math.max(40, math.floor(vp.X * 0.14)), cy},
            {math.min(math.floor(vp.X) - 40, math.floor(vp.X * 0.86)), cy},
            {cx, math.max(85, math.floor(vp.Y * 0.16))},
            {cx, math.min(math.floor(vp.Y) - 40, math.floor(vp.Y * 0.86))}
        }

        local menuOpen = (MainFrame and MainFrame.Visible)
        local mp, ms
        if menuOpen then mp = MainFrame.AbsolutePosition; ms = MainFrame.AbsoluteSize end

        for _, pt in ipairs(candidates) do
            local px, py = pt[1], pt[2]
            local blocked = false
            if menuOpen and mp and ms then
                if px >= mp.X and px <= (mp.X + ms.X) and py >= mp.Y and py <= (mp.Y + ms.Y) then blocked = true end
            end
            if not blocked and playerGui then
                local okObjs, objs = pcall(function() return playerGui:GetGuiObjectsAtPosition(px, py) end)
                if okObjs and type(objs) == "table" then
                    for _, guiObj in ipairs(objs) do
                        if guiObj:IsA("GuiButton") or (guiObj:IsA("Frame") and guiObj.Active and guiObj.BackgroundTransparency < 0.95) then
                            blocked = true
                            break
                        end
                    end
                end
            end
            if not blocked then return px, py end
        end
        return cx, cy
    end

    local function SetMouse1(down)
        local cam = Workspace.CurrentCamera
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if down then
            EngineAddons.AfkMouseHeld = true
            EngineAddons.AfkForceMouse1 = true
            if type(mouse1press) == "function" then pcall(mouse1press) end
            if not VU then VU = SafeService("VirtualUser") end
            if VU then
                pcall(function()
                    VU:CaptureController()
                    VU:Button1Down(Vector2.new(0, 0), cam and cam.CFrame or CFrame.new())
                end)
            end
            if VIM then
                local tx, ty = GetUnobstructedClickPos(cam)
                EngineAddons.AfkClickX = tx
                EngineAddons.AfkClickY = ty
                pcall(function() VIM:SendMouseButtonEvent(tx, ty, 0, true, game, 0) end)
            end
            if tool then
                pcall(function() tool:Activate() end)
                if type(firesignal) == "function" then pcall(firesignal, tool.Activated) end
            end
            if type(firesignal) == "function" then
                local okM, m = pcall(function() return LocalPlayer:GetMouse() end)
                if okM and m then pcall(firesignal, m.Button1Down) end
            end
        else
            EngineAddons.AfkForceMouse1 = false
            if EngineAddons.AfkMouseHeld then
                EngineAddons.AfkMouseHeld = false
                if type(mouse1release) == "function" then pcall(mouse1release) end
                if VU then
                    pcall(function() VU:Button1Up(Vector2.new(0, 0), cam and cam.CFrame or CFrame.new()) end)
                end
                if VIM then
                    local tx = EngineAddons.AfkClickX or (cam and math.floor(cam.ViewportSize.X * 0.5) or 640)
                    local ty = EngineAddons.AfkClickY or (cam and math.floor(cam.ViewportSize.Y * 0.5) or 360)
                    pcall(function() VIM:SendMouseButtonEvent(tx, ty, 0, false, game, 0) end)
                end
                if tool then
                    pcall(function() tool:Deactivate() end)
                    if type(firesignal) == "function" then pcall(firesignal, tool.Deactivated) end
                end
                if type(firesignal) == "function" then
                    local okM, m = pcall(function() return LocalPlayer:GetMouse() end)
                    if okM and m then pcall(firesignal, m.Button1Up) end
                end
            end
        end
    end

    local function SetMouse2(down)
        local cam = Workspace.CurrentCamera
        if down then
            EngineAddons.AfkMouse2Held = true
            EngineAddons.AfkForceMouse2 = true
            if type(mouse2press) == "function" then pcall(mouse2press) end
            if not VU then VU = SafeService("VirtualUser") end
            if VU then
                pcall(function()
                    VU:CaptureController()
                    VU:Button2Down(Vector2.new(0, 0), cam and cam.CFrame or CFrame.new())
                end)
            end
            if VIM then
                local tx, ty
                if MainFrame and not MainFrame.Visible and cam then
                    tx = math.floor(cam.ViewportSize.X * 0.5)
                    ty = math.floor(cam.ViewportSize.Y * 0.5)
                else
                    tx, ty = GetUnobstructedClickPos(cam)
                end
                EngineAddons.AfkClick2X = tx
                EngineAddons.AfkClick2Y = ty
                pcall(function() VIM:SendMouseButtonEvent(tx, ty, 1, true, game, 0) end)
            end
            if type(firesignal) == "function" then
                local okM, m = pcall(function() return LocalPlayer:GetMouse() end)
                if okM and m then pcall(firesignal, m.Button2Down) end
            end
        else
            EngineAddons.AfkForceMouse2 = false
            if EngineAddons.AfkMouse2Held then
                EngineAddons.AfkMouse2Held = false
                if type(mouse2release) == "function" then pcall(mouse2release) end
                if VU then
                    pcall(function() VU:Button2Up(Vector2.new(0, 0), cam and cam.CFrame or CFrame.new()) end)
                end
                if VIM then
                    local tx = EngineAddons.AfkClick2X or (cam and math.floor(cam.ViewportSize.X * 0.5) or 640)
                    local ty = EngineAddons.AfkClick2Y or (cam and math.floor(cam.ViewportSize.Y * 0.5) or 360)
                    pcall(function() VIM:SendMouseButtonEvent(tx, ty, 1, false, game, 0) end)
                end
                if type(firesignal) == "function" then
                    local okM, m = pcall(function() return LocalPlayer:GetMouse() end)
                    if okM and m then pcall(firesignal, m.Button2Up) end
                end
            end
        end
    end

    local function ShouldFireNow()
        return ScriptActive and Config.AFK.TriggerEnabled and EngineAddons.AfkTriggerFiring
    end

    local function SyncFireLoop()
        if not ShouldFireNow() then
            EngineAddons.AfkFireGen = EngineAddons.AfkFireGen + 1
            EngineAddons.AfkFireLoopRunning = false
            SetMouse1(false)
            return
        end
        if EngineAddons.AfkFireLoopRunning then return end
        EngineAddons.AfkFireLoopRunning = true
        EngineAddons.AfkFireGen = EngineAddons.AfkFireGen + 1
        local myGen = EngineAddons.AfkFireGen

        task.spawn(function()
            while ScriptActive and EngineAddons.AfkFireGen == myGen and ShouldFireNow() do
                if Config.AFK.FireStyle == "Basılı Tut (Otomatik)" then
                    if not EngineAddons.AfkMouseHeld then
                        SetMouse1(true)
                    else
                        EngineAddons.AfkForceMouse1 = true
                        local char = LocalPlayer.Character
                        local tool = char and char:FindFirstChildOfClass("Tool")
                        if tool then pcall(function() tool:Activate() end) end
                    end
                    task.wait(0.05)
                else
                    SetMouse1(true)
                    task.wait(0.045)
                    if not (ScriptActive and EngineAddons.AfkFireGen == myGen and ShouldFireNow()) then break end
                    SetMouse1(false)
                    task.wait(0.025)
                end
            end
            if EngineAddons.AfkFireGen == myGen then
                SetMouse1(false)
                EngineAddons.AfkFireLoopRunning = false
            end
        end)
    end

    local function TapKeyE()
        EngineAddons.AfkKeyEHeld = true
        if VIM then
            pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
            task.wait(0.04)
            pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
        end
        if type(keypress) == "function" and type(keyrelease) == "function" then
            pcall(keypress, 0x45)
            task.wait(0.03)
            pcall(keyrelease, 0x45)
        end
        EngineAddons.AfkKeyEHeld = false

        if type(fireproximityprompt) == "function" and LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or LocalPlayer.Character:FindFirstChild("Torso")
            if root then
                local rPos = root.Position
                for _, obj in ipairs(EngineAddons.AfkNpcList) do
                    if obj and obj.Model and obj.Model.Parent then
                        local pr = obj.Model:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if pr and pr.Enabled and pr.KeyboardKeyCode == Enum.KeyCode.E then
                            local pp = pr.Parent and pr.Parent:IsA("BasePart") and pr.Parent.Position or (obj.Root and obj.Root.Position)
                            if pp and (pp - rPos).Magnitude <= math.max(pr.MaxActivationDistance, 14) then
                                pcall(fireproximityprompt, pr)
                            end
                        end
                    end
                end
            end
        end
    end

    local function TryRegisterNpc(hum)
        if not (hum and hum.Parent and hum:IsA("Humanoid")) then return end
        local mdl = hum.Parent
        if not mdl:IsA("Model") or mdl == LocalPlayer.Character then return end
        if Players:GetPlayerFromCharacter(mdl) ~= nil then return end
        if hum.Health <= 0 then return end
        for _, rec in ipairs(EngineAddons.AfkNpcList) do
            if rec.Humanoid == hum then return end
        end
        local root = mdl:FindFirstChild("HumanoidRootPart")
            or mdl:FindFirstChild("Torso")
            or mdl:FindFirstChild("UpperTorso")
            or mdl.PrimaryPart
            or mdl:FindFirstChildWhichIsA("BasePart")
        if root and root:IsA("BasePart") then
            table.insert(EngineAddons.AfkNpcList, {
                Model = mdl,
                Humanoid = hum,
                Root = root,
                Head = mdl:FindFirstChild("Head")
            })
        end
    end

    local function RefreshNpcCacheAsync(gen)
        table.clear(EngineAddons.AfkNpcList)
        local all = Workspace:GetDescendants()
        for i = 1, #all do
            if not ScriptActive or EngineAddons.AfkScanGen ~= gen then return end
            local d = all[i]
            if d:IsA("Humanoid") then TryRegisterNpc(d) end
            if (i % 350) == 0 then task.wait() end
        end
        if EngineAddons.AfkScanGen == gen and EngineAddons.AfkStatusLabel then
            if Config.AFK.Enabled then
                EngineAddons.AfkFarmStatus = string.format("NPC Aimbot: Aktif (%d NPC | Tuş: %s)", #EngineAddons.AfkNpcList, tostring(Config.AFK.KeyName))
            else
                EngineAddons.AfkFarmStatus = "NPC Aimbot: Kapalı"
            end
            UpdateAfkLabels()
        end
    end

    local AfkRayParams = RaycastParams.new()
    AfkRayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function HasPartLineOfSight(originPos, targetPart, targetModel, baseExcludes)
        if not (originPos and targetPart and targetPart.Parent) then return false end
        local excludes = {}
        for i = 1, #baseExcludes do excludes[i] = baseExcludes[i] end

        for _ = 1, 5 do
            local diff = targetPart.Position - originPos
            if diff.Magnitude < 0.25 then return true end
            AfkRayParams.FilterDescendantsInstances = excludes
            local res = Workspace:Raycast(originPos, diff, AfkRayParams)
            if not res or not res.Instance then return true end
            if res.Instance:IsDescendantOf(targetModel) then return true end
            if (not res.Instance.CanCollide) or res.Instance.Transparency >= 0.8 then
                table.insert(excludes, res.Instance)
            else
                return false
            end
        end
        return false
    end

    local function IsNpcAlive(hum, mdl)
        if not (mdl and mdl.Parent and hum and hum.Parent) then return false end
        if hum.Health <= 0 then return false end
        local okSt, st = pcall(function() return hum:GetState() end)
        if okSt and st == Enum.HumanoidStateType.Dead then return false end
        return true
    end

    local function ResolveNpcPart(rec)
        if not rec or not rec.Model or not rec.Model.Parent then return nil end
        if not rec.Root or not rec.Root.Parent then
            rec.Root = rec.Model:FindFirstChild("HumanoidRootPart")
                or rec.Model:FindFirstChild("Torso")
                or rec.Model:FindFirstChild("UpperTorso")
                or rec.Model.PrimaryPart
                or rec.Model:FindFirstChildWhichIsA("BasePart")
        end
        if not rec.Head or not rec.Head.Parent then
            rec.Head = rec.Model:FindFirstChild("Head")
        end
        local aimPart = Config.AFK.AimPart
        if aimPart == "Head" then return rec.Head or rec.Root
        elseif aimPart == "HumanoidRootPart" then return rec.Root or rec.Head
        else return rec.Model:FindFirstChild("UpperTorso") or rec.Model:FindFirstChild("Torso") or rec.Root or rec.Head end
    end

    local function CheckNpcWall(targetPart, targetModel, cam)
        if not Config.AFK.WallCheck then return true end
        local myChar = LocalPlayer.Character
        if not myChar or not cam then return false end
        return HasPartLineOfSight(cam.CFrame.Position, targetPart, targetModel, {myChar, cam})
    end

    local function GetNpcTargetPart(cam, aimOrigin)
        if not cam then return nil, nil, nil end
        local camPos = cam.CFrame.Position
        local maxDist = Config.AFK.MaxDistance or 600

        local curPart = EngineAddons.AfkTargetPart
        local curHum = EngineAddons.AfkTargetHum
        local curMdl = EngineAddons.AfkTargetModel
        if curPart and curPart.Parent and IsNpcAlive(curHum, curMdl) and (curPart.Position - camPos).Magnitude <= maxDist then
            if CheckNpcWall(curPart, curMdl, cam) then return curPart, curHum, curMdl end
        end

        EngineAddons.AfkTargetPart = nil
        EngineAddons.AfkTargetHum = nil
        EngineAddons.AfkTargetModel = nil

        if #EngineAddons.AfkNpcList == 0 and (os.clock() - LastNpcScanAt) >= 2.0 then
            LastNpcScanAt = os.clock()
            local gen = EngineAddons.AfkScanGen
            task.spawn(function() RefreshNpcCacheAsync(gen) end)
        end

        local bestPart, bestHum, bestMdl = nil, nil, nil
        local shortestDist = Config.AFK.FOV or 180

        for idx = #EngineAddons.AfkNpcList, 1, -1 do
            local rec = EngineAddons.AfkNpcList[idx]
            if not IsNpcAlive(rec.Humanoid, rec.Model) then
                table.remove(EngineAddons.AfkNpcList, idx)
            else
                local part = ResolveNpcPart(rec)
                if part and part:IsA("BasePart") and (part.Position - camPos).Magnitude <= maxDist then
                    if CheckNpcWall(part, rec.Model, cam) then
                        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen and sp.Z > 0 then
                            local dist = (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude
                            if dist <= shortestDist then
                                shortestDist = dist
                                bestPart = part
                                bestHum = rec.Humanoid
                                bestMdl = rec.Model
                            end
                        end
                    end
                end
            end
        end

        EngineAddons.AfkTargetPart = bestPart
        EngineAddons.AfkTargetHum = bestHum
        EngineAddons.AfkTargetModel = bestMdl
        return bestPart, bestHum, bestMdl
    end

    local function IsCrosshairOnNpc(cam)
        if not cam then return false end
        local list = LocalPlayer.Character and {LocalPlayer.Character, cam} or {cam}
        AfkRayParams.FilterDescendantsInstances = list
        local res = Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * (Config.AFK.MaxDistance or 600), AfkRayParams)
        if res and res.Instance then
            local mdl = res.Instance:FindFirstAncestorOfClass("Model")
            if mdl and mdl ~= LocalPlayer.Character and Players:GetPlayerFromCharacter(mdl) == nil then
                local hum = mdl:FindFirstChildOfClass("Humanoid")
                if IsNpcAlive(hum, mdl) then return true end
            end
        end
        return false
    end

    local function SyncNpcFovCircle(aimOrigin)
        if Config.AFK.Enabled and Config.AFK.DrawFOV then
            local drawingOk = false
            if NpcFovDrawing then
                drawingOk = pcall(function()
                    NpcFovDrawing.Visible = true
                    NpcFovDrawing.Radius = Config.AFK.FOV
                    NpcFovDrawing.Position = aimOrigin
                    NpcFovDrawing.Color = Color3.fromRGB(0, 225, 255)
                end)
                if not drawingOk then NpcFovDrawing = nil end
            end
            if drawingOk then
                BackupNpcFOV.Visible = false
            else
                BackupNpcFOV.Visible = true
                BackupNpcFOV.Size = UDim2.new(0, Config.AFK.FOV * 2, 0, Config.AFK.FOV * 2)
                BackupNpcFOV.Position = UDim2.new(0, aimOrigin.X, 0, aimOrigin.Y)
            end
        else
            if NpcFovDrawing then pcall(function() NpcFovDrawing.Visible = false end) end
            BackupNpcFOV.Visible = false
        end
    end

    function EngineAddons.ProcessAfkAim(cam, dt, isPostCamera)
        if not cam then return end
        local aimOrigin = GetAimOrigin(cam)
        if not isPostCamera then SyncNpcFovCircle(aimOrigin) end

        local npcAimActive = IsNpcAimActive() and not IsAimActive()
        if isPostCamera then
            if npcAimActive and Config.AFK.Mode == "Camera" and Config.AFK.Smoothness <= 0.05 then
                local tgt = GetNpcTargetPart(cam, aimOrigin)
                if tgt and tgt.Parent then
                    local camPos = cam.CFrame.Position
                    if (tgt.Position - camPos).Magnitude >= 0.05 then
                        cam.CFrame = CFrame.lookAt(camPos, tgt.Position)
                        cam.Focus = CFrame.new(tgt.Position)
                    end
                end
            end
            return
        end

        if npcAimActive then
            local targetPart = GetNpcTargetPart(cam, aimOrigin)
            if targetPart and targetPart.Parent then
                local targetPos = targetPart.Position
                local camPos = cam.CFrame.Position
                if (targetPos - camPos).Magnitude >= 0.05 then
                    local smooth = math.clamp(Config.AFK.Smoothness or 0, 0, 10)
                    if Config.AFK.Mode == "Mouse" and type(mousemoverel) == "function" then
                        local sp, onScreen = cam:WorldToViewportPoint(targetPos)
                        if onScreen and sp.Z > 0 then
                            local dx = sp.X - aimOrigin.X
                            local dy = sp.Y - aimOrigin.Y
                            local factor = (smooth <= 0.05) and 1 or math.clamp(1 - math.exp(-(dt or 0.016) / ((smooth * 18) / 1000)), 0.04, 1)
                            pcall(mousemoverel, dx * factor, dy * factor)
                        end
                    else
                        local targetCF = CFrame.lookAt(camPos, targetPos)
                        if smooth <= 0.05 then
                            cam.CFrame = targetCF
                            cam.Focus = CFrame.new(targetPos)
                        else
                            local tau = (smooth * 18) / 1000
                            local alpha = math.clamp(1 - math.exp(-(dt or 0.016) / tau), 0.03, 1)
                            cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
                            cam.Focus = CFrame.new(targetPos)
                        end
                    end
                end
            end
        else
            EngineAddons.AfkTargetPart = nil
            EngineAddons.AfkTargetHum = nil
            EngineAddons.AfkTargetModel = nil
        end

        local wantFire = false
        if IsNpcTriggerActive() then
            if npcAimActive and EngineAddons.AfkTargetPart and IsNpcAlive(EngineAddons.AfkTargetHum, EngineAddons.AfkTargetModel) then
                if Config.AFK.Mode == "Mouse" then
                    local sp, onScreen = cam:WorldToViewportPoint(EngineAddons.AfkTargetPart.Position)
                    if onScreen and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude <= 18 then wantFire = true
                    elseif IsCrosshairOnNpc(cam) then wantFire = true end
                else
                    local camPos = cam.CFrame.Position
                    local dir = EngineAddons.AfkTargetPart.Position - camPos
                    if dir.Magnitude > 0.05 and cam.CFrame.LookVector:Dot(dir.Unit) >= 0.992 then wantFire = true
                    elseif IsCrosshairOnNpc(cam) then wantFire = true end
                end
            elseif IsCrosshairOnNpc(cam) then
                wantFire = true
            end
        end

        if wantFire ~= EngineAddons.AfkTriggerFiring then
            EngineAddons.AfkTriggerFiring = wantFire
            SyncFireLoop()
            if Config.AFK.TriggerEnabled then
                EngineAddons.AfkFireStatus = wantFire and "Oto Sıkma: ATEŞ EDİYOR" or ("Oto Sıkma: Aktif (" .. tostring(Config.AFK.TriggerKeyName) .. ")")
                UpdateAfkLabels()
            end
        end
    end

    function EngineAddons.SyncAfkScanner()
        local needScanner = Config.AFK.Enabled or Config.AFK.TriggerEnabled
        EngineAddons.AfkScanGen = EngineAddons.AfkScanGen + 1
        local myGen = EngineAddons.AfkScanGen

        if not needScanner then
            if EngineAddons.AfkNpcConn then
                pcall(function() EngineAddons.AfkNpcConn:Disconnect() end)
                EngineAddons.AfkNpcConn = nil
            end
            EngineAddons.AfkTargetPart = nil
            EngineAddons.AfkTargetHum = nil
            EngineAddons.AfkTargetModel = nil
            EngineAddons.AfkTriggerFiring = false
            SyncFireLoop()
            EngineAddons.AfkFarmStatus = "NPC Aimbot: Kapalı"
            UpdateAfkLabels()
            return
        end

        if not EngineAddons.AfkNpcConn then
            EngineAddons.AfkNpcConn = Workspace.DescendantAdded:Connect(function(d)
                if ScriptActive and (Config.AFK.Enabled or Config.AFK.TriggerEnabled) and d:IsA("Humanoid") then
                    task.delay(0.04, function() TryRegisterNpc(d) end)
                end
            end)
        end

        EngineAddons.AfkFarmStatus = Config.AFK.Enabled and "NPC Aimbot: NPC'ler taranıyor..." or "NPC Aimbot: Kapalı"
        UpdateAfkLabels()
        LastNpcScanAt = os.clock()
        task.spawn(function() RefreshNpcCacheAsync(myGen) end)
    end

    function EngineAddons.SetAfkTrigger(enable)
        EngineAddons.SyncAfkScanner()
        if not enable then
            EngineAddons.AfkTriggerFiring = false
            SyncFireLoop()
            EngineAddons.AfkFireStatus = "Oto Sıkma: Kapalı"
        else
            local modeText = (Config.AFK.TriggerMode == "Tuşsuz (Otomatik)") and "Tuşsuz Otomatik" or tostring(Config.AFK.TriggerKeyName)
            EngineAddons.AfkFireStatus = "Oto Sıkma: Aktif (" .. modeText .. ")"
        end
        UpdateAfkLabels()
    end

    function EngineAddons.SetAfkAutoRightClick(enable)
        EngineAddons.AfkRmbGen = EngineAddons.AfkRmbGen + 1
        local myGen = EngineAddons.AfkRmbGen
        if not enable then SetMouse2(false); return end

        SetMouse2(true)
        task.spawn(function()
            local wasMenuOpen = (MainFrame and MainFrame.Visible) or false
            local ch0 = LocalPlayer.Character
            local lastTool = ch0 and ch0:FindFirstChildOfClass("Tool") or nil

            while ScriptActive and Config.AFK.AutoRightClickEnabled and EngineAddons.AfkRmbGen == myGen do
                EngineAddons.AfkForceMouse2 = true
                local menuOpen = (MainFrame and MainFrame.Visible) or false
                local char = LocalPlayer.Character
                local curTool = char and char:FindFirstChildOfClass("Tool") or nil

                local needRefresh = false
                if wasMenuOpen and not menuOpen then needRefresh = true
                elseif curTool and curTool ~= lastTool then needRefresh = true end

                wasMenuOpen = menuOpen
                lastTool = curTool

                if needRefresh then
                    SetMouse2(false)
                    task.wait(0.03)
                    if not (ScriptActive and Config.AFK.AutoRightClickEnabled and EngineAddons.AfkRmbGen == myGen) then break end
                    SetMouse2(true)
                elseif (not menuOpen) and type(mouse2press) == "function" then
                    pcall(mouse2press)
                end
                task.wait(0.12)
            end
            if EngineAddons.AfkRmbGen == myGen then SetMouse2(false) end
        end)
    end

    function EngineAddons.SetAfkAutoE(enable)
        EngineAddons.AfkEGen = EngineAddons.AfkEGen + 1
        local myGen = EngineAddons.AfkEGen
        if not enable then
            EngineAddons.AfkEStatus = "E Durumu: Kapalı"
            UpdateAfkLabels()
            return
        end

        task.spawn(function()
            local pressCount = 0
            while ScriptActive and Config.AFK.AutoEEnabled and EngineAddons.AfkEGen == myGen do
                pressCount = pressCount + 1
                EngineAddons.AfkEStatus = string.format("Oto E Spam Aktif | Basım: %d", pressCount)
                UpdateAfkLabels()
                TapKeyE()
                task.wait(0.04)
            end
        end)
    end

    function EngineAddons.StopAfkAll()
        Config.AFK.Enabled = false
        Config.AFK.TriggerEnabled = false
        Config.AFK.AutoRightClickEnabled = false
        Config.AFK.AutoEEnabled = false
        EngineAddons.SetAfkTrigger(false)
        EngineAddons.SyncAfkScanner()
        EngineAddons.SetAfkAutoRightClick(false)
        EngineAddons.SetAfkAutoE(false)
        RemoveDrawing(NpcFovDrawing)
        NpcFovDrawing = nil
        if BackupNpcFOV then pcall(function() BackupNpcFOV.Visible = false end) end
    end

    AddPageBanner(AfkPage, "▶", "NPC AİMBOT & AFK", "Tüm NPC'lere FOV, smooth ve tuşlu kilitlenme, oto sıkma ve oto E")

    local stLbl = Instance.new("TextLabel")
    stLbl.LayoutOrder = NextOrder(AfkPage)
    stLbl.Size = UDim2.new(1, 0, 0, 18)
    stLbl.BackgroundTransparency = 1
    stLbl.Font = Enum.Font.GothamSemibold
    stLbl.TextSize = 11
    stLbl.TextColor3 = Colors.Accent
    stLbl.TextXAlignment = Enum.TextXAlignment.Left
    stLbl.Text = "NPC Aimbot: Kapalı"
    stLbl.Parent = AfkPage
    EngineAddons.AfkStatusLabel = stLbl

    local fLbl = Instance.new("TextLabel")
    fLbl.LayoutOrder = NextOrder(AfkPage)
    fLbl.Size = UDim2.new(1, 0, 0, 18)
    fLbl.BackgroundTransparency = 1
    fLbl.Font = Enum.Font.GothamSemibold
    fLbl.TextSize = 11
    fLbl.TextColor3 = Colors.TextSecondary
    fLbl.TextXAlignment = Enum.TextXAlignment.Left
    fLbl.Text = "Oto Sıkma: Kapalı"
    fLbl.Parent = AfkPage
    EngineAddons.AfkFireStatusLabel = fLbl

    local eLbl = Instance.new("TextLabel")
    eLbl.LayoutOrder = NextOrder(AfkPage)
    eLbl.Size = UDim2.new(1, 0, 0, 18)
    eLbl.BackgroundTransparency = 1
    eLbl.Font = Enum.Font.GothamSemibold
    eLbl.TextSize = 11
    eLbl.TextColor3 = Colors.TextSecondary
    eLbl.TextXAlignment = Enum.TextXAlignment.Left
    eLbl.Text = "E Durumu: Kapalı"
    eLbl.Parent = AfkPage
    EngineAddons.AfkEStatusLabel = eLbl

    RegisterTheme(function() stLbl.TextColor3 = Colors.Accent end)

    AddSection(AfkPage, "NPC Aimbot")
    AddToggle(AfkPage, "NPC Aimbot", function() return Config.AFK.Enabled end, function(v)
        Config.AFK.Enabled = v
        EngineAddons.SyncAfkScanner()
    end)
    AddKeybind(AfkPage, "NPC Aimbot Tuşu (Mouse / Klavye)", function() return Config.AFK.KeyName end, function(kt, val, kn)
        Config.AFK.KeyType = kt
        if kt == "Mouse" then Config.AFK.MouseBtn = val else Config.AFK.KeyCodeName = val end
        Config.AFK.KeyName = kn
        if Config.AFK.Enabled then
            EngineAddons.AfkFarmStatus = string.format("NPC Aimbot: Aktif (%d NPC | Tuş: %s)", #EngineAddons.AfkNpcList, tostring(kn))
            UpdateAfkLabels()
        end
    end, true)
    AddCycleButton(AfkPage, "Kilit Modu", {"Camera", "Mouse"}, function() return Config.AFK.Mode end, function(v) Config.AFK.Mode = v end)
    AddCycleButton(AfkPage, "Hedef Bölgesi", {"Head", "HumanoidRootPart", "Torso"}, function() return Config.AFK.AimPart end, function(v)
        Config.AFK.AimPart = v
        EngineAddons.AfkTargetPart = nil
    end)
    AddSlider(AfkPage, "NPC Aimbot Smooth (0 = Anında Rage)", 0, 10, 0.5, function() return Config.AFK.Smoothness end, function(v) Config.AFK.Smoothness = v end,
        function(v)
            if v <= 0.05 then return "0 (RAGE)" end
            return string.format("%.1f (%dms)", v, math.floor(v * 18))
        end)
    AddSlider(AfkPage, "NPC Aimbot FOV", 20, 1000, 5, function() return Config.AFK.FOV end, function(v) Config.AFK.FOV = v end)
    AddToggle(AfkPage, "FOV Çemberini Göster", function() return Config.AFK.DrawFOV end, function(v) Config.AFK.DrawFOV = v end)
    AddToggle(AfkPage, "Duvar Kontrolü (Wall Check)", function() return Config.AFK.WallCheck end, function(v) Config.AFK.WallCheck = v end)
    AddSlider(AfkPage, "NPC Menzili (Max Mesafe)", 50, 1500, 25, function() return Config.AFK.MaxDistance end, function(v) Config.AFK.MaxDistance = v end,
        function(v) return tostring(math.floor(v)) .. " st" end)

    AddSection(AfkPage, "Oto Sıkma (NPC Trigger)")
    AddToggle(AfkPage, "Oto Sıkma Aktif (Kilitlenince Sıkar)", function() return Config.AFK.TriggerEnabled end, function(v)
        Config.AFK.TriggerEnabled = v
        EngineAddons.SetAfkTrigger(v)
    end)
    AddCycleButton(AfkPage, "Trigger Modu", {"Tuşa Basınca", "Tuşsuz (Otomatik)"}, function() return Config.AFK.TriggerMode end, function(v)
        Config.AFK.TriggerMode = v
        if Config.AFK.TriggerEnabled then EngineAddons.SetAfkTrigger(true) end
    end)
    AddKeybind(AfkPage, "Oto Sıkma Tuşu (Mouse / Klavye)", function() return Config.AFK.TriggerKeyName end, function(kt, val, kn)
        Config.AFK.TriggerKeyType = kt
        if kt == "Mouse" then Config.AFK.TriggerMouseBtn = val else Config.AFK.TriggerKeyCodeName = val end
        Config.AFK.TriggerKeyName = kn
        if Config.AFK.TriggerEnabled then EngineAddons.SetAfkTrigger(true) end
    end, true)
    AddCycleButton(AfkPage, "Sıkma Şekli", {"Seri Tık (Her Silah)", "Basılı Tut (Otomatik)"}, function() return Config.AFK.FireStyle end, function(v) Config.AFK.FireStyle = v end)

    AddSection(AfkPage, "Otomatik Sağ Tık & E Spam")
    AddToggle(AfkPage, "Otomatik Sağ Tık (Basılı Tut)", function() return Config.AFK.AutoRightClickEnabled end, function(v)
        Config.AFK.AutoRightClickEnabled = v
        EngineAddons.SetAfkAutoRightClick(v)
    end)
    AddToggle(AfkPage, "Oto E Spam Aktif (Direkt Basar)", function() return Config.AFK.AutoEEnabled end, function(v)
        Config.AFK.AutoEEnabled = v
        EngineAddons.SetAfkAutoE(v)
    end)
    end)
    if not okAfk then
        warn("[ICLAL CODE AFK] Kurulum hatası:", errAfk)
    end
end

-- -----------------------------------------------------------------------------
-- 11. SETTINGS
-- -----------------------------------------------------------------------------
local ConfigFileName = "ICLALCode_NoirConfig.json"
local MemorySavedConfig = nil

local SettingsStatus = Instance.new("TextLabel")
SettingsStatus.LayoutOrder = NextOrder(SettingsPage)
SettingsStatus.Size = UDim2.new(1, 0, 0, 22)
SettingsStatus.BackgroundTransparency = 1
SettingsStatus.Font = Enum.Font.GothamSemibold
SettingsStatus.TextSize = 12
SettingsStatus.TextColor3 = Colors.TextSecondary
SettingsStatus.TextXAlignment = Enum.TextXAlignment.Left
SettingsStatus.Text = "Durum: Hazır (" .. ExecutorName .. ")"
SettingsStatus.Parent = SettingsPage

local function SerializeConfig()
    local saveTbl = DeepCopy(Config)
    saveTbl.Teleport.SelectedPlayer = nil
    saveTbl.Teleport.RoofFollow = false
    return saveTbl
end

local function ApplyLoadedConfig(loaded)
    if type(loaded) ~= "table" then return end
    for section, tbl in pairs(loaded) do
        if type(tbl) == "table" and type(Config[section]) == "table" then
            for k, v in pairs(tbl) do
                if Config[section][k] ~= nil then Config[section][k] = v end
            end
        end
    end
    ApplyMenuTheme()
    ApplyStreamProof(Config.Extras.StreamProof)
    ToggleFpsBoost(Config.Extras.FpsBoost)
    if Config.Extras.NoRecoil or Config.Extras.NoSpread or Config.Extras.NoStamina then
        EngineAddons.ScheduleGcScan(true)
    else
        RestoreWeaponMods()
        EngineAddons.RestoreStaminaMods()
    end
    EngineAddons.ApplyWorld()
    if EngineAddons.SetFireShake then EngineAddons.SetFireShake(Config.Extras.NoFireShake) end
    if EngineAddons.SetWatermarkVisible then EngineAddons.SetWatermarkVisible(Config.Extras.Watermark) end
    if EngineAddons.SyncAfkScanner then EngineAddons.SyncAfkScanner() end
    if EngineAddons.SetAfkTrigger then EngineAddons.SetAfkTrigger(Config.AFK.TriggerEnabled) end
    if EngineAddons.SetAfkAutoRightClick then EngineAddons.SetAfkAutoRightClick(Config.AFK.AutoRightClickEnabled) end
    if EngineAddons.SetAfkAutoE then EngineAddons.SetAfkAutoE(Config.AFK.AutoEEnabled) end
    RefreshAllControls()
end

AddSection(SettingsPage, "Configuration")
AddActionButton(SettingsPage, "Save Config (Kaydet)", false, function()
    local data = SerializeConfig()
    MemorySavedConfig = data
    if type(writefile) == "function" then
        local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
        if ok and json and pcall(writefile, ConfigFileName, json) then
            SettingsStatus.Text = "Durum: Config dosyaya kaydedildi"
            return
        end
    end
    SettingsStatus.Text = "Durum: Config oturum belleğine kaydedildi"
end)

AddActionButton(SettingsPage, "Load Config (Yükle)", false, function()
    if type(isfile) == "function" and type(readfile) == "function" then
        local okEx, exists = pcall(isfile, ConfigFileName)
        if okEx and exists then
            local rok, content = pcall(readfile, ConfigFileName)
            if rok and content then
                local dok, decoded = pcall(function() return HttpService:JSONDecode(content) end)
                if dok and decoded then
                    ApplyLoadedConfig(decoded)
                    SettingsStatus.Text = "Durum: Config dosyadan yüklendi"
                    return
                end
            end
        end
    end
    if MemorySavedConfig then
        ApplyLoadedConfig(MemorySavedConfig)
        SettingsStatus.Text = "Durum: Config bellekten yüklendi"
    else
        SettingsStatus.Text = "Durum: Kayıtlı config bulunamadı"
    end
end)

AddActionButton(SettingsPage, "Reset / Delete Config (Sıfırla & Sil)", false, function()
    MemorySavedConfig = nil
    if type(isfile) == "function" and type(delfile) == "function" then
        pcall(function() if isfile(ConfigFileName) then delfile(ConfigFileName) end end)
    end
    Config = DeepCopy(DefaultConfig)
    SetFollowState(false)
    RestoreSelfChams()
    RestoreCollisions()
    RestoreWallPass()
    ToggleFpsBoost(false)
    RestoreWeaponMods()
    if EngineAddons.SetFireShake then EngineAddons.SetFireShake(false) end
    if EngineAddons.StopAfkAll then EngineAddons.StopAfkAll() end
    EngineAddons.RestoreStaminaMods()
    EngineAddons.RestoreWorld()
    ApplyStreamProof(false)
    ApplyMenuTheme()
    if EngineAddons.SetWatermarkVisible then EngineAddons.SetWatermarkVisible(Config.Extras.Watermark) end
    RefreshAllControls()
    SettingsStatus.Text = "Durum: Ayarlar sıfırlandı"
end)

do
    AddSection(SettingsPage, "Config Paylaşım (Import / Export)")
    local codeFrame = Instance.new("Frame")
    codeFrame.LayoutOrder = NextOrder(SettingsPage)
    codeFrame.Size = UDim2.new(1, 0, 0, 56)
    codeFrame.BackgroundColor3 = Colors.SidebarBg
    codeFrame.BorderSizePixel = 0
    codeFrame.Parent = SettingsPage

    local cfc = Instance.new("UICorner")
    cfc.CornerRadius = UDim.new(0, 5)
    cfc.Parent = codeFrame

    local cfs = Instance.new("UIStroke")
    cfs.Color = Colors.Border
    cfs.Thickness = 1
    cfs.Parent = codeFrame

    local codeBox = Instance.new("TextBox")
    codeBox.Size = UDim2.new(1, -12, 1, -8)
    codeBox.Position = UDim2.new(0, 6, 0, 4)
    codeBox.BackgroundTransparency = 1
    codeBox.ClearTextOnFocus = false
    codeBox.MultiLine = false
    codeBox.TextWrapped = true
    codeBox.TextTruncate = Enum.TextTruncate.AtEnd
    codeBox.Font = Enum.Font.Code
    codeBox.TextSize = 11
    codeBox.TextColor3 = Colors.TextPrimary
    codeBox.PlaceholderColor3 = Colors.TextSecondary
    codeBox.PlaceholderText = "Paylaşılan config kodunu (JSON veya ICLAL1:...) buraya yapıştır..."
    codeBox.Text = ""
    codeBox.Parent = codeFrame

    AddActionButton(SettingsPage, "Export Config (Kodu Oluştur & Kopyala)", false, function()
        local ok, json = pcall(function() return HttpService:JSONEncode(SerializeConfig()) end)
        if not ok or not json then
            SettingsStatus.Text = "Durum: Config dışa aktarılamadı"
            return
        end
        local outCode = json
        if crypt and type(crypt.base64encode) == "function" then
            local bOk, enc = pcall(crypt.base64encode, json)
            if bOk and type(enc) == "string" and #enc > 0 then
                outCode = "ICLAL1:" .. enc
            end
        end
        codeBox.Text = outCode
        local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
        if type(clip) == "function" then
            pcall(clip, outCode)
            SettingsStatus.Text = "Durum: Config kodu oluşturuldu ve panoya kopyalandı"
        else
            SettingsStatus.Text = "Durum: Config kodu kutuya yazıldı (kopyala)"
        end
    end)

    AddActionButton(SettingsPage, "Import Config (Kodu Yükle)", false, function()
        local raw = tostring(codeBox.Text or ""):match("^%s*(.-)%s*$")
        if #raw < 2 then
            SettingsStatus.Text = "Durum: Önce kutuya config kodu yapıştır"
            return
        end
        local jsonStr = raw
        if raw:sub(1, 7) == "ICLAL1:" then
            local b64 = raw:sub(8)
            if crypt and type(crypt.base64decode) == "function" then
                local bOk, dec = pcall(crypt.base64decode, b64)
                if bOk and type(dec) == "string" then jsonStr = dec
                else SettingsStatus.Text = "Durum: Geçersiz ICLAL1 config kodu"; return end
            else
                SettingsStatus.Text = "Durum: Bu executor base64 kodunu açamadı, ham JSON kullan"
                return
            end
        end
        local dok, decoded = pcall(function() return HttpService:JSONDecode(jsonStr) end)
        if dok and type(decoded) == "table" then
            ApplyLoadedConfig(decoded)
            SettingsStatus.Text = "Durum: Paylaşılan config başarıyla yüklendi!"
        else
            SettingsStatus.Text = "Durum: Geçersiz config formatı"
        end
    end)

    RegisterTheme(function()
        codeFrame.BackgroundColor3 = Colors.SidebarBg
        cfs.Color = Colors.Border
        codeBox.TextColor3 = Colors.TextPrimary
    end)
end

AddSection(SettingsPage, "Menü Rengi & Tema")
AddColorSwatches(SettingsPage, "Menü Arka Planı", {
    {9, 9, 11}, {18, 18, 22}, {10, 14, 24}, {18, 10, 24}, {22, 10, 12}
}, function(r, g, b)
    Config.Theme.MainBg = {r, g, b}
    Config.Theme.SidebarBg = {math.min(r + 4, 255), math.min(g + 4, 255), math.min(b + 5, 255)}
    ApplyMenuTheme()
end)
AddColorSwatches(SettingsPage, "Vurgu / İkon Rengi", {
    {255, 255, 255}, {0, 225, 255}, {165, 95, 255}, {255, 75, 75}, {75, 255, 145}, {255, 210, 65}
}, function(r, g, b)
    Config.Theme.Accent = {r, g, b}
    ApplyMenuTheme()
end)
AddColorSwatches(SettingsPage, "Yazı Rengi", {
    {255, 255, 255}, {215, 220, 230}, {185, 240, 255}, {235, 215, 255}
}, function(r, g, b)
    Config.Theme.Text = {r, g, b}
    ApplyMenuTheme()
end)

AddSection(SettingsPage, "Uygulama & Güncelleme")
AddActionButton(SettingsPage, "Durum / Güncelleme Kontrolü", false, function()
    SettingsStatus.Text = "Sürüm: ICLAL CODE v3.5 | Executor: " .. ExecutorName .. " | Güncel"
end)

local function UnloadScript()
    if not ScriptActive then return end
    ScriptActive = false
    Config.Aimbot.Enabled = false
    Config.ESP.Enabled = false
    Config.ESP.Chams = false
    Config.ESP.SelfChams = false
    Config.ESP.VehicleESP = false
    Config.ESP.VehicleChams = false
    Config.Movement.FlyEnabled = false
    Config.Movement.SpeedEnabled = false
    Config.Movement.NoClip = false
    Config.AntiAim.Enabled = false
    Config.MagicBullet.Enabled = false
    Config.View.FovEnabled = false
    Config.View.AspectEnabled = false
    Config.View.Perspective = "Varsayılan"
    Config.Extras.FpsBoost = false
    Config.Extras.NoRecoil = false
    Config.Extras.NoSpread = false
    Config.Extras.NoFireShake = false
    Config.Extras.NoStamina = false
    SetFollowState(false)
    UnfreezeTarget()
    ToggleGodmode(false)
    ToggleFEGhostInvis(false)
    RestoreSelfChams()
    RestoreCollisions()
    RestoreWallPass()
    if EngineAddons.FpsAddedConn then pcall(function() EngineAddons.FpsAddedConn:Disconnect() end) EngineAddons.FpsAddedConn = nil end
    if EngineAddons.WorldSnowConn then pcall(function() EngineAddons.WorldSnowConn:Disconnect() end) EngineAddons.WorldSnowConn = nil end
    if EngineAddons.WorldCloudConn then pcall(function() EngineAddons.WorldCloudConn:Disconnect() end) EngineAddons.WorldCloudConn = nil end
    for _, fc in ipairs(EngineAddons.WorldFogConns) do pcall(function() fc:Disconnect() end) end
    table.clear(EngineAddons.WorldFogConns)
    ToggleFpsBoost(false)
    RestoreWeaponMods()
    if EngineAddons.SetFireShake then EngineAddons.SetFireShake(false) end
    if EngineAddons.StopAfkAll then EngineAddons.StopAfkAll() end
    EngineAddons.RestoreStaminaMods()
    EngineAddons.RestoreWorld()
    ApplyViewSettings(Workspace.CurrentCamera or Camera)
    CleanupFlyPhysics()

    if AutoRotateSaved ~= nil then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.AutoRotate = AutoRotateSaved end) end
        AutoRotateSaved = nil
    end

    if AimbotRenderBound then
        pcall(function() RunService:UnbindFromRenderStep("ICLALAimbotRender") end)
        AimbotRenderBound = false
    end

    for p, _ in pairs(EspVisuals) do DestroyPlayerEsp(p) end
    for mdl, _ in pairs(VehicleVisuals) do DestroyVehicleEsp(mdl) end
    for _, conn in ipairs(Connections) do pcall(function() conn:Disconnect() end) end
    table.clear(Connections)

    RemoveDrawing(FOVCircleDrawing)
    FOVCircleDrawing = nil
    if ScreenGui then pcall(function() ScreenGui:Destroy() end) end
end

AddActionButton(SettingsPage, "Uygulamayı Kaldır (Unload & Temizle)", true, UnloadScript)

warn("[ICLAL CODE] v3.5 başarıyla yüklendi! (" .. ExecutorName .. ") Aç/Kapat: INSERT")
