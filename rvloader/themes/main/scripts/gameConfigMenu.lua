-- gameConfigMenu.lua - Opciones de configuracion de juegos de Wii y GameCube
-- Lo usan la configuracion de cada juego (gamesview.lua) y la configuracion
-- global en Ajustes (settings.lua), para que siempre tengan las mismas opciones.
--   ms       : MenuSystem donde se agregan las opciones
--   gameType : tipo de juego (K.gameType.GC_GAME o K.gameType.WII_GAME)
--   K        : tabla con las constantes (GamesView o GlobalGameConfig)
--   isGlobal : true en la configuracion global (sin trucos ni mapeos por juego)

function buildGameConfigMenu(ms, gameType, K, isGlobal)
    if not isGlobal then
        -- Si esta en Si, el juego usa la configuracion global de Ajustes
        ms:addYesNoEntry("Use global config", false, K.config.YES, K.config.NO)
    end

    if gameType == K.gameType.GC_GAME then
        ms:addYesNoEntry("Force progressive", false, K.config.YES, K.config.NO)
        ms:addYesNoEntry("Force widescreen", false, K.config.YES, K.config.NO)
        ms:addYesNoEntry("Force RVL-DD stretching", false, K.config.YES, K.config.NO)
        ms:addYesNoEntry("Native SI", false, K.config.YES, K.config.NO)
        ms:addEntry("Video mode", false)
        ms:addEntryOption("Auto", K.nintendont.VIDEO_AUTO)
        ms:addEntryOption("NTSC", K.nintendont.VIDEO_NTSC)
        ms:addEntryOption("PAL50", K.nintendont.VIDEO_PAL50)
        ms:addEntryOption("PAL60", K.nintendont.VIDEO_PAL60)
        ms:addEntryOption("MPAL", K.nintendont.VIDEO_MPAL)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        ms:addEntry("Language", false)
        ms:addEntryOption("Auto", K.nintendont.LANG_AUTO)
        ms:addEntryOption("English", K.nintendont.LANG_ENGLISH)
        ms:addEntryOption("German", K.nintendont.LANG_GERMAN)
        ms:addEntryOption("French", K.nintendont.LANG_FRENCH)
        ms:addEntryOption("Spanish", K.nintendont.LANG_SPANISH)
        ms:addEntryOption("Italian", K.nintendont.LANG_ITALIAN)
        ms:addEntryOption("Dutch", K.nintendont.LANG_DUTCH)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        if not isGlobal then
            ms:addYesNoEntry("Enable Cheats", false, K.config.YES, K.config.NO)
        end
        ms:addYesNoEntry("Memory Card Emulation", false, K.config.YES, K.config.NO)
        ms:addEntry("Max Pads", false)
        ms:addRangeToOptions(1, 4, 1)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        ms:addEntry("Video Width", false)
        ms:addEntryOption("Auto", 0)
        ms:addRangeToOptions(640, 720, 1)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        if not isGlobal and Gcp.isV2() then
            ms:addEntry("Configure GC+2.0 map", false)
            ms:setEntrySelectAction(activateGCPMapping)
        end
    elseif gameType == K.gameType.WII_GAME then
        -- Idioma del juego: 0 = automatico; 1..8 = codigo de idioma de la Wii + 1
        ms:addEntry("Game Language", false)
        ms:addEntryOption("Auto", 0)
        ms:addEntryOption("Japanese", 1)
        ms:addEntryOption("English", 2)
        ms:addEntryOption("German", 3)
        ms:addEntryOption("French", 4)
        ms:addEntryOption("Spanish", 5)
        ms:addEntryOption("Italian", 6)
        ms:addEntryOption("Dutch", 7)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        ms:addEntry("Enable WiFi", false)
        ms:addEntryOption("Auto", K.hiidra.WIFI_AUTO)
        ms:addEntryOption("Yes", K.hiidra.WIFI_ON)
        ms:addEntryOption("No", K.hiidra.WIFI_OFF)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        ms:addYesNoEntry("Enable Bluetooth", false, K.config.YES, K.config.NO)
        ms:addYesNoEntry("Enable USB saves", false, K.config.YES, K.config.NO)
        ms:addYesNoEntry("Enable GC2Wiimote", false, K.config.YES, K.config.NO)
        if not isGlobal then
            ms:addEntry("Configure GC2Wiimote", false)
            ms:setEntrySelectAction(activateGC2WMapping)
        end
        ms:addYesNoEntry("Patch MX chip", false, K.config.YES, K.config.NO)
        ms:addEntry("PADRead Mode", false)
        ms:addEntryOption("Auto", K.hiidra.PADREAD_AUTO)
        ms:addEntryOption("Bypass", K.hiidra.PADREAD_BYPASS)
        ms:addEntryOption("Redirect", K.hiidra.PADREAD_REDIRECT)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        ms:addEntry("Deflicker Mode", false)
        ms:addEntryOption("Auto", K.hiidra.DEFLICKER_AUTO)
        ms:addEntryOption("OFF (Safe)", K.hiidra.DEFLICKER_OFF)
        ms:addEntryOption("OFF (Extended)", K.hiidra.DEFLICKER_OFF_EXTENDED)
        ms:addEntryOption("ON (Low)", K.hiidra.DEFLICKER_ON_LOW)
        ms:addEntryOption("ON (Medium)", K.hiidra.DEFLICKER_ON_MEDIUM)
        ms:addEntryOption("ON (High)", K.hiidra.DEFLICKER_ON_HIGH)
        ms:setEntryIncreaseAction(ms.increaseEntryValue)
        ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        if not isGlobal then
            ms:addYesNoEntry("Enable Cheats", false, K.config.YES, K.config.NO)
        end
        if not isGlobal then
            ms:addEntry("Cheats Hooktype", false)
            ms:addEntryOption("VBI", K.hiidra.HOOKTYPE_VBI)
            ms:addEntryOption("KPADRead", K.hiidra.HOOKTYPE_KPADRead)
            ms:addEntryOption("Joypad", K.hiidra.HOOKTYPE_Joypad)
            ms:addEntryOption("GXDraw", K.hiidra.HOOKTYPE_GXDraw)
            ms:addEntryOption("GXFlush", K.hiidra.HOOKTYPE_GXFlush)
            ms:addEntryOption("OSSleepThread", K.hiidra.HOOKTYPE_OSSleepThread)
            ms:addEntryOption("AXNextFrame", K.hiidra.HOOKTYPE_AXNextFrame)
            ms:setEntryIncreaseAction(ms.increaseEntryValue)
            ms:setEntryDecreaseAction(ms.decreaseEntryValue)
        end
        if not isGlobal then
            ms:addEntry("Configure cheats", false)
            ms:setEntrySelectAction(activateCheatsConfig)
        end
    end
end
