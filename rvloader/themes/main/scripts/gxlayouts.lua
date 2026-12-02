-- gxlayouts.lua - Pantalla y vistas al estilo de USB Loader GX
--
-- Adaptado de USB Loader GX (GPL): GameBrowseMenu.cpp, gui_gamelist.cpp,
-- gui_gamegrid.cpp, gui_gamecarousel.cpp y GuiBannerGrid.cpp, con sus
-- posiciones y colores del tema Default.them (pantalla de 640x480).
--
-- Vistas (se cambian con el boton 2 del Wiimote o X del control):
--   "banner"   : cuadricula tipo Menu Wii, 4x3 por pagina (Banner Grid)
--   "grid"     : pared de caratulas en perspectiva, 2 filas
--   "carousel" : carrusel en arco
--   "list"     : lista con caratula a la izquierda
-- + / - del Wiimote (R / L del control) cambian de pagina.

local GX_LAYOUTS = {"banner", "grid", "carousel", "list"}
local GX_LAYOUT_FILE = "/rvloader/configs/gx_layout.txt"

local SW, SH, OX = 640, 480, 0
local gxLayout = "banner"
local gxImgs = {}
local gxFonts = {}
local loaded = {}
local drawnThisFrame = {}

local C_BLUE = nil
local C_HIGHLITE = nil
local C_BLACK = nil
local C_DARK = nil

local function I(v)
    return math.floor(v + 0.5)
end

-- ---------- Imagenes ----------

local function gxImg(name)
    local t = gxImgs[name]
    if t == nil then
        local h = Gfx.loadImage("assets/gx/" .. name)
        if h and h ~= 0 then
            local w0, h0 = Gfx.getImageSize(h)
            t = {img = h, w = w0, h = h0, nw = w0, nh = h0}
        else
            t = false
        end
        gxImgs[name] = t
    end
    return t
end

local function drawImg(name, x, y, w, h)
    local t = gxImg(name)
    if not t then
        return
    end
    w = I(w or t.nw)
    h = I(h or t.nh)
    if t.w ~= w or t.h ~= h then
        Gfx.resizeImage(t.img, w, h)
        t.w = w
        t.h = h
    end
    Gfx.drawImage(t.img, I(x), I(y))
end

local function imgW(name)
    local t = gxImg(name)
    return t and t.nw or 0
end

-- ---------- Texto ----------

local function gxText(size, x, y, str, col)
    local f = gxFonts[size]
    local old = Gfx.getFontColor(f)
    local oldA = Gfx.getFontVerticalAlignment(f)
    Gfx.setFontColor(f, col)
    Gfx.setFontVerticalAlignment(f, Gfx.TOP_ALIGN)
    local w = Gfx.print(f, I(x), I(y), str)
    Gfx.setFontVerticalAlignment(f, oldA)
    Gfx.setFontColor(f, old)
    return w
end

local function gxTextW(size, str)
    return Gfx.getTextWidth(gxFonts[size], str)
end

local function gxTextCentered(size, cx, y, str, col, maxW)
    local w = gxTextW(size, str)
    if maxW and w > maxW then
        Gfx.pushMatrix()
        Gfx.translate(I(cx - maxW / 2), I(y))
        Gfx.pushScissorBox(I(maxW), size + 12)
        gxText(size, 0, 0, str, col)
        Gfx.popScissorBox()
        Gfx.popMatrix()
    else
        gxText(size, cx - w / 2, y, str, col)
    end
end

local function name(i)
    return GamesView.getGameName(i) or ""
end

-- ---------- Caratulas ----------

local function cover(x, y, idx, w, h)
    GamesView.drawGameCoverEx(I(x), I(y), idx, I(w), I(h), 255)
    loaded[idx] = true
    drawnThisFrame[idx] = true
end

local function coverCorners(idx, c)
    GamesView.drawGameCoverCorners(idx, c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8])
    loaded[idx] = true
    drawnThisFrame[idx] = true
end

local function releaseUnused()
    for idx, _ in pairs(loaded) do
        if not drawnThisFrame[idx] then
            GamesView.releaseGameCover(idx)
            loaded[idx] = nil
        end
    end
    drawnThisFrame = {}
end

