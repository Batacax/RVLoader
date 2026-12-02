-- Estilo GX: lista de juegos con caratula grande, colores claros,
-- imagenes y sonidos de USB Loader GX (ver CREDITOS.txt)
STYLE = {
    layout = "list",
    bgTop = {0xF2, 0xF4, 0xF7},
    bgBottom = {0xC9, 0xD3, 0xDF},
    panel = {0xFF, 0xFF, 0xFF, 0xE0},
    rowAlt = {0xF0, 0xF0, 0xF0, 0x80},
    text = {0x20, 0x24, 0x2B},
    selText = {0x0D, 0x2B, 0x52},
    selector = {0x1E, 0x88, 0xE5},
    selectorDim = {0x90, 0xB8, 0xE0},
    coverFrame = {0x00, 0x00, 0x00, 0x30},
    textDim = {0x40, 0x48, 0x55},
    barText = {0x30, 0x38, 0x45},
    listBottomMargin = 130,

    images = {
        background = "assets/gx/background.png",
        panel = "assets/gx/bg_browser.png",
        selection = "assets/gx/bg_browser_selection.png",
        scrollThumb = "assets/gx/scrollbar_box.png",
        scrollTrack = "assets/gx/scrollBarTile.png",
    },

    sounds = {
        move = "assets/gx/sounds/button_over.mp3",
        click = "assets/gx/sounds/button_click.mp3",
        open = "assets/gx/sounds/menuin.mp3",
        close = "assets/gx/sounds/menuout.mp3",
    },
    soundVolume = 200,

    -- Musica de fondo (para quitarla, borra esta linea)
    music = "assets/gx/sounds/bg_music.mp3",
    musicVolume = 140,
}
