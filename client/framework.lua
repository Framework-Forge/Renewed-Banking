FullyLoaded = false

local function initalizeBanking()
    CreatePeds()
    local locales = locale:getAll()
    SendNUIMessage({
        action = 'updateLocale',
        translations = locales,
        currency = Config.currency,
        locale = locale.currentLocale
    })
end

function SendBankingLocale()
    local locales = locale:getAll()
    SendNUIMessage({
        action = 'updateLocale',
        translations = locales,
        currency = Config.currency,
        locale = locale.currentLocale
    })
end
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    Wait(100)
    FullyLoaded = true
    initalizeBanking()
end)

RegisterNetEvent('esx:playerLoaded', function()
    Wait(100)
    FullyLoaded = true
    initalizeBanking()
end)

AddEventHandler('onResourceStart', function(resourceName)
    Wait(100)
    if resourceName ~= GetCurrentResourceName() or FullyLoaded then return end
    local isLoaded = pr_lib.framework.IsPlayerLoaded
    if not isLoaded or not isLoaded() or FullyLoaded then return end
    FullyLoaded = true
    initalizeBanking()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    FullyLoaded = false
    DeletePeds()
end)

AddEventHandler('esx:onPlayerLogout', function()
    FullyLoaded = false
    DeletePeds()
end)
