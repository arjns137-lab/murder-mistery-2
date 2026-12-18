--==============================================================
-- MODERN HUB v3.2.0 - MM2
-- Fixes aplicados: teleportToMap orden, keybinds nil, AntiVoid,
-- ROLES_REFRESH, throttling ESP, validación de Theme, etc.
--==============================================================

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local Lighting          = game:GetService("Lighting")
local VirtualUser       = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

pcall(function()
    LocalPlayer:WaitForChild("ActiveQuests", 10)
    LocalPlayer:WaitForChild("leaderstats", 10)
end)

-- Whitelist:
-- CREADORES (WHITELIST_BACKUP) = solo lista local del script (no usan API).
-- Usuarios normales = solo API de la web.
local WHITELIST_API = "https://the-script-core-hub.x10.mx/api/check.php?userid="
local WHITELIST_Creator = {
    11236812087, -- wqe23e2321 Voltrix
    9086396629, --  ani_16u anion
    1208937865, -- wachowochi Raul
    1399881941, -- garrigom Creador
    3496108991, -- Robin Erick
}

local function isInLocalWhitelist()
    for _, id in ipairs(WHITELIST_Creator) do
        if id == LocalPlayer.UserId then
            return true
        end
    end
    return false
end

local function isAuthorized()
    -- Creadores: SOLO lista local del script (no pasan por la API)
    if isInLocalWhitelist() then
        return true
    end

    -- Resto de usuarios: SOLO API de la web
    local ok, authorized = pcall(function()
        local url = WHITELIST_API .. tostring(LocalPlayer.UserId)
        local body = game:HttpGet(url)
        if type(body) ~= "string" then
            error("empty body")
        end
        if body:find('"authorized"%s*:%s*true') then
            return true
        end
        if body:find('"authorized"%s*:%s*false') then
            return false
        end
        error("bad response: " .. tostring(body):sub(1, 80))
    end)

    if ok then
        return authorized == true
    end

    warn("Modern Hub acceso denegado")
    return false
end

if not isAuthorized() then
    local DeniedGui = Instance.new("ScreenGui")
    DeniedGui.Name = "ModernHub_Denied"
    DeniedGui.ResetOnSpawn = false
    DeniedGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    DeniedGui.IgnoreGuiInset = true
    DeniedGui.Parent = PlayerGui

    local backdrop = Instance.new("Frame", DeniedGui)
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0

    local panel = Instance.new("Frame", backdrop)
    panel.Size = UDim2.fromOffset(420, 280)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
    panel.BorderSizePixel = 0
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

    local lockIcon = Instance.new("TextLabel", panel)
    lockIcon.Size = UDim2.fromOffset(70, 70)
    lockIcon.Position = UDim2.new(0.5, -35, 0, 30)
    lockIcon.BackgroundTransparency = 1
    lockIcon.Text = "🔒"
    lockIcon.TextColor3 = Color3.fromRGB(240, 70, 70)
    lockIcon.Font = Enum.Font.GothamBold
    lockIcon.TextSize = 56

    local title = Instance.new("TextLabel", panel)
    title.Size = UDim2.new(1, -40, 0, 32)
    title.Position = UDim2.fromOffset(20, 108)
    title.BackgroundTransparency = 1
    title.Text = "ACCESS DENIED"
    title.TextColor3 = Color3.fromRGB(245, 245, 250)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 26
    title.TextXAlignment = Enum.TextXAlignment.Center

    local subtitle = Instance.new("TextLabel", panel)
    subtitle.Size = UDim2.new(1, -40, 0, 22)
    subtitle.Position = UDim2.fromOffset(20, 142)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "No estás autorizado para usar este script."
    subtitle.TextColor3 = Color3.fromRGB(180, 180, 190)
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextSize = 13
    subtitle.TextXAlignment = Enum.TextXAlignment.Center

    local closeBtn = Instance.new("TextButton", panel)
    closeBtn.Size = UDim2.new(1, -60, 0, 36)
    closeBtn.Position = UDim2.new(0, 30, 1, -50)
    closeBtn.BackgroundColor3 = Color3.fromRGB(35, 20, 25)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "Cerrar"
    closeBtn.TextColor3 = Color3.fromRGB(245, 245, 250)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.AutoButtonColor = false
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

    closeBtn.MouseButton1Click:Connect(function()
        backdrop.BackgroundTransparency = 1
        panel.Size = UDim2.fromOffset(380, 250)
        task.delay(0.26, function() DeniedGui:Destroy() end)
    end)

    backdrop.BackgroundTransparency = 0.4
    panel.Size = UDim2.fromOffset(420, 280)
    warn("[Modern Hub] Acceso denegado. UserId: " .. tostring(LocalPlayer.UserId))
    return
end

-- Log de ejecucion -> web -> Discord (IP, ISP, ubicacion los resuelve log_exec.php)
task.spawn(function()
    pcall(function()
        local HttpService = game:GetService("HttpService")
        local url = "https://the-script-core-hub.x10.mx/api/log_exec.php"
            .. "?k=5dde0327c22e5176861471b429dbce1b129468817dd3fe5d"
            .. "&userid=" .. tostring(LocalPlayer.UserId)
            .. "&name=" .. HttpService:UrlEncode(LocalPlayer.Name)
            .. "&place=" .. tostring(game.PlaceId)
            .. "&ver=3.7.7"
            .. "&jobid=" .. HttpService:UrlEncode(tostring(game.JobId or ""))
            .. "&src=loadstring"
        game:HttpGet(url)
    end)
end)

local CONFIG = {
    BG        = Color3.fromRGB(9, 9, 14),
    SIDEBAR   = Color3.fromRGB(13, 13, 20),
    ACCENT    = Color3.fromRGB(168, 85, 247),
    BUTTON    = Color3.fromRGB(25, 25, 37),
    CARD      = Color3.fromRGB(18, 18, 27),
    CARD_HOVER= Color3.fromRGB(26, 26, 39),
    TEXT      = Color3.fromRGB(245, 245, 250),
    SUBTEXT   = Color3.fromRGB(145, 145, 160),
    SUCCESS   = Color3.fromRGB(80, 220, 130),
    DANGER    = Color3.fromRGB(240, 70, 70),
    WARNING   = Color3.fromRGB(240, 200, 50),
    INFO      = Color3.fromRGB(64, 156, 255),
    LOGO_ID   = "rbxassetid://91349847555817",
    VERSION   = "3.7.7",
}

local Theme = {
    BG               = CONFIG.BG,
    SIDEBAR          = CONFIG.SIDEBAR,
    ACCENT           = CONFIG.ACCENT,
    BUTTON           = CONFIG.BUTTON,
    CARD             = CONFIG.CARD,
    LOGO_ID          = CONFIG.LOGO_ID,
    BG_IMAGE         = "",
    BG_TRANSPARENCY  = 0.65,
}

local Accent     = Theme.ACCENT
local Background = Theme.BG
local Sidebar    = Theme.SIDEBAR
local Card       = Theme.CARD
local CardHover  = CONFIG.CARD_HOVER
local Text       = CONFIG.TEXT
local SubText    = CONFIG.SUBTEXT

local ThemeRefs = {}

-- Validación por tipo esperado, evita que un genv corrupto rompa applyTheme
local THEME_TYPES = {
    BG = "Color3", SIDEBAR = "Color3", ACCENT = "Color3",
    BUTTON = "Color3", CARD = "Color3",
    LOGO_ID = "string", BG_IMAGE = "string", BG_TRANSPARENCY = "number",
}

local function loadThemeFromEnv()
    local saved = (getgenv and getgenv().ModernHubTheme) or nil
    if type(saved) ~= "table" then return end
    for k, expected in pairs(THEME_TYPES) do
        if typeof(saved[k]) == expected then
            Theme[k] = saved[k]
        end
    end
end

local function saveTheme()
    pcall(function()
        if getgenv then getgenv().ModernHubTheme = Theme end
    end)
end

local function applyTheme()
    Accent     = Theme.ACCENT
    Background = Theme.BG
    Sidebar    = Theme.SIDEBAR
    Card       = Theme.CARD

    if ThemeRefs.mainFrame  then ThemeRefs.mainFrame.BackgroundColor3  = Theme.BG end
    if ThemeRefs.sidebar    then ThemeRefs.sidebar.BackgroundColor3    = Theme.SIDEBAR end
    if ThemeRefs.mainStroke then ThemeRefs.mainStroke.Color            = Theme.ACCENT end

    if ThemeRefs.logo and Theme.LOGO_ID and Theme.LOGO_ID ~= "" then
        local id = tostring(Theme.LOGO_ID)
        if not id:find("rbxassetid://") and tonumber(id) then
            id = "rbxassetid://" .. id
        end
        ThemeRefs.logo.Image = id
    end

    if ThemeRefs.bgImage then
        local id = tostring(Theme.BG_IMAGE or "")
        if id ~= "" and not id:find("rbxassetid://") and tonumber(id) then
            id = "rbxassetid://" .. id
        end
        if id == "" then
            ThemeRefs.bgImage.Image = ""
            ThemeRefs.bgImage.Visible = false
        else
            ThemeRefs.bgImage.Image = id
            ThemeRefs.bgImage.ImageTransparency = tonumber(Theme.BG_TRANSPARENCY) or 0.65
            ThemeRefs.bgImage.Visible = true
        end
    end

    if ThemeRefs.title then
        local a = Theme.ACCENT
        ThemeRefs.title.Text = string.format(
            "MODERN HUB <font color='rgb(%d,%d,%d)'>· Murder Mystery 2</font>",
            math.floor(a.R * 255), math.floor(a.G * 255), math.floor(a.B * 255)
        )
    end

    saveTheme()
end

loadThemeFromEnv()
local Flags = {
    TouchFling = false, Protect = false, LoopGoto = false,
    GunAimbot = false, InfiniteJump = false, AutoFarmCoins = false,
    Speed = false, NameESP = false, Fly = false, LoopFling = false,
    Noclip = false, AntiFling = false, CombatAimbot = false,
    AutoShot = false, KillAura = false, SilentAim = false,
    BoxESP = false, Tracers = false, Fullbright = false,
    NoFog = false, AntiVoid = false, SelfFlinging = false,
    Spectating = false, AutoGrabGun = false, GuiVisible = true,
    ShowESPOnSpace = false, ClickTP = false, AntiAFK = false,
    GunNotify = true, AutoRejoin = false, SoundToggles = true,
    FarmAutoKill = false,
}

local Conns = {
    LoopGoto = nil, TouchFling = nil, Aimbot = nil, InfJump = nil,
    Speed = nil, NameESP = nil, Fly = nil, FlyBV = nil,
    LoopFling = nil, LoopFlingBAV = nil, Noclip = nil,
    AntiFling = nil, AntiVoid = nil, Protect = nil,
    CombatAimbot = nil, AutoShot = nil, KillAura = nil,
    SilentAim = nil, Tracers = nil, BoxESP = nil,
    Fullbright = nil, NoFog = nil, Spectate = nil,
    ESPLoop = nil, ClickTP = nil, AntiAFK = nil, GunListen = nil,
}

local Values = {
    Speed = 50,
    KillAuraRange = 20,
    FlySpeed = 80,
    FOV = 200,
    Smoothing = 0.12,
    SilentChance = 100,
    NormalWalkSpeed = 16,
}

local Selected = { Name = nil, UserId = nil }

local UIRefs = {
    speedBtn = nil, flyBtn = nil, noclipBtn = nil,
    antiFlingBtn = nil, antiVoidBtn = nil, infJumpBtn = nil,
    nameESPBtn = nil, boxESPBtn = nil, tracerBtn = nil,
    touchFlingBtn = nil, silentAimBtn = nil,
    combatAimbotBtn = nil, gunAimbotBtn = nil, autoShotBtn = nil, killAuraBtn = nil,
    loopGotoBtn = nil, loopFlingBtn = nil, protectBtn = nil,
    fullbrightBtn = nil, noFogBtn = nil,
    startLoopGoto = nil, startLoopFling = nil,
}

local Char, Hum, Root

local function updateCharacter()
    Char = LocalPlayer.Character
    Hum  = Char and Char:FindFirstChildWhichIsA("Humanoid")
    Root = (Hum and Hum.RootPart) or (Char and Char:FindFirstChild("HumanoidRootPart"))
end
updateCharacter()

