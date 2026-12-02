-- globalGameSettings.lua - Configuracion global de juegos de Wii y GameCube
-- Se aplica a los juegos que tienen "Usar config. global" en Si.
-- Los juegos nuevos la usan por defecto; los que ya estaban configurados
-- conservan su configuracion hasta que se les active esa opcion.

require 'scripts/class'
require 'scripts/menuSystem'
require 'scripts/settingsMenu'
require 'scripts/gameConfigMenu'

globalGameSettings = class(SettingsMenu)

function globalGameSettings:setup(gameType)
    self.gameType = gameType
    self.menuSystem.lineWidth = self.menuSystem.columnWidth - 40
    buildGameConfigMenu(self.menuSystem, gameType, GlobalGameConfig, true)
    self:load()
end

function globalGameSettings:load()
    GlobalGameConfig.open(self.gameType)
    local options = self.menuSystem:getEntriesWithOptions()
    for i = 1, #options do
        self.menuSystem:setEntryValue(options[i], GlobalGameConfig.getValue(options[i]))
    end
end

function globalGameSettings:save()
    GlobalGameConfig.open(self.gameType)
    local options = self.menuSystem:getEntriesWithOptions()
    for i = 1, #options do
        GlobalGameConfig.setValue(options[i], self.menuSystem:getEntryValue(options[i]))
    end
    GlobalGameConfig.save()
end

function globalGameSettings:draw(onFocus)
    self.menuSystem:printMenu(onFocus)
end

function globalGameSettings:handleInputs(onFocus)
    local down = Pad.gendown(0)

    -- Al salir con B se guarda la configuracion
    if down.BUTTON_B then
        self:save()
        handlingLeftColumn = true
        return
    end

    self.menuSystem:handleInputs()
end

wiiGlobalSettings = class(globalGameSettings)

function wiiGlobalSettings:init(font, lineHeight, columnWidth, sideMargin)
    SettingsMenu.init(self, font, lineHeight, columnWidth, sideMargin)
    self:setup(GlobalGameConfig.gameType.WII_GAME)
end

gcGlobalSettings = class(globalGameSettings)

function gcGlobalSettings:init(font, lineHeight, columnWidth, sideMargin)
    SettingsMenu.init(self, font, lineHeight, columnWidth, sideMargin)
    self:setup(GlobalGameConfig.gameType.GC_GAME)
end