-- Globo con el nombre del juego (tooltip_left / tile / right)
local function tooltip(cx, y, str)
    local tw = gxTextW(18, str)
    local w = tw + 24
    local x = cx - (w + 48) / 2
    if x < 20 then
        x = 20
    elseif x + w + 48 > SW - 20 then
        x = SW - 20 - w - 48
    end
    drawImg("tooltip_left.png", x, y)
    drawImg("tooltip_tile.png", x + 24, y, w, 48)
    drawImg("tooltip_right.png", x + 24 + w, y)
    gxText(18, x + 24 + 12, y + 13, str, C_DARK)
end

-- ---------- Guardar la vista elegida ----------

local function loadLayoutChoice()
    local ok, f = pcall(io.open, GX_LAYOUT_FILE, "r")
    if ok and f then
        local v = f:read("*l")
        f:close()
        for _, l in ipairs(GX_LAYOUTS) do
            if v == l then
                return l
            end
        end
    end
    return nil
end

local function saveLayoutChoice()
    local ok, f = pcall(io.open, GX_LAYOUT_FILE, "w")
    if ok and f then
        f:write(gxLayout)
        f:close()
    end
end

-- ===================== Pantalla comun (GameBrowseMenu) =====================

local TOOLBAR_LAYOUT_ICON = {
    list = "arrangeList", grid = "arrangeGrid", carousel = "arrangeCarousel", banner = "arrangeBannerGrid",
}

local function drawChrome()
    drawImg("background.png", 0, 0, SW, SH)

    -- Barra de iconos de arriba (posiciones de "grid layout ... btn pos x", y = 13)
    drawImg("favIcon_gray.png", OX + 100, 13)
    drawImg("searchIcon_gray.png", OX + 134, 13)
    drawImg("abcIcon.png", OX + 180, 13)
    drawImg("category_gray.png", OX + 260, 13)
    local lx = {list = 300, grid = 340, carousel = 380, banner = 420}
    for l, x in pairs(lx) do
        local icon = TOOLBAR_LAYOUT_ICON[l] .. ((l == gxLayout) and ".png" or "_gray.png")
        drawImg(icon, OX + x - 6, 7, 36, 36)
    end
    drawImg("dvd_gray.png", OX + 494, 13)

    -- Botones de abajo (settings 64,371 / sd 160,395 / home 489,371 / apagar 576,355)
    drawImg("settings_button.png", OX + 64, 371)
    drawImg("sdcard.png", OX + 160, 395)
    drawImg("menu_button.png", OX + 489, 371)
    drawImg("wiimote_poweroff.png", OX + 576, 355)

    -- Reloj (clock.ttf, 275,335, gris con "88:88" tenue detras)
    if Time.available() then
        gxText(40, OX + 275, 335, "88:88", Gfx.RGBA8(138, 138, 138, 40))
        gxText(40, OX + 275, 335, os.date("!%I:%M"), Gfx.RGBA8(138, 138, 138, 240))
    end

    -- Textos de informacion (hdd info y = 400, game count y = 420)
    local viewName = "Juegos"
    local t = GamesView.getGamesType()
    if t == GamesView.gameType.WII_GAME then
        viewName = "Juegos de Wii"
    elseif t == GamesView.gameType.GC_GAME then
        viewName = "Juegos de GameCube"
    elseif t == GamesView.gameType.WII_VC then
        viewName = "Consola Virtual"
    elseif t == GamesView.gameType.WII_CHANNEL then
        viewName = "Canales Wii"
    end
    gxTextCentered(18, SW / 2, 400, viewName, C_BLUE)
    gxTextCentered(18, SW / 2, 420, "Juegos: " .. gamesCount, C_BLUE)
end

local function clampSel()
    if selectedGame >= gamesCount then
        selectedGame = gamesCount - 1
    end
    if selectedGame < 0 then
        selectedGame = 0
    end
end

-- ===================== Lista (gui_gamelist) =====================

local LIST_PAGE = 9
local listOffset = 0