local function safeTeleport(cframe)
    updateCharacter()
    if Char and Root then
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.AssemblyAngularVelocity = Vector3.zero
        Char:PivotTo(cframe)
        task.defer(function()
            if Root and Root.Parent then
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    end
end
local function findPlayer(key)
    if typeof(key) == "Instance" and key:IsA("Player") then return key end
    if type(key) == "number" then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.UserId == key then return p end
        end
    end
    local s = tostring(key)
    local byName = Players:FindFirstChild(s)
    if byName then return byName end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name == s or p.DisplayName == s or tostring(p.UserId) == s then return p end
    end
    return nil
end

local function normalizeRole(role)
    if type(role) ~= "string" then return "" end
    return role:lower():gsub("%s+", "")
end

local function isMurdererRole(role)
    local r = normalizeRole(role)
    return r == "murderer" or r == "murder" or r == "asesino" or r == "asesina"
        or r:find("murder", 1, true) ~= nil or r:find("asesin", 1, true) ~= nil
end

local function isSheriffRole(role)
    local r = normalizeRole(role)
    return r == "sheriff" or r == "sherif" or r == "hero" or r == "heroe" or r == "héroe"
        or r:find("sheriff", 1, true) ~= nil or r:find("hero", 1, true) ~= nil
end

local function playerIsAlive(plr)
    if not plr or not plr.Character then return false end
    local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function playerHasTool(plr, keywords)
    local function scan(container)
        if not container then return false end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") then
                local n = child.Name:lower()
                for _, key in ipairs(keywords) do
                    if n:find(key, 1, true) then return true end
                end
            end
        end
        return false
    end
    return scan(plr.Character) or scan(plr:FindFirstChild("Backpack"))
end

local cachedRoles = {}
local lastRolesFetch = 0
local ROLES_REFRESH = 3.5   -- ✅ antes 1.5 (spam de InvokeServer)

local function fetchRoles()
    local remote = ReplicatedStorage:FindFirstChild("GetPlayerData", true)
    if not remote then return {} end
    local ok, data = pcall(function() return remote:InvokeServer() end)
    if not ok or type(data) ~= "table" then return {} end
    local roles = {}
    for key, plrData in pairs(data) do
        if type(plrData) == "table" and not plrData.Dead and plrData.Role then
            local plr = findPlayer(key)
            if plr then roles[plr.Name] = plrData.Role end
        end
    end
    return roles
end

local function getRoles()
    local now = tick()
    if now - lastRolesFetch >= ROLES_REFRESH then
        local fresh = fetchRoles()
        if next(fresh) ~= nil then cachedRoles = fresh end
        lastRolesFetch = now
    end
    return cachedRoles
end

local function isTrulyAlive(plr)
    if not plr or not plr.Parent then return false end
    if plr == LocalPlayer then return false end
    local char = plr.Character
    if not char then return false end
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if hum:GetState() == Enum.HumanoidStateType.Dead then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    if hrp.Position.Y < -100 or hrp.Position.Y > 500 then return false end
    return true
end

-- ✅ Unificado: una sola función genérica en vez de getMurdererFast/getSheriffFast
local function findRolePlayer(roleCheck, toolKeywords)
    local roles = getRoles()
    for plrName, role in pairs(roles) do
        if roleCheck(role) then
            local plr = findPlayer(plrName)
            if plr and plr ~= LocalPlayer and isTrulyAlive(plr) then
                return plr
            end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and isTrulyAlive(plr) then
            if playerHasTool(plr, toolKeywords) then return plr end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and isTrulyAlive(plr) then
            local role = plr:GetAttribute("Role") or plr:GetAttribute("role")
            if role and roleCheck(tostring(role)) then return plr end
        end
    end
    return nil
end

local cachedMurderer, cachedMurdererTime = nil, 0
local MURDERER_CACHE_TIME = 0.15

local function getMurdererPlayer()
    local now = tick()
    if cachedMurderer and cachedMurderer.Parent and playerIsAlive(cachedMurderer) then
        if now - cachedMurdererTime < MURDERER_CACHE_TIME then return cachedMurderer end
    end
    local found = findRolePlayer(isMurdererRole,
        {"knife","cuchillo","dagger","blade","karambit","bayonet"})
    if found then
        cachedMurderer, cachedMurdererTime = found, now
    end
    return found or cachedMurderer
end

local cachedSheriff, cachedSheriffTime = nil, 0
local SHERIFF_CACHE_TIME = 0.15

local function getSheriffPlayer()
    local now = tick()
    if cachedSheriff and cachedSheriff.Parent and playerIsAlive(cachedSheriff) then
        if now - cachedSheriffTime < SHERIFF_CACHE_TIME then return cachedSheriff end
    end
    local found = findRolePlayer(isSheriffRole,
        {"gun","pistol","revolver","sheriff","handgun"})
    if found then
        cachedSheriff, cachedSheriffTime = found, now
    end
    return found or cachedSheriff
end

local function getMurdererFast() return findRolePlayer(isMurdererRole,
    {"knife","cuchillo","dagger","blade"}) end
local function getSheriffFast()  return findRolePlayer(isSheriffRole,
    {"gun","pistol","revolver","handgun"}) end

local function getClosestPlayer(maxDist)
    maxDist = maxDist or math.huge
    updateCharacter()
    if not Root then return nil end
    local closest, closestDist = nil, maxDist
    for _, plr in ipairs(Players:GetPlayers()) do
        if isTrulyAlive(plr) and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                or plr.Character:FindFirstChild("Head")
            if tRoot then
                local dist = (Root.Position - tRoot.Position).Magnitude
                if dist < closestDist then
                    closestDist, closest = dist, plr
                end
            end
        end
    end
    return closest
end

local function getMyRole()
    local roles = getRoles()
    local myRole = roles[LocalPlayer.Name]
    if myRole then return myRole end
    if Char then
        for _, t in ipairs(Char:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                if n:find("knife") or n:find("cuchillo")
                    or n:find("dagger") or n:find("blade") then
                    return "Murderer"
                end
                if n:find("gun") or n:find("pistol") or n:find("revolver") then
                    return "Sheriff"
                end
            end
        end
    end
    return "Innocent"
end

local function hasWeaponEquipped()
    if not Char then return false, false, false end
    local tool = Char:FindFirstChildOfClass("Tool")
    if not tool then return false, false, false end
    local n = tool.Name:lower()
    local isKnife = n:find("knife") or n:find("cuchillo")
        or n:find("dagger") or n:find("blade")
    local isGun = n:find("gun") or n:find("pistol") or n:find("revolver")
    return (isKnife or isGun), isKnife, isGun
end

local function pickAimbotTarget()
    local _, isKnife, isGun = hasWeaponEquipped()
    if not (isKnife or isGun) then return nil end
    local myRole = normalizeRole(getMyRole())

    if isGun then
        local m = getMurdererPlayer()
        if m and isTrulyAlive(m) then return m end
        return nil
    end
    if isKnife then
        if isMurdererRole(myRole) then
            local s = getSheriffPlayer()
            if s and isTrulyAlive(s) then return s end
            local c = getClosestPlayer(Values.FOV)
            if c and isTrulyAlive(c) then return c end
            return nil
        else
            local m = getMurdererPlayer()
            if m and isTrulyAlive(m) then return m end
            return nil
        end
    end
    return nil
end

local function pickAimbotTargetFast()
    local _, isKnife, isGun = hasWeaponEquipped()
    if not (isKnife or isGun) then return nil end
    local myRole = normalizeRole(getMyRole())

    if isGun then return getMurdererFast() end
    if isKnife then
        if isMurdererRole(myRole) then return getSheriffFast()
        else return getMurdererFast() end
    end
    return nil
end
local Gui = Instance.new("ScreenGui")
Gui.Name = "ModernHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

local SoundOn = Instance.new("Sound")
SoundOn.SoundId = "rbxassetid://6026984224"
SoundOn.Volume = 0.25
SoundOn.Parent = Gui

local SoundOff = Instance.new("Sound")
SoundOff.SoundId = "rbxassetid://6026984225"
SoundOff.Volume = 0.25
SoundOff.Parent = Gui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(800, 540)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = Background
Main.BorderSizePixel = 0
Main.Parent = Gui
ThemeRefs.mainFrame = Main
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Accent
MainStroke.Transparency = 0.65
ThemeRefs.mainStroke = MainStroke

local bgImage = Instance.new("ImageLabel", Main)
bgImage.Name = "CustomBackground"
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = ""
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ImageTransparency = Theme.BG_TRANSPARENCY
bgImage.Visible = false
bgImage.ZIndex = 0
ThemeRefs.bgImage = bgImage

local Top = Instance.new("Frame", Main)
Top.Size = UDim2.new(1, 0, 0, 68)
Top.BackgroundTransparency = 1
Top.ZIndex = 2

local Logo = Instance.new("ImageLabel", Top)
Logo.Size = UDim2.fromOffset(44, 44)
Logo.Position = UDim2.fromOffset(16, 12)
Logo.BackgroundColor3 = Accent
Logo.BorderSizePixel = 0
Logo.Image = Theme.LOGO_ID
ThemeRefs.logo = Logo
Instance.new("UICorner", Logo).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", Top)
Title.Size = UDim2.new(0, 460, 0, 26)
Title.Position = UDim2.fromOffset(72, 12)
Title.BackgroundTransparency = 1
Title.Text = "MODERN HUB"
Title.RichText = true
Title.TextColor3 = Text
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
ThemeRefs.title = Title

local Subtitle = Instance.new("TextLabel", Top)
Subtitle.Size = UDim2.new(0, 460, 0, 18)
Subtitle.Position = UDim2.fromOffset(72, 36)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Murder Mystery 2 · v" .. CONFIG.VERSION
Subtitle.TextColor3 = SubText
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 11
Subtitle.TextXAlignment = Enum.TextXAlignment.Left

local Status = Instance.new("Frame", Top)
Status.Size = UDim2.fromOffset(100, 30)
Status.Position = UDim2.new(1, -146, 0, 19)
Status.BackgroundColor3 = Color3.fromRGB(18, 45, 30)
Status.BorderSizePixel = 0
Instance.new("UICorner", Status).CornerRadius = UDim.new(1, 0)

local StatusDot = Instance.new("Frame", Status)
StatusDot.Size = UDim2.fromOffset(8, 8)
StatusDot.Position = UDim2.fromOffset(12, 11)
StatusDot.BackgroundColor3 = CONFIG.SUCCESS
StatusDot.BorderSizePixel = 0
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local StatusText = Instance.new("TextLabel", Status)
StatusText.Size = UDim2.new(1, -30, 1, 0)
StatusText.Position = UDim2.fromOffset(28, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "READY"
StatusText.TextColor3 = CONFIG.SUCCESS
StatusText.Font = Enum.Font.GothamBold
StatusText.TextSize = 10
StatusText.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton", Top)
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.Position = UDim2.new(1, -184, 0, 19)
MinBtn.BackgroundColor3 = CONFIG.BUTTON
MinBtn.BorderSizePixel = 0
MinBtn.Text = "—"
MinBtn.TextColor3 = Text
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.AutoButtonColor = false
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)

local CloseBtn = Instance.new("TextButton", Top)
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.Position = UDim2.new(1, -52, 0, 19)
CloseBtn.BackgroundColor3 = CONFIG.BUTTON
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Text
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 20
CloseBtn.AutoButtonColor = false
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

local SidebarFrame = Instance.new("Frame", Main)
SidebarFrame.Size = UDim2.new(0, 200, 1, -84)
SidebarFrame.Position = UDim2.fromOffset(12, 72)
SidebarFrame.BackgroundColor3 = Theme.SIDEBAR
SidebarFrame.BorderSizePixel = 0
ThemeRefs.sidebar = SidebarFrame
Instance.new("UICorner", SidebarFrame).CornerRadius = UDim.new(0, 13)

local SidebarPad = Instance.new("UIPadding", SidebarFrame)
SidebarPad.PaddingTop   = UDim.new(0, 14)
SidebarPad.PaddingLeft  = UDim.new(0, 10)
SidebarPad.PaddingRight = UDim.new(0, 10)

local NavLayout = Instance.new("UIListLayout", SidebarFrame)
NavLayout.Padding = UDim.new(0, 7)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -228, 1, -84)
Content.Position = UDim2.fromOffset(218, 72)
Content.BackgroundTransparency = 1

local PageTitle = Instance.new("TextLabel", Content)
PageTitle.Size = UDim2.new(1, 0, 0, 32)
PageTitle.BackgroundTransparency = 1
PageTitle.Text = "Dashboard"
PageTitle.TextColor3 = Text
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextSize = 22
PageTitle.TextXAlignment = Enum.TextXAlignment.Left

local PageSubtitle = Instance.new("TextLabel", Content)
PageSubtitle.Size = UDim2.new(1, 0, 0, 20)
PageSubtitle.Position = UDim2.fromOffset(0, 30)
PageSubtitle.BackgroundTransparency = 1
PageSubtitle.Text = "Overview and quick controls."
PageSubtitle.TextColor3 = SubText
PageSubtitle.Font = Enum.Font.Gotham
PageSubtitle.TextSize = 12
PageSubtitle.TextXAlignment = Enum.TextXAlignment.Left

local Pages, NavButtons = {}, {}

local function CreatePage(name)
    local Page = Instance.new("ScrollingFrame", Content)
    Page.Name = name
    Page.Size = UDim2.new(1, 0, 1, -65)
    Page.Position = UDim2.fromOffset(0, 65)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.ScrollBarImageColor3 = Accent
    Page.CanvasSize = UDim2.new()
    Page.ScrollBarImageTransparency = 0.3
    Page.Visible = false

    local Layout = Instance.new("UIListLayout", Page)
    Layout.Padding = UDim.new(0, 10)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Page.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y + 20)
    end)

    Pages[name] = Page
    return Page
end

local Dashboard    = CreatePage("Dashboard")
local Visuals      = CreatePage("Visuals")
local PlayerPage   = CreatePage("Player")
local CombatPage   = CreatePage("Combat")
local TrollPage    = CreatePage("Troll")
local SettingsPage = CreatePage("Settings")

local function ShowPage(name, title, subtitle)
    for pageName, page in pairs(Pages) do
        if pageName == name then
            page.Visible = true
            page.Position = UDim2.fromOffset(20, 65)
            TweenService:Create(page, TweenInfo.new(0.25, Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 65) }):Play()
        else
            page.Visible = false
        end
    end
    if title then PageTitle.Text = title end
    if subtitle then PageSubtitle.Text = subtitle end

        for key, btn in pairs(NavButtons) do
        local lab = btn:FindFirstChild("Label")
        local navText = btn:GetAttribute("NavText")
        if lab and navText then lab.Text = navText end
    local lbl, icon
        for _, c in ipairs(btn:GetChildren()) do
            if c:IsA("TextLabel") then
                if c.TextSize == 16 then icon = c else lbl = c end
            end
        end
        if key == name then
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = CardHover }):Play()
                        if lbl  then TweenService:Create(lbl,  TweenInfo.new(0.15), { TextColor3 = Text }):Play() end
            if icon then TweenService:Create(icon, TweenInfo.new(0.15), { TextColor3 = Accent }):Play() end
        else
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SIDEBAR }):Play()
            if lbl  then TweenService:Create(lbl,  TweenInfo.new(0.15), { TextColor3 = SubText }):Play() end
            if icon then TweenService:Create(icon, TweenInfo.new(0.15), { TextColor3 = SubText }):Play() end
        end
    end
end

local function CreateNav(text, icon, order, pageKey)
    local Button = Instance.new("TextButton", SidebarFrame)
    Button.Name = "Nav_" .. tostring(pageKey)
    Button.Size = UDim2.new(1, 0, 0, 44)
    Button.BackgroundColor3 = Theme.SIDEBAR
    Button.BorderSizePixel = 0
    Button.Text = ""
    Button.LayoutOrder = order
    Button.AutoButtonColor = false
    Button.ClipsDescendants = false
    NavButtons[pageKey] = Button
    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 9)

    local Icon = Instance.new("TextLabel", Button)
    Icon.Name = "Icon"
    Icon.Size = UDim2.fromOffset(34, 44)
    Icon.BackgroundTransparency = 1
    Icon.Text = tostring(icon or "")
    Icon.TextColor3 = SubText
    Icon.Font = Enum.Font.GothamBold
    Icon.TextSize = 16

    local Label = Instance.new("TextLabel", Button)
    Label.Name = "Label"
    Label.Size = UDim2.new(1, -48, 1, 0)
    Label.Position = UDim2.fromOffset(42, 0)
    Label.BackgroundTransparency = 1
    Label.Text = tostring(text or pageKey)
    Label.TextColor3 = SubText
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextWrapped = false
    Label.TextTruncate = Enum.TextTruncate.None
    Button:SetAttribute("NavText", tostring(text or pageKey))

    return Button
end

CreateNav("Dashboard", "D", 1, "Dashboard").MouseButton1Click:Connect(function()
    ShowPage("Dashboard", "Dashboard", "Overview and quick controls.")
end)
CreateNav("Visuals", "V", 2, "Visuals").MouseButton1Click:Connect(function()
    ShowPage("Visuals", "Visuals", "ESP, tracers and visual tools.")
end)
CreateNav("Player", "P", 3, "Player").MouseButton1Click:Connect(function()
    ShowPage("Player", "Player", "Movement and player utility.")
end)
CreateNav("Combat", "C", 4, "Combat").MouseButton1Click:Connect(function()
    ShowPage("Combat", "Combat", "Aimbot, kill aura and shooting tools.")
end)
CreateNav("Troll", "T", 5, "Troll").MouseButton1Click:Connect(function()
    ShowPage("Troll", "Troll", "Fling, protect and spectate tools.")
end)
CreateNav("Settings", "S", 6, "Settings").MouseButton1Click:Connect(function()
    ShowPage("Settings", "Settings", "Keybinds, appearance and preferences.")
end)

--==============================================================
-- Card base
--==============================================================
local function CreateCard(parent, title, description, height)
    local CardFrame = Instance.new("Frame", parent)
    CardFrame.Size = UDim2.new(1, -5, 0, height or 82)
    CardFrame.BackgroundColor3 = Theme.CARD
    CardFrame.BorderSizePixel = 0
    CardFrame:SetAttribute("ThemeRole", "Card")
    Instance.new("UICorner", CardFrame).CornerRadius = UDim.new(0, 11)

    local Stroke = Instance.new("UIStroke", CardFrame)
    Stroke.Color = Color3.fromRGB(35, 35, 48)
    Stroke.Transparency = 0.35

    local TitleL = Instance.new("TextLabel", CardFrame)
    TitleL.Size = UDim2.new(1, -140, 0, 22)
    TitleL.Position = UDim2.fromOffset(14, 11)
    TitleL.BackgroundTransparency = 1
    TitleL.Text = title
    TitleL.TextColor3 = Text
    TitleL.Font = Enum.Font.GothamBold
    TitleL.TextSize = 13
    TitleL.TextXAlignment = Enum.TextXAlignment.Left

    local DescriptionL = Instance.new("TextLabel", CardFrame)
    DescriptionL.Size = UDim2.new(1, -30, 0, 32)
    DescriptionL.Position = UDim2.fromOffset(14, 36)
    DescriptionL.BackgroundTransparency = 1
    DescriptionL.Text = description or ""
    DescriptionL.TextColor3 = SubText
    DescriptionL.Font = Enum.Font.Gotham
    DescriptionL.TextSize = 11
    DescriptionL.TextWrapped = true
    DescriptionL.TextXAlignment = Enum.TextXAlignment.Left

    CardFrame.MouseEnter:Connect(function()
        TweenService:Create(CardFrame, TweenInfo.new(0.15), { BackgroundColor3 = CardHover }):Play()
        TweenService:Create(Stroke, TweenInfo.new(0.15),
            { Color = Accent, Transparency = 0.2 }):Play()
    end)
    CardFrame.MouseLeave:Connect(function()
        TweenService:Create(CardFrame, TweenInfo.new(0.15), { BackgroundColor3 = Theme.CARD }):Play()
        TweenService:Create(Stroke, TweenInfo.new(0.15),
            { Color = Color3.fromRGB(35, 35, 48), Transparency = 0.35 }):Play()
    end)

    return CardFrame
end

--==============================================================
-- Toggle (fix: knob sin salto raro, alineado con su estado)
--==============================================================
local function CreateToggle(parent, title, description, default, callback)
    local CardFrame = CreateCard(parent, title, description)
    local Toggle = Instance.new("TextButton", CardFrame)
    Toggle.Size = UDim2.fromOffset(48, 26)
    Toggle.Position = UDim2.new(1, -62, 0.5, -13)
    Toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
    Toggle.BorderSizePixel = 0
    Toggle.Text = ""
    Toggle.AutoButtonColor = false
    Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame", Toggle)
    Circle.Size = UDim2.fromOffset(20, 20)
    Circle.Position = UDim2.fromOffset(3, 3)
    Circle.BackgroundColor3 = Color3.fromRGB(220, 220, 225)
    Circle.BorderSizePixel = 0
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local Enabled = default == true

    local function Update(play)
        local bg  = Enabled and Theme.ACCENT or Color3.fromRGB(40, 40, 52)
        local pos = Enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        if play then
            TweenService:Create(Toggle, TweenInfo.new(0.18), { BackgroundColor3 = bg }):Play()
            TweenService:Create(Circle, TweenInfo.new(0.18), { Position = pos }):Play()
        else
            Toggle.BackgroundColor3 = bg
            Circle.Position = pos
        end
    end
    Update(false)

    Toggle.MouseButton1Click:Connect(function()
        Enabled = not Enabled

        -- efecto "pop": agrandamos y hacemos rebote, sin desincronizar el final
        Circle.Size = UDim2.fromOffset(24, 24)
        Circle.Position = Enabled and UDim2.fromOffset(23, 1) or UDim2.fromOffset(1, 1)
        Update(true)
        TweenService:Create(Circle, TweenInfo.new(0.15, Enum.EasingStyle.Back,
            Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(20, 20),
            Position = Enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
        }):Play()

        pcall(function()
            if Enabled then SoundOn:Play() else SoundOff:Play() end
        end)
        if callback then pcall(callback, Enabled) end
    end)

    return {
        Card = CardFrame,
        Set = function(v) Enabled = v Update(true) end,
        Get = function() return Enabled end,
    }
end

--==============================================================
-- Action button
--==============================================================
local function CreateActionButton(parent, title, description, buttonText, callback)
    local CardFrame = CreateCard(parent, title, description)
    local Btn = Instance.new("TextButton", CardFrame)
    Btn.Size = UDim2.fromOffset(120, 30)
    Btn.Position = UDim2.new(1, -132, 0.5, -15)
    Btn.BackgroundColor3 = Theme.BUTTON
    Btn.Text = buttonText or "Run"
    Btn.TextColor3 = Text
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 12
    Btn.AutoButtonColor = false
    Btn:SetAttribute("ThemeRole", "Button")
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 7)

    local Stroke = Instance.new("UIStroke", Btn)
    Stroke.Color = Theme.ACCENT
    Stroke.Transparency = 0.5

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), { BackgroundColor3 = CardHover }):Play()
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.BUTTON }):Play()
    end)
    Btn.MouseButton1Click:Connect(function()
        Btn.Size = UDim2.fromOffset(115, 28)
        TweenService:Create(Btn, TweenInfo.new(0.12, Enum.EasingStyle.Back,
            Enum.EasingDirection.Out), { Size = UDim2.fromOffset(120, 30) }):Play()
        if callback then pcall(callback, Btn) end
    end)

    return Btn, CardFrame
end

--==============================================================
-- Input card
--==============================================================
local function CreateInputCard(parent, title, description, placeholder, defaultText, callback)
    local CardFrame = CreateCard(parent, title, description)
    local Box = Instance.new("TextBox", CardFrame)
    Box.Size = UDim2.fromOffset(100, 30)
    Box.Position = UDim2.new(1, -114, 0.5, -15)
    Box.BackgroundColor3 = Color3.fromRGB(30, 24, 45)
    Box.Text = tostring(defaultText or "")
    Box.PlaceholderText = placeholder or ""
    Box.TextColor3 = Text
    Box.PlaceholderColor3 = SubText
    Box.Font = Enum.Font.GothamBold
    Box.TextSize = 12
    Box.ClearTextOnFocus = false
    Box:SetAttribute("ThemeRole", "Input")
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 7)

    local pad = Instance.new("UIPadding", Box)
    pad.PaddingLeft = UDim.new(0, 8)

    local Stroke = Instance.new("UIStroke", Box)
    Stroke.Color = Theme.ACCENT
    Stroke.Transparency = 0.55

    Box.FocusLost:Connect(function()
        if callback then pcall(callback, Box.Text, Box) end
    end)

    return Box, CardFrame
end

