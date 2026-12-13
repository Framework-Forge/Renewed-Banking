-- Compatibility entry points for callers of the former context menus.
for _, event in ipairs({ 'accountManagmentMenu', 'viewAccountsMenu' }) do
    AddEventHandler('Renewed-Banking:client:' .. event, function()
        TriggerEvent('Renewed-Banking:client:openBankUI', { atm = false, view = 'accounts' })
    end)
end
