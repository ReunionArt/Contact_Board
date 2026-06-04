local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SphereManager = {}

-- Paramètres de la zone
local MAP_SIZE = 500
local CENTER_RADIUS = 100

-- Paramètres des objets
local MAX_SPHERES = 500
local MAX_BONUSES = 50

local SPHERE_COLORS = {
    Color3.fromRGB(255, 0, 0),
    Color3.fromRGB(0, 255, 0),
    Color3.fromRGB(0, 0, 255),
    Color3.fromRGB(255, 255, 0),
    Color3.fromRGB(255, 0, 255),
    Color3.fromRGB(0, 255, 255)
}

local BONUS_TYPES = {
    "Shield",
    "Speed",
    "Magnet"
}

-- Dossiers de conteneurs dans le Workspace
local spheresFolder = Instance.new("Folder")
spheresFolder.Name = "Spheres"
spheresFolder.Parent = Workspace

local bonusesFolder = Instance.new("Folder")
bonusesFolder.Name = "Bonuses"
bonusesFolder.Parent = Workspace

local function getRandomPosition(isVIP)
    local x, z
    -- Si c'est VIP, on peut générer dans une zone spécifique (ex: au centre, ou ailleurs)
    -- Ici, la zone centrale (rayon 100) est plus dense
    local inCenter = math.random() < 0.4 -- 40% de chance d'apparaître au centre

    if isVIP then
        -- Coordonnées d'une zone VIP hypothétique (restreinte plus tard par un portail/mur)
        x = math.random(1000, 1200)
        z = math.random(1000, 1200)
    elseif inCenter then
        local angle = math.random() * math.pi * 2
        local r = math.random() * CENTER_RADIUS
        x = math.cos(angle) * r
        z = math.sin(angle) * r
    else
        x = math.random(-MAP_SIZE/2, MAP_SIZE/2)
        z = math.random(-MAP_SIZE/2, MAP_SIZE/2)

        -- S'assurer qu'il n'est pas dans le centre
        if x^2 + z^2 <= CENTER_RADIUS^2 then
            x = x + (x > 0 and CENTER_RADIUS or -CENTER_RADIUS)
            z = z + (z > 0 and CENTER_RADIUS or -CENTER_RADIUS)
        end
    end

    return Vector3.new(x, 1, z)
end

function SphereManager.SpawnSphere(isVIP)
    if #spheresFolder:GetChildren() >= MAX_SPHERES then return end

    local sphere = Instance.new("Part")
    sphere.Shape = Enum.PartType.Ball
    sphere.Size = Vector3.new(2, 2, 2)
    sphere.Position = getRandomPosition(isVIP)
    sphere.Color = SPHERE_COLORS[math.random(1, #SPHERE_COLORS)]
    sphere.Material = Enum.Material.Neon
    sphere.Anchored = true
    sphere.CanCollide = false

    -- Valeur d'absorption
    local value = Instance.new("IntValue")
    value.Name = "SizeValue"
    value.Value = isVIP and 5 or 1 -- Les sphères VIP donnent plus de taille
    value.Parent = sphere

    sphere.Parent = spheresFolder
end

function SphereManager.SpawnBonus(isVIP)
    if #bonusesFolder:GetChildren() >= MAX_BONUSES then return end

    local bonusType = BONUS_TYPES[math.random(1, #BONUS_TYPES)]

    local bonus = Instance.new("Part")
    bonus.Shape = Enum.PartType.Block
    bonus.Size = Vector3.new(3, 3, 3)
    bonus.Position = getRandomPosition(isVIP)
    bonus.Anchored = true
    bonus.CanCollide = false

    if bonusType == "Shield" then
        bonus.Color = Color3.fromRGB(100, 100, 255)
    elseif bonusType == "Speed" then
        bonus.Color = Color3.fromRGB(255, 255, 100)
    elseif bonusType == "Magnet" then
        bonus.Color = Color3.fromRGB(255, 100, 100)
    end

    local typeValue = Instance.new("StringValue")
    typeValue.Name = "BonusType"
    typeValue.Value = bonusType
    typeValue.Parent = bonus

    bonus.Parent = bonusesFolder
end

function SphereManager.StartSpawning()
    -- Création d'une zone de restriction VIP (Zone de téléportation si non-VIP)
    local vipWall = Instance.new("Part")
    vipWall.Name = "VIP_Barrier"
    vipWall.Size = Vector3.new(250, 100, 250)
    vipWall.Position = Vector3.new(1100, 50, 1100)
    vipWall.Anchored = true
    vipWall.CanCollide = false
    vipWall.Transparency = 0.8
    vipWall.BrickColor = BrickColor.new("Bright yellow")
    vipWall.Material = Enum.Material.ForceField
    vipWall.Parent = Workspace

    vipWall.Touched:Connect(function(hit)
        local character = hit.Parent
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            local player = game:GetService("Players"):GetPlayerFromCharacter(character)
            if player then
                local Monetization = require(script.Parent.Monetization)
                if not Monetization.IsVIP(player) then
                    -- Téléporter les non-VIP en dehors de la zone
                    if character.PrimaryPart then
                        character:SetPrimaryPartCFrame(CFrame.new(0, 10, 0))
                    end
                end
            end
        end
    end)

    task.spawn(function()
        while task.wait(0.5) do
            SphereManager.SpawnSphere(false)
            -- 10% de chance d'avoir une sphère dans la zone VIP
            if math.random() < 0.1 then
                SphereManager.SpawnSphere(true)
            end
        end
    end)

    task.spawn(function()
        while task.wait(5) do
            SphereManager.SpawnBonus(false)
            if math.random() < 0.1 then
                SphereManager.SpawnBonus(true)
            end
        end
    end)
end

return SphereManager