--==============================================================
-- Slider
--==============================================================
local function CreateSlider(parent, title, description, min, max, default, callback)
    local CardFrame = CreateCard(parent, title, description, 92)

    local valueLabel = Instance.new("TextLabel", CardFrame)
    valueLabel.Size = UDim2.fromOffset(60, 20)
    valueLabel.Position = UDim2.new(1, -74, 0, 12)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Theme.ACCENT
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 13
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", CardFrame)
    track.Size = UDim2.new(1, -28, 0, 6)
    track.Position = UDim2.fromOffset(14, 68)
    track.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Theme.ACCENT
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.fromOffset(14, 14)
    knob.Position = UDim2.new((default - min) / (max - min), -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local kStroke = Instance.new("UIStroke", knob)
    kStroke.Color = Theme.ACCENT
    kStroke.Thickness = 2

    local currentValue = default
    local dragging = false

    local function setValueFromX(x)
        local relX = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local val = min + relX * (max - min)
        currentValue = math.floor(val)
        valueLabel.Text = tostring(currentValue)
        fill.Size = UDim2.new(relX, 0, 1, 0)
        knob.Position = UDim2.new(relX, -7, 0.5, -7)
        if callback then pcall(callback, currentValue) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setValueFromX(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging then
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                setValueFromX(input.Position.X)
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return {
        Card = CardFrame,
        Get = function() return currentValue end,
        Set = function(v)
            v = math.clamp(v, min, max)
            currentValue = v
            valueLabel.Text = tostring(v)
            local relX = (v - min) / (max - min)
            fill.Size = UDim2.new(relX, 0, 1, 0)
            knob.Position = UDim2.new(relX, -7, 0.5, -7)
            if callback then pcall(callback, v) end
        end,
    }
end

--==============================================================
-- Dropdown de jugadores con avatar
--==============================================================
local function CreateDropdown(parent, title, description, height)
    local CardFrame = CreateCard(parent, title, description, height or 260)

    local Label = Instance.new("TextLabel", CardFrame)
    Label.Size = UDim2.new(1, -28, 0, 18)
    Label.Position = UDim2.fromOffset(14, 44)
    Label.BackgroundTransparency = 1
    Label.Text = "Selected: None"
    Label.TextColor3 = Text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 11
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local DropBtn = Instance.new("TextButton", CardFrame)
    DropBtn.Size = UDim2.new(1, -28, 0, 34)
    DropBtn.Position = UDim2.fromOffset(14, 66)
    DropBtn.BackgroundColor3 = Color3.fromRGB(30, 24, 45)
    DropBtn.Text = "  Select a player... ▼"
    DropBtn.TextColor3 = SubText
    DropBtn.Font = Enum.Font.GothamMedium
    DropBtn.TextSize = 12
    DropBtn.TextXAlignment = Enum.TextXAlignment.Left
    DropBtn.AutoButtonColor = false
    DropBtn:SetAttribute("ThemeRole", "Input")
    Instance.new("UICorner", DropBtn).CornerRadius = UDim.new(0, 7)

    local DropAvatar = Instance.new("ImageLabel", DropBtn)
    DropAvatar.Name = "SelectedAvatar"
    DropAvatar.Size = UDim2.fromOffset(24, 24)
    DropAvatar.Position = UDim2.fromOffset(6, 5)
    DropAvatar.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    DropAvatar.BorderSizePixel = 0
    DropAvatar.Visible = false
    Instance.new("UICorner", DropAvatar).CornerRadius = UDim.new(1, 0)

    local Stroke = Instance.new("UIStroke", DropBtn)
    Stroke.Color = Theme.ACCENT
    Stroke.Transparency = 0.55

    local Scroll = Instance.new("ScrollingFrame", CardFrame)
    Scroll.Size = UDim2.new(1, -28, 0, height and (height - 116) or 140)
    Scroll.Position = UDim2.fromOffset(14, 106)
    Scroll.BackgroundTransparency = 1
    Scroll.BorderSizePixel = 0
    Scroll.ScrollBarThickness = 3
    Scroll.ScrollBarImageColor3 = Theme.ACCENT
    Scroll.CanvasSize = UDim2.new()

    local ScrollLayout = Instance.new("UIListLayout", Scroll)
    ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ScrollLayout.Padding = UDim.new(0, 5)

    local state = { selected = nil, selectedUserId = nil }
    local onSelectCallback = nil

    local function updateSelectedAvatar()
        if state.selectedUserId then
            DropAvatar.Visible = true
            task.spawn(function()
                local ok, content = pcall(function()
                    return Players:GetUserThumbnailAsync(state.selectedUserId,
                        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                end)
                if ok and content then DropAvatar.Image = content end
            end)
            DropBtn.Text = "      " .. state.selected .. " ▼"
        else
            DropAvatar.Visible = false
            DropBtn.Text = "  Select a player... ▼"
        end
    end

    local function refresh()
        for _, c in ipairs(Scroll:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local b = Instance.new("TextButton", Scroll)
                b.Size = UDim2.new(1, -4, 0, 36)
                b.BackgroundColor3 = Color3.fromRGB(24, 20, 36)
                b.Text = ""
                b.AutoButtonColor = false
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

                local av = Instance.new("ImageLabel", b)
                av.Size = UDim2.fromOffset(26, 26)
                av.Position = UDim2.fromOffset(5, 5)
                av.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
                av.BorderSizePixel = 0
                Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)

                task.spawn(function()
                    local ok, content = pcall(function()
                        return Players:GetUserThumbnailAsync(p.UserId,
                            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    end)
                    if ok and content and av.Parent then av.Image = content end
                end)

                local nl = Instance.new("TextLabel", b)
                nl.Size = UDim2.new(1, -46, 1, 0)
                nl.Position = UDim2.fromOffset(40, 0)
                nl.BackgroundTransparency = 1
                nl.Text = p.Name
                nl.TextColor3 = (state.selected == p.Name) and Theme.ACCENT or SubText
                nl.Font = Enum.Font.GothamMedium
                nl.TextSize = 12
                nl.TextXAlignment = Enum.TextXAlignment.Left

                b.MouseButton1Click:Connect(function()
                    state.selected = p.Name
                    state.selectedUserId = p.UserId
                    DropBtn.TextColor3 = Theme.ACCENT
                    Label.Text = "Selected: " .. p.Name
                    updateSelectedAvatar()
                    refresh()
                    if onSelectCallback then onSelectCallback(state.selected, state.selectedUserId) end
                end)
            end
        end

        Scroll.CanvasSize = UDim2.fromOffset(0, ScrollLayout.AbsoluteContentSize.Y + 4)
    end

    DropBtn.MouseButton1Click:Connect(refresh)
    Players.PlayerAdded:Connect(refresh)
    Players.PlayerRemoving:Connect(function(p)
        if state.selected == p.Name then
            state.selected = nil
            state.selectedUserId = nil
            DropBtn.TextColor3 = SubText
            Label.Text = "Selected: None"
            updateSelectedAvatar()
        end
        refresh()
    end)

    refresh()

    return {
        Card = CardFrame,
        Get = function() return state.selected, state.selectedUserId end,
        SetCallback = function(fn) onSelectCallback = fn end,
        Refresh = refresh,
    }
end

local function CreateSection(parent, text)
    local sec = Instance.new("TextLabel", parent)
    sec.Size = UDim2.new(1, -5, 0, 24)
    sec.BackgroundTransparency = 1
    sec.Text = text
    sec.TextColor3 = SubText
    sec.Font = Enum.Font.GothamBold
    sec.TextSize = 12
    sec.TextXAlignment = Enum.TextXAlignment.Left
    return sec
end
--==============================================================
-- ESP / VISUALES
--==============================================================
local function clearESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                for _, name in ipairs({"NameESP","BoxESP","TracerHL"}) do
                    local c = head:FindFirstChild(name)
                    if c then c:Destroy() end
                end
            end
        end
    end
end

local function updateNameESP()
    if not (Flags.NameESP or Flags.ShowESPOnSpace) then return end
    local roles = getRoles()
    updateCharacter()

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            local hrp  = plr.Character:FindFirstChild("HumanoidRootPart")
            local bill = head:FindFirstChild("NameESP")

            if not bill then
                bill = Instance.new("BillboardGui")
                bill.Name = "NameESP"
                bill.Size = UDim2.new(0, 240, 0, 50)
                bill.StudsOffset = Vector3.new(0, 2.8, 0)
                bill.AlwaysOnTop = true
                bill.MaxDistance = 500
                bill.Parent = head

                local label = Instance.new("TextLabel", bill)
                label.Name = "MainLabel"
                label.Size = UDim2.new(1, 0, 0, 26)
                label.Position = UDim2.fromOffset(0, 0)
                label.BackgroundTransparency = 1
                label.Text = plr.DisplayName
                label.TextColor3 = Color3.new(1, 1, 1)
                label.Font = Enum.Font.GothamBold
                label.TextSize = 14
                label.TextStrokeTransparency = 0.3

                local distLabel = Instance.new("TextLabel", bill)
                distLabel.Name = "DistLabel"
                distLabel.Size = UDim2.new(1, 0, 0, 22)
                distLabel.Position = UDim2.fromOffset(0, 26)
                distLabel.BackgroundTransparency = 1
                distLabel.Text = "0 studs"
                distLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
                distLabel.Font = Enum.Font.GothamBold
                distLabel.TextSize = 12
                distLabel.TextStrokeTransparency = 0.4
            end

            local mainLbl = bill:FindFirstChild("MainLabel")
            local distLbl = bill:FindFirstChild("DistLabel")

            if mainLbl then
                local role  = roles[plr.Name]
                local color = Color3.fromRGB(220, 220, 220)
                if role and isMurdererRole(role) then
                    color = Color3.fromRGB(255, 60, 60)
                elseif role and isSheriffRole(role) then
                    color = Color3.fromRGB(60, 140, 255)
                end
                mainLbl.TextColor3 = color
                mainLbl.Text = plr.DisplayName
            end

            if distLbl then
                local refPos = hrp and hrp.Position or head.Position
                if Root then
                    local dist = math.floor((Root.Position - refPos).Magnitude)
                    distLbl.Text = dist .. " studs"
                    distLbl.Visible = true
                else
                    distLbl.Visible = false
                end
            end
        end
    end
end

local function toggleNameESP(enable)
    Flags.NameESP = enable
    if Conns.NameESP then Conns.NameESP:Disconnect() Conns.NameESP = nil end
    if enable then
        clearESP()
        -- ✅ throttle ~15 Hz en vez de Heartbeat puro
        local acc = 0
        Conns.NameESP = RunService.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.066 then return end
            acc = 0
            pcall(updateNameESP)
        end)
    else
        if not Flags.ShowESPOnSpace then clearESP() end
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space then
        Flags.ShowESPOnSpace = true
        if not Conns.ESPLoop then
            local acc = 0
            Conns.ESPLoop = RunService.Heartbeat:Connect(function(dt)
                acc = acc + dt
                if acc < 0.066 then return end
                acc = 0
                pcall(updateNameESP)
            end)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then
        Flags.ShowESPOnSpace = false
        if not Flags.NameESP then
            if Conns.ESPLoop then
                Conns.ESPLoop:Disconnect()
                Conns.ESPLoop = nil
            end
            clearESP()
        end
    end
end)

local function updateBoxESP()
    if not Flags.BoxESP then return end
    local roles = getRoles()
    updateCharacter()
    if not Root then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            local hrp  = plr.Character:FindFirstChild("HumanoidRootPart")
            local box  = head:FindFirstChild("BoxESP")

            if not box then
                box = Instance.new("BillboardGui")
                box.Name = "BoxESP"
                box.Size = UDim2.new(0, 60, 0, 90)
                box.StudsOffset = Vector3.new(0, 0, 0)
                box.AlwaysOnTop = true
                box.MaxDistance = 500
                box.Parent = head

                local frame = Instance.new("Frame", box)
                frame.Name = "BoxFrame"
                frame.Size = UDim2.new(1, 0, 1, 0)
                frame.BackgroundTransparency = 1
                frame.BorderSizePixel = 0

                local stroke = Instance.new("UIStroke", frame)
                stroke.Name = "BoxStroke"
                stroke.Color = Color3.fromRGB(255, 60, 60)
                stroke.Thickness = 2
                stroke.Transparency = 0.2

                Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 3)
            end

            local frame = box:FindFirstChild("BoxFrame")
            if frame then
                local stroke = frame:FindFirstChild("BoxStroke")
                if stroke then
                    local role  = roles[plr.Name]
                    local color = Color3.fromRGB(200, 200, 200)
                    if role and isMurdererRole(role) then
                        color = Color3.fromRGB(255, 60, 60)
                    elseif role and isSheriffRole(role) then
                        color = Color3.fromRGB(60, 140, 255)
                    end
                    stroke.Color = color

                    local refPos = hrp and hrp.Position or head.Position
                    local dist   = (Root.Position - refPos).Magnitude
                    if dist < 20 then
                        stroke.Thickness = 3
                        stroke.Transparency = 0.1
                    else
                        stroke.Thickness = 2
                        stroke.Transparency = 0.35
                    end
                end
            end
        end
    end
end

local function toggleBoxESP(enable)
    Flags.BoxESP = enable
    if Conns.BoxESP then Conns.BoxESP:Disconnect() Conns.BoxESP = nil end
    if enable then
        clearESP()
        local acc = 0
        Conns.BoxESP = RunService.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.066 then return end
            acc = 0
            pcall(updateBoxESP)
        end)
    else
        clearESP()
    end
end

local function updateTracers()
    if not Flags.Tracers then return end
    updateCharacter()
    if not Root then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            local hl   = head:FindFirstChild("TracerHL")
            if not hl then
                hl = Instance.new("Highlight", head)
                hl.Name = "TracerHL"
                hl.Adornee = plr.Character
                hl.FillTransparency = 1
                hl.OutlineTransparency = 0.3
                hl.OutlineColor = Theme.ACCENT
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            else
                hl.OutlineColor = Theme.ACCENT
            end
        end
    end
end

local function toggleTracers(enable)
    Flags.Tracers = enable
    if Conns.Tracers then Conns.Tracers:Disconnect() Conns.Tracers = nil end
    if enable then
        local acc = 0
        Conns.Tracers = RunService.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.066 then return end
            acc = 0
            pcall(updateTracers)
        end)
    else
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then
                local head = plr.Character:FindFirstChild("Head")
                if head then
                    local hl = head:FindFirstChild("TracerHL")
                    if hl then hl:Destroy() end
                end
            end
        end
    end
end

--==============================================================
-- Fullbright / NoFog
--==============================================================
local function toggleFullbright(enable)
    Flags.Fullbright = enable
    if Conns.Fullbright then Conns.Fullbright:Disconnect() Conns.Fullbright = nil end
    if enable then
        Conns.Fullbright = RunService.Heartbeat:Connect(function()
            if not Flags.Fullbright then return end
            Lighting.Ambient         = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient  = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness      = 3
        end)
    else
        Lighting.Ambient        = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.Brightness     = 2
    end
end

local function toggleNoFog(enable)
    Flags.NoFog = enable
    if Conns.NoFog then Conns.NoFog:Disconnect() Conns.NoFog = nil end
    if enable then
        Conns.NoFog = RunService.Heartbeat:Connect(function()
            if not Flags.NoFog then return end
            Lighting.FogEnd   = 100000
            Lighting.FogStart = 0
            Lighting.FogColor = Color3.fromRGB(255, 255, 255)
        end)
    else
        Lighting.FogEnd   = 100000
        Lighting.FogStart = 0
    end
end

--==============================================================
-- Fly / Speed / Noclip / InfiniteJump
--==============================================================
local function toggleFly(enable)
    Flags.Fly = enable
    updateCharacter()
    if enable then
        if not Root then return end
        if Conns.FlyBV then Conns.FlyBV:Destroy() end
        Conns.FlyBV = Instance.new("BodyVelocity")
        Conns.FlyBV.Name = "FlyVelocity"
        Conns.FlyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        Conns.FlyBV.Velocity = Vector3.zero
        Conns.FlyBV.Parent = Root

        if Conns.Fly then Conns.Fly:Disconnect() end
        Conns.Fly = RunService.RenderStepped:Connect(function()
            if not Flags.Fly or not Root or not Root.Parent then return end
            local cam = Workspace.CurrentCamera
            local moveDir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end
            if moveDir.Magnitude > 0 then
                Conns.FlyBV.Velocity = moveDir.Unit * Values.FlySpeed
            else
                Conns.FlyBV.Velocity = Vector3.zero
            end
        end)
    else
        if Conns.Fly then Conns.Fly:Disconnect() Conns.Fly = nil end
        if Conns.FlyBV then Conns.FlyBV:Destroy() Conns.FlyBV = nil end
        updateCharacter()
        if Root then Root.AssemblyLinearVelocity = Vector3.zero end
    end
end

local function toggleSpeed(enable)
    Flags.Speed = enable
    updateCharacter()
    if enable then
        if Conns.Speed then Conns.Speed:Disconnect() end
        Conns.Speed = RunService.Heartbeat:Connect(function()
            updateCharacter()
            if Hum and Hum.Parent then Hum.WalkSpeed = Values.Speed end
        end)
    else
        if Conns.Speed then Conns.Speed:Disconnect() Conns.Speed = nil end
        updateCharacter()
        if Hum and Hum.Parent then Hum.WalkSpeed = Values.NormalWalkSpeed end
    end
end

