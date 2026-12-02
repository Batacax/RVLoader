-- Estilo GX: copia de la pantalla principal de USB Loader GX con sus 4 vistas
-- (Banner Grid, cuadricula, carrusel y lista), imagenes, fuentes y sonidos.
-- Ver CREDITOS.txt.
--
-- Controles: boton 2 del Wiimote (X del control) cambia de vista,
-- + / - (R / L) cambian de pagina, A inicia, 1 (B) configura el juego.
STYLE = {
    gx = true,
    gxLayout = "banner",   -- vista inicial: "banner", "grid", "carousel" o "list"
    hideBottomBar = true,
    hideTopBarText = true,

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
