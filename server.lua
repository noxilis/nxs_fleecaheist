local ESX = exports["es_extended"]:getSharedObject()

local activePlayerRob = {}  -- ✅ protection anti-cheat: enregistre quels joueurs sont en braquage

-- ✅ Webhook
local webhook = "https://discord.com/api/webhooks/1411915439772139530/x-NXx7Wa_Z374Uhb5bvugGEYr6DbTlm5S868vvJCv7TrNwRXjeX7CuH-DWSbHLchO_oL"

local function LogDiscord(title, msg, color)
    PerformHttpRequest(webhook, function() end, "POST", json.encode({
        username = "Fleeca - Logs",
        embeds = {{
            title = title,
            description = msg,
            color = color or 3066993
        }}
    }), { ["Content-Type"] = "application/json" })
end

local lastRob = {}       -- cooldown: lastRob[bank.name] = timestamp
local activeRob = {}     -- banque actuellement braquée

-- ✅ compter policiers
local function CountPolice()
    local count = 0
    for _, playerId in ipairs(ESX.GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
            local job = xPlayer.getJob()
            if job and (job.name == "police" or job.name == "saspn") then
                count = count + 1
            end
        end
    end
    return count
end

-- ✅ check item
RegisterServerEvent("bankrob:server:checkItemSync")
AddEventHandler("bankrob:server:checkItemSync", function(item, count)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local has = false

    if xPlayer then
        local inv = xPlayer.getInventoryItem(item)
        if inv and inv.count >= (count or 1) then has = true end
    end

    TriggerClientEvent("bankrob:client:itemChecked", src, has)
end)

-- ✅ remove item
RegisterServerEvent("bankrob:server:removeItem")
AddEventHandler("bankrob:server:removeItem", function(item, count)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        xPlayer.removeInventoryItem(item, count)
    end
end)

-- ✅ demande démarrage
RegisterServerEvent("bankrob:server:requestStart")
AddEventHandler("bankrob:server:requestStart", function(bankIndex)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local bank = Config.Banks[bankIndex]
    if not bank then
        TriggerClientEvent("bankrob:client:startResult", src, false, "Banque introuvable.")
        return
    end

    if activeRob[bank.name] then
        TriggerClientEvent("bankrob:client:startResult", src, false, "Cette banque est déjà braquée.")
        return
    end

    -- ✅ policiers
    local policeCount = CountPolice()
    if policeCount < (bank.requiredPolice or 0) then
        TriggerClientEvent("bankrob:client:startResult", src, false,
            ("Il faut ~b~%s policiers~s~ en ville (actuellement %s)")
            :format(bank.requiredPolice, policeCount)
        )
        LogDiscord("Tentative refusée",
            ("%s (%s) tente de braquer %s mais manque de policiers (%s/%s)")
            :format(xPlayer.getName(), src, bank.name, policeCount, bank.requiredPolice),
            15158332
        )
        return
    end

    -- ✅ cooldown
    local now = os.time()
    if lastRob[bank.name] then
        local since = now - lastRob[bank.name]
        if bank.cooldown and since < bank.cooldown then
            local remaining = bank.cooldown - since
            TriggerClientEvent("bankrob:client:startResult", src, false,
                ("Cette banque est encore sécurisée, reviens dans %s secondes.")
                :format(remaining)
            )
            LogDiscord("Cooldown actif",
                ("%s (%s) a essayé de braquer %s (reste %s sec)")
                :format(xPlayer.getName(), src, bank.name, remaining),
                15158332
            )
            return
        end
    end

    -- ✅ autoriser
    activeRob[bank.name] = true
    activePlayerRob[src] = bank.name -- ✅ protection anti-cheat

    TriggerClientEvent("bankrob:client:startResult", src, true, "GO")

    LogDiscord("Braquage commencé",
        ("%s (%s) commence un braquage à %s")
        :format(xPlayer.getName(), src, bank.name),
        16753920
    )
end)

-- ✅ donner la récompense (protégé)
RegisterServerEvent("bankrob:server:giveReward")
AddEventHandler("bankrob:server:giveReward", function(bankName, minReward, maxReward)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    -- ✅ ANTI-CHEAT : le joueur a-t-il réellement braqué ?
    if activePlayerRob[src] ~= bankName then
        print(("^1[ANTI-CHEAT] %s (%s) a tenté de giveReward sans braquage.")
            :format(xPlayer.getName(), src))
        LogDiscord("⚠ Tentative Cheat",
            ("%s (%s) a tenté de forcer la récompense sans braquage.")
            :format(xPlayer.getName(), src),
            16711680
        )
        return
    end

    activePlayerRob[src] = nil -- ✅ 1 seule récompense

    local reward = math.random(minReward, maxReward)

    if Config.General.moneyAccount == "black_money" then
        xPlayer.addAccountMoney("black_money", reward)
    else
        xPlayer.addMoney(reward)
    end

    -- ✅ cooldown
    lastRob[bankName] = os.time()
    activeRob[bankName] = nil

    TriggerClientEvent("esx:showNotification", src, ("~g~Vous avez reçu %s$"):format(reward))

    LogDiscord("Braquage réussi",
        ("%s (%s) a braqué %s et gagné %s$")
        :format(xPlayer.getName(), src, bankName, reward),
        5763719
    )
end)

-- ✅ annulation
RegisterServerEvent("bankrob:server:cancelRob")
AddEventHandler("bankrob:server:cancelRob", function(bankName)
    activeRob[bankName] = nil
    activePlayerRob[source] = nil -- ✅ important !
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        LogDiscord("Braquage annulé",
            ("%s (%s) a quitté la zone pendant %s")
            :format(xPlayer.getName(), src, bankName),
            15158332
        )
    end
end)

-- ✅ alerte police
RegisterServerEvent("bankrob:server:policeAlert")
AddEventHandler("bankrob:server:policeAlert", function(bankName, pos)
    local src = source

    -- ✅ protection : seulement ceux qui braquent peuvent alerter
    if activePlayerRob[src] ~= bankName then return end

    for _, playerId in ipairs(ESX.GetPlayers()) do
        local xP = ESX.GetPlayerFromId(playerId)
        if xP then
            local job = xP.getJob()
            if job and (job.name == "police" or job.name == "saspn") then
                TriggerClientEvent("bankrob:client:policeNotify", playerId, bankName, pos)
            end
        end
    end

    LogDiscord("Alerte Police",
        ("Alerte envoyée : braquage en cours à %s"):format(bankName),
        15105570
    )
end)
