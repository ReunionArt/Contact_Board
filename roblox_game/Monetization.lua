local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Monetization = {}

-- IDs fictifs pour les Developer Products et Game Passes (à remplacer par de vrais IDs Roblox)
local PRODUCTS = {
    KILL_EVERYONE = 12345678,
    REVENGE = 87654321
}

local GAME_PASSES = {
    PERM_SPEED = 1111111,
    PERM_SHIELD = 2222222,
    VIP_ACCESS = 3333333
}

-- Fonction appelée quand un joueur rejoint pour vérifier ses Game Passes
local function onPlayerAdded(player)
    -- Vérification Bouclier Permanent
    local hasPermShield = false
    pcall(function()
        hasPermShield = MarketplaceService:UserOwnsGamePassAsync(player.UserId, GAME_PASSES.PERM_SHIELD)
    end)

    if hasPermShield then
        player.CharacterAdded:Connect(function(character)
            local shield = Instance.new("BoolValue")
            shield.Name = "HasShield"
            shield.Value = true
            shield.Parent = character

            local forceField = Instance.new("ForceField")
            forceField.Parent = character
        end)
    end

    -- Vérification Vitesse Permanente
    local hasPermSpeed = false
    pcall(function()
        hasPermSpeed = MarketplaceService:UserOwnsGamePassAsync(player.UserId, GAME_PASSES.PERM_SPEED)
    end)

    if hasPermSpeed then
        player.CharacterAdded:Connect(function(character)
            local speedMultiplier = Instance.new("NumberValue")
            speedMultiplier.Name = "SpeedMultiplier"
            speedMultiplier.Value = 1.5 -- 50% de bonus de vitesse permanent
            speedMultiplier.Parent = character
        end)
    end
end

-- Gestion des achats de Developer Products
local function processReceipt(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    if receiptInfo.ProductId == PRODUCTS.KILL_EVERYONE then
        -- Tuer tous les autres joueurs
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                local humanoid = otherPlayer.Character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Health = 0
                end
            end
        end
        return Enum.ProductPurchaseDecision.PurchaseGranted

    elseif receiptInfo.ProductId == PRODUCTS.REVENGE then
        local lastKilledByVal = player:FindFirstChild("LastKilledBy")
        if lastKilledByVal and lastKilledByVal.Value then
            local killer = lastKilledByVal.Value
            if killer and killer.Character then
                local humanoid = killer.Character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Health = 0
                    print(player.Name .. " a pris sa revanche sur " .. killer.Name)
                end
            end
        end
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    return Enum.ProductPurchaseDecision.NotProcessedYet
end

function Monetization.Init()
    MarketplaceService.ProcessReceipt = processReceipt
    Players.PlayerAdded:Connect(onPlayerAdded)
end

function Monetization.IsVIP(player)
    local isVIP = false
    pcall(function()
        isVIP = MarketplaceService:UserOwnsGamePassAsync(player.UserId, GAME_PASSES.VIP_ACCESS)
    end)
    return isVIP
end

return Monetization