local function toggleNoclip(enable)
    Flags.Noclip = enable
    updateCharacter()
    if enable then
        if Conns.Noclip then Conns.Noclip:Disconnect() end
        Conns.Noclip = RunService.Stepped:Connect(function()
            if not Flags.Noclip then return end
            updateCharacter()
            if Char then
                for _, part in ipairs(Char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if Conns.Noclip then Conns.Noclip:Disconnect() Conns.Noclip = nil end
        updateCharacter()
        if Char then
            for _, part in ipairs(Char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end

local lastJump = 0
local function toggleInfiniteJump(enable)
    Flags.InfiniteJump = enable
    if enable then
        if Conns.InfJump then Conns.InfJump:Disconnect() end
        Conns.InfJump = UserInputService.JumpRequest:Connect(function()
            if not Flags.InfiniteJump then return end
            if tick() - lastJump < 0.05 then return end
            lastJump = tick()
            updateCharacter()
            if Hum then Hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if Conns.InfJump then Conns.InfJump:Disconnect() Conns.InfJump = nil end
    end
end

--==============================================================
-- AntiFling v2 (Stepped + clamp duro + no-collide cercanos)
--==============================================================
local SAFE_MOVER_NAMES = {
    FlyVelocity    = true,
    FlingVelocity  = true,
    LoopFlingBAV   = true,
}
local MAX_LINEAR_SOFT = 40
local MAX_LINEAR_HARD = 70
local MAX_ANGULAR     = 15
local ANTI_FLING_RADIUS = 28

local function destroyForeignMovers(part)
    if not part then return end
    for _, obj in ipairs(part:GetChildren()) do
        local classOk = obj:IsA("BodyAngularVelocity")
            or obj:IsA("BodyVelocity") or obj:IsA("BodyForce")
            or obj:IsA("BodyThrust")   or obj:IsA("BodyGyro")
            or obj:IsA("BodyPosition") or obj:IsA("Torque")
            or obj:IsA("VectorForce")  or obj:IsA("AngularVelocity")
            or obj:IsA("LinearVelocity") or obj:IsA("AlignPosition")
            or obj:IsA("AlignOrientation") or obj:IsA("LineForce")
            or obj:IsA("RocketPropulsion")
        if classOk and not SAFE_MOVER_NAMES[obj.Name] then
            pcall(function() obj:Destroy() end)
        end
    end
end

local function toggleAntiFling(enable)
    Flags.AntiFling = enable
    if Conns.AntiFling then
        pcall(function()
            if typeof(Conns.AntiFling) == "RBXScriptConnection" then
                Conns.AntiFling:Disconnect()
            else
                task.cancel(Conns.AntiFling)
            end
        end)
        Conns.AntiFling = nil
    end
    if not enable then return end

    -- Stepped = más cerca del paso de física (mejor que solo Heartbeat)
    Conns.AntiFling = RunService.Stepped:Connect(function()
        if not Flags.AntiFling then return end
        -- no interferir con TU fling
        if Flags.SelfFlinging or Flags.LoopFling or Flags.TouchFling then return end

        updateCharacter()
        if not (Char and Root and Hum and Hum.Health > 0) then return end

        -- 1) Quitar body movers ajenos de tu character
        for _, part in ipairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then
                destroyForeignMovers(part)
            end
        end

        -- 2) Sin colisión con jugadores cercanos (reduce fling por contacto)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hrp:IsA("BasePart") then
                    local dist = (Root.Position - hrp.Position).Magnitude
                    if dist <= ANTI_FLING_RADIUS then
                        hrp.CanCollide = false
                        for _, n in ipairs({"Torso", "UpperTorso", "LowerTorso", "Head"}) do
                            local p = plr.Character:FindFirstChild(n)
                            if p and p:IsA("BasePart") then
                                p.CanCollide = false
                            end
                        end
                    end
                end
            end
        end

        -- 3) Clamp de velocidad (si te lanzan, se corta)
        local linear  = Root.AssemblyLinearVelocity
        local angular = Root.AssemblyAngularVelocity
        local linMag  = linear.Magnitude
        local angMag  = angular.Magnitude

        if linMag > MAX_LINEAR_HARD or angMag > MAX_ANGULAR * 2 then
            Root.AssemblyLinearVelocity  = Vector3.zero
            Root.AssemblyAngularVelocity = Vector3.zero
            -- micro-ancla 1 frame si el impulso es extremo
            if linMag > 120 or angMag > 40 then
                local was = Root.Anchored
                Root.Anchored = true
                task.defer(function()
                    if Root and Root.Parent then
                        Root.Anchored = was
                        Root.AssemblyLinearVelocity = Vector3.zero
                        Root.AssemblyAngularVelocity = Vector3.zero
                    end
                end)
            end
        elseif linMag > MAX_LINEAR_SOFT then
            Root.AssemblyLinearVelocity = linear.Unit * (MAX_LINEAR_SOFT * 0.4)
        end
        if angMag > MAX_ANGULAR then
            Root.AssemblyAngularVelocity = Vector3.zero
        end

        -- 4) Estados típicos de fling
        if Hum.Sit then
            Hum.Sit = false
            pcall(function()
                if Hum.SeatPart then Hum.Sit = false end
            end)
        end
        if Hum.PlatformStand and not Flags.Fly then
            Hum.PlatformStand = false
            Hum.AutoRotate = true
            pcall(function() Hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end

        local state = Hum:GetState()
        if state == Enum.HumanoidStateType.Physics
            or state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.FallingDown then
            pcall(function() Hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    end)
end

--==============================================================
-- Teleports base (✅ declarados ANTES de AntiVoid)
--==============================================================
local function teleportToMap()
    updateCharacter()
    if not (Char and Root) then return end
    local coinContainer = Workspace:FindFirstChild("CoinContainer", true)
    if coinContainer then
        local part = coinContainer:FindFirstChildWhichIsA("BasePart", true)
        if part then safeTeleport(part.CFrame * CFrame.new(0, 5, 0)) return end
    end
    for _, name in ipairs({"Map","CurrentMap","GameMap","ActiveMap","Mapa","RoundMap"}) do
        local map = Workspace:FindFirstChild(name, true)
        if map then
            local spawn = map:FindFirstChild("Spawns", true)
                or map:FindFirstChild("Spawn", true)
                or map:FindFirstChildWhichIsA("SpawnLocation", true)
            if spawn then safeTeleport(spawn.CFrame * CFrame.new(0, 5, 0)) return end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Size.Magnitude > 50 then
            safeTeleport(obj.CFrame * CFrame.new(0, 10, 0))
            return
        end
    end
end

local function teleportToLobby()
    updateCharacter()
    if not (Char and Root) then return end
    for _, name in ipairs({"Lobby","lobby","LOBBY","WaitingRoom","Menu","Hub"}) do
        local lobby = Workspace:FindFirstChild(name, true)
        if lobby then
            local spawn = lobby:FindFirstChild("Spawn", true)
                or lobby:FindFirstChild("Spawns", true)
                or lobby:FindFirstChildWhichIsA("SpawnLocation", true)
            if spawn then safeTeleport(spawn.CFrame * CFrame.new(0, 5, 0)) return end
        end
    end
    local spawnLocation = Workspace:FindFirstChildOfClass("SpawnLocation")
    if spawnLocation then
        safeTeleport(spawnLocation.CFrame * CFrame.new(0, 5, 0))
        return
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("SpawnLocation") then
            safeTeleport(obj.CFrame * CFrame.new(0, 5, 0))
            return
        end
    end
end

--==============================================================
-- AntiVoid (✅ ahora teleportToMap SÍ existe)
--==============================================================
local function toggleAntiVoid(enable)
    Flags.AntiVoid = enable
    if Conns.AntiVoid then Conns.AntiVoid:Disconnect() Conns.AntiVoid = nil end
    if not enable then return end

    Conns.AntiVoid = RunService.Heartbeat:Connect(function()
        if not Flags.AntiVoid then return end
        updateCharacter()
        if not (Char and Root) then return end
        if Root.Position.Y < -50 then
            pcall(teleportToMap)
        end
    end)
end
--==============================================================
-- Combat: Aimbots
--==============================================================
local function toggleCombatAimbot(enable)
    Flags.CombatAimbot = enable
    if Conns.CombatAimbot then
        Conns.CombatAimbot:Disconnect()
        Conns.CombatAimbot = nil
    end
    if not enable then return end

    local currentTarget = nil
    local recheckTimer  = 0

    Conns.CombatAimbot = RunService.RenderStepped:Connect(function(dt)
        if not Flags.CombatAimbot then
            if Conns.CombatAimbot then
                Conns.CombatAimbot:Disconnect()
                Conns.CombatAimbot = nil
            end
            return
        end
        updateCharacter()
        if not (Char and Hum and Hum.Health > 0) then return end

        recheckTimer = recheckTimer + dt
        local needRecheck = (currentTarget == nil)
            or (not isTrulyAlive(currentTarget))
            or (recheckTimer >= 0.1)

        if needRecheck then
            recheckTimer = 0
            if not isTrulyAlive(currentTarget) then
                currentTarget = pickAimbotTargetFast()
            else
                local fresh = pickAimbotTargetFast()
                if fresh and fresh ~= currentTarget then
                    currentTarget = fresh
                end
            end
        end
        if not currentTarget or not isTrulyAlive(currentTarget) then return end

        local torso = currentTarget.Character:FindFirstChild("UpperTorso")
            or currentTarget.Character:FindFirstChild("Torso")
            or currentTarget.Character:FindFirstChild("HumanoidRootPart")
        if not torso then return end

        local cam = Workspace.CurrentCamera
        cam.CFrame = CFrame.new(cam.CFrame.Position, torso.Position)
    end)
end

local function toggleGunAimbot(enable)
    Flags.GunAimbot = enable
    if Conns.Aimbot then Conns.Aimbot:Disconnect() Conns.Aimbot = nil end
    if not enable then return end

    Conns.Aimbot = RunService.RenderStepped:Connect(function()
        if not Flags.GunAimbot then
            if Conns.Aimbot then Conns.Aimbot:Disconnect() Conns.Aimbot = nil end
            return
        end
        updateCharacter()
        if not (Char and Hum and Hum.Health > 0) then return end

        local target = pickAimbotTarget()
        if not target or not target.Character then return end

        local torso = target.Character:FindFirstChild("UpperTorso")
            or target.Character:FindFirstChild("Torso")
            or target.Character:FindFirstChild("HumanoidRootPart")
        if not torso then return end

        local cam     = Workspace.CurrentCamera
        local camPos  = cam.CFrame.Position
        local tRoot   = target.Character:FindFirstChild("HumanoidRootPart") or torso
        local vel     = tRoot.AssemblyLinearVelocity
        local predicted = torso.Position + (vel * 0.08)

        local dist = (camPos - predicted).Magnitude
        if dist > Values.FOV then return end

        local tool   = Char:FindFirstChildOfClass("Tool")
        local origin = camPos
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then origin = handle.Position end
        end

        local desiredCF = CFrame.new(camPos, camPos + (predicted - origin).Unit * 1000)
        cam.CFrame = cam.CFrame:Lerp(desiredCF, 0.55)
    end)
end

local function toggleSilentAim(enable)
    Flags.SilentAim = enable
    if Conns.SilentAim then Conns.SilentAim:Disconnect() Conns.SilentAim = nil end
    if not enable then return end

    -- Nota: es un Aimlock suave (mueve cámara), no un SilentAim real
    Conns.SilentAim = RunService.RenderStepped:Connect(function()
        if not Flags.SilentAim then
            if Conns.SilentAim then Conns.SilentAim:Disconnect() Conns.SilentAim = nil end
            return
        end
        updateCharacter()
        if not (Char and Hum and Hum.Health > 0) then return end

        local target = pickAimbotTarget()
        if not target or not target.Character then return end

        local torso = target.Character:FindFirstChild("UpperTorso")
            or target.Character:FindFirstChild("Torso")
            or target.Character:FindFirstChild("HumanoidRootPart")
        if not torso then return end

        local cam = Workspace.CurrentCamera
        cam.CFrame = CFrame.new(cam.CFrame.Position, torso.Position)
    end)
end

local function toggleAutoShot(enable)
    Flags.AutoShot = enable
    if Conns.AutoShot then Conns.AutoShot:Disconnect() Conns.AutoShot = nil end
    if not enable then return end

    Conns.AutoShot = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not Flags.AutoShot then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end

        updateCharacter()
        if not (Char and Hum and Hum.Health > 0) then return end

        local tool = Char:FindFirstChildOfClass("Tool")
        if not tool then return end
        local name = tool.Name:lower()
        local isGun = name:find("gun") or name:find("pistol") or name:find("revolver")
        if not isGun then return end

        local murderer = getMurdererPlayer()
        if not murderer or not murderer.Character then return end
        local torso = murderer.Character:FindFirstChild("UpperTorso")
            or murderer.Character:FindFirstChild("Torso")
            or murderer.Character:FindFirstChild("HumanoidRootPart")
        if not torso then return end

        local cam = Workspace.CurrentCamera
        local originalCFrame = cam.CFrame
        cam.CFrame = CFrame.new(cam.CFrame.Position, torso.Position)

        task.defer(function()
            task.wait(0.05)
            if cam and originalCFrame then cam.CFrame = originalCFrame end
        end)
    end)
end

--==============================================================
-- Killing
--==============================================================
local function isKnifeTool(t)
    if not t then return false end
    local n = t.Name:lower()
    return n:find("knife") or n:find("cuchillo")
        or n:find("dagger") or n:find("blade")
end

local function KillAllWithKnife()
    updateCharacter()
    if not (Char and Root and Hum and Hum.Health > 0) then return end

    local knife = Char:FindFirstChildOfClass("Tool")
    if not isKnifeTool(knife) then
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and isKnifeTool(tool) then
                    knife = tool
                    pcall(function() Hum:EquipTool(tool) end)
                    task.wait(0.08)
                    break
                end
            end
        end
    end
    if not knife then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and playerIsAlive(plr) then
            local tChar = plr.Character
            local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart")
                or tChar:FindFirstChild("Head"))
            local tHum  = tChar and tChar:FindFirstChildWhichIsA("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                Root.CFrame = tRoot.CFrame * CFrame.new(0, 0.3, 1.2)
                pcall(function() knife:Activate() end)
                task.wait(0.04)
                pcall(function() knife:Activate() end)
                task.wait(0.04)
                pcall(function() knife:Activate() end)
                task.wait(0.03)
            end
        end
    end
end

local function toggleKillAura(enable)
    Flags.KillAura = enable
    if Conns.KillAura then Conns.KillAura:Disconnect() Conns.KillAura = nil end
    if not enable then return end

    Conns.KillAura = RunService.Heartbeat:Connect(function()
        if not Flags.KillAura then return end
        updateCharacter()
        if not (Char and Root and Hum and Hum.Health > 0) then return end

        local knife = Char:FindFirstChildOfClass("Tool")
        if not isKnifeTool(knife) then
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            if backpack then
                for _, tool in ipairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") and isKnifeTool(tool) then
                        knife = tool
                        pcall(function() Hum:EquipTool(tool) end)
                        break
                    end
                end
            end
        end
        if not knife then return end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and playerIsAlive(plr) then
                local tChar = plr.Character
                local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart")
                    or tChar:FindFirstChild("Head"))
                if tRoot and Root then
                    local dist = (Root.Position - tRoot.Position).Magnitude
                    if dist <= Values.KillAuraRange then
                        if dist > 4 then
                            Root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 1.8)
                        end
                        pcall(function() knife:Activate() end)
                    end
                end
            end
        end
    end)
end

local function KillTargetPlayer()
    if not Selected.Name then return end
    local target = Players:FindFirstChild(Selected.Name)
    if not target or not playerIsAlive(target) then return end
    updateCharacter()
    if not (Char and Root and Hum and Hum.Health > 0) then return end

    local knife = Char:FindFirstChildOfClass("Tool")
    if not isKnifeTool(knife) then
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and isKnifeTool(tool) then
                    knife = tool
                    pcall(function() Hum:EquipTool(tool) end)
                    task.wait(0.2)
                    break
                end
            end
        end
    end
    if not knife then return end

    local tChar = target.Character
    local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart")
        or tChar:FindFirstChild("Head"))
    if not tRoot then return end

    for _ = 1, 5 do
        if not playerIsAlive(target) then break end
        safeTeleport(tRoot.CFrame * CFrame.new(0, 0.5, 1.4))
        pcall(function() knife:Activate() end)
        task.wait(0.12)
    end
end

