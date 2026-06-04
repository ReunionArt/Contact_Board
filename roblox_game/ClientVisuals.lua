local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local BASE_ABSORPTION_RADIUS = 5

-- Création du cercle d'absorption
local function createAbsorptionCircle(character)
    if character:FindFirstChild("AbsorptionCircle") then return end

    local circle = Instance.new("Part")
    circle.Name = "AbsorptionCircle"
    circle.Size = Vector3.new(0.1, 0.1, 0.1)
    circle.Anchored = true
    circle.CanCollide = false
    circle.CastShadow = false
    circle.Color = Color3.fromRGB(255, 255, 255)
    circle.Material = Enum.Material.Neon
    circle.Transparency = 1

    -- Utilisation d'un decal/texture pour faire les pointillés
    local decal = Instance.new("Decal")
    decal.Texture = "rbxassetid://6022837330" -- ID fictif pour un cercle en pointillés, à remplacer
    decal.Face = Enum.NormalId.Top
    decal.Parent = circle

    circle.Parent = character

    -- Mise à jour visuelle du cercle
    local renderConnection
    renderConnection = RunService.RenderStepped:Connect(function()
        if character and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0 then
            local currentSize = character:FindFirstChild("CurrentSize")
            local sizeVal = currentSize and currentSize.Value or 10

            local hasMagnet = character:FindFirstChild("HasMagnet")
            local radius = BASE_ABSORPTION_RADIUS + (sizeVal * 0.1)

            if hasMagnet then
                radius = radius * 3
                circle.Color = Color3.fromRGB(255, 100, 100) -- Rouge si aimant actif
            else
                circle.Color = Color3.fromRGB(255, 255, 255)
            end

            circle.Size = Vector3.new(radius * 2, 0.1, radius * 2)
            circle.Position = character.HumanoidRootPart.Position - Vector3.new(0, character.HumanoidRootPart.Size.Y/2 + 2.5, 0)

            -- Ajustement de la caméra basé sur la taille
            camera.FieldOfView = math.clamp(70 + (sizeVal * 0.05), 70, 120)
        else
            -- Si le personnage est détruit ou mort, on déconnecte l'événement pour éviter les fuites de mémoire
            if renderConnection then
                renderConnection:Disconnect()
                renderConnection = nil
            end
        end
    end)
end

player.CharacterAdded:Connect(function(character)
    createAbsorptionCircle(character)
end)

if player.Character then
    createAbsorptionCircle(player.Character)
end
