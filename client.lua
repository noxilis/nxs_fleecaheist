local ESX = exports["es_extended"]:getSharedObject()

local isRobbing = false
local currentBank = nil
local currentBankIndex = nil

RegisterNetEvent("bankrob:client:startResult")
RegisterNetEvent("bankrob:client:itemChecked")
RegisterNetEvent("bankrob:client:policeNotify")

local function Notify(msg)
    ESX.ShowNotification(msg)
end

local function Draw3DText(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255,255,255,215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-----------------------------------------
-- ✅ Alertes Police
-----------------------------------------
AddEventHandler("bankrob:client:policeNotify", function(bankName, pos)
    ESX.ShowNotification(("~r~Braquage en cours : %s"):format(bankName))

    -- ✅ Bip radio (InteractSound)
    TriggerEvent('InteractSound_CL:PlayOnOne', 'rp_radio', 0.6)

    local blip = AddBlipForCoord(pos.x, pos.y, pos.z)
    SetBlipSprite(blip, 161)
    SetBlipScale(blip, 1.2)
    SetBlipColour(blip, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Braquage Banque")
    EndTextCommandSetBlipName(blip)

    Citizen.Wait(20000)
    RemoveBlip(blip)
end)

-----------------------------------------
-- ✅ Vérification item ESX (Promise)
-----------------------------------------
local function HasItem(item, count, timeout)
    local p = promise.new()
    local handler

    handler = AddEventHandler("bankrob:client:itemChecked", function(has)
        p:resolve(has)
        RemoveEventHandler(handler)
    end)

    TriggerServerEvent("bankrob:server:checkItemSync", item, count)
    return Citizen.Await(p, timeout or 2000)
end

-----------------------------------------
-- ✅ Check cooldown & police
-----------------------------------------
local function RequestStart(bankIndex, timeout)
    local p = promise.new()
    local handler

    handler = AddEventHandler("bankrob:client:startResult", function(ok, msg)
        p:resolve({ok = ok, msg = msg})
        RemoveEventHandler(handler)
    end)

    TriggerServerEvent("bankrob:server:requestStart", bankIndex)
    return Citizen.Await(p, timeout or 2000)
end

-----------------------------------------
-- ✅ Boucle principale
-----------------------------------------
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pcoords = GetEntityCoords(ped)

        for idx, bank in ipairs(Config.Banks) do
            local dist = #(pcoords - bank.pos)
            if dist < Config.General.drawDistance then
                sleep = 0
                DrawMarker(
                    Config.General.markerType,
                    bank.pos.x, bank.pos.y, bank.pos.z - 1.0,
                    0,0,0,0,0,0,
                    1.2,1.2,0.5,
                    255,0,0,100,
                    false,false,2,false
                )

                if dist < 1.5 and not isRobbing then
                    Draw3DText(
                        bank.pos.x, bank.pos.y, bank.pos.z + 1.0,
                        "Appuyez sur [~g~E~s~] pour braquer\n" ..
                        bank.name .. "\nTemps: " .. bank.robTime .. "s\nRécompense: $" .. bank.rewardMin .. " - $" .. bank.rewardMax
                    )

                    if IsControlJustReleased(0, Config.General.startKey) then
                        
                        -- ✅ Check cooldown et police
                        local result = RequestStart(idx)
                        if not result then
                            Notify("Erreur serveur.")
                        else
                            if not result.ok then
                                Notify("~r~" .. result.msg)

                            else
                                -- ✅ Check item
                                local has = HasItem(bank.requiredItem, bank.requiredCount)
                                if not has then
                                    Notify("~r~Vous n'avez pas l'équipement requis.")
                                    TriggerServerEvent("bankrob:server:cancelRob", bank.name)

                                else
                                    -- ✅ Minijeu ox_lib
                                    if Config.General.enableMinigame then
                                        local win = lib.skillCheck({'easy','medium','medium'})
                                        if not win then
                                            Notify("~r~Minijeu échoué")
                                            TriggerServerEvent("bankrob:server:cancelRob", bank.name)
                                            goto continue_bank_loop
                                        end
                                    end

                                    -- ✅ enlever l'item
                                    TriggerServerEvent("bankrob:server:removeItem", bank.requiredItem, bank.requiredCount)

                                    -- ✅ DÉBUT DU BRAQUAGE
                                    isRobbing     = true
                                    currentBank   = bank
                                    currentBankIndex = idx

                                    Notify("~g~Braquage lancé ! Ne quittez pas la zone.")
                                    TriggerServerEvent("bankrob:server:policeAlert", bank.name, bank.pos)

                                    -- ✅ progressBar
                                    Citizen.CreateThread(function()
                                        local finished = lib.progressBar({
                                            duration = bank.robTime * 1000,
                                            label = 'Braquage en cours...',
                                            useWhileDead = false,
                                            canCancel = false, 
                                            disable = {
                                                move = false,
                                                car = true,
                                                combat = true,
                                                sprint = false,
                                                jump = true,
                                                exit = true,
                                            }
                                        })

                                        -- ✅ Fin du braquage si timer terminé
                                        if finished and isRobbing then
                                            TriggerServerEvent("bankrob:server:giveReward", bank.name, bank.rewardMin, bank.rewardMax)
                                            Notify("~g~Braquage terminé !")
                                            isRobbing = false
                                            currentBank = nil
                                        end
                                    end)

                                    -- ✅ Annulation si sortie de zone
Citizen.CreateThread(function()
    while isRobbing do
        Citizen.Wait(500)
        local dist = #(GetEntityCoords(PlayerPedId()) - bank.pos)
        if dist > Config.General.cancelDistance then
            Notify("~r~Braquage annulé : vous avez quitté la zone !")
            isRobbing = false
            TriggerServerEvent("bankrob:server:cancelRob", bank.name)
            lib.cancelProgressBar()  -- ✅ fonction correcte
            return
        end
    end
end)


                                end -- has item
                            end -- ok
                        end -- result
                    end -- key released
                end -- dist < 1.5
            end -- drawDistance
            ::continue_bank_loop::
        end

        Citizen.Wait(sleep)
    end
end)

-----------------------------------------
-- ✅ Si la ressource restart → on stop la progressBar
-----------------------------------------
AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() then
        lib.cancelProgress()
        isRobbing = false
        currentBank = nil
    end
end)