--==============================================================
-- Fling (✅ conn:Disconnect() dentro del Heartbeat)
--==============================================================
local function SHubFling(TargetPlayer)
    if not TargetPlayer or TargetPlayer == LocalPlayer then return end
    updateCharacter()
    if not (Char and Hum and Root) then return end
    local TCharacter = TargetPlayer.Character
    if not TCharacter then return end
    local THum  = TCharacter:FindFirstChildWhichIsA("Humanoid")
    local TRoot = TCharacter:FindFirstChild("HumanoidRootPart")
        or TCharacter:FindFirstChild("Head")
    if not TRoot or (THum and THum.Health <= 0) then return end

    Flags.SelfFlinging = true
    local oldPos = Root.CFrame * CFrame.new(0, 8, 0)
    local savedParts = {}
    for _, part in ipairs(Char:GetDescendants()) do
        if part:IsA("BasePart") then
            savedParts[part] = { CanCollide = part.CanCollide, Massless = part.Massless }
        end
    end
    for _, part in ipairs(Char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
            part.Massless   = true
        end
    end
    Root.CanCollide = true
    Root.Massless   = false
    Hum.PlatformStand = true
    Hum.AutoRotate    = false

    local bav = Instance.new("BodyAngularVelocity")
    bav.Name = "FlingVelocity"
    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav.P = math.huge
    bav.AngularVelocity = Vector3.new(0, 99999, 0)
    bav.Parent = Root

    local duration = 1.8
    local start = tick()
    local conn
    conn = RunService.Heartbeat:Connect(function()
        -- ✅ desconecta de verdad cuando termina
        if tick() - start >= duration then
            if conn then conn:Disconnect() end
            return
        end
        updateCharacter()
        if not (Root and Root.Parent and TRoot and TRoot.Parent) then return end
        Hum.PlatformStand = true
        Hum.AutoRotate    = false
        local targetVel = TRoot.AssemblyLinearVelocity
        local predicted = TRoot.Position + (targetVel * 0.08)
        Root.CFrame = CFrame.new(predicted) * CFrame.new(0, 0.1, 0)
        local vel = Root.AssemblyLinearVelocity
        Root.AssemblyLinearVelocity = vel * 1e9 + Vector3.new(0, 1e9, 0)
        Root.AssemblyLinearVelocity = Vector3.new(
            math.random(-60000, 60000),
            math.random(35000, 60000),
            math.random(-60000, 60000)
        )
        Root.AssemblyAngularVelocity = Vector3.new(0, 99999, 0)
    end)

    task.wait(duration)
    if conn then conn:Disconnect() end
    if bav and bav.Parent then pcall(function() bav:Destroy() end) end

    updateCharacter()
    for _ = 1, 12 do
        if Root and Root.Parent then
            Root.AssemblyLinearVelocity  = Vector3.zero
            Root.AssemblyAngularVelocity = Vector3.zero
        end
        RunService.Heartbeat:Wait()
    end
    if Hum and Hum.Parent then
        Hum.PlatformStand = false
        Hum.AutoRotate    = true
        pcall(function() Hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    for part, props in pairs(savedParts) do
        if part and part.Parent then
            part.CanCollide = props.CanCollide
            part.Massless   = props.Massless
        end
    end
    if Root and Root.Parent then
        Root.AssemblyLinearVelocity  = Vector3.zero
        Root.AssemblyAngularVelocity = Vector3.zero
        safeTeleport(oldPos)
    end
    Flags.SelfFlinging = false
end

local function FlingAll()
    task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildWhichIsA("Humanoid")
                if hum and hum.Health > 0 then
                    task.spawn(SHubFling, p)
                    task.wait(0.08)
                end
            end
        end
    end)
end

local function toggleTouchFling(enable)
    Flags.TouchFling = enable
    updateCharacter()

    if enable then
        Flags.SelfFlinging = true
        if Conns.TouchFling then
            pcall(function() task.cancel(Conns.TouchFling) end)
            Conns.TouchFling = nil
        end
        Conns.TouchFling = task.spawn(function()
            local movel = 0.1
            while Flags.TouchFling do
                updateCharacter()
                if not (Char and Root and Hum and Hum.Health > 0) then
                    task.wait()
                else
                    for _, part in ipairs(Char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                    RunService.Heartbeat:Wait()
                    local vel = Root.AssemblyLinearVelocity
                    Root.AssemblyLinearVelocity = vel * 9e8 + Vector3.new(0, 9e8, 0)
                    RunService.RenderStepped:Wait()
                    if Char and Char.Parent and Root and Root.Parent then
                        Root.AssemblyLinearVelocity = vel
                    end
                    RunService.Stepped:Wait()
                    if Char and Char.Parent and Root and Root.Parent then
                        Root.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0)
                        movel = movel * -1
                    end
                end
            end
        end)
    else
        Flags.SelfFlinging = false
        if Conns.TouchFling then
            pcall(function() task.cancel(Conns.TouchFling) end)
            Conns.TouchFling = nil
        end
        updateCharacter()
        if Char then
            for _, part in ipairs(Char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
        if Root then
            Root.AssemblyLinearVelocity  = Vector3.zero
            Root.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

--==============================================================
-- Protect (bloquea balas / cuchillo del murderer al target)
--==============================================================
local function toggleProtect(enable)
    Flags.Protect = enable
    if Conns.Protect then Conns.Protect:Disconnect() Conns.Protect = nil end
    if not enable then return end
    if not Selected.Name then Flags.Protect = false return end

    Conns.Protect = RunService.Heartbeat:Connect(function()
        if not Flags.Protect or not Selected.Name then return end
        if Flags.SelfFlinging then return end
        updateCharacter()
        if not (Char and Root and Hum and Hum.Health > 0) then return end

        local ally = Players:FindFirstChild(Selected.Name)
                if not ally then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Name == Selected.Name or p.DisplayName == Selected.Name then
                    ally = p
                    break
                end
            end
        end
        if not ally or ally == LocalPlayer or not ally.Character then return end

        local aChar = ally.Character
        local aHum  = aChar:FindFirstChildWhichIsA("Humanoid")
        local aRoot = aChar:FindFirstChild("HumanoidRootPart")
        if not aHum or not aRoot or aHum.Health <= 0 then return end

        for _, part in ipairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end

        local blockingShot = false

        local sheriff = getSheriffPlayer()
        if sheriff and sheriff.Character and sheriff ~= ally then
            local sChar = sheriff.Character
            local sRoot = sChar:FindFirstChild("HumanoidRootPart")
            local sHum  = sChar:FindFirstChildWhichIsA("Humanoid")
            if sRoot and sHum and sHum.Health > 0 then
                local origin = sRoot.Position
                local look   = sRoot.CFrame.LookVector
                for _, t in ipairs(sChar:GetChildren()) do
                    if t:IsA("Tool") then
                        local n = t.Name:lower()
                        if n:find("gun") or n:find("pistol") or n:find("revolver") then
                            local handle = t:FindFirstChild("Handle")
                                or t:FindFirstChildWhichIsA("BasePart")
                            if handle then
                                origin = handle.Position
                                look   = handle.CFrame.LookVector
                            end
                            break
                        end
                    end
                end
                local toAlly = aRoot.Position - origin
                local proj   = look * math.max(0, toAlly:Dot(look))
                local closest = origin + proj
                if (closest - aRoot.Position).Magnitude <= 6 and toAlly:Dot(look) > 0 then
                    blockingShot = true
                    local dir = closest - origin
                    if dir.Magnitude > 1 then
                        local blockPos = closest - dir.Unit * 2.2
                        safeTeleport(CFrame.new(blockPos, blockPos + look))
                    end
                end
            end
        end

        if not blockingShot then
            local murderer = getMurdererPlayer()
            if murderer and murderer.Character and murderer ~= ally then
                local mChar = murderer.Character
                local mRoot = mChar:FindFirstChild("HumanoidRootPart")
                local mHum  = mChar:FindFirstChildWhichIsA("Humanoid")
                if mRoot and mHum and mHum.Health > 0 then
                    local hasKnife = false
                                      for _, t in ipairs(mChar:GetChildren()) do
                        if t:IsA("Tool") and isKnifeTool(t) then
                            hasKnife = true
                            break
                        end
                    end
                    local dist = (mRoot.Position - aRoot.Position).Magnitude
                    if hasKnife and dist <= 12 then
                        blockingShot = true
                        local mid = mRoot.Position:Lerp(aRoot.Position, 0.45)
                        safeTeleport(CFrame.new(mid + Vector3.new(0, 1, 0), mRoot.Position))
                    end
                end
            end
        end

                if not blockingShot then
            local distToAlly = (Root.Position - aRoot.Position).Magnitude
            if distToAlly > 8 then
                safeTeleport(aRoot.CFrame * CFrame.new(0, 0, 2.5))
            end
        end
    end)
end

--==============================================================
-- Grab Gun / Coins
--==============================================================
local function GrabGun()
    updateCharacter()
    if not (Char and Root) then return end   -- ✅ chequeo explícito
    local gun = Workspace:FindFirstChild("GunDrop", true)
    if not gun then return end
    local gunPart = gun:IsA("BasePart") and gun
        or gun:FindFirstChildWhichIsA("BasePart", true)
    if not gunPart then return end

    if type(firetouchinterest) == "function" then
        pcall(function()
            firetouchinterest(Root, gunPart, 0)
            task.wait(0.03)
            firetouchinterest(Root, gunPart, 1)
        end)
    else
        safeTeleport(gunPart.CFrame * CFrame.new(0, 2, 0))
    end
end

--==============================================================
-- Coin farm = misma lógica open-source (Octree embebido, SIN HttpGet)
--==============================================================
local function CreateFarmOctree()
    local MAX_SUB_REGIONS = 4
    local DEFAULT_TOP_REGION_SIZE = 512

    local function IsPointInBox(point, boxCenter, boxSize)
        local half = boxSize / 2
        return point.X >= boxCenter.X - half and point.X <= boxCenter.X + half
            and point.Y >= boxCenter.Y - half and point.Y <= boxCenter.Y + half
            and point.Z >= boxCenter.Z - half and point.Z <= boxCenter.Z + half
    end

    local function RoundTo(x, mult)
        return math.round(x / mult) * mult
    end

    local function SwapRemove(tbl, index)
        local n = #tbl
        tbl[index] = tbl[n]
        tbl[n] = nil
    end

    local function CountNodesInRegion(region)
        if region.Nodes then
            return #region.Nodes
        end
        local n = 0
        for _, subRegion in ipairs(region.Regions) do
            n += CountNodesInRegion(subRegion)
        end
        return n
    end

    local Octree = {}
    Octree.__index = Octree

    local function GetTopRegion(self, position, create)
        local size = self.Size
        local origin = Vector3.new(RoundTo(position.X, size), RoundTo(position.Y, size), RoundTo(position.Z, size))
        local region = self.Regions[origin]
        if not region and create then
            region = {
                Regions = {},
                Level = 1,
                Size = size,
                Radius = math.sqrt(size * size + size * size + size * size),
                Center = origin,
            }
            table.freeze(region)
            self.Regions[origin] = region
        end
        return region
    end

    function Octree:ClearAllNodes()
        table.clear(self.Regions)
    end

    function Octree:ForEachNode()
        local function GetNodes(regions)
            for _, region in regions or self.Regions do
                local nodes = region.Nodes
                if nodes then
                    for _, node in nodes do
                        coroutine.yield(node)
                    end
                else
                    GetNodes(region.Regions)
                end
            end
        end
        return coroutine.wrap(GetNodes)
    end

    function Octree:FindFirstNode(object)
        for node in self:ForEachNode() do
            if node.Object == object then
                return node
            end
        end
        return nil
    end

    function Octree:_getRegion(maxLevel, position)
        local selfRef = self
        local function GetRegion(regionParent, regions, level)
            local region = nil
            for _, r in regions do
                if IsPointInBox(position, r.Center, r.Size) then
                    region = r
                    break
                end
            end
            if not region then
                local size = selfRef.Size / (2 ^ (level - 1))
                local origin
                if regionParent then
                    origin = regionParent.Center
                else
                    origin = Vector3.new(RoundTo(position.X, size), RoundTo(position.Y, size), RoundTo(position.Z, size))
                end
                local center = origin
                if regionParent then
                    center += Vector3.new(
                        position.X > origin.X and size / 2 or -size / 2,
                        position.Y > origin.Y and size / 2 or -size / 2,
                        position.Z > origin.Z and size / 2 or -size / 2
                    )
                end
                local newRegion = {
                    Regions = {},
                    Level = level,
                    Size = size,
                    Radius = math.sqrt(size * size + size * size + size * size),
                    Center = center,
                    Parent = regionParent,
                    Nodes = level == MAX_SUB_REGIONS and {} or nil,
                }
                table.freeze(newRegion)
                table.insert(regions, newRegion)
                region = newRegion
            end
            if level == maxLevel then
                return region
            end
            return GetRegion(region, region.Regions, level + 1)
        end
        local startRegion = GetTopRegion(self, position, true)
        return GetRegion(startRegion, startRegion.Regions, 2)
    end

    function Octree:CreateNode(position, object)
        local region = self:_getRegion(MAX_SUB_REGIONS, position)
        local node = {
            Region = region,
            Position = position,
            Object = object,
        }
        if region.Nodes then
            table.insert(region.Nodes, node)
        end
        return node
    end

    function Octree:RemoveNode(node)
        if not node or not node.Region then return end
        local nodes = node.Region.Nodes
        if not nodes then
            node.Region = nil
            return
        end
        local index = table.find(nodes, node)
        if index then
            SwapRemove(nodes, index)
        end
        if #nodes == 0 then
            local region = node.Region
            while region do
                local parent = region.Parent
                if parent then
                    if CountNodesInRegion(region) == 0 then
                        local regionIndex = table.find(parent.Regions, region)
                        if regionIndex then
                            SwapRemove(parent.Regions, regionIndex)
                        end
                    end
                end
                region = parent
            end
        end
        node.Region = nil
    end

    local function GetRegionsInRadius(self, position, radius)
        local regionsFound = {}
        local function ScanRegions(regions)
            for _, region in ipairs(regions) do
                local distance = (position - region.Center).Magnitude
                if distance < (radius + region.Radius) then
                    if region.Nodes then
                        table.insert(regionsFound, region)
                    else
                        ScanRegions(region.Regions)
                    end
                end
            end
        end
        local startRegions = {}
        local size = self.Size
        local maxOffset = math.ceil(radius / size)
        if radius < self.Size then
            for i = 0, 26 do
                local x = i % 3 - 1
                local y = math.floor(i / 9) - 1
                local z = math.floor(i / 3) % 3 - 1
                local offset = Vector3.new(x * radius, y * radius, z * radius)
                local startRegion = GetTopRegion(self, position + offset, false)
                if startRegion and not startRegions[startRegion] then
                    startRegions[startRegion] = true
                    ScanRegions(startRegion.Regions)
                end
            end
        elseif maxOffset <= 3 then
            for x = -maxOffset, maxOffset do
                for y = -maxOffset, maxOffset do
                    for z = -maxOffset, maxOffset do
                        local offset = Vector3.new(x * size, y * size, z * size)
                        local startRegion = GetTopRegion(self, position + offset, false)
                        if startRegion and not startRegions[startRegion] then
                            startRegions[startRegion] = true
                            ScanRegions(startRegion.Regions)
                        end
                    end
                end
            end
        else
            for _, region in self.Regions do
                local distance = (position - region.Center).Magnitude
                if distance < (radius + region.Radius) then
                    ScanRegions(region.Regions)
                end
            end
        end
        return regionsFound
    end

    function Octree:SearchRadius(position, radius)
        local nodes = {}
        local regions = GetRegionsInRadius(self, position, radius)
        for _, region in ipairs(regions) do
            if region.Nodes then
                for _, node in ipairs(region.Nodes) do
                    if (node.Position - position).Magnitude < radius then
                        table.insert(nodes, node)
                    end
                end
            end
        end
        return nodes
    end

    function Octree:GetNearest(position, radius, maxNodes)
        local nodes = self:SearchRadius(position, radius)
        table.sort(nodes, function(n0, n1)
            return (n0.Position - position).Magnitude < (n1.Position - position).Magnitude
        end)
        if maxNodes and #nodes > maxNodes then
            local out = {}
            for i = 1, maxNodes do
                out[i] = nodes[i]
            end
            return out
        end
        return nodes
    end

    return setmetatable({
        Size = DEFAULT_TOP_REGION_SIZE,
        Regions = {},
    }, Octree)
end

local FarmRT = {
    walkspeed = 29,
    radius = 400,
    octree = CreateFarmOctree(),
    coinContainer = nil,
    touchedCoins = {},
    positionChangeConnections = {},
    Added = nil,
    Removing = nil,
    waitNextRound = false, -- tras bolsa llena: no farm hasta nueva partida
}

local function farmLoadOctree()
    if not FarmRT.octree then
        FarmRT.octree = CreateFarmOctree()
    end
    return true
end

local function farmDisconnect(conn)
    if conn and typeof(conn) == "RBXScriptConnection" then
        pcall(function() conn:Disconnect() end)
    end
end

local function farmCleanUp()
    for _, connection in pairs(FarmRT.positionChangeConnections) do
        farmDisconnect(connection)
    end
    farmDisconnect(FarmRT.Added)
    farmDisconnect(FarmRT.Removing)
    table.clear(FarmRT.touchedCoins)
    table.clear(FarmRT.positionChangeConnections)
    FarmRT.Added = nil
    FarmRT.Removing = nil
    if FarmRT.octree then
        pcall(function() FarmRT.octree:ClearAllNodes() end)
    end
end

local function farmGetMap()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name == "Spawns" and v.Parent and v.Parent.Name ~= "Lobby" then
            return v.Parent
        end
    end
    return nil
end

local function isCoinTouched(coin)
    return FarmRT.touchedCoins[coin] == true
end

local function markCoinAsTouched(coin)
    if not coin then return end
    FarmRT.touchedCoins[coin] = true
    if FarmRT.octree then
        pcall(function()
            local node = FarmRT.octree:FindFirstNode(coin)
            if node then FarmRT.octree:RemoveNode(node) end
        end)
    end
end

local function setupTouchTracking(coin)
    local touchInterest = coin:FindFirstChildWhichIsA("TouchTransmitter")
    if not touchInterest then return end
    local connection
    connection = touchInterest.AncestryChanged:Connect(function(_, parent)
        if parent == nil then
            markCoinAsTouched(coin)
            farmDisconnect(connection)
        end
    end)
    FarmRT.positionChangeConnections[coin] = connection
end

local function setupPositionTracking(coin, lastY)
    local connection
    connection = coin:GetPropertyChangedSignal("Position"):Connect(function()
        if not coin or not coin.Parent then
            farmDisconnect(connection)
            return
        end
        local currentY = coin.Position.Y
        if lastY and lastY ~= currentY then
            markCoinAsTouched(coin)
            farmDisconnect(connection)
            pcall(function() coin:Destroy() end)
        end
    end)
    FarmRT.positionChangeConnections[coin] = connection
end

-- MISMA función que el script de referencia
local function moveToPositionSlowly(targetPosition, duration)
    updateCharacter()
    local char = Char or LocalPlayer.Character
    if not char then return end
    local primary = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
    if not primary then return end

    local startPosition = primary.Position
    local startTime = tick()
    duration = math.max(duration or 0.5, 0.2)

    -- si hay octree, re-apunta al más cercano actual (igual que el original)
    if FarmRT.octree then
        pcall(function()
            local nearestNode = FarmRT.octree:GetNearest(primary.Position, FarmRT.radius, 1)[1]
            if nearestNode then
                local closestCoin = nearestNode.Object
                if closestCoin and not isCoinTouched(closestCoin) then
                    targetPosition = closestCoin.Position
                end
            end
        end)
    end

    while Flags.AutoFarmCoins do
        char = LocalPlayer.Character
        if not char then break end
        primary = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
        if not primary then break end

        local elapsedTime = tick() - startTime
        local alpha = math.min(elapsedTime / duration, 1)
        char:PivotTo(CFrame.new(startPosition:Lerp(targetPosition, alpha)))

        if alpha >= 1 then
            task.wait(0.2)
            break
        end
        task.wait()
    end
end

local function populateOctree()
    if not FarmRT.coinContainer then return end
    if FarmRT.octree then
        pcall(function() FarmRT.octree:ClearAllNodes() end)
    end

    for _, descendant in pairs(FarmRT.coinContainer:GetDescendants()) do
        if descendant:IsA("TouchTransmitter") then
            local parentCoin = descendant.Parent
            if parentCoin and not isCoinTouched(parentCoin) then
                if FarmRT.octree then
                    pcall(function()
                        FarmRT.octree:CreateNode(parentCoin.Position, parentCoin)
                    end)
                end
                setupTouchTracking(parentCoin)
                if parentCoin:IsA("BasePart") then
                    setupPositionTracking(parentCoin, parentCoin.Position.Y)
                end
            end
        end
    end

    farmDisconnect(FarmRT.Added)
    farmDisconnect(FarmRT.Removing)

    FarmRT.Added = FarmRT.coinContainer.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("TouchTransmitter") then
            local parentCoin = descendant.Parent
            if parentCoin and not isCoinTouched(parentCoin) then
                if FarmRT.octree then
                    pcall(function()
                        FarmRT.octree:CreateNode(parentCoin.Position, parentCoin)
                    end)
                end
                setupTouchTracking(parentCoin)
                if parentCoin:IsA("BasePart") then
                    setupPositionTracking(parentCoin, parentCoin.Position.Y)
                end
            end
        end
    end)

    FarmRT.Removing = FarmRT.coinContainer.DescendantRemoving:Connect(function(descendant)
        if descendant:IsA("TouchTransmitter") and descendant.Parent and descendant.Parent.Name == "Coin_Server" then
            markCoinAsTouched(descendant.Parent)
        end
    end)
end

-- MISMA comprobación de bolsa que el script
local function IsBagFull()
    -- SOLO bolsa de monedas (no al activar el toggle)
    local ok, result = pcall(function()
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then return false end
        local main = playerGui:FindFirstChild("MainGUI")
        if not main then return false end

        local gameGui = main:FindFirstChild("Game")
        if not gameGui then return false end
        local bags = gameGui:FindFirstChild("CoinBags")
        if not bags then return false end

        -- Contador de monedas de la bolsa
        local container = bags:FindFirstChild("Container")
        if container then
            for _, token in ipairs(container:GetChildren()) do
                local coinsLabel = token:FindFirstChild("Coins", true)
                if not coinsLabel then
                    local cf = token:FindFirstChild("CurrencyFrame", true)
                    coinsLabel = cf and (cf:FindFirstChild("Coins", true) or (cf:FindFirstChild("Icon") and cf.Icon:FindFirstChild("Coins")))
                end
                if coinsLabel and (coinsLabel:IsA("TextLabel") or coinsLabel:IsA("TextButton")) then
                    local n = tonumber(coinsLabel.Text)
                    if n then
                        local limit = 50 -- siempre 50 (bolsa llena)
                        if n >= limit then return true end
                    end
                end
                -- "Full!" solo dentro de CoinBags
                for _, d in ipairs(token:GetDescendants()) do
                    if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
                        local t = (d.Text or ""):lower()
                        if t:find("full", 1, true) then
                            return true
                        end
                    end
                end
            end
        end

            -- FullBagIcon solo si está bajo CoinBags / Game
        local fullIcon = bags:FindFirstChild("FullBagIcon", true)
            or gameGui:FindFirstChild("FullBagIcon", true)
        if fullIcon and fullIcon:IsA("GuiObject") and fullIcon.Visible then
            return true
        end

        return false
    end)
    return ok and result == true
end

local function ResetCharacterForFullBag()
    updateCharacter()
    FarmRT.waitNextRound = true -- no farm en lobby; espera siguiente partida
    farmCleanUp()
    pcall(function()
        if ShowToast then
            ShowToast("Bolsa llena — reset. Esperando siguiente partida...", CONFIG.WARNING, 3)
        end
    end)
    pcall(function()
        if Hum then Hum.Health = 0 end
    end)
    pcall(function()
        if Char then Char:BreakJoints() end
    end)
    pcall(function()
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Dead) end
    end)
end

