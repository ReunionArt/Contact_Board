-- MainServer.lua
-- Placer ce script dans ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- On suppose que les modules sont placés dans ServerScriptService
-- Pour notre environnement de test on va utiliser require avec le chemin relatif
-- mais dans un vrai jeu Roblox, ils seraient dans ReplicatedStorage ou ServerScriptService
-- On fait un script principal qui appelle les autres.

-- Dans notre structure de répertoire actuelle, nous n'avons pas d'arborescence Roblox complète
-- Nous devons donc adapter. Dans un vrai projet Roblox, on ferait `require(script.Parent.SphereManager)`.

-- Par simulation d'un environnement Roblox, voici comment ça devrait s'initialiser :
local SphereManager = require(script.Parent.SphereManager)
local InteractionManager = require(script.Parent.InteractionManager)
local Monetization = require(script.Parent.Monetization)

-- GameManager s'initialise de lui-même car on a directement mis des `Players.PlayerAdded:Connect` dedans,
-- mais nous devons nous assurer qu'il est chargé.
require(script.Parent.GameManager)

-- Initialiser la boutique (nouveau module)
local ShopManager = require(script.Parent.ShopManager)
ShopManager.Init()

-- Initialiser la monétisation
Monetization.Init()

-- Démarrer la génération de sphères et de bonus
SphereManager.StartSpawning()

-- Démarrer la boucle de collision (absorption)
InteractionManager.StartCollisionLoop()

print("Jeu initialisé avec succès !")
