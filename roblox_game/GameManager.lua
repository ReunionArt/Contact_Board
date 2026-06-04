local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local PlayerDataStore = DataStoreService:GetDataStore("PlayerData_v1")

-- Configuration de base
local STARTING_SIZE = 10
local STARTING_SPEED = 16
local MIN_SPEED = 8
local SIZE_TO_LEVEL = 100 -- Nombre de points de taille pour gagner un niveau
local LEVEL_COINS_REWARD = 50 -- Pièces gagnées par niveau

local function onPlayerAdded(player)
    -- Initialisation des leaderstats (système de classement)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local level = Instance.new("IntValue")
    level.Name = "Level"
    level.Value = 1
    level.Parent = leaderstats

    local size = Instance.new("IntValue")
    size.Name = "Size"
    size.Value = STARTING_SIZE
    size.Parent = leaderstats

    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = 0
    coins.Parent = leaderstats

    local diamonds = Instance.new("IntValue")
    diamonds.Name = "Diamonds"
    diamonds.Value = 0
    diamonds.Parent = leaderstats

    local rebirths = Instance.new("IntValue")
    rebirths.Name = "Rebirths"
    rebirths.Value = 0
    rebirths.Parent = leaderstats

    -- Chargement des données
    local success, data = pcall(function()
        return PlayerDataStore:GetAsync(tostring(player.UserId))
    end)

    if success and data then
        level.Value = data.Level or 1
        size.Value = data.Size or STARTING_SIZE
        coins.Value = data.Coins or 0
        diamonds.Value = data.Diamonds or 0
        rebirths.Value = data.Rebirths or 0
    end

    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid")

        -- Reset de la taille en cas de mort
        humanoid.Died:Connect(function()
            size.Value = STARTING_SIZE
        end)

        -- Ajouter une valeur de taille au personnage pour un accès facile
        local charSize = Instance.new("IntValue")
        charSize.Name = "CurrentSize"
        charSize.Value = size.Value
        charSize.Parent = character

        local function updateSizeAndSpeed(newSize)
            charSize.Value = newSize

            -- Calcul de la nouvelle vitesse : la vitesse diminue quand la taille augmente
            local speedReduction = math.floor(newSize / 50)
            local newSpeed = math.max(MIN_SPEED, STARTING_SPEED - speedReduction)

            -- Appliquer les bonus permanents s'ils existent (gérés dans Monetization.lua)
            local speedMultiplier = character:FindFirstChild("SpeedMultiplier") and character.SpeedMultiplier.Value or 1
            humanoid.WalkSpeed = newSpeed * speedMultiplier

            -- Redimensionner le personnage (mise à l'échelle visuelle simplifiée)
            local scaleFactor = newSize / STARTING_SIZE
            -- Le get/apply description doit être appelé après que le rig soit complètement prêt,
            -- on utilise pcall au cas où la description n'est pas encore appliquée
            pcall(function()
                local humanoidDescription = humanoid:GetAppliedDescription()
                if humanoidDescription then
                    humanoidDescription.DepthScale = scaleFactor
                    humanoidDescription.HeightScale = scaleFactor
                    humanoidDescription.WidthScale = scaleFactor
                    humanoidDescription.HeadScale = scaleFactor
                    humanoid:ApplyDescription(humanoidDescription)
                end
            end)
        end

        -- Appliquer la taille initiale au respawn
        updateSizeAndSpeed(size.Value)

    end)

    -- Synchroniser la taille (leaderstats -> character) et ajuster la vitesse
    -- Placé en dehors de CharacterAdded pour éviter les fuites de mémoire (multiples connexions)
    size.Changed:Connect(function(newSize)
        -- S'assurer que le personnage existe actuellement
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            local character = player.Character
            local humanoid = character:FindFirstChild("Humanoid")
            local charSize = character:FindFirstChild("CurrentSize")

            if charSize and humanoid then
                charSize.Value = newSize

                -- Calcul de la nouvelle vitesse : la vitesse diminue quand la taille augmente
                local speedReduction = math.floor(newSize / 50)
                local newSpeed = math.max(MIN_SPEED, STARTING_SPEED - speedReduction)

                -- Appliquer les bonus permanents s'ils existent (gérés dans Monetization.lua)
                local speedMultiplier = character:FindFirstChild("SpeedMultiplier") and character.SpeedMultiplier.Value or 1
                humanoid.WalkSpeed = newSpeed * speedMultiplier

                -- Redimensionner le personnage (mise à l'échelle visuelle simplifiée)
                local scaleFactor = newSize / STARTING_SIZE
                pcall(function()
                    local humanoidDescription = humanoid:GetAppliedDescription()
                    if humanoidDescription then
                        humanoidDescription.DepthScale = scaleFactor
                        humanoidDescription.HeightScale = scaleFactor
                        humanoidDescription.WidthScale = scaleFactor
                        humanoidDescription.HeadScale = scaleFactor
                        humanoid:ApplyDescription(humanoidDescription)
                    end
                end)
            end
        end

        -- Vérifier la montée en niveau
        if newSize >= level.Value * SIZE_TO_LEVEL then
            level.Value = level.Value + 1
            local rebirthBonus = 1 + (rebirths.Value * 0.5)
            coins.Value = coins.Value + math.floor(LEVEL_COINS_REWARD * rebirthBonus)
            -- TODO: Jouer un effet/son de Level Up sur le client
        end
    end)
end

Players.PlayerAdded:Connect(onPlayerAdded)

-- Gestion de la déconnexion (sauvegarde des données)
Players.PlayerRemoving:Connect(function(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats then
        local data = {
            Level = leaderstats.Level.Value,
            Size = leaderstats.Size.Value,
            Coins = leaderstats.Coins.Value,
            Diamonds = leaderstats.Diamonds.Value,
            Rebirths = leaderstats.Rebirths.Value
        }

        pcall(function()
            PlayerDataStore:SetAsync(tostring(player.UserId), data)
        end)
    end
end)

-- Global Leaderboard (Mise à jour périodique)
task.spawn(function()
    while task.wait(60) do -- Mise à jour toutes les 60 secondes
        -- Logique simplifiée : Dans un vrai jeu Roblox, on utiliserait un OrderedDataStore
        -- pour faire un vrai classement global. Ici c'est un mock de la structure.
        local orderedDataStore = DataStoreService:GetOrderedDataStore("GlobalLeaderboard_Size_v1")
        for _, player in ipairs(Players:GetPlayers()) do
            local size = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Size")
            if size then
                pcall(function()
                    orderedDataStore:SetAsync(tostring(player.UserId), size.Value)
                end)
            end
        end
    end
end)


return {
    StartingSize = STARTING_SIZE
}
