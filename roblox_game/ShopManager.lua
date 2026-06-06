local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ShopManager = {}

-- Configurations de la boutique
local ITEMS = {
    SKINS = {
        {id = "skin_1", name = "Skin Basique", price = 100, currency = "Coins"},
        {id = "skin_2", name = "Skin Premium", price = 50, currency = "Diamonds"},
    },
    TRAILS = {
        {id = "trail_1", name = "Traînée Bleue", price = 150, currency = "Coins"},
    },
    ACCESSORIES = {
        {id = "hat_1", name = "Chapeau Cool", price = 20, currency = "Diamonds"}
    }
}

local REBIRTH_REQUIREMENT_LEVEL = 100

-- RemoteEvents pour la communication Client-Serveur
-- (On assume que ces remotes existent dans ReplicatedStorage, dans un vrai jeu on les créerait)
local function createRemoteIfNotExist(name)
    local remote = ReplicatedStorage:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = ReplicatedStorage
    end
    return remote
end

local BuyItemEvent = createRemoteIfNotExist("BuyItemEvent")
local RequestRebirthEvent = createRemoteIfNotExist("RequestRebirthEvent")

function ShopManager.Init()
    -- Gérer l'achat d'items
    BuyItemEvent.OnServerEvent:Connect(function(player, category, itemId)
        local leaderstats = player:FindFirstChild("leaderstats")
        if not leaderstats then return end

        local categoryItems = ITEMS[category]
        if not categoryItems then return end

        local itemToBuy = nil
        for _, item in ipairs(categoryItems) do
            if item.id == itemId then
                itemToBuy = item
                break
            end
        end

        if itemToBuy then
            local currencyStat = leaderstats:FindFirstChild(itemToBuy.currency)
            if currencyStat and currencyStat.Value >= itemToBuy.price then
                -- Acheter
                currencyStat.Value = currencyStat.Value - itemToBuy.price
                -- TODO: Sauvegarder l'inventaire du joueur (DataStore de l'inventaire)
                -- TODO: Équiper l'item
                print(player.Name .. " a acheté " .. itemToBuy.name)
            end
        end
    end)

    -- Gérer les Rebirths
    RequestRebirthEvent.OnServerEvent:Connect(function(player)
        local leaderstats = player:FindFirstChild("leaderstats")
        if not leaderstats then return end

        local level = leaderstats:FindFirstChild("Level")
        local rebirths = leaderstats:FindFirstChild("Rebirths")
        local size = leaderstats:FindFirstChild("Size")

        if level and rebirths and size then
            if level.Value >= REBIRTH_REQUIREMENT_LEVEL then
                -- Effectuer le Rebirth
                level.Value = 1
                size.Value = 10 -- STARTING_SIZE (idéalement récupéré de GameManager)
                rebirths.Value = rebirths.Value + 1

                -- Si le personnage existe, le réinitialiser visuellement (ou le tuer pour respawn)
                if player.Character then
                    local humanoid = player.Character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid.Health = 0
                    end
                end
                print(player.Name .. " a fait un Rebirth ! Total: " .. rebirths.Value)
            end
        end
    end)
end

return ShopManager
