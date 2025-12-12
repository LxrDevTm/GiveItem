local QBCore = exports[Config.CoreResource]:GetCoreObject()

RegisterNetEvent('giveitemui:openMenu', function(items, players)
    if not items or #items == 0 then
        QBCore.Functions.Notify('No items found.', 'error')
        return
    end

    if not players or #players == 0 then
        QBCore.Functions.Notify('No players online.', 'error')
        return
    end

    local input = exports[Config.OxLibResource]:inputDialog(Config.MenuTitle or 'Give Item Menu', {
        {
            type = 'select',
            label = 'Item',
            options = items,
            required = true,
            searchable = true,
        },
        {
            type = 'select',
            label = 'Target Player (Online)',
            options = players,
            required = true,
            searchable = true,
        },
        {
            type = 'number',
            label = 'Amount',
            required = true,
            min = 1,
            default = 1,
        }
    })

    if not input then
        return
    end

    local itemName = input[1]
    local targetId = input[2]
    local amount   = input[3]

    if not itemName or not targetId or not amount then
        QBCore.Functions.Notify('Invalid input.', 'error')
        return
    end

    TriggerServerEvent('giveitemui:giveItem', itemName, tonumber(targetId) or 0, amount)
end)