local function isPlayerInRound()
    -- Alive attribute (MM2)
    if LocalPlayer:GetAttribute("Alive") == true then
        return true
    end
    -- MainGUI timer visible
    local ok, inRound = pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local main = pg and pg:FindFirstChild("MainGUI")
        if not main then return false end
        local gameGui = main:FindFirstChild("Game")
        if not gameGui then return false end
        local timer = gameGui:FindFirstChild("Timer")
        if timer and timer:IsA("GuiObject") and timer.Visible then
            return true
        end
        local xp = gameGui:FindFirstChild("EarnedXP")
        if xp and xp:IsA("GuiObject") and xp.Visible then
            return true
        end
        return false
    end)
    if ok and inRound then return true end

    -- mapa con CoinContainer / Spawns (partida cargada)
    if farmGetMap and farmGetMap() then
        local map = farmGetMap()
        if map and map:FindFirstChild("CoinContainer") then
            -- en lobby no suele haber CoinContainer del mapa de ronda
            if LocalPlayer:GetAttribute("Alive") ~= false then
                return true
            end
        end
    end
    return false
end

local function waitForNextRoundIfNeeded()
    if not FarmRT.waitNextRound then return end
    pcall(function()
        if ShowToast then
            ShowToast("Esperando siguiente partida...", CONFIG.INFO, 2)
        end
    end)
    -- espera a salir del estado actual y entrar en ronda nueva
    local timeout = tick() + 180
    while Flags.AutoFarmCoins and tick() < timeout do
        -- primero espera a NO estar en ronda (lobby / entre partidas)
        if not isPlayerInRound() then
            break
        end
        task.wait(0.5)
    end
    while Flags.AutoFarmCoins and tick() < timeout do
        if isPlayerInRound() and LocalPlayer:GetAttribute("Alive") == true then
            -- nueva partida
            FarmRT.waitNextRound = false
            table.clear(FarmRT.touchedCoins)
            pcall(function()
                if ShowToast then
                    ShowToast("Partida detectada — farm ON", CONFIG.SUCCESS, 2)
                end
            end)
            task.wait(1.2) -- deja spawnear monedas
            return
        end
        task.wait(0.5)
    end
    -- timeout: reanuda igual
    FarmRT.waitNextRound = false
end

-- Durante autofarm: Murder → mata a todos | Sheriff → mata al murder
local function equipKnife()
    updateCharacter()
    if not (Char and Hum) then return nil end
    local knife = Char:FindFirstChildOfClass("Tool")
    if isKnifeTool(knife) then return knife end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and isKnifeTool(tool) then
                pcall(function() Hum:EquipTool(tool) end)
                task.wait(0.08)
                return tool
            end
        end
    end
    return nil
end

local function isGunTool(t)
    if not t then return false end
    local n = t.Name:lower()
    return n:find("gun") or n:find("pistol") or n:find("revolver") or n:find("sheriff")
end

local function equipGun()
    updateCharacter()
    if not (Char and Hum) then return nil end
    local gun = Char:FindFirstChildOfClass("Tool")
    if isGunTool(gun) then return gun end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and isGunTool(tool) then
                pcall(function() Hum:EquipTool(tool) end)
                task.wait(0.08)
                return tool
            end
        end
    end
    return nil
end

local lastFarmCombat = 0
local function farmRoleCombat()
    if not Flags.AutoFarmCoins then return end
    if not Flags.FarmAutoKill then return end -- toggle: solo monedas si está off
    if tick() - lastFarmCombat < 0.15 then return end
    lastFarmCombat = tick()

    updateCharacter()
    if not (Char and Root and Hum and Hum.Health > 0) then return end

    local role = normalizeRole(getMyRole())
    -- también por tool por si el remote de roles falla
    local _, isKnife, isGun = hasWeaponEquipped()
    local asMurder = isMurdererRole(role) or isKnife
    local asSheriff = isSheriffRole(role) or (isGun and not isKnife)

    -- Murder: NO matar hasta tener la bolsa llena (prioridad monedas)
    if asMurder then
        if not IsBagFull() then
            return
        end
        local knife = equipKnife()
        if not knife then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if not Flags.AutoFarmCoins then break end
            if plr ~= LocalPlayer and isTrulyAlive(plr) then
                local tChar = plr.Character
                local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart")
                    or tChar:FindFirstChild("Head"))
                local tHum = tChar and tChar:FindFirstChildWhichIsA("Humanoid")
                if tRoot and tHum and tHum.Health > 0 then
                    pcall(function()
                        Root.AssemblyLinearVelocity = Vector3.zero
                        Root.CFrame = tRoot.CFrame * CFrame.new(0, 0.2, 1.5)
                    end)
                    pcall(function() knife:Activate() end)
                    task.wait(0.03)
                    pcall(function() knife:Activate() end)
                    task.wait(0.02)
                end
            end
        end
        return
    end

    if asSheriff or isSheriffRole(role) then
        -- Sheriff: primero monedas; solo dispara con bolsa llena
        if not IsBagFull() then
            return
        end
        local gun = equipGun()
        if not gun then return end
        local murder = getMurdererPlayer() or getMurdererFast()
        if not murder or not isTrulyAlive(murder) then return end

        -- Prioridad al murder: varios intentos (no se va a monedas al instante)
        for attempt = 1, 8 do
            if not Flags.AutoFarmCoins then break end
            if not isTrulyAlive(murder) then break end

            updateCharacter()
            if not (Root and Hum and Hum.Health > 0) then break end

            gun = equipGun() or gun
            local tChar = murder.Character
            if not tChar then break end
            local tRoot = tChar:FindFirstChild("HumanoidRootPart")
                or tChar:FindFirstChild("Head")
            local tHead = tChar:FindFirstChild("Head")
                or tChar:FindFirstChild("UpperTorso")
                or tRoot
            if not tRoot then break end

            local tHum = tChar:FindFirstChildWhichIsA("Humanoid")
            local vel = tRoot.AssemblyLinearVelocity or Vector3.zero
            local predicted = (tHead and tHead.Position or tRoot.Position) + vel * 0.1

            pcall(function()
                Root.AssemblyLinearVelocity = Vector3.zero
                -- mira al murder y se queda cerca
                local pos = tRoot.Position + (tRoot.CFrame.LookVector * -5) + Vector3.new(0, 1.5, 0)
                Root.CFrame = CFrame.lookAt(pos, predicted)
            end)

            pcall(function()
                local cam = Workspace.CurrentCamera
                cam.CFrame = CFrame.new(cam.CFrame.Position, predicted)
            end)

            if gun then
                pcall(function() gun:Activate() end)
                task.wait(0.07)
                pcall(function() gun:Activate() end)
            end

            -- VirtualUser click por si Activate no basta
            pcall(function()
                VirtualUser:Button1Down(Vector2.new(0, 0))
                task.wait(0.04)
                VirtualUser:Button1Up(Vector2.new(0, 0))
            end)

            task.wait(0.12)
            if tHum and tHum.Health <= 0 then break end
        end
    end
end

-- MISMA CollectCoins, controlada por Flags.AutoFarmCoins
local function CollectCoins()

    local map = farmGetMap()
    if not map then return end
    FarmRT.coinContainer = map:FindFirstChild("CoinContainer")
    if not FarmRT.coinContainer then return end

    farmLoadOctree()
    populateOctree()

    while Flags.AutoFarmCoins do
        if IsBagFull() then
            -- Si FarmAutoKill: combat por rol, luego reset
            if Flags.FarmAutoKill then
                local roleNow = normalizeRole(getMyRole())
                if isMurdererRole(roleNow) then
                    pcall(function()
                        if ShowToast then
                            ShowToast("Bolsa llena — eliminando a todos...", CONFIG.DANGER, 2)
                        end
                    end)
                    pcall(farmRoleCombat)
                    pcall(KillAllWithKnife)
                    task.wait(0.4)
                elseif isSheriffRole(roleNow) then
                    pcall(function()
                        if ShowToast then
                            ShowToast("Bolsa llena — buscando al murder...", CONFIG.WARNING, 2)
                        end
                    end)
                    pcall(farmRoleCombat)
                    task.wait(0.5)
                    pcall(farmRoleCombat)
                    task.wait(0.4)
                end
            end
            ResetCharacterForFullBag()
            task.wait(3) -- espera respawn
            break
        end

        -- Combat por rol solo aplica con bolsa llena (farmRoleCombat lo comprueba)
        pcall(farmRoleCombat)

        updateCharacter()
        local char = LocalPlayer.Character
        if not char then break end
        local primary = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
        if not primary then break end

        local closestCoin = nil
        if FarmRT.octree then
            local ok, nearestNode = pcall(function()
                return FarmRT.octree:GetNearest(primary.Position, FarmRT.radius, 1)[1]
            end)
            if ok and nearestNode then
                closestCoin = nearestNode.Object
            end
        end

        -- fallback sin octree: más cercana en container
        if not closestCoin then
            local bestDist = math.huge
            for _, d in ipairs(FarmRT.coinContainer:GetDescendants()) do
                if d:IsA("BasePart") and d.Transparency < 1 and not isCoinTouched(d) then
                    local dist = (primary.Position - d.Position).Magnitude
                    if dist < bestDist and dist < FarmRT.radius then
                        bestDist = dist
                        closestCoin = d
                    end
                end
            end
        end

        if closestCoin and not isCoinTouched(closestCoin) and closestCoin.Parent then
            local targetPosition = closestCoin.Position
            local duration = (primary.Position - targetPosition).Magnitude / FarmRT.walkspeed
            moveToPositionSlowly(targetPosition, duration)
            markCoinAsTouched(closestCoin)
            task.wait(0.2)
        else
            task.wait(0.5)
            -- re-populate por si spawnean más
            if FarmRT.coinContainer and FarmRT.coinContainer.Parent then
                populateOctree()
            else
                break
            end
        end
    end

    farmCleanUp()
end

local function farmCoinsOnce()
    if not Flags.AutoFarmCoins then return end

    -- Tras bolsa llena: no farmear en lobby; esperar siguiente partida
    if FarmRT.waitNextRound then
        waitForNextRoundIfNeeded()
        return
    end

    updateCharacter()
    if not (Char and Root and Hum and Hum.Health > 0) then return end

    if IsBagFull() then
        if Flags.FarmAutoKill then
            local roleNow = normalizeRole(getMyRole())
            if isMurdererRole(roleNow) then
                pcall(function()
                    if ShowToast then
                        ShowToast("Bolsa llena — eliminando a todos...", CONFIG.DANGER, 2)
                    end
                end)
                pcall(farmRoleCombat)
                pcall(KillAllWithKnife)
                task.wait(0.4)
            elseif isSheriffRole(roleNow) then
                pcall(function()
                    if ShowToast then
                        ShowToast("Bolsa llena — buscando al murder...", CONFIG.WARNING, 2)
                    end
                end)
                pcall(farmRoleCombat)
                task.wait(0.5)
                pcall(farmRoleCombat)
                task.wait(0.4)
            end
        end
        ResetCharacterForFullBag()
        waitForNextRoundIfNeeded()
        return
    end

    pcall(farmRoleCombat)
    CollectCoins()

    if Flags.AutoFarmCoins and IsBagFull() then
        if Flags.FarmAutoKill then
            local roleNow = normalizeRole(getMyRole())
            if isMurdererRole(roleNow) then
                pcall(KillAllWithKnife)
                task.wait(0.4)
            elseif isSheriffRole(roleNow) then
                pcall(farmRoleCombat)
                task.wait(0.5)
            end
        end
        ResetCharacterForFullBag()
        waitForNextRoundIfNeeded()
    end
end

local function resolveSelectedTarget()
    if Selected.UserId then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.UserId == Selected.UserId then
                Selected.Name = p.Name
                return p
            end
        end
    end
    if Selected.Name then
        local p = Players:FindFirstChild(Selected.Name)
        if p then
            Selected.UserId = p.UserId
            return p
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Name == Selected.Name or plr.DisplayName == Selected.Name then
                Selected.Name   = plr.Name
                Selected.UserId = plr.UserId
                return plr
            end
        end
    end
    return nil
end
--==============================================================
-- Loop Fling
--==============================================================
local function stopLoopFling()
    Flags.LoopFling     = false
    Flags.SelfFlinging  = false
    if Conns.LoopFling then
        pcall(function()
            if typeof(Conns.LoopFling) == "RBXScriptConnection" then
                Conns.LoopFling:Disconnect()
            else
                task.cancel(Conns.LoopFling)
            end
        end)
        Conns.LoopFling = nil
    end
    if Conns.LoopFlingBAV then
        pcall(function() Conns.LoopFlingBAV:Destroy() end)
        Conns.LoopFlingBAV = nil
    end
    updateCharacter()
    if Hum and Hum.Parent then
        Hum.PlatformStand = false
        Hum.AutoRotate    = true
    end
    if Char then
        for _, part in ipairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
                part.Massless   = false
            end
        end
    end
    if Root and Root.Parent then
        Root.AssemblyLinearVelocity  = Vector3.zero
        Root.AssemblyAngularVelocity = Vector3.zero
    end
end

UIRefs.startLoopFling = function()
    local target = resolveSelectedTarget()
    if not target or target == LocalPlayer then
        Flags.LoopFling = true
        return
    end
    Selected.Name   = target.Name
    Selected.UserId = target.UserId

    if Conns.LoopFling then Conns.LoopFling:Disconnect() Conns.LoopFling = nil end
    if Conns.LoopFlingBAV then
        pcall(function() Conns.LoopFlingBAV:Destroy() end)
        Conns.LoopFlingBAV = nil
    end

    Flags.LoopFling    = true
    Flags.SelfFlinging = true
    updateCharacter()
    if not (Char and Hum and Root) then return end

    for _, part in ipairs(Char:GetDescendants()) do
        if part:IsA("BasePart") then
            if part == Root then
                part.CanCollide = true
                part.Massless   = false
            else
                part.CanCollide = false
                part.Massless   = true
            end
        end
    end
    Hum.PlatformStand = true
    Hum.AutoRotate    = false

    local function ensureBAV()
        if not Root or not Root.Parent then return end
        if Conns.LoopFlingBAV and Conns.LoopFlingBAV.Parent == Root then return end
        if Conns.LoopFlingBAV then
            pcall(function() Conns.LoopFlingBAV:Destroy() end)
        end
        Conns.LoopFlingBAV = Instance.new("BodyAngularVelocity")
        Conns.LoopFlingBAV.Name            = "LoopFlingBAV"
        Conns.LoopFlingBAV.MaxTorque       = Vector3.new(math.huge, math.huge, math.huge)
        Conns.LoopFlingBAV.P               = math.huge
        Conns.LoopFlingBAV.AngularVelocity = Vector3.new(0, 99999, 0)
        Conns.LoopFlingBAV.Parent          = Root
    end
    ensureBAV()

    local movel      = 0.1
    local FLING_TIME = 1.6
    local MAP_WAIT   = 0.35

    Conns.LoopFling = task.spawn(function()
        while Flags.LoopFling do
            local flingUntil = tick() + FLING_TIME
            while Flags.LoopFling and tick() < flingUntil do
                local target2 = resolveSelectedTarget()
                if target2 and target2.Character then
                    local tRoot = target2.Character:FindFirstChild("HumanoidRootPart")
                        or target2.Character:FindFirstChild("Head")
                    local tHum = target2.Character:FindFirstChildWhichIsA("Humanoid")
                    if tRoot and (not tHum or tHum.Health > 0) then
                        updateCharacter()
                        if Root and Root.Parent and Hum and Hum.Parent and Hum.Health > 0 then
                            Hum.PlatformStand = true
                            Hum.AutoRotate    = false
                            Root.CanCollide   = true
                            Root.Massless     = false
                            if Char then
                                for _, part in ipairs(Char:GetDescendants()) do
                                    if part:IsA("BasePart") and part ~= Root then
                                        part.CanCollide = false
                                        part.Massless   = true
                                    end
                                end
                            end
                            ensureBAV()
                            local targetVel = tRoot.AssemblyLinearVelocity
                            if typeof(targetVel) ~= "Vector3" then
                                targetVel = tRoot.Velocity or Vector3.zero
                            end
                            local speed = targetVel.Magnitude
                            local predTime = 0.12
                            if speed > 40 then
                                predTime = 0.18
                            elseif speed > 20 then
                                predTime = 0.15
                            end

                            local yBoost = 0
                            if tHum then
                                local state = tHum:GetState()
                                if state == Enum.HumanoidStateType.Jumping
                                    or state == Enum.HumanoidStateType.Freefall
                                    or state == Enum.HumanoidStateType.Flying then
                                    predTime = predTime + 0.06
                                    yBoost = math.clamp(targetVel.Y * 0.05, -2, 4)
                                end
                            end
                            if targetVel.Y > 10 then
                                yBoost = yBoost + 1.2
                            elseif targetVel.Y < -20 then
                                yBoost = yBoost - 0.8
                            end

                            local predictedPos = tRoot.Position + (targetVel * predTime)
                                + Vector3.new(0, yBoost, 0)
                            Root.CFrame = CFrame.new(predictedPos + Vector3.new(0, 0.2, 0))
                            Root.AssemblyLinearVelocity = Vector3.new(
                                math.random(-60000, 60000),
                                math.random(35000, 65000),
                                math.random(-60000, 60000)
                            )
                            Root.AssemblyAngularVelocity = Vector3.new(
                                math.random(-20000, 20000),
                                99999,
                                math.random(-20000, 20000)
                            )
                            Root.AssemblyLinearVelocity = Root.AssemblyLinearVelocity
                                + Vector3.new(0, movel, 0)
                            movel = movel * -1
                        end
                    end
                end
                RunService.Heartbeat:Wait()
            end

            if not Flags.LoopFling then break end

            updateCharacter()
            if Conns.LoopFlingBAV then
                pcall(function() Conns.LoopFlingBAV:Destroy() end)
                Conns.LoopFlingBAV = nil
            end
            if Root and Root.Parent then
                Root.AssemblyLinearVelocity  = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end
            if Hum and Hum.Parent then
                Hum.PlatformStand = false
                Hum.AutoRotate    = true
            end
            pcall(teleportToMap)
            updateCharacter()
            if Root and Root.Parent then
                Root.AssemblyLinearVelocity  = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end
            task.wait(MAP_WAIT)
            if Flags.LoopFling then
                updateCharacter()
                if Char and Hum and Root then
                    Hum.PlatformStand = true
                    Hum.AutoRotate    = false
                    ensureBAV()
                end
            end
        end
    end)
end


--==============================================================
-- Loop Goto
--==============================================================
local function stopLoopGoto()
    Flags.LoopGoto = false
    if Conns.LoopGoto then
        Conns.LoopGoto:Disconnect()
        Conns.LoopGoto = nil
    end
end

UIRefs.startLoopGoto = function()
    if not Selected.Name then return end
    if Conns.LoopGoto then Conns.LoopGoto:Disconnect() Conns.LoopGoto = nil end
    Flags.LoopGoto = true

    Conns.LoopGoto = RunService.Heartbeat:Connect(function()
        if not Flags.LoopGoto or not Selected.Name then return end
        local target = Players:FindFirstChild(Selected.Name)
        if not target or not target.Character then return end

        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local tHum  = target.Character:FindFirstChildWhichIsA("Humanoid")
        updateCharacter()
        if not (tRoot and Root and Hum and Char and Hum.Health > 0) then return end
        if tHum and tHum.Health <= 0 then return end

        for _, part in ipairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
        safeTeleport(tRoot.CFrame * CFrame.new(0, 0, 2))
    end)
