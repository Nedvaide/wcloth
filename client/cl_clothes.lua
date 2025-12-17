local inShop = false

-- 🔧 Fonction d'applique d'un vêtement au ped
local function applyClothFromMetadata(md)
    if not md or not md.component or not md.drawable then return end

    local ped = PlayerPedId()

    if md.gender == "m" and not IsPedMale(ped) then
        TriggerEvent('chat:addMessage', { args = { "[Vêtements]", "Ce vêtement est pour un personnage masculin." } })
        return
    elseif md.gender == "f" and IsPedMale(ped) then
        TriggerEvent('chat:addMessage', { args = { "[Vêtements]", "Ce vêtement est pour un personnage féminin." } })
        return
    end

    SetPedComponentVariation(
        ped,
        md.component,
        md.drawable,
        md.texture or 0,
        md.palette or 0
    )
end

-- ✨ Utilisation d’un item (appelé par le serveur)
RegisterNetEvent('clothes:applyFromItem', function(item)
    if not item or type(item) ~= "table" then return end
    applyClothFromMetadata(item.metadata or {})
end)

-- 🛍️ Ouverture de la boutique (catalogue reçu du serveur)
RegisterNetEvent('clothes:openShopNUI', function(list, shopName)
    if inShop then return end
    inShop = true

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "openShop",
        shop   = shopName or "default",
        items  = list or {}
    })
end)

-- 🛍️ Commande de test pour ouvrir la boutique avec tout le catalogue
RegisterCommand("clothesshop", function()
    if inShop then return end
    TriggerServerEvent('clothes:requestCatalogue', nil)
end, false)

-- NUI -> fermer
RegisterNUICallback("closeShop", function(_, cb)
    inShop = false
    SetNuiFocus(false, false)
    cb(true)
end)

-- NUI -> acheter
RegisterNUICallback("buyCloth", function(data, cb)
    if not data or not data.articleId then cb(false) return end
    TriggerServerEvent('clothes:buy', data.articleId)
    cb(true)
end)

-- 🔁 Pour un preview côté NUI (ped clone)
-- -> tu peux envoyer les données à la NUI si tu veux des previews plus complexes.
RegisterNUICallback("previewCloth", function(data, cb)
    -- Ici tu peux soit :
    -- 1) appliquer directement sur le ped (simple),
    -- 2) OU envoyer les données à une autre NUI de preview,
    --    OU gérer un ped "preview" comme dans ton inventaire.
    if data then
        applyClothFromMetadata(data)
    end
    cb(true)
end)
