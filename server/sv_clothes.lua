local ClothesCacheById = {}
local ClothesList = {}

-- 🔁 Chargement catalogue BDD
local function loadClothesCatalogue()
    ClothesCacheById = {}
    ClothesList = {}

    local rows = MySQL.Sync.fetchAll("SELECT * FROM clothes_catalogue WHERE is_active = 1", {})

    for _, r in ipairs(rows) do
        ClothesCacheById[r.article_id] = r
        ClothesList[#ClothesList+1] = r
    end

    print(("[Clothes] Catalogue chargé (%d articles)"):format(#ClothesList))
end

CreateThread(function()
    Wait(2000)
    loadClothesCatalogue()
end)

RegisterCommand("reloadclothes", function(src)
    if src ~= 0 then return end
    loadClothesCatalogue()
end, false)

-- 🔧 FONCTION A ADAPTER : ajout dans ton inventaire
---@param src number
---@param itemName string
---@param count number
---@param metadata table
local function AddItemToInventory(src, itemName, count, metadata)
    -- ADAPTE ICI à ton système d’inventaire
    -- Exemple ESX basique:
    -- local xPlayer = ESX.GetPlayerFromId(src)
    -- xPlayer.addInventoryItem(itemName, count, metadata)
    --
    -- Exemple Warni (si tu as un export comme ça):
    -- exports['warni_inventory']:addItem(src, itemName, count, metadata)

    print(("[Clothes] AddItemToInventory -> src=%d, item=%s, count=%d"):format(src, itemName, count))
end

-- 🛍️ Envoi du catalogue à un client (pour NUI)
RegisterNetEvent('clothes:requestCatalogue', function(shop)
    local src = source
    local shopList = {}

    for _, row in ipairs(ClothesList) do
        if (not shop) or row.shop == shop then
            shopList[#shopList+1] = {
                article_id = row.article_id,
                label      = row.label,
                gender     = row.gender,
                category   = row.category,
                price      = row.price,
                component  = row.component,
                drawable   = row.drawable,
                texture    = row.texture,
                palette    = row.palette
            }
        end
    end

    TriggerClientEvent('clothes:openShopNUI', src, shopList, shop or "default")
end)

-- 🛒 Achat d’un article
RegisterNetEvent('clothes:buy', function(articleId)
    local src = source
    local xPlayer = ESX and ESX.GetPlayerFromId(src) or nil

    local cfg = ClothesCacheById[articleId]
    if not cfg then
        print(("[Clothes] Article inconnu: %s"):format(articleId))
        return
    end

    local price = cfg.price or 0

    if xPlayer then
        if xPlayer.getMoney() < price then
            TriggerClientEvent('esx:showNotification', src, "Tu n'as pas assez d'argent.")
            return
        end
        xPlayer.removeMoney(price)
    else
        -- si tu n'utilises pas ESX, gère ton argent ici
    end

    -- Type d'item en fonction de la catégorie
    local baseItem = ({
        top    = "cloth_top",
        pants  = "cloth_pants",
        shoes  = "cloth_shoes",
        acc    = "cloth_accessory",
        hat    = "cloth_accessory",
        mask   = "cloth_accessory",
        bag    = "cloth_accessory",
    })[cfg.category] or "cloth_top"

    local metadata = {
        label     = cfg.label,
        gender    = cfg.gender,
        category  = cfg.category,
        component = cfg.component,
        drawable  = cfg.drawable,
        texture   = cfg.texture,
        palette   = cfg.palette or 0,
        articleId = cfg.article_id,
        price     = cfg.price
    }

    AddItemToInventory(src, baseItem, 1, metadata)

    if xPlayer then
        TriggerClientEvent('esx:showNotification', src, "Tu as acheté ~b~"..cfg.label.."~s~.")
    end
end)

-- 🧥 Utilisation d’un vêtement depuis l’inventaire
-- => à appeler depuis ton système d’inventaire avec l’item COMPLET (name + metadata)
RegisterNetEvent('clothes:useFromInventory', function(item)
    local src = source
    if type(item) ~= "table" then return end

    TriggerClientEvent('clothes:applyFromItem', src, item)
end)