end

--==============================================================
-- Spectate
--==============================================================
local function stopSpectate()
    Flags.Spectating = false
    if Conns.Spectate then Conns.Spectate:Disconnect() Conns.Spectate = nil end
    local cam = Workspace.CurrentCamera
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then cam.CameraSubject = hum end
end

local function startSpectate()
    if not Selected.Name then return end
    local target = Players:FindFirstChild(Selected.Name)
    if not target then return end
    stopSpectate()
    Flags.Spectating = true

    Conns.Spectate = RunService.RenderStepped:Connect(function()
        if not Flags.Spectating then return end
        if not Selected.Name then stopSpectate() return end
        local t2 = Players:FindFirstChild(Selected.Name)
        if not t2 then stopSpectate() return end
        local hum = t2.Character and t2.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Parent then
            Workspace.CurrentCamera.CameraSubject = hum
        end
    end)
end

--==============================================================
-- Cleanup / Reapply
--==============================================================
local function cleanupConnections()
    local function dc(conn)
        if not conn then return end
        pcall(function()
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            else
                task.cancel(conn)
            end
        end)
    end

    dc(Conns.TouchFling);   Conns.TouchFling   = nil
    dc(Conns.Aimbot);       Conns.Aimbot       = nil
    dc(Conns.InfJump);      Conns.InfJump      = nil
    dc(Conns.Speed);        Conns.Speed        = nil
    dc(Conns.NameESP);      Conns.NameESP      = nil
    dc(Conns.Tracers);      Conns.Tracers      = nil
    dc(Conns.BoxESP);       Conns.BoxESP       = nil
    dc(Conns.Fullbright);   Conns.Fullbright   = nil
    dc(Conns.NoFog);        Conns.NoFog        = nil
    dc(Conns.Fly);          Conns.Fly          = nil
    dc(Conns.LoopFling);    Conns.LoopFling    = nil
    dc(Conns.Noclip);       Conns.Noclip       = nil
    dc(Conns.AntiFling);    Conns.AntiFling    = nil
    dc(Conns.AntiVoid);     Conns.AntiVoid     = nil
    dc(Conns.Protect);      Conns.Protect      = nil
    dc(Conns.CombatAimbot); Conns.CombatAimbot = nil
    dc(Conns.AutoShot);     Conns.AutoShot     = nil
    dc(Conns.KillAura);     Conns.KillAura     = nil
    dc(Conns.SilentAim);    Conns.SilentAim    = nil
    dc(Conns.LoopGoto);     Conns.LoopGoto     = nil

    if Conns.FlyBV then
        pcall(function() Conns.FlyBV:Destroy() end)
        Conns.FlyBV = nil
    end
    if Conns.LoopFlingBAV then
        pcall(function() Conns.LoopFlingBAV:Destroy() end)
        Conns.LoopFlingBAV = nil
    end
end

local function reapplyActiveFeatures()
    updateCharacter()
    if not (Char and Hum and Root) then return end

    if Flags.Speed        then toggleSpeed(true)        end
    if Flags.Fly          then toggleFly(true)          end
    if Flags.Noclip       then toggleNoclip(true)       end
    if Flags.AntiFling    then toggleAntiFling(true)    end
    if Flags.AntiVoid     then toggleAntiVoid(true)     end
    if Flags.InfiniteJump then toggleInfiniteJump(true) end
    if Flags.NameESP      then toggleNameESP(true)      end
    if Flags.BoxESP       then toggleBoxESP(true)       end
    if Flags.Tracers      then toggleTracers(true)      end
    if Flags.Fullbright   then toggleFullbright(true)   end
    if Flags.NoFog        then toggleNoFog(true)        end
    if Flags.TouchFling   then toggleTouchFling(true)   end
    if Flags.GunAimbot    then toggleGunAimbot(true)    end
    if Flags.CombatAimbot then toggleCombatAimbot(true) end
    if Flags.SilentAim    then toggleSilentAim(true)    end
    if Flags.AutoShot     then toggleAutoShot(true)     end
    if Flags.KillAura     then toggleKillAura(true)     end
    if Flags.LoopGoto and Selected.Name and UIRefs.startLoopGoto then
        UIRefs.startLoopGoto()
    end
    if Flags.LoopFling and Selected.Name and UIRefs.startLoopFling then
        UIRefs.startLoopFling()
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    cleanupConnections()
    Flags.SelfFlinging = false
    task.wait(0.5)
    updateCharacter()
    reapplyActiveFeatures()
end)

--==============================================================
-- Toast System
--==============================================================
local ToastHolder = Instance.new("Frame", Gui)
ToastHolder.Name = "Toasts"
ToastHolder.Size = UDim2.new(0, 260, 1, -40)
ToastHolder.Position = UDim2.new(1, -272, 0, 20)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 100

local ToastLayout = Instance.new("UIListLayout", ToastHolder)
ToastLayout.SortOrder          = Enum.SortOrder.LayoutOrder
ToastLayout.VerticalAlignment  = Enum.VerticalAlignment.Bottom
ToastLayout.Padding            = UDim.new(0, 8)

function ShowToast(message, color, duration)
    color    = color or Theme.ACCENT
    duration = duration or 2.5

    local toast = Instance.new("Frame", ToastHolder)
    toast.Size = UDim2.fromOffset(250, 44)
    toast.BackgroundColor3 = Color3.fromRGB(18, 18, 27)
    toast.BorderSizePixel = 0
    toast.ZIndex = 101
    toast.Position = UDim2.fromOffset(30, 0)
    toast.BackgroundTransparency = 1
    toast.LayoutOrder = math.floor(tick() * 1000)   -- ✅ orden garantizado
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", toast)
    stroke.Color = color
    stroke.Transparency = 0.35

    local accentBar = Instance.new("Frame", toast)
    accentBar.Size = UDim2.new(0, 3, 1, -12)
    accentBar.Position = UDim2.fromOffset(6, 6)
    accentBar.BackgroundColor3 = color
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 102
    Instance.new("UICorner", accentBar).CornerRadius = UDim.new(1, 0)

    local label = Instance.new("TextLabel", toast)
    label.Size = UDim2.new(1, -30, 1, 0)
    label.Position = UDim2.fromOffset(20, 0)
    label.BackgroundTransparency = 1
    label.Text = message
    label.TextColor3 = CONFIG.TEXT
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.ZIndex = 102

    TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 0,
    }):Play()

    task.delay(duration, function()
        TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quint,
            Enum.EasingDirection.In), {
            Position = UDim2.fromOffset(30, 0),
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
        task.delay(0.3, function() toast:Destroy() end)
    end)
end

local function playToggleSound(enabled)
    if not Flags.SoundToggles then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = enabled and "rbxassetid://6026984224"
            or "rbxassetid://6026984225"
        s.Volume = 0.25
        s.Parent = Gui
        s:Play()
        task.delay(0.5, function() s:Destroy() end)
    end)
end
--==============================================================
-- DASHBOARD
--==============================================================
CreateSection(Dashboard, "QUICK ACTIONS")

CreateActionButton(Dashboard, "Grab Gun",
    "Recoge el arma del mapa al instante.",
    "Grab",
    function() GrabGun() end)

CreateToggle(Dashboard, "Auto Grab Gun",
    "Recoge el arma automáticamente cuando aparece.",
    false,
    function(state) Flags.AutoGrabGun = state end)

task.spawn(function()
    while Gui.Parent do
        if Flags.AutoGrabGun then pcall(GrabGun) end
        task.wait(0.15)
    end
end)

CreateActionButton(Dashboard, "Teleport to Map",
    "Te lleva al mapa de la partida actual.",
    "TP",
    function() teleportToMap() end)

CreateActionButton(Dashboard, "Teleport to Lobby",
    "Te devuelve al lobby.",
    "TP",
    function() teleportToLobby() end)

CreateToggle(Dashboard, "Auto Farm Coins",
    "Solo se obtienen monedas. Bolsa llena = reinicio y a esperar la siguiente ronda.",
    false,
    function(state)
        Flags.AutoFarmCoins = state
        if state then
            -- al activar: NO resetear personaje; solo limpiar cache y farmear
            FarmRT.waitNextRound = false
            farmCleanUp()
            task.spawn(function()
                pcall(function()
                    if ShowToast then ShowToast("Auto Farm ON", CONFIG.SUCCESS, 2) end
                end)
                while Flags.AutoFarmCoins and Gui.Parent do
                    pcall(farmCoinsOnce)
                    task.wait(0.22)
                end
                farmCleanUp()
            end)
        else
            FarmRT.waitNextRound = false
            farmCleanUp()
            pcall(function()
                if ShowToast then ShowToast("Auto Farm OFF", CONFIG.DANGER, 1.5) end
            end)
        end
    end)

CreateToggle(Dashboard, "Farm Auto Kill",
    "During Auto Farm: Murder kills all / Sheriff kills murder after 50 coins. Off = coins only.",
    false,
    function(state)
        Flags.FarmAutoKill = state
        pcall(function()
            if ShowToast then
                if state then
                    ShowToast("Farm Auto Kill ON", CONFIG.SUCCESS, 2)
                else
                    ShowToast("Farm Auto Kill OFF (coins only)", CONFIG.WARNING, 2)
                end
            end
        end)
    end)

CreateToggle(Dashboard, "Anti-AFK",
    "Evita que te expulsen por inactividad.",
    false,
    function(state)
        Flags.AntiAFK = state
        if state and not Conns.AntiAFK then
            Conns.AntiAFK = task.spawn(function()
                while Flags.AntiAFK and Gui.Parent do
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new())
                    end)
                    task.wait(60)
                end
            end)
        end
    end)

CreateToggle(Dashboard, "Gun Dropped Notify",
    "Aviso cuando el arma aparece en el suelo.",
    true,
    function(state) Flags.GunNotify = state end)

--==============================================================
-- VISUALS
--==============================================================
CreateSection(Visuals, "ESP Y VISUALES")

UIRefs.nameESPBtn = CreateToggle(Visuals, "Name ESP",
    "Muestra nombres y distancia. Mantén Espacio para ver studs.",
    false,
    function(state) toggleNameESP(state) end)

UIRefs.boxESPBtn = CreateToggle(Visuals, "Box ESP",
    "Caja alrededor de cada jugador, color por rol.",
    false,
    function(state) toggleBoxESP(state) end)

UIRefs.tracerBtn = CreateToggle(Visuals, "Outline (antes Tracers)",
    "Resalta a los jugadores con un contorno visible.",
    false,
    function(state) toggleTracers(state) end)

UIRefs.fullbrightBtn = CreateToggle(Visuals, "Fullbright",
    "Ilumina todo el mapa.",
    false,
    function(state) toggleFullbright(state) end)

UIRefs.noFogBtn = CreateToggle(Visuals, "No Fog",
    "Quita la niebla del mapa.",
    false,
    function(state) toggleNoFog(state) end)

--==============================================================
-- PLAYER
--==============================================================
CreateSection(PlayerPage, "MOVIMIENTO")

UIRefs.infJumpBtn = CreateToggle(PlayerPage, "Infinite Jump",
    "Salta infinitamente sin tocar el suelo.",
    false,
    function(state) toggleInfiniteJump(state) end)

UIRefs.speedBtn = CreateToggle(PlayerPage, "Speed",
    "Aumenta tu velocidad de caminar.",
    false,
    function(state) toggleSpeed(state) end)

CreateSlider(PlayerPage, "Walk Speed",
    "Velocidad de caminar.",
    16, 300, 50,
    function(value)
        Values.Speed = value
        if Flags.Speed then
            updateCharacter()
            if Hum then Hum.WalkSpeed = Values.Speed end
        end
    end)

UIRefs.flyBtn = CreateToggle(PlayerPage, "Fly",
    "Vuela con WASD + Espacio (subir) + LeftCtrl (bajar).",
    false,
    function(state) toggleFly(state) end)

CreateSlider(PlayerPage, "Fly Speed",
    "Velocidad de vuelo.",
    20, 300, 80,
    function(value) Values.FlySpeed = value end)

UIRefs.noclipBtn = CreateToggle(PlayerPage, "Noclip",
    "Atraviesa paredes.",
    false,
    function(state) toggleNoclip(state) end)

CreateToggle(PlayerPage, "Click TP",
    "Click izquierdo: teletransporte a donde apuntas.",
    false,
    function(state) Flags.ClickTP = state end)

CreateSection(PlayerPage, "PROTECCION")

UIRefs.antiFlingBtn = CreateToggle(PlayerPage, "Anti Fling",
    "Bloquea intentos de fling hacia ti.",
    false,
    function(state) toggleAntiFling(state) end)

UIRefs.antiVoidBtn = CreateToggle(PlayerPage, "Anti Void",
    "Te rescata si caes al vacío.",
    false,
    function(state) toggleAntiVoid(state) end)

--==============================================================
-- COMBAT
--==============================================================
CreateSection(CombatPage, "AIMBOT")

UIRefs.combatAimbotBtn = CreateToggle(CombatPage, "Murder Aimlock",
    "Apunta al murderer/sheriff. Solo con cuchillo o pistola.",
    false,
    function(state) toggleCombatAimbot(state) end)

UIRefs.silentAimBtn = CreateToggle(CombatPage, "Silent Aim (Aimlock)",
    "Apunta sin mover la cámara visiblemente.",
    false,
    function(state) toggleSilentAim(state) end)

CreateSlider(CombatPage, "Aimbot FOV",
    "Rango de detección del aimbot.",
    50, 500, 200,
    function(value) Values.FOV = value end)

UIRefs.gunAimbotBtn = CreateToggle(CombatPage, "Gun Aimbot",
    "Apunta al murderer con el arma equipada.",
    false,
    function(state) toggleGunAimbot(state) end)

UIRefs.autoShotBtn = CreateToggle(CombatPage, "Auto Shot Murderer",
    "Dispara al murderer aunque apuntes a otro lado.",
    false,
    function(state) toggleAutoShot(state) end)

CreateSection(CombatPage, "KILLING")

CreateActionButton(CombatPage, "Kill All",
    "Mata a todos los jugadores con el cuchillo.",
    "Run",
    function() task.spawn(KillAllWithKnife) end)

UIRefs.killAuraBtn = CreateToggle(CombatPage, "Kill Aura",
    "Ataca automáticamente a quien esté en rango.",
    false,
    function(state) toggleKillAura(state) end)

CreateSlider(CombatPage, "Kill Aura Range",
    "Rango del kill aura.",
    5, 100, 20,
    function(value) Values.KillAuraRange = value end)

--==============================================================
-- TROLL
--==============================================================
CreateSection(TrollPage, "TARGET")

local trollDropdown = CreateDropdown(TrollPage, "Target Player",
    "Selecciona el jugador objetivo.", 260)

trollDropdown.SetCallback(function(name, uid)
    Selected.Name   = name
    Selected.UserId = uid
end)

CreateActionButton(TrollPage, "Kill Target (Selected)",
    "Mata al jugador seleccionado con el cuchillo.",
    "Run",
    function() task.spawn(KillTargetPlayer) end)

CreateSection(TrollPage, "FLING")

CreateActionButton(TrollPage, "Fling Target",
    "Flinguea al jugador seleccionado.",
    "Fling",
    function()
        local target = resolveSelectedTarget()
        if target and target ~= LocalPlayer then
            task.spawn(SHubFling, target)
        end
    end)

UIRefs.loopFlingBtn = CreateToggle(TrollPage, "Loop Fling",
    "Flinguea en bucle al target seleccionado.",
    false,
    function(state)
        if state then
            if not Selected.Name then
                if UIRefs.loopFlingBtn and UIRefs.loopFlingBtn.Set then
                    UIRefs.loopFlingBtn.Set(false)
                end
                return
            end
            UIRefs.startLoopFling()
        else
            stopLoopFling()
        end
    end)

CreateActionButton(TrollPage, "Fling Murderer",
    "Flinguea al murderer actual.",
    "Fling",
    function()
        local target = getMurdererPlayer()
        if not target or target == LocalPlayer then return end
        if not playerIsAlive(target) or not target.Character then return end
        task.spawn(SHubFling, target)
    end)

CreateActionButton(TrollPage, "Fling Sheriff",
    "Flinguea al sheriff actual.",
    "Fling",
    function()
        local target = getSheriffPlayer()
        if not target or target == LocalPlayer then return end
        if not playerIsAlive(target) or not target.Character then return end
        task.spawn(SHubFling, target)
    end)

CreateActionButton(TrollPage, "Fling All",
    "Flinguea a todos los jugadores.",
    "Fling",
    function() FlingAll() end)

CreateSection(TrollPage, "UTILIDADES")

UIRefs.protectBtn = CreateToggle(TrollPage, "Protect",
    "Protege al target seleccionado.",
    false,
    function(state)
        if state and not Selected.Name then
            if UIRefs.protectBtn and UIRefs.protectBtn.Set then
                UIRefs.protectBtn.Set(false)
            end
            return
        end
        toggleProtect(state)
    end)

UIRefs.touchFlingBtn = CreateToggle(TrollPage, "Touch Fling",
    "Flinguea a quien te toque.",
    false,
    function(state) toggleTouchFling(state) end)

CreateActionButton(TrollPage, "Spectate Selected",
    "Observa al jugador seleccionado.",
    "Start",
    function(btn)
        if Flags.Spectating then
            stopSpectate()
            btn.Text = "Start"
            btn.TextColor3 = Text
        else
            if not Selected.Name then return end
            startSpectate()
            btn.Text = "Stop"
            btn.TextColor3 = Theme.ACCENT
        end
    end)

CreateActionButton(TrollPage, "Teleport Selected",
    "Te teletransporta al jugador seleccionado.",
    "TP",
    function()
        if not Selected.Name then return end
        local t = Players:FindFirstChild(Selected.Name)
        if not t then return end
        local tRoot = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then safeTeleport(tRoot.CFrame * CFrame.new(0, 3, 0)) end
    end)

UIRefs.loopGotoBtn = CreateToggle(TrollPage, "Loop Goto",
    "Sigue en bucle al jugador seleccionado.",
    false,
    function(state)
        if state then
            if not Selected.Name then
                if UIRefs.loopGotoBtn and UIRefs.loopGotoBtn.Set then
                    UIRefs.loopGotoBtn.Set(false)
                end
                return
            end
            UIRefs.startLoopGoto()
        else
            stopLoopGoto()
        end
    end)

--==============================================================
-- SETTINGS: Keybinds con guardado en getgenv
--==============================================================
CreateSection(SettingsPage, "KEYBINDS")

local keybinds = {
    ToggleMenu      = Enum.KeyCode.RightControl,
    Fly             = Enum.KeyCode.F,
    Speed           = Enum.KeyCode.V,
    Noclip          = Enum.KeyCode.N,
    AntiFling       = Enum.KeyCode.X,
    InfiniteJump    = Enum.KeyCode.J,
    NameESP         = Enum.KeyCode.E,
    BoxESP          = Enum.KeyCode.B,
    TouchFling      = Enum.KeyCode.T,
    LoopFling       = Enum.KeyCode.L,
    CombatAimbot    = Enum.KeyCode.Z,
    GunAimbot       = Enum.KeyCode.G,
    SilentAim       = Enum.KeyCode.H,
    KillAura        = Enum.KeyCode.K,
    ClickTP         = Enum.KeyCode.C,
}

