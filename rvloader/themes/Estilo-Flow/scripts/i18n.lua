-- i18n.lua - Traducción al español de la interfaz de RVLoader
--
-- Solo traduce el texto en el momento de dibujarlo (Gfx.print / Gfx.getTextWidth).
-- Los nombres internos de las opciones siguen en inglés porque RVLoader los usa
-- como claves para guardar la configuración de cada juego; así no se pierde
-- ni se rompe ninguna configuración guardada.
--
-- Para volver al inglés: cambia I18N_ENABLED a false.
-- Para corregir o agregar una traducción: edita la tabla de abajo.

if I18N_LOADED then return end
I18N_LOADED = true

local I18N_ENABLED = true

local ES = {
    -- Pestañas y títulos
    ["GC games"] = "Juegos GC",
    ["Wii games"] = "Juegos Wii",
    ["Wii VC"] = "Consola Virtual",
    ["Wii channels"] = "Canales Wii",
    ["Wii homebrews"] = "Homebrew Wii",
    ["Settings"] = "Ajustes",
    ["Loader"] = "Cargador",
    ["Controller"] = "Control",
    ["Power"] = "Energía",
    ["Fan"] = "Ventilador",
    ["Audio"] = "Audio",
    ["Status"] = "Estado",
    ["Info"] = "Info",
    ["About"] = "Acerca de",

    -- Botones de la parte de abajo
    ["Boot game"] = "Iniciar juego",
    ["Configure game"] = "Configurar juego",
    ["Boot homebrew"] = "Iniciar homebrew",
    ["Configure homebrew"] = "Configurar homebrew",
    ["Press L+R to go back"] = "Pulsa L+R para volver",

    -- Configuración del juego
    ["Video mode"] = "Modo de video",
    ["Language"] = "Idioma",
    ["Game Language"] = "Idioma del juego",
    ["Use global config"] = "Usar config. global",
    ["Wii global"] = "Wii global",
    ["GC global"] = "GC global",
    ["Max Pads"] = "Máx. controles",
    ["Video Width"] = "Ancho de video",
    ["Memory Card Emulation"] = "Emular Memory Card",
    ["Native SI"] = "SI nativo",
    ["Force progressive"] = "Forzar progresivo",
    ["Force widescreen"] = "Forzar pantalla ancha",
    ["Force RVL-DD stretching"] = "Forzar estirado RVL-DD",
    ["Enable USB saves"] = "Partidas en USB",
    ["Enable GC2Wiimote"] = "Activar GC2Wiimote",
    ["Configure GC2Wiimote"] = "Configurar GC2Wiimote",
    ["Configure GC+2.0 map"] = "Configurar mapa GC+2.0",
    ["Patch MX chip"] = "Parchear chip MX",
    ["PADRead Mode"] = "Modo PADRead",
    ["Deflicker Mode"] = "Modo antiparpadeo",
    ["Enable Cheats"] = "Activar trucos",
    ["Cheats Hooktype"] = "Tipo de hook (trucos)",
    ["Configure cheats"] = "Configurar trucos",
    ["Enable WiFi"] = "Activar WiFi",
    ["Enable Bluetooth"] = "Activar Bluetooth",
    ["Reinstall & boot"] = "Reinstalar e iniciar",

    -- Valores
    ["Yes"] = "Sí",
    ["No"] = "No",
    ["Auto"] = "Auto",
    ["None"] = "Ninguno",
    ["Never"] = "Nunca",
    ["Bypass"] = "Omitir (Bypass)",
    ["Redirect"] = "Redirigir",
    ["OFF (Safe)"] = "Apagado (seguro)",
    ["OFF (Extended)"] = "Apagado (extendido)",
    ["ON (Low)"] = "Encendido (bajo)",
    ["ON (Medium)"] = "Encendido (medio)",
    ["ON (High)"] = "Encendido (alto)",
    ["Japanese"] = "Japonés",
    ["English"] = "Inglés",
    ["German"] = "Alemán",
    ["French"] = "Francés",
    ["Spanish"] = "Español",
    ["Italian"] = "Italiano",
    ["Dutch"] = "Neerlandés",
    ["Standard"] = "Estándar",
    ["Sideways"] = "De lado",
    ["Nunchuk"] = "Nunchuk",
    ["Classic controller"] = "Control clásico",
    ["GC controller"] = "Control GC",
    ["Up"] = "Arriba",
    ["Down"] = "Abajo",
    ["Left"] = "Izquierda",
    ["Right"] = "Derecha",
    ["Buttons"] = "Botones",
    ["Analog"] = "Analógico",
    ["Digital"] = "Digital",
    ["Direct"] = "Directo",
    ["Toggle"] = "Alternar",
    ["Momentary"] = "Momentáneo",
    ["Radial"] = "Radial",
    ["Scaled radial"] = "Radial escalado",
    ["Active high"] = "Activo en alto",
    ["Active low"] = "Activo en bajo",
    ["Addressable"] = "Direccionable",
    ["Addressable type B"] = "Direccionable tipo B",
    ["Addressable type D"] = "Direccionable tipo D",
    ["Potentiometer"] = "Potenciómetro",
    ["Default (verbose)"] = "Predeterminado (detallado)",
    ["Spinning Disc"] = "Disco girando",

    -- Diálogos y acciones
    ["Save"] = "Guardar",
    ["Cancel"] = "Cancelar",
    ["Save config"] = "Guardar config.",
    ["Save configuration"] = "Guardar configuración",
    ["Map"] = "Asignar",
    ["Modifier"] = "Modificador",
    ["Neg. modifier"] = "Modif. negativo",
    ["Shift"] = "Shift",
    ["Press A to save or B to cancel."] = "Pulsa A para guardar o B para cancelar.",
    ["Press B to cancel."] = "Pulsa B para cancelar.",
    ["Press A to confirm, B to cancel."] = "Pulsa A para confirmar, B para cancelar.",
    ["Press B to cancel at any time"] = "Pulsa B para cancelar en cualquier momento",
    ["Otherwise press B"] = "Si no, pulsa B",
    ["Hold A+B to activate rumble"] = "Mantén A+B para activar la vibración",
    ["If nothing is held for 3 seconds this menu will disappear."] = "Si no mantienes nada por 3 segundos, este menú desaparecerá.",
    ["Multiple selections will be considered as independently valid."] = "Varias selecciones se toman como válidas por separado.",
    ["Only one button can be mapped at once."] = "Solo se puede asignar un botón a la vez.",
    ["Only one button can be used as modifier."] = "Solo un botón puede ser modificador.",
    ["Only one button can be used as negative modifier."] = "Solo un botón puede ser modificador negativo.",
    ["Only one stick can be used."] = "Solo se puede usar una palanca.",
    ["Hold the button for 1 second selected as modifier."] = "Mantén 1 segundo el botón que será el modificador.",
    ["Hold the button for 1 seconds selected as negative modifier."] = "Mantén 1 segundo el botón que será el modificador negativo.",
    ["Hold the button for 1 second to map to the selected action."] = "Mantén el botón 1 segundo para asignarlo a la acción.",
    ["Hold the buttons for 1 second to map to the selected action."] = "Mantén los botones 1 segundo para asignarlos a la acción.",
    ["Hold the stick for 1 second to map to the selected action."] = "Mantén la palanca 1 segundo para asignarla a la acción.",

    -- Ajustes del cargador
    ["Background image:"] = "Imagen de fondo:",
    ["Selected theme:"] = "Tema seleccionado:",
    ["Wii game loading screen"] = "Pantalla de carga de Wii",
    ["Misc settings"] = "Otros ajustes",
    ["Boot priiloader"] = "Iniciar Priiloader",
    ["Run installer"] = "Ejecutar instalador",
    ["Booting Hiidra"] = "Iniciando Hiidra",
    ["Developed by Aurelio"] = "Desarrollado por Aurelio",
    ["Powered by LUA"] = "Hecho con LUA",

    -- Ajustes de controles
    ["Buttons tester"] = "Probar botones",
    ["Sticks wizard"] = "Asistente de palancas",
    ["Sticks deadzone:"] = "Zona muerta palancas:",
    ["Sticks deadzone mode:"] = "Modo de zona muerta:",
    ["Triggers mode:"] = "Modo de gatillos:",
    ["Rumble intensity:"] = "Intensidad de vibración:",
    ["Wiimote orientation"] = "Orientación del Wiimote",
    ["Wiimote extension"] = "Extensión del Wiimote",
    ["Motion plus enabled"] = "Motion Plus activado",
    ["Test your sticks and make sure they work properly."] = "Prueba las palancas y revisa que funcionen bien.",
    ["Move the left stick to the far right."] = "Mueve la palanca izquierda todo a la derecha.",
    ["Move the left stick in anti-clockwise direction."] = "Gira la palanca izquierda en sentido antihorario.",
    ["Release the left stick."] = "Suelta la palanca izquierda.",
    ["Move the C-stick to the far right."] = "Mueve el C-stick todo a la derecha.",
    ["Move the C-stick in anti-clockwise direction."] = "Gira el C-stick en sentido antihorario.",
    ["Release the C-stick."] = "Suelta el C-stick.",
    ["Keep turning"] = "Sigue girando",
    ["Keep turning."] = "Sigue girando.",

    -- Energía, batería y ventilador (consolas portátiles)
    ["Charge settings"] = "Ajustes de carga",
    ["Charge voltage:"] = "Voltaje de carga:",
    ["Charging current:"] = "Corriente de carga:",
    ["Precharge current:"] = "Corriente de precarga:",
    ["Termination current:"] = "Corriente de corte:",
    ["Battery capacity:"] = "Capacidad de batería:",
    ["Charging"] = "Cargando",
    ["Not charging"] = "Sin cargar",
    ["Charging complete"] = "Carga completa",
    ["Enable shipping mode"] = "Activar modo de envío",
    ["The system will turn off."] = "El sistema se apagará.",
    ["Power can be re-enabled only by plugging in a charger."] = "Solo se puede volver a encender conectando un cargador.",
    ["Power button polarity:"] = "Polaridad botón encendido:",
    ["Power button type:"] = "Tipo de botón encendido:",
    ["Status LED intensity:"] = "Intensidad LED de estado:",
    ["Status LED type:"] = "Tipo de LED de estado:",
    ["Firmware settings"] = "Ajustes de firmware",
    ["Firmware update"] = "Actualizar firmware",
    ["Old version:"] = "Versión anterior:",
    ["New version:"] = "Versión nueva:",
    ["PMS2 version:"] = "Versión PMS2:",
    ["Update progress:"] = "Progreso:",
    ["Updating, don't power off!"] = "Actualizando, ¡no apagues!",
    ["Update complete! Will now return"] = "¡Actualización completa! Regresando",
    ["Update failed"] = "Falló la actualización",
    ["This might take several minutes"] = "Esto puede tardar varios minutos",
    ["Make sure you have /pms2.bin on your USB drive"] = "Revisa que /pms2.bin esté en tu USB",
    ["Make sure you have /pms2_lite.bin on your USB drive"] = "Revisa que /pms2_lite.bin esté en tu USB",
    ["Make sure you have /GCPlus2.0Update.hex on your USB drive"] = "Revisa que /GCPlus2.0Update.hex esté en tu USB",
    ["Fan speed:"] = "Velocidad ventilador:",
    ["Fan speed min:"] = "Velocidad mín.:",
    ["Fan speed max:"] = "Velocidad máx.:",
    ["Current fan speed:"] = "Velocidad actual:",
    ["Target temperature:"] = "Temperatura objetivo:",
    ["Temperature:"] = "Temperatura:",
    ["Speed:"] = "Velocidad:",
    ["Cur state:"] = "Estado actual:",
    ["Run calibration"] = "Calibrar",
    ["Performing fan calibration"] = "Calibrando ventilador",
    ["Hold L+R to cancel calibration"] = "Mantén L+R para cancelar la calibración",
    ["Press A if you hear the fan spinning"] = "Pulsa A si oyes girar el ventilador",
    ["Fan might stop spinning multiple times"] = "El ventilador puede detenerse varias veces",
    ["Calibration complete. Will now exit"] = "Calibración completa. Saliendo",
    ["Stablizing..."] = "Estabilizando...",
    ["Heating. Fan will not spin"] = "Calentando. El ventilador no girará",
    ["Cooling. Fan will spin at full speed"] = "Enfriando. El ventilador girará al máximo",
    ["No thermistor detected"] = "No se detectó termistor",
    ["Your cooling system is insufficient"] = "Tu sistema de enfriamiento es insuficiente",
    ["Turn the system off and improve the cooling system"] = "Apaga el sistema y mejora el enfriamiento",

    -- Audio
    ["Headphones volume:"] = "Volumen audífonos:",
    ["Speakers volume:"] = "Volumen bocinas:",
    ["Volume control system:"] = "Control de volumen:",

    -- Detección de hardware
    ["MX-Chip detected"] = "Chip MX detectado",
    ["GC+1.0 detected"] = "GC+1.0 detectado",
    ["GC+2.0 detected"] = "GC+2.0 detectado",
    ["PMS2 detected"] = "PMS2 detectado",
    ["PMS Lite detected"] = "PMS Lite detectado",
    ["UAMP HUD detected"] = "UAMP HUD detectado",
}

