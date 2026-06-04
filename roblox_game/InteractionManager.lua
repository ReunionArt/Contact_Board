local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local InteractionManager = {}

local BASE_ABSORPTION_RADIUS = 5
local PLAYER_KILL_DIAMONDS = 10

local function getPlayerSize(player)
    if player and player:FindFirstChild("leaderstats") then
        local size = player.leaderstats:FindFirstChild("Size")
        if size then return size.Value end
    end
    return 0
end

local function applyBonus(player, bonusType)
    local character = player.Character
    if not character then return end

    if bonusType == "Shield" then
        local shield = Instance.new("BoolValue")
        shield.Name = "HasShield"
        shield.Value = true
        shield.Parent = character

        -- Effet visuel
        local forceField = Instance.new("ForceField")
        forceField.Parent = character

        task.delay(30, function()
            if shield.Parent then shield:Destroy() end
            if forceField.Parent then forceField:Destroy() end
        end)

    elseif bonusType == "Speed" then
        local speedMultiplier = character:FindFirstChild("SpeedMultiplier")
        if not speedMultiplier then
            speedMultiplier = Instance.new("NumberValue")
            speedMultiplier.Name = "SpeedMultiplier"
            speedMultiplier.Value = 1
            speedMultiplier.Parent = character
        end

        speedMultiplier.Value = speedMultiplier.Value * 2
        -- Force update speed
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then humanoid.WalkSpeed = humanoid.WalkSpeed * 2 end

        task.delay(30, function()
            if speedMultiplier.Parent then
                speedMultiplier.Value = speedMultiplier.Value / 2
                if humanoid then humanoid.WalkSpeed = humanoid.WalkSpeed / 2 end
            end
        end)

    elseif bonusType == "Magnet" then
        local magnet = Instance.new("BoolValue")
        magnet.Name = "HasMagnet"
        magnet.Value = true
        magnet.Parent = character

        task.delay(30, function()
            if magnet.Parent then magnet:Destroy() end
        end)
    end
end

function InteractionManager.StartCollisionLoop()
    task.spawn(function()
        while task.wait(0.1) do
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                if character and character.PrimaryPart then
                    local rootPart = character.PrimaryPart
                    local currentSize = getPlayerSize(player)
                    local leaderstats = player:FindFirstChild("leaderstats")

                    if currentSize > 0 and leaderstats then
                        local sizeStat = leaderstats:FindFirstChild("Size")
                        local diamondsStat = leaderstats:FindFirstChild("Diamonds")

                        -- Rayon d'absorption basé sur la taille et l'aimant
                        local hasMagnet = character:FindFirstChild("HasMagnet")
                        local absorptionRadius = BASE_ABSORPTION_RADIUS + (currentSize * 0.1)
                        if hasMagnet then
                            absorptionRadius = absorptionRadius * 3
                        end

                        -- 1. Absorption des Sphères
                        local spheresFolder = Workspace:FindFirstChild("Spheres")
                        if spheresFolder then
                            for _, sphere in ipairs(spheresFolder:GetChildren()) do
                                if (sphere.Position - rootPart.Position).Magnitude <= absorptionRadius then
                                    local sizeValue = sphere:FindFirstChild("SizeValue")
                                    if sizeValue then
                                        sizeStat.Value = sizeStat.Value + sizeValue.Value
                                    end
                                    sphere:Destroy()
                                end
                            end
                        end

                        -- 2. Absorption des Bonus
                        local bonusesFolder = Workspace:FindFirstChild("Bonuses")
                        if bonusesFolder then
                            for _, bonus in ipairs(bonusesFolder:GetChildren()) do
                                if (bonus.Position - rootPart.Position).Magnitude <= absorptionRadius then
                                    local bonusType = bonus:FindFirstChild("BonusType")
                                    if bonusType then
                                        applyBonus(player, bonusType.Value)
                                    end
                                    bonus:Destroy()
                                end
                            end
                        end

                        -- 3. Absorption d'autres joueurs
                        for _, otherPlayer in ipairs(Players:GetPlayers()) do
                            if otherPlayer ~= player then
                                local otherCharacter = otherPlayer.Character
                                if otherCharacter and otherCharacter.PrimaryPart then
                                    local otherSize = getPlayerSize(otherPlayer)

                                    -- Vérifier si l'autre joueur a un bouclier et s'il est en vie
                                    local otherHasShield = otherCharacter:FindFirstChild("HasShield")
                                    local otherHumanoid = otherCharacter:FindFirstChild("Humanoid")

                                    if not otherHasShield and currentSize > otherSize * 1.2 and otherHumanoid and otherHumanoid.Health > 0 then -- Doit être 20% plus gros et en vie
                                        local dist = (otherCharacter.PrimaryPart.Position - rootPart.Position).Magnitude
                                        if dist <= absorptionRadius then
                                            -- Enregistrer le meurtre pour le système de vengeance
                                            local lastKilledBy = Instance.new("ObjectValue")
                                            lastKilledBy.Name = "LastKilledBy"
                                            lastKilledBy.Value = player

                                            local existing = otherPlayer:FindFirstChild("LastKilledBy")
                                            if existing then
                                                existing:Destroy()
                                            end
                                            lastKilledBy.Parent = otherPlayer

                                            -- Tuer le joueur (le réinitialiser)
                                            otherHumanoid.Health = 0

                                            -- Gagner de la taille et des diamants
                                            sizeStat.Value = sizeStat.Value + math.floor(otherSize * 0.5)
                                            if diamondsStat then
                                                diamondsStat.Value = diamondsStat.Value + PLAYER_KILL_DIAMONDS
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

return InteractionManager