local keybindLabels = {
    ToggleMenu      = "Toggle Menu",
    Fly             = "Fly",
    Speed           = "Speed",
    Noclip          = "Noclip",
    AntiFling       = "Anti Fling",
    InfiniteJump    = "Infinite Jump",
    NameESP         = "Name ESP",
    BoxESP          = "Box ESP",
    TouchFling      = "Touch Fling",
    LoopFling       = "Loop Fling",
    CombatAimbot    = "Combat Aimbot",
    GunAimbot       = "Gun Aimbot",
    SilentAim       = "Silent Aim",
    KillAura        = "Kill Aura",
    ClickTP         = "Click TP",
}

local keybindOrder = {
    "ToggleMenu","Fly","Speed","Noclip","AntiFling","InfiniteJump",
    "NameESP","BoxESP","TouchFling","LoopFling",
    "CombatAimbot","GunAimbot","SilentAim","KillAura","ClickTP",
}

-- ✅ Cargar keybinds guardadas
local function loadKeybinds()
    local saved = (getgenv and getgenv().ModernHubKeybinds) or nil
    if type(saved) ~= "table" then return end
    for k, name in pairs(saved) do
        if keybinds[k] ~= nil and type(name) == "string" then
            local ok, keyCode = pcall(function() return Enum.KeyCode[name] end)
            if ok and keyCode then keybinds[k] = keyCode end
        end
    end
end

local function saveKeybinds()
    pcall(function()
        if not getgenv then return end
        local out = {}
        for k, v in pairs(keybinds) do
            if v then out[k] = tostring(v):gsub("Enum.KeyCode.", "") end
        end
        getgenv().ModernHubKeybinds = out
    end)
end

loadKeybinds()

local keybindButtons  = {}
local waitingForKey  = nil

local function getKeyName(keyCode)
    if not keyCode then return "None" end
    local name = tostring(keyCode):gsub("Enum.KeyCode.", "")
    if name == "RightControl" then return "RCtrl"  end
    if name == "LeftControl"  then return "LCtrl"  end
    if name == "RightShift"   then return "RShift" end
    if name == "LeftShift"    then return "LShift" end
    if name == "RightAlt"     then return "RAlt"   end
    if name == "LeftAlt"      then return "LAlt"   end
    if name == "CapsLock"     then return "Caps"   end
    return name
end

for _, name in ipairs(keybindOrder) do
    local row = Instance.new("Frame", SettingsPage)
    row.Size = UDim2.new(1, -5, 0, 40)
    row.BackgroundColor3 = Theme.CARD
    row.BorderSizePixel = 0
    row:SetAttribute("ThemeRole", "KeyRow")
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, -110, 1, 0)
    label.Position = UDim2.fromOffset(12, 0)
    label.BackgroundTransparency = 1
    label.Text = keybindLabels[name]
    label.TextColor3 = Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left

    local keyBtn = Instance.new("TextButton", row)
    keyBtn.Size = UDim2.fromOffset(80, 26)
    keyBtn.Position = UDim2.new(1, -92, 0.5, -13)
    keyBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
    keyBtn.Text = getKeyName(keybinds[name])
    keyBtn.TextColor3 = Text
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextSize = 12
    keyBtn.AutoButtonColor = false
    keyBtn:SetAttribute("ThemeRole", "KeyBtn")
    Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 6)

    keybindButtons[name] = keyBtn
    keyBtn.MouseButton1Click:Connect(function()
        if waitingForKey then return end
        waitingForKey = name
        keyBtn.Text = "..."
        keyBtn.TextColor3 = Theme.ACCENT
    end)
end

--==============================================================
-- APARIENCIA
--==============================================================
CreateSection(SettingsPage, "APARIENCIA")

local presetRow = Instance.new("Frame", SettingsPage)
presetRow.Size = UDim2.new(1, -5, 0, 62)
presetRow.BackgroundColor3 = Theme.CARD
presetRow.BorderSizePixel = 0
presetRow:SetAttribute("ThemeRole", "KeyRow")
Instance.new("UICorner", presetRow).CornerRadius = UDim.new(0, 8)

local presetLabel = Instance.new("TextLabel", presetRow)
presetLabel.Size = UDim2.new(1, -20, 0, 20)
presetLabel.Position = UDim2.fromOffset(12, 6)
presetLabel.BackgroundTransparency = 1
presetLabel.Text = "Accent Color"
presetLabel.TextColor3 = Text
presetLabel.Font = Enum.Font.GothamBold
presetLabel.TextSize = 12
presetLabel.TextXAlignment = Enum.TextXAlignment.Left

local ACCENT_PRESETS = {
    Color3.fromRGB(168, 85, 247),
    Color3.fromRGB(255, 105, 180),
    Color3.fromRGB(64, 156, 255),
    Color3.fromRGB(0, 220, 220),
    Color3.fromRGB(80, 220, 120),
    Color3.fromRGB(255, 140, 50),
    Color3.fromRGB(240, 70, 70),
    Color3.fromRGB(240, 200, 50),
    Color3.fromRGB(230, 230, 235),
}

local function makeAccentFrom(accent)
    local function mix(c, t, amt)
        return Color3.new(
            c.R + (t.R - c.R) * amt,
            c.G + (t.G - c.G) * amt,
            c.B + (t.B - c.B) * amt
        )
    end
    local dark = Color3.fromRGB(10, 8, 18)
    Theme.ACCENT  = accent
    Theme.BG      = mix(dark, accent, 0.06)
    Theme.SIDEBAR = mix(dark, accent, 0.10)
    Theme.BUTTON  = mix(Color3.fromRGB(28, 22, 40), accent, 0.18)
    Theme.CARD    = mix(Color3.fromRGB(18, 14, 28), accent, 0.12)
    applyTheme()
end

for i, color in ipairs(ACCENT_PRESETS) do
    local b = Instance.new("TextButton", presetRow)
    b.Size = UDim2.fromOffset(28, 28)
    b.Position = UDim2.fromOffset(12 + (i - 1) * 32, 28)
    b.BackgroundColor3 = color
    b.Text = ""
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke", b)
    st.Color = Color3.new(1, 1, 1)
    st.Transparency = 0.7
    b.MouseButton1Click:Connect(function() makeAccentFrom(color) end)
end

CreateActionButton(SettingsPage, "Reset Theme",
    "Vuelve al tema por defecto (morado).",
    "Reset",
    function()
        Theme.BG              = CONFIG.BG
        Theme.SIDEBAR         = CONFIG.SIDEBAR
        Theme.ACCENT          = CONFIG.ACCENT
        Theme.BUTTON          = CONFIG.BUTTON
        Theme.CARD            = CONFIG.CARD
        Theme.LOGO_ID         = CONFIG.LOGO_ID
        Theme.BG_IMAGE        = ""
        Theme.BG_TRANSPARENCY = 0.65
        applyTheme()
    end)

CreateSection(SettingsPage, "IMAGENES PERSONALIZADAS")

local function normalizeAssetId(text)
    text = tostring(text or ""):gsub("%s+", "")
    if text == "" then return "" end
    if text:find("rbxassetid://") then return text end
    if text:find("http") then return text end
    if tonumber(text) then return "rbxassetid://" .. text end
    return text
end

CreateInputCard(SettingsPage, "Logo (Asset ID)",
    "Asset ID del logo.",
    "91349847555817",
    tostring(Theme.LOGO_ID or ""):gsub("rbxassetid://", ""),
    function(text, box)
        local id = normalizeAssetId(text)
        if id == "" then id = CONFIG.LOGO_ID end
        Theme.LOGO_ID = id
        box.Text = tostring(id):gsub("rbxassetid://", "")
        applyTheme()
    end)

CreateInputCard(SettingsPage, "Background (Asset ID)",
    "Asset ID del fondo. Vacío = off.",
    "123456789",
    tostring(Theme.BG_IMAGE or ""):gsub("rbxassetid://", ""),
    function(text, box)
        local id = normalizeAssetId(text)
        Theme.BG_IMAGE = id
        box.Text = tostring(id):gsub("rbxassetid://", "")
        applyTheme()
    end)

CreateSlider(SettingsPage, "Background Transparency",
    "0 = visible, 100 = invisible.",
    0, 100, 65,
    function(value)
        Theme.BG_TRANSPARENCY = value / 100
        applyTheme()
    end)

--==============================================================
-- INPUT: Keybinds + toggle menu + teclas de acción
--==============================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end   -- ✅ evita robar teclas al escribir

    -- Asignación de tecla pendiente
    if waitingForKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local newKey = input.KeyCode
            for k, v in pairs(keybinds) do
                if v == newKey and k ~= waitingForKey then
                    -- ✅ en vez de nil, "desasignar" con Unknown
                    keybinds[k] = Enum.KeyCode.Unknown
                    if keybindButtons[k] then
                        keybindButtons[k].Text = "None"
                        keybindButtons[k].TextColor3 = Text
                    end
                end
            end
            keybinds[waitingForKey] = newKey
            if keybindButtons[waitingForKey] then
                keybindButtons[waitingForKey].Text = getKeyName(newKey)
                keybindButtons[waitingForKey].TextColor3 = Text
            end
            waitingForKey = nil
            saveKeybinds()   -- ✅ persistimos
        end
        return
    end

    local key = input.KeyCode

    if key == keybinds.ToggleMenu then
        Flags.GuiVisible = not Flags.GuiVisible
        if Flags.GuiVisible then
            Main.Visible = true
            Main.Size = UDim2.fromOffset(740, 500)
            Main.BackgroundTransparency = 1
            TweenService:Create(Main, TweenInfo.new(0.28, Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(800, 540),
                BackgroundTransparency = 0,
            }):Play()
        else
            TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Quint,
                Enum.EasingDirection.In), {
                Size = UDim2.fromOffset(740, 500),
                BackgroundTransparency = 1,
            }):Play()
            task.delay(0.2, function()
                if not Flags.GuiVisible then Main.Visible = false end
            end)
        end
        return
    end

    if key == keybinds.Fly then
        local s = not Flags.Fly
        toggleFly(s)
        if UIRefs.flyBtn and UIRefs.flyBtn.Set then UIRefs.flyBtn.Set(s) end
        return
    end
    if key == keybinds.Speed then
        local s = not Flags.Speed
        toggleSpeed(s)
        if UIRefs.speedBtn and UIRefs.speedBtn.Set then UIRefs.speedBtn.Set(s) end
        return
    end
    if key == keybinds.Noclip then
        local s = not Flags.Noclip
        toggleNoclip(s)
        if UIRefs.noclipBtn and UIRefs.noclipBtn.Set then UIRefs.noclipBtn.Set(s) end
        return
    end
    if key == keybinds.AntiFling then
        local s = not Flags.AntiFling
        toggleAntiFling(s)
        if UIRefs.antiFlingBtn and UIRefs.antiFlingBtn.Set then UIRefs.antiFlingBtn.Set(s) end
        return
    end
    if key == keybinds.InfiniteJump then
        local s = not Flags.InfiniteJump
        toggleInfiniteJump(s)
        if UIRefs.infJumpBtn and UIRefs.infJumpBtn.Set then UIRefs.infJumpBtn.Set(s) end
        return
    end
    if key == keybinds.NameESP then
        local s = not Flags.NameESP
        toggleNameESP(s)
        if UIRefs.nameESPBtn and UIRefs.nameESPBtn.Set then UIRefs.nameESPBtn.Set(s) end
        return
    end
    if key == keybinds.BoxESP then
        local s = not Flags.BoxESP
        toggleBoxESP(s)
        if UIRefs.boxESPBtn and UIRefs.boxESPBtn.Set then UIRefs.boxESPBtn.Set(s) end
        return
    end
    if key == keybinds.TouchFling then
        local s = not Flags.TouchFling
        toggleTouchFling(s)
        if UIRefs.touchFlingBtn and UIRefs.touchFlingBtn.Set then UIRefs.touchFlingBtn.Set(s) end
        return
    end
    if key == keybinds.LoopFling then
        if Flags.LoopFling then
            stopLoopFling()
            if UIRefs.loopFlingBtn and UIRefs.loopFlingBtn.Set then UIRefs.loopFlingBtn.Set(false) end
        else
            if Selected.Name then
                UIRefs.startLoopFling()
                if UIRefs.loopFlingBtn and UIRefs.loopFlingBtn.Set then UIRefs.loopFlingBtn.Set(true) end
            end
        end
        return
    end
    if key == keybinds.CombatAimbot then
        local s = not Flags.CombatAimbot
        toggleCombatAimbot(s)
        if UIRefs.combatAimbotBtn and UIRefs.combatAimbotBtn.Set then UIRefs.combatAimbotBtn.Set(s) end
        return
    end
    if key == keybinds.GunAimbot then
        local s = not Flags.GunAimbot
        toggleGunAimbot(s)
        if UIRefs.gunAimbotBtn and UIRefs.gunAimbotBtn.Set then UIRefs.gunAimbotBtn.Set(s) end
        return
    end
    if key == keybinds.SilentAim then
        local s = not Flags.SilentAim
        toggleSilentAim(s)
        if UIRefs.silentAimBtn and UIRefs.silentAimBtn.Set then UIRefs.silentAimBtn.Set(s) end
        return
    end
    if key == keybinds.KillAura then
        local s = not Flags.KillAura
        toggleKillAura(s)
        if UIRefs.killAuraBtn and UIRefs.killAuraBtn.Set then UIRefs.killAuraBtn.Set(s) end
        return
    end
end)

-- Click TP (✅ sin robar input si hay TextBox activo)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or not Flags.ClickTP then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local mouse = LocalPlayer:GetMouse()
    if mouse and mouse.Hit then
        safeTeleport(CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)))
    end
end)

-- Limpieza de target cuando el jugador se va
Players.PlayerRemoving:Connect(function(p)
    local wasTarget = (Selected.Name == p.Name)
        or (Selected.UserId and p.UserId == Selected.UserId)
    if wasTarget then
        if Flags.Spectating then stopSpectate() end
        stopLoopGoto()
        if Flags.LoopFling then
            Selected.UserId = p.UserId
            Selected.Name   = p.Name
        else
            Selected.Name   = nil
            Selected.UserId = nil
        end
    end
end)

--==============================================================
-- MINIMIZAR / RESTAURAR / DRAG
--==============================================================
local isMinimized = false
local RestoreBtn  = Instance.new("TextButton", Main)
RestoreBtn.Size = UDim2.new(1, 0, 1, 0)
RestoreBtn.BackgroundTransparency = 1
RestoreBtn.Text = ""
RestoreBtn.AutoButtonColor = false
RestoreBtn.Visible = false
RestoreBtn.ZIndex = 50

local normalSize    = UDim2.fromOffset(800, 540)
local minimizedSize = UDim2.fromOffset(70, 70)

local draggingMin = false
local dragStartMin, startPosMin

RestoreBtn.InputBegan:Connect(function(input)
    if not isMinimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingMin  = true
        dragStartMin = input.Position
        startPosMin  = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingMin = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not draggingMin or not isMinimized then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStartMin
        Main.Position = UDim2.new(
            startPosMin.X.Scale, startPosMin.X.Offset + delta.X,
            startPosMin.Y.Scale, startPosMin.Y.Offset + delta.Y
        )
    end
end)

local function minimize()
    if isMinimized then return end
    isMinimized = true

    Main.ClipsDescendants = true
    Content.Visible       = false
    SidebarFrame.Visible  = false
    MinBtn.Visible        = false
    CloseBtn.Visible      = false
    Status.Visible        = false

    TweenService:Create(Logo, TweenInfo.new(0.35, Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(52, 52),
        Position = UDim2.fromOffset(9, 9),
    }):Play()

    TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out), { Size = minimizedSize }):Play()

    task.delay(0.36, function()
        if isMinimized then RestoreBtn.Visible = true end
    end)
end

local function restore()
    if not isMinimized then return end
    isMinimized = false
    RestoreBtn.Visible = false

    TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out), { Size = normalSize }):Play()

    TweenService:Create(Logo, TweenInfo.new(0.35, Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.fromOffset(16, 12),
    }):Play()

    task.delay(0.2, function()
        if not isMinimized then
            Main.ClipsDescendants = false
            Content.Visible       = true
            SidebarFrame.Visible  = true
            MinBtn.Visible        = true
            CloseBtn.Visible      = true
            Status.Visible        = true
        end
    end)
end

local clickStartTime, clickStartPos = 0, nil
local CLICK_MAX_TIME = 0.25

RestoreBtn.InputBegan:Connect(function(input)
    if not isMinimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        clickStartTime = tick()
        clickStartPos  = input.Position
    end
end)

RestoreBtn.InputEnded:Connect(function(input)
    if not isMinimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        local elapsed = tick() - clickStartTime
        local moved = 0
        if clickStartPos then
            moved = (input.Position - clickStartPos).Magnitude
        end
        if elapsed <= CLICK_MAX_TIME and moved <= 5 then
            restore()
        end
    end
end)

MinBtn.MouseButton1Click:Connect(minimize)

CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quint,
        Enum.EasingDirection.In), {
        Size = UDim2.fromOffset(740, 500),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.25, function()
        Gui:Destroy()
    end)
end)

-- Drag de la ventana desde la topbar
local dragThreshold = 6
local isDragging = false
local dragStart, startPos
local pressed = false
local pressStartPos = nil

Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        pressed = true
        pressStartPos = input.Position
        isDragging = false
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not pressed then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        if not isDragging and pressStartPos then
            local moved = (input.Position - pressStartPos).Magnitude
            if moved >= dragThreshold then
                isDragging = true
            end
        end
        if isDragging then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        pressed = false
        isDragging = false
        pressStartPos = nil
    end
end)

-- Latido del Status
task.spawn(function()
    while Gui.Parent do
        TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine),
            { BackgroundTransparency = 0.55 }):Play()
        task.wait(0.9)
        TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine),
            { BackgroundTransparency = 0 }):Play()
        task.wait(0.9)
    end
end)

-- Página inicial y tema
ShowPage("Dashboard", "Dashboard", "Overview and quick controls.")
pcall(applyTheme)

-- Loop de notificación del arma
task.spawn(function()
    while Gui.Parent do
        if Flags.GunNotify then
            local gun = Workspace:FindFirstChild("GunDrop", true)
            if gun and not gun:GetAttribute("ModernHubGunNotified") then
                gun:SetAttribute("ModernHubGunNotified", true)
                ShowToast("¡Arma en el suelo!", CONFIG.SUCCESS, 3)
                task.delay(3, function()
                    if gun and gun.Parent then
                        gun:SetAttribute("ModernHubGunNotified", nil)
                    end
                end)
            end
        end
        task.wait(0.5)
    end
end)

print("[Modern Hub v" .. CONFIG.VERSION .. "] Loaded ✓")
