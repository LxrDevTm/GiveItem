local QBCore = exports[Config.CoreResource]:GetCoreObject()

local function IsAllowed(src)
    for _, perm in ipairs(Config.AllowedPermissions or {}) do
        if QBCore.Functions.HasPermission(src, perm) then
            return true
        end
    end
    return false
end

local function GetCharNameFromPlayer(Player)
    if not Player or not Player.PlayerData then return 'Unknown' end

    local charinfo = Player.PlayerData.charinfo
    if type(charinfo) == 'string' then
        local ok, decoded = pcall(json.decode, charinfo)
        if ok and decoded then charinfo = decoded end
    end

    if charinfo and (charinfo.firstname or charinfo.lastname) then
        local fname = charinfo.firstname or ''
        local lname = charinfo.lastname or ''
        local full = (fname .. ' ' .. lname):gsub('^%s+', ''):gsub('%s+$', '')
        if full ~= '' then
            return full
        end
    end

    if Player.PlayerData.name then
        return Player.PlayerData.name
    end

    return 'Unknown'
end

local function GetSteamNameFromSource(src)
    local name = GetPlayerName(src)
    if not name or name == '' then
        return 'Unknown'
    end
    return name
end

local function SendLogToDiscord(title, description)
    if not Config.EnableDiscordLog then return end
    if not Config.Webhook or Config.Webhook == '' then return end

    local payload = json.encode({
        username = 'Logs',
        embeds = {{
            title = title,
            description = description,
            color = 16711680,
            footer = { text = 'Give Item Menu' },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }}
    })

    PerformHttpRequest(Config.Webhook, function() end, 'POST', payload, {
        ['Content-Type'] = 'application/json'
    })
end

local function BuildItems()
    local items = {}

    for name, data in pairs(QBCore.Shared.Items or {}) do
        if type(data) == 'table' then
            local label = data.label or name
            items[#items+1] = {
                value = name,
                label = string.format('%s (%s)', label, name)
            }
        end
    end

    table.sort(items, function(a, b)
        return a.label < b.label
    end)

    return items
end

local function BuildPlayers()
    local list = {}
    local players = QBCore.Functions.GetPlayers()

    for _, src in ipairs(players) do
        local Player = QBCore.Functions.GetPlayer(src)
        if Player then
            local charName  = GetCharNameFromPlayer(Player)
            local steamName = GetSteamNameFromSource(src)
            list[#list+1] = {
                value = src,
                label = string.format('ID %s | %s | %s', src, charName, steamName)
            }
        end
    end

    table.sort(list, function(a, b)
        return a.label < b.label
    end)

    return list
end

QBCore.Commands.Add(Config.Command or 'giveitemui', 'Open Give Item Menu', {}, false, function(source, args)
    if not IsAllowed(source) then
        TriggerClientEvent('QBCore:Notify', source, 'You dont have permission to use this.', 'error')
        return
    end

    local items = BuildItems()
    if #items == 0 then
        TriggerClientEvent('QBCore:Notify', source, 'No items found in QBCore.Shared.Items.', 'error')
        return
    end

    local players = BuildPlayers()
    if #players == 0 then
        TriggerClientEvent('QBCore:Notify', source, 'No players online.', 'error')
        return
    end

    TriggerClientEvent('giveitemui:openMenu', source, items, players)
end, Config.MinPermission or 'admin')


RegisterNetEvent('giveitemui:giveItem', function(itemName, targetId, amount)
    local src = source

    if not IsAllowed(src) then
        TriggerClientEvent('QBCore:Notify', src, 'You dont have permission to use this.', 'error')
        return
    end

    if type(itemName) ~= 'string' or not QBCore.Shared.Items[itemName] then
        TriggerClientEvent('QBCore:Notify', src, 'Invalid item.', 'error')
        return
    end

    targetId = tonumber(targetId)
    amount   = tonumber(amount) or 1

    if not targetId or targetId <= 0 then
        TriggerClientEvent('QBCore:Notify', src, 'Invalid player ID.', 'error')
        return
    end

    if amount <= 0 then
        TriggerClientEvent('QBCore:Notify', src, 'Invalid amount.', 'error')
        return
    end

    local Target = QBCore.Functions.GetPlayer(targetId)
    if not Target then
        TriggerClientEvent('QBCore:Notify', src, 'Player not online.', 'error')
        return
    end

    local Admin       = QBCore.Functions.GetPlayer(src)
    local targetName  = GetCharNameFromPlayer(Target)
    local adminName   = GetCharNameFromPlayer(Admin)
    local adminSteam  = GetSteamNameFromSource(src)
    local targetSteam = GetSteamNameFromSource(targetId)
    local timeStr     = os.date('%Y-%m-%d %H:%M:%S')

    local success = Target.Functions.AddItem(itemName, amount)
    if not success then
        TriggerClientEvent('QBCore:Notify', src, 'Failed to add item (inventory full?)', 'error')
        return
    end

    TriggerClientEvent('QBCore:Notify', src,
        string.format('Gave %sx %s to %s (ID %s)', amount, itemName, targetName, targetId),
        'success'
    )

    TriggerClientEvent('QBCore:Notify', targetId,
        string.format('You received %sx %s from %s', amount, itemName, adminName),
        'success'
    )

    if Config.EnableConsoleLog then
        print(string.format(
            '[%s] %s (ID %s | Steam %s) gave %sx %s to %s (ID %s | Steam %s)',
            timeStr, adminName, src, adminSteam, amount, itemName, targetName, targetId, targetSteam
        ))
    end

    local desc = string.format(
        '**Time:** %s\n**Admin:** %s (ID %s | Steam: %s)\n**Target:** %s (ID %s | Steam: %s)\n**Item:** %s\n**Amount:** %s',
        timeStr, adminName, src, adminSteam, targetName, targetId, targetSteam, itemName, amount
    )
    SendLogToDiscord('Give Item (Online)', desc)
end)
