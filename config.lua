Config = {}

Config.General = {
    drawDistance   = 10.0,
    markerType     = 1,
    startKey       = 38,         -- Touche E
    cancelDistance = 8.0,
    moneyAccount   = 'black_money',    -- 'money' ou 'black_money'
    minPolice      = 1,          -- nombre de policiers minimum en ligne pour lancer un braquage
    enableMinigame = true,       -- active le minijeu avant de commencer
    minigameSeqLen = 3,          -- (non utilisé si ox_lib.skillCheck)
    minigameTimeout = 3000       -- (non utilisé si ox_lib.skillCheck)
}

Config.Banks = {
    {
        name = "Banque Centrale",
        pos = vector3(146.7113, -1045.0118, 29.3778),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 300,
        rewardMin = 15000,
        rewardMax = 25000,
        requiredPolice = 2,
        cooldown = 3600 -- 1 heure en secondes
    },
    {
        name = "Banque Centre-Ville",
        pos = vector3(310.8889, -283.1073, 54.1745),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 240,
        rewardMin = 15000,
        rewardMax = 25000,
                requiredPolice = 2,
        cooldown = 3600 -- 1 min
    },
    {
        name = "Banque Centre-Ville (ls custom)",
        pos = vector3(-354.3624, -54.0395, 49.0463),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 360,
        rewardMin = 15000,
        rewardMax = 25000,
                requiredPolice = 2,
        cooldown = 3600 -- 1 heures
    },
    {
        name = "Banque Momingwood",
        pos = vector3(-1211.7692, -335.7695, 37.7908),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 360,
        rewardMin = 15000,
        rewardMax = 25000,
                requiredPolice = 2,
        cooldown = 3600 -- 1 heures
    },
    {
        name = "Banque Autoroute",
        pos = vector3(-2957.4492, 481.1508, 15.7069),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 360,
        rewardMin = 15000,
        rewardMax = 25000,
                requiredPolice = 2,
        cooldown = 3600 -- 2 heures
    },
    {
        name = "Banque Sandy Shores",
        pos = vector3(1176.8196, 2711.7646, 38.0978),
        requiredItem = "hack_usb",
        requiredCount = 1,
        robTime = 360,
        rewardMin = 15000,
        rewardMax = 25000,
        requiredPolice = 2,
        cooldown = 3600 -- 1 heures
    },
        {
        name = "Banque Paleto",
        pos = vector3(-106.9717, 6474.6636, 31.6267),
        requiredItem = "hack_usb",
        requiredCount = 2,
        robTime = 360,
        rewardMin = 15000,
        rewardMax = 25000,
        requiredPolice = 2,
        cooldown = 7200 -- 2 heures
    },
            {
        name = "Pacifique Banque",
        pos = vector3(258.4832, 215.9822, 101.6835),
        requiredItem = "hack_usb",
        requiredCount = 10,
        robTime = 360,
        rewardMin = 200000,
        rewardMax = 350000,
        requiredPolice = 7,
        cooldown = 72000 -- 2 heures
    },
}