local function drawList(onFocus)
    -- Caratula del juego seleccionado ("cover/download btn pos" 26,58)
    if gamesCount > 0 then
        cover(OX + 26, 58, selectedGame, 160, 224)
    end

    -- Panel de la lista (200,49 - 396x280) con 9 renglones de 30 px
    local px, py = OX + 200, 49
    drawImg("bg_options.png", px, py, 396, 280)

    if selectedGame < listOffset then
        listOffset = selectedGame
    elseif selectedGame >= listOffset + LIST_PAGE then
        listOffset = selectedGame - LIST_PAGE + 1
    end

    Gfx.pushMatrix()
    Gfx.translate(px, py)
    Gfx.pushScissorBox(396, 280)
    for r = 0, LIST_PAGE - 1 do
        local i = listOffset + r
        if i >= gamesCount then
            break
        end
        local y = 30 * r + 4
        if i == selectedGame and onFocus then
            drawImg("bg_options_entry.png", 5, y, 352, 28)
        end
        Gfx.pushMatrix()
        Gfx.translate(29, y + 2)
        Gfx.pushScissorBox(320, 28)
        gxText(20, 0, 0, name(i), C_BLACK)
        Gfx.popScissorBox()
        Gfx.popMatrix()
    end
    Gfx.popScissorBox()
    Gfx.popMatrix()

    -- Barra de desplazamiento a la derecha del panel
    if gamesCount > LIST_PAGE then
        local sx = px + 396 - 36
        drawImg("scrollbar_arrowup.png", sx, py + 8)
        drawImg("scrollBarTile.png", sx + 14, py + 30, 4, 280 - 60)
        local thumbY = py + 30 + (280 - 60 - 32) * listOffset // math.max(1, gamesCount - LIST_PAGE)
        drawImg("scrollbar_box.png", sx, thumbY)
        drawImg("scrollbar_arrowdown.png", sx, py + 280 - 28)
    end
end

local function handleList(down)
    if down.BUTTON_DOWN then
        selectedGame = selectedGame + 1
    elseif down.BUTTON_UP then
        selectedGame = selectedGame - 1
    elseif down.BUTTON_RIGHT or down.TRIGGER_R then
        selectedGame = selectedGame + LIST_PAGE
    elseif down.BUTTON_LEFT or down.TRIGGER_L then
        selectedGame = selectedGame - LIST_PAGE
    end
end

-- ===================== Cuadricula 2 filas (gui_gamegrid, rows = 2) =====================

-- Pos2 (4:3) y Skew2 de gui_gamegrid.cpp: 9 columnas x 2 filas
local POS2 = {
    {-166, 50}, {-166, 193}, {-54, 50}, {-54, 193}, {58, 50}, {58, 193},
    {166, 50}, {166, 193}, {272, 50}, {272, 193}, {378, 50}, {378, 193},
    {487, 50}, {487, 193}, {599, 50}, {599, 193}, {700, 50}, {700, 193},
}
local SKEW2 = {
    {-5, -49, 5, -27, 5, 0, -5, 0}, {-5, 0, 5, 0, 5, 27, -5, 49},
    {-5, -49, 5, -27, 5, 0, -5, 0}, {-5, 0, 5, 0, 5, 27, -5, 49},
    {-4, -22, 4, -14, 4, 0, -4, 0}, {-4, 0, 4, 0, 4, 14, -4, 22},
    {0, -9, 0, -5, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 5, 0, 9},
    {0, 0, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, 0, 0},
    {0, -5, 0, -9, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 9, 0, 5},
    {-4, -14, 4, -22, 4, 0, -4, 0}, {-4, 0, 4, 0, 4, 22, -4, 14},
    {-5, -27, 5, -49, 5, 0, -5, 0}, {-5, 0, 5, 0, 5, 49, -5, 27},
    {-5, -27, 5, -49, 5, 0, -5, 0}, {-5, 0, 5, 0, 5, 49, -5, 27},
}
local GRID_W, GRID_H = 96, 134 -- caratula de 160x224 a escala 0.6
local gridScroll = nil

local function gridSlotGeom(slot, row)
    -- slot va de 0 a 8 y puede ser fraccionario (animacion): se interpola entre columnas
    if slot < 0 or slot > 8 then
        return nil
    end
    local s0 = math.floor(slot)
    local f = slot - s0
    local a = 2 * s0 + row + 1
    local b = (f > 0) and (a + 2) or a
    local px = POS2[a][1] * (1 - f) + POS2[b][1] * f
    local py = POS2[a][2] * (1 - f) + POS2[b][2] * f
    local sk = {}
    for k = 1, 8 do
        sk[k] = (SKEW2[a][k] * (1 - f) + SKEW2[b][k] * f) * 0.6
    end
    return px, py, sk
end