-- Textos que empiezan igual y luego llevan un valor (por ejemplo "Theme: main")
local ES_PREFIX = {
    {"Theme: ", "Tema: "},
    {"Background: ", "Fondo: "},
    {"GC+2.0 map: ", "Mapa GC+2.0: "},
    {"This can take up to ", "Esto puede tardar hasta "},
    {"Battery SOC: ", "Carga batería: "},
    {"Battery voltage: ", "Voltaje batería: "},
    {"Battery current: ", "Corriente batería: "},
}

function tr(str)
    if not I18N_ENABLED or type(str) ~= "string" then
        return str
    end
    local t = ES[str]
    if t then
        return t
    end
    for _, p in ipairs(ES_PREFIX) do
        if str:sub(1, #p[1]) == p[1] then
            return p[2] .. str:sub(#p[1] + 1)
        end
    end
    return str
end

-- Envolver las funciones de dibujo de texto
if Gfx and Gfx.print and not Gfx.__i18nWrapped then
    local origPrint = Gfx.print
    local origWidth = Gfx.getTextWidth

    -- RVLoader exige exactamente 4 y 2 argumentos en estas funciones
    Gfx.print = function(font, x, y, str)
        return origPrint(font, x, y, tr(str))
    end

    if origWidth then
        Gfx.getTextWidth = function(font, str)
            return origWidth(font, tr(str))
        end
    end

    Gfx.__i18nWrapped = true
end