local function drawGrid(onFocus)
    local selCol = selectedGame // 2
    local target = selCol - 4
    if gridScroll == nil then
        gridScroll = target
    end
    gridScroll = gridScroll + (target - gridScroll) * 0.3
    if math.abs(target - gridScroll) < 0.01 then
        gridScroll = target
    end

    local firstCol = math.max(0, math.floor(gridScroll))
    local lastCol = math.min((gamesCount - 1) // 2, math.floor(gridScroll) + 9)
    local selX, selY, selRow = nil, nil, 0
    for col = firstCol, lastCol do
        for row = 0, 1 do
            local i = col * 2 + row
            if i < gamesCount then
                local px, py, sk = gridSlotGeom(col - gridScroll, row)
                if px then
                    local x = OX + px + 32
                    local y = py + 10
                    if i == selectedGame and onFocus then
                        Gfx.drawRectangle(I(x + sk[1] - 4), I(y + math.min(sk[2], sk[4]) - 4), GRID_W + 8, I(GRID_H + 8 + math.max(sk[6], sk[8]) - math.min(sk[2], sk[4])), C_HIGHLITE)
                        selX, selY, selRow = x + GRID_W / 2, y, row
                    end
                    coverCorners(i, {
                        I(x + sk[1]), I(y + sk[2]),
                        I(x + GRID_W + sk[3]), I(y + sk[4]),
                        I(x + GRID_W + sk[5]), I(y + GRID_H + sk[6]),
                        I(x + sk[7]), I(y + GRID_H + sk[8]),
                    })
                end
            end
        end
    end

    -- Nombre del juego seleccionado en un globo
    if selX and gamesCount > 0 then
        if selRow == 0 then
            tooltip(selX, selY + GRID_H - 10, name(selectedGame))
        else
            tooltip(selX, selY - 38, name(selectedGame))
        end
    end
end

local function handleGrid(down)
    if down.BUTTON_RIGHT then
        if selectedGame + 2 < gamesCount then
            selectedGame = selectedGame + 2
        end
    elseif down.BUTTON_LEFT then
        selectedGame = selectedGame - 2
    elseif down.BUTTON_DOWN and selectedGame % 2 == 0 then
        if selectedGame + 1 < gamesCount then
            selectedGame = selectedGame + 1
        end
    elseif down.BUTTON_UP and selectedGame % 2 == 1 then
        selectedGame = selectedGame - 1
    elseif down.TRIGGER_R then
        selectedGame = math.min(gamesCount - 1, selectedGame + 14)
    elseif down.TRIGGER_L then
        selectedGame = selectedGame - 14
    end
end

-- ===================== Carrusel (gui_gamecarousel) =====================

-- 11 caratulas en un arco de radio 780, separadas 7 grados, escala 0.8
local CAR_RADIUS = 780
local CAR_DEG = 7
local CAR_W, CAR_H = 128, 179
local CAR_CX, CAR_CY = 320, 975
local carPos = nil

local function drawCarousel(onFocus)
    if gamesCount == 0 then
        return
    end
    if carPos == nil then
        carPos = selectedGame
    end
    carPos = carPos + (selectedGame - carPos) * 0.25
    if math.abs(selectedGame - carPos) < 0.01 then
        carPos = selectedGame
    end

    local order = {}
    for i = math.max(0, math.floor(carPos) - 6), math.min(gamesCount - 1, math.ceil(carPos) + 6) do
        table.insert(order, i)
    end
    table.sort(order, function(a, b) return math.abs(a - carPos) > math.abs(b - carPos) end)

    for _, i in ipairs(order) do
        local d = i - carPos
        if math.abs(d) <= 5.5 then
            local a = math.rad(90 - d * CAR_DEG)
            local cx = OX + CAR_CX + CAR_RADIUS * math.cos(a)
            local cy = CAR_CY - CAR_RADIUS * math.sin(a)
            Gfx.pushMatrix()
            Gfx.translate(I(cx), I(cy))
            Gfx.rotate(0, 0, d * CAR_DEG)
            if i == selectedGame and onFocus and math.abs(d) < 0.05 then
                Gfx.drawRectangle(I(-CAR_W / 2 - 4), I(-CAR_H / 2 - 4), CAR_W + 8, CAR_H + 8, C_HIGHLITE)
            end
            cover(-CAR_W / 2, -CAR_H / 2, i, CAR_W, CAR_H)
            Gfx.popMatrix()
        end
    end

    -- Flechas (20,65) y (-20,65) y nombre del juego (y = 330, azul)
    if selectedGame > 0 then
        drawImg("startgame_arrow_left.png", OX + 20, 65)
    end
    if selectedGame < gamesCount - 1 then
        drawImg("startgame_arrow_right.png", OX + 640 - 20 - imgW("startgame_arrow_right.png"), 65)
    end
    gxTextCentered(18, SW / 2, 304, name(selectedGame), C_BLUE, 560)
end

local function handleCarousel(down)
    if down.BUTTON_RIGHT then
        selectedGame = selectedGame + 1
    elseif down.BUTTON_LEFT then
        selectedGame = selectedGame - 1
    elseif down.TRIGGER_R or down.BUTTON_UP then
        selectedGame = math.min(gamesCount - 1, selectedGame + 5)
    elseif down.TRIGGER_L or down.BUTTON_DOWN then
        selectedGame = selectedGame - 5
    end
end

-- ===================== Banner Grid (GuiBannerGrid) =====================

-- 4x3 cuadros de 128x96 por pagina; posicion como en GuiBannerGrid:
-- x = 320 - 2*128 + 128*col, y = (480-96)/2 - 96 - 50 + 96*row
local CH_W, CH_H = 128, 96
local BG_X, BG_Y = 64, 46
local PER_PAGE = 12
local bannerAnim = nil

local function drawTile(x, y, idx, selected)
    -- Marco del canal
    Gfx.drawRectangle(I(x + 3), I(y + 3), CH_W - 6, CH_H - 6, Gfx.RGBA8(200, 200, 200, 255))
    Gfx.draw4ColorsRectangle(I(x + 4), I(y + 4), CH_W - 8, CH_H - 8,
        Gfx.RGBA8(255, 255, 255, 255), Gfx.RGBA8(255, 255, 255, 255),
        Gfx.RGBA8(226, 226, 226, 255), Gfx.RGBA8(226, 226, 226, 255))

    if idx ~= nil then
        -- Caratula recortada al tamano del cuadro (en lugar del banner del juego)
        local iw, ih = CH_W - 12, CH_H - 12
        local cw = iw
        local chh = I(cw * 224 / 160)
        Gfx.pushMatrix()
        Gfx.translate(I(x + 6), I(y + 6))
        Gfx.pushScissorBox(iw, ih)
        cover(0, -(chh - ih) // 2, idx, cw, chh)
        Gfx.popScissorBox()
        Gfx.popMatrix()
    else
        -- Canal vacio
        gxTextCentered(20, x + CH_W / 2, y + CH_H / 2 - 13, "Wii", Gfx.RGBA8(205, 205, 205, 255))
    end

    if selected then
        local c = C_HIGHLITE
        Gfx.drawRectangle(I(x + 1), I(y + 1), CH_W - 2, 4, c)
        Gfx.drawRectangle(I(x + 1), I(y + CH_H - 5), CH_W - 2, 4, c)
        Gfx.drawRectangle(I(x + 1), I(y + 1), 4, CH_H - 2, c)
        Gfx.drawRectangle(I(x + CH_W - 5), I(y + 1), 4, CH_H - 2, c)
    end
end

local function drawBanner(onFocus)
    local pageCnt = math.max(1, (gamesCount + PER_PAGE - 1) // PER_PAGE)
    local page = selectedGame // PER_PAGE
    if bannerAnim == nil then
        bannerAnim = page
    end
    bannerAnim = bannerAnim + (page - bannerAnim) * 0.25
    if math.abs(page - bannerAnim) < 0.005 then
        bannerAnim = page
    end
    local animating = bannerAnim ~= page

    -- Fondo de la rejilla
    Gfx.drawRectangle(OX + BG_X - 4, BG_Y - 4, 4 * CH_W + 8, 3 * CH_H + 8, Gfx.RGBA8(237, 237, 237, 255))

    Gfx.pushMatrix()
    Gfx.translate(OX + BG_X - 4, BG_Y - 4)
    Gfx.pushScissorBox(4 * CH_W + 8, 3 * CH_H + 8)
    Gfx.translate(4, 4)
    local selTipX, selTipY = nil, nil
    for p = math.max(0, math.floor(bannerAnim)), math.min(pageCnt - 1, math.ceil(bannerAnim)) do
        local px = (p - bannerAnim) * 4 * CH_W
        for j = 0, PER_PAGE - 1 do
            local idx = p * PER_PAGE + j
            local col, row = j % 4, j // 4
            local x = px + col * CH_W
            local y = row * CH_H
            local isSel = (idx == selectedGame) and onFocus and not animating
            drawTile(x, y, (idx < gamesCount) and idx or nil, isSel)
            if isSel then
                selTipX, selTipY = OX + BG_X + x + CH_W / 2, BG_Y + y + CH_H - 18
            end
        end
    end
    Gfx.popScissorBox()
    Gfx.popMatrix()

    -- Flechas de pagina (izquierda / derecha, a media altura de la rejilla)
    local ay = I(SH / 2 - 50 - 26)
    if page > 0 then
        drawImg("startgame_arrow_left.png", OX + 20 - 14, ay)
    end
    if page < pageCnt - 1 then
        drawImg("startgame_arrow_right.png", OX + 640 - 20 + 14 - imgW("startgame_arrow_right.png"), ay)
    end

    -- Globo con el nombre (como el tooltip de cada canal)
    if selTipX and gamesCount > 0 then
        tooltip(selTipX, selTipY, name(selectedGame))
    end
end

local function handleBanner(down)
    local j = selectedGame % PER_PAGE
    local col, row = j % 4, j // 4
    local page = selectedGame // PER_PAGE
    local new = selectedGame
    if down.BUTTON_RIGHT then
        if col < 3 then
            new = selectedGame + 1
        else
            new = (page + 1) * PER_PAGE + row * 4
        end
    elseif down.BUTTON_LEFT then
        if col > 0 then
            new = selectedGame - 1
        elseif page > 0 then
            new = (page - 1) * PER_PAGE + row * 4 + 3
        end
    elseif down.BUTTON_DOWN and row < 2 then
        new = selectedGame + 4
    elseif down.BUTTON_UP and row > 0 then
        new = selectedGame - 4
    elseif down.TRIGGER_R then
        new = math.min(gamesCount - 1, (page + 1) * PER_PAGE)
    elseif down.TRIGGER_L and page > 0 then
        new = (page - 1) * PER_PAGE
    end
    if new >= gamesCount then
        -- Ir al ultimo juego si el lugar esta vacio
        if new // PER_PAGE > page or down.BUTTON_DOWN then
            new = gamesCount - 1
        else
            new = selectedGame
        end
    end
    if new >= 0 then
        selectedGame = new
    end
end

-- ===================== Entrada principal =====================

function gxInit()
    local ss = Gui.getScreenSize()
    SW, SH = ss.x, ss.y
    OX = (SW - 640) // 2

    C_BLUE = Gfx.RGBA8(55, 190, 237, 255)
    C_HIGHLITE = Gfx.RGBA8(52, 190, 237, 255)
    C_BLACK = Gfx.RGBA8(0, 0, 0, 255)
    C_DARK = Gfx.RGBA8(40, 40, 40, 255)

    gxFonts[18] = Gfx.loadFont("assets/gx/font.ttf", 18)
    gxFonts[20] = Gfx.loadFont("assets/gx/font.ttf", 20)
    gxFonts[40] = Gfx.loadFont("assets/gx/clock.ttf", 40)

    gxLayout = loadLayoutChoice() or STYLE.gxLayout or "banner"
end

function gxDraw(onFocus)
    drawChrome()
    if gamesCount > 0 then
        if gxLayout == "list" then
            drawList(onFocus)
        elseif gxLayout == "grid" then
            drawGrid(onFocus)
        elseif gxLayout == "carousel" then
            drawCarousel(onFocus)
        else
            drawBanner(onFocus)
        end
    end
    releaseUnused()
end

function gxHandle(down)
    if down.BUTTON_X then
        for k, l in ipairs(GX_LAYOUTS) do
            if l == gxLayout then
                gxLayout = GX_LAYOUTS[k % #GX_LAYOUTS + 1]
                break
            end
        end
        gridScroll, carPos, bannerAnim = nil, nil, nil
        saveLayoutChoice()
        playThemeSound("open")
        return
    end

    if gxLayout == "list" then
        handleList(down)
    elseif gxLayout == "grid" then
        handleGrid(down)
    elseif gxLayout == "carousel" then
        handleCarousel(down)
    else
        handleBanner(down)
    end
    clampSel()
end
