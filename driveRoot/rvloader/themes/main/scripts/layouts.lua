-- layouts.lua - Acomodos de la lista de juegos para los temas
--
-- Cada tema elige su acomodo y colores en scripts/themeStyle.lua:
--   "grid" : cuadricula original de RVLoader
--   "list" : lista de nombres con caratula grande (estilo USB Loader GX)
--   "flow" : carrusel de caratulas (estilo WiiFlow)
--   "cfg"  : cuadricula de caratulas chicas (estilo Configurable USB Loader)

if not pcall(require, 'scripts/themeStyle') then
    STYLE = nil
end
STYLE = STYLE or {}
STYLE.layout = STYLE.layout or "grid"

local WHITE = Gfx.RGBA8(0xFF, 0xFF, 0xFF, 0xFF)

if STYLE.gx then
    require 'scripts/gxlayouts'
end

local function color(c, default)
    if c then
        return Gfx.RGBA8(c[1], c[2], c[3], c[4] or 0xFF)
    end
    return default
end

local function int(v)
    return math.floor(v + 0.5)
end

-- Texto con color y alineado arriba; devuelve el ancho
local function text(font, x, y, str, col)
    local oldColor = Gfx.getFontColor(font)
    local oldAlign = Gfx.getFontVerticalAlignment(font)
    Gfx.setFontColor(font, col or WHITE)
    Gfx.setFontVerticalAlignment(font, Gfx.TOP_ALIGN)
    local w = Gfx.print(font, int(x), int(y), str)
    Gfx.setFontVerticalAlignment(font, oldAlign)
    Gfx.setFontColor(font, oldColor)
    return w
end

-- Texto centrado y recortado al ancho maxW
local function textCentered(font, cx, y, maxW, str, col)
    local w = Gfx.getTextWidth(font, str)
    if w > maxW then
        w = maxW
    end
    Gfx.pushMatrix()
    Gfx.translate(int(cx - w / 2), int(y))
    Gfx.pushScissorBox(int(maxW), 30)
    text(font, 0, 0, str, col)
    Gfx.popScissorBox()
    Gfx.popMatrix()
end

local function gameName(i)
    local name = GamesView.getGameName(i)
    if name == nil then
        return ""
    end
    return name
end

-- ===================== Imagenes y sonidos del tema =====================
-- STYLE.images = { background=..., panel=..., selection=..., scrollThumb=... }
-- STYLE.sounds = { move=..., click=..., open=..., close=... }  (archivos .mp3)

local themeImages = {}
local themeSounds = {}

local function loadThemeAssets()
    if STYLE.images then
        for k, path in pairs(STYLE.images) do
            local img = Gfx.loadImage(path)
            if img and img ~= 0 then
                themeImages[k] = {img = img, w = -1, h = -1}
            end
        end
    end
    if STYLE.sounds and Sfx then
        for k, path in pairs(STYLE.sounds) do
            local snd = Sfx.open(path)
            if snd and snd ~= 0 then
                Sfx.setVolume(snd, STYLE.soundVolume or 200)
                themeSounds[k] = snd
            end
        end
    end
end

-- Dibuja una imagen del tema estirada a w x h; devuelve false si el tema no la tiene
local function drawThemeImage(name, x, y, w, h)
    local t = themeImages[name]
    if not t then
        return false
    end
    w = int(w)
    h = int(h)
    if t.w ~= w or t.h ~= h then
        Gfx.resizeImage(t.img, w, h)
        t.w = w
        t.h = h
    end
    Gfx.drawImage(t.img, int(x), int(y))
    return true
end

function playThemeSound(name)
    local snd = themeSounds[name]
    if snd then
        Sfx.stop(snd)
        Sfx.play(snd)
    end
end

-- Caratulas dibujadas a tamano libre: se liberan las que ya no se ven
local loadedCovers = {}

local function coverEx(x, y, idx, w, h, alpha)
    GamesView.drawGameCoverEx(int(x), int(y), idx, int(w), int(h), int(alpha))
    loadedCovers[idx] = true
end

local function releaseCoversOutside(first, last)
    for idx, _ in pairs(loadedCovers) do
        if idx < first or idx > last then
            GamesView.releaseGameCover(idx)
            loadedCovers[idx] = nil
        end
    end
end

local function drawBackground()
    local d = getDimensions()
    if drawThemeImage("background", 0, 0, d[1], d[2]) then
        return
    end
    if STYLE.bgTop or STYLE.bgBottom then
        local top = color(STYLE.bgTop, 0)
        local bottom = color(STYLE.bgBottom, top)
        local d = getDimensions()
        Gfx.draw4ColorsRectangle(0, 0, d[1], d[2], top, top, bottom, bottom)
    end
end

function selectorColor()
    return color(STYLE.selector, Gfx.RGBA8(0x25, 0xcb, 0xf9, 0xff))
end

-- Fondo de la barra de botones de abajo (para temas claros)
local barOldColor = nil

function drawBottomBarBackground()
    if STYLE.barColor then
        local d = getDimensions()
        Gfx.drawRectangle(0, d[2] - 32 - 2 * SETTINGS_SIDE_MARGIN, d[1], 32 + 2 * SETTINGS_SIDE_MARGIN, color(STYLE.barColor))
    end
    if STYLE.barText then
        barOldColor = Gfx.getFontColor(fonts[SETTING_FONT_SIZE])
        Gfx.setFontColor(fonts[SETTING_FONT_SIZE], color(STYLE.barText))
    end
end

function drawBottomBarEnd()
    if barOldColor then
        Gfx.setFontColor(fonts[SETTING_FONT_SIZE], barOldColor)
        barOldColor = nil
    end
end

local function clampSelection()
    if selectedGame >= gamesCount then
        selectedGame = gamesCount - 1
    end
    if selectedGame < 0 then
        selectedGame = 0
    end
end

-- ===================== Lista (estilo GX) =====================

local listScroll = 0
local LIST_ROW_H = 28

local function drawListLayout(onFocus)
    local d = getDimensions()
    local areaH = d[2] - (STYLE.listBottomMargin or (32 + 2 * SETTINGS_SIDE_MARGIN + 8))
    local panelX = 16
    local panelY = 8
    local panelW = int(d[1] * 0.56)
    local panelH = areaH - panelY
    local rows = math.max(1, panelH // LIST_ROW_H)

    drawBackground()

    -- Panel de la lista
    if not drawThemeImage("panel", panelX - 6, panelY - 6, panelW + 12, panelH + 12) then
        Gfx.drawRectangle(panelX, panelY, panelW, panelH, color(STYLE.panel, Gfx.RGBA8(0xFF, 0xFF, 0xFF, 0xC0)))
    end

    if selectedGame < listScroll then
        listScroll = selectedGame
    elseif selectedGame >= listScroll + rows then
        listScroll = selectedGame - rows + 1
    end

    Gfx.pushMatrix()
    Gfx.translate(panelX, panelY)
    Gfx.pushScissorBox(panelW, panelH)
    for r = 0, rows - 1 do
        local i = listScroll + r
        if i >= gamesCount then
            break
        end
        local y = r * LIST_ROW_H
        local col = color(STYLE.text, WHITE)
        if i == selectedGame then
            if not (onFocus and drawThemeImage("selection", 0, y, panelW, LIST_ROW_H)) then
                Gfx.drawRectangle(0, y, panelW, LIST_ROW_H, onFocus and selectorColor() or color(STYLE.selectorDim, selectorColor()))
            end
            col = color(STYLE.selText, WHITE)
        elseif r % 2 == 1 and STYLE.rowAlt then
            Gfx.drawRectangle(0, y, panelW, LIST_ROW_H, color(STYLE.rowAlt))
        end
        Gfx.pushMatrix()
        Gfx.translate(10, y + 3)
        Gfx.pushScissorBox(panelW - 20, LIST_ROW_H)
        text(fonts[16], 0, 0, gameName(i), col)
        Gfx.popScissorBox()
        Gfx.popMatrix()
    end
    Gfx.popScissorBox()
    Gfx.popMatrix()

    -- Barra de desplazamiento
    if gamesCount > rows then
        local barH = math.max(20, panelH * rows // gamesCount)
        local barY = panelY + (panelH - barH) * listScroll // math.max(1, gamesCount - rows)
        if themeImages["scrollThumb"] then
            drawThemeImage("scrollTrack", panelX + panelW + 12, panelY, 4, panelH)
            local thumbY = panelY + (panelH - 20) * listScroll // math.max(1, gamesCount - rows)
            drawThemeImage("scrollThumb", panelX + panelW + 4, thumbY, 20, 20)
        else
            Gfx.drawRectangle(panelX + panelW + 4, barY, 4, barH, selectorColor())
        end
    end

    -- Caratula grande del juego seleccionado
    if gamesCount > 0 then
        local rightX = panelX + panelW + 16
        local rightW = d[1] - rightX - 16
        local cw = math.min(rightW - 20, 180)
        local ch = int(cw * 1.4)
        if ch > panelH - 50 then
            ch = panelH - 50
            cw = int(ch / 1.4)
        end
        local cx = rightX + (rightW - cw) / 2
        Gfx.drawRectangle(int(cx) - 4, panelY - 4 + 6, cw + 8, ch + 8, color(STYLE.coverFrame, Gfx.RGBA8(0, 0, 0, 0x60)))
        coverEx(cx, panelY + 6, selectedGame, cw, ch, 255)
        textCentered(fonts[16], rightX + rightW / 2, panelY + ch + 20, rightW, string.format("%d / %d", selectedGame + 1, gamesCount), color(STYLE.text, WHITE))
    end

    releaseCoversOutside(selectedGame, selectedGame)
end

local function handleListLayout(down)
    local d = getDimensions()
    local panelH = d[2] - (STYLE.listBottomMargin or (32 + 2 * SETTINGS_SIDE_MARGIN + 8)) - 8
    local rows = math.max(1, panelH // LIST_ROW_H)

    if down.BUTTON_DOWN then
        selectedGame = selectedGame + 1
    elseif down.BUTTON_UP then
        selectedGame = selectedGame - 1
    elseif down.BUTTON_RIGHT then
        selectedGame = selectedGame + rows
    elseif down.BUTTON_LEFT then
        selectedGame = selectedGame - rows
    end
    clampSelection()
end

-- ===================== Carrusel (estilo WiiFlow) =====================

local flowPos = 0
local FLOW_SIDE = 3

local function drawFlowLayout(onFocus)
    local d = getDimensions()
    drawBackground()

    if gamesCount == 0 then
        return
    end

    -- Animacion suave hacia la caratula seleccionada
    flowPos = flowPos + (selectedGame - flowPos) * 0.25
    if math.abs(selectedGame - flowPos) < 0.01 then
        flowPos = selectedGame
    end

    local cx = d[1] / 2
    local baseW = 170
    local baseH = 238
    local topY = 24
    local first = math.max(0, math.floor(flowPos) - FLOW_SIDE)
    local last = math.min(gamesCount - 1, math.ceil(flowPos) + FLOW_SIDE)

    -- Ordenar de la mas lejana a la mas cercana para que la del centro quede encima
    local order = {}
    for i = first, last do
        table.insert(order, i)
    end
    table.sort(order, function(a, b) return math.abs(a - flowPos) > math.abs(b - flowPos) end)

    for _, i in ipairs(order) do
        local dist = i - flowPos
        local ad = math.abs(dist)
        if ad <= FLOW_SIDE + 0.5 then
            local scale = 1 / (1 + 0.3 * ad)
            local w = baseW * scale
            local h = baseH * scale
            local offset
            if ad <= 1 then
                offset = ad * 150
            else
                offset = 150 + (ad - 1) * 85
            end
            if dist < 0 then
                offset = -offset
            end
            local x = cx + offset - w / 2
            local y = topY + (baseH - h) / 2
            local alpha = 255 - math.min(200, ad * 70)
            coverEx(x, y, i, w, h, alpha)

            -- Reflejo sencillo en el piso
            if STYLE.reflection then
                Gfx.drawRectangle(int(x), int(topY + baseH + 4), int(w), int(h * 0.15), Gfx.RGBA8(0xFF, 0xFF, 0xFF, int(alpha * 0.08)))
            end
        end
    end

    -- Marco de la caratula seleccionada
    if onFocus then
        Gfx.drawRectangle(int(cx - baseW / 2), topY + baseH + 2, baseW, 3, selectorColor())
    end

    local titleY = topY + baseH + 30
    textCentered(fonts[20], cx, titleY, d[1] - 40, gameName(selectedGame), color(STYLE.text, WHITE))
    textCentered(fonts[16], cx, titleY + 28, 200, string.format("%d / %d", selectedGame + 1, gamesCount), color(STYLE.textDim, WHITE))

    releaseCoversOutside(first, last)
end

local function handleFlowLayout(down)
    if down.BUTTON_RIGHT then
        selectedGame = selectedGame + 1
    elseif down.BUTTON_LEFT then
        selectedGame = selectedGame - 1
    elseif down.BUTTON_DOWN then
        selectedGame = selectedGame + 10
    elseif down.BUTTON_UP then
        selectedGame = selectedGame - 10
    end
    clampSelection()
end

-- ===================== Cuadricula chica (estilo CFG) =====================

local cfg = {}

local function cfgSetup()
    local d = getDimensions()
    cfg.titleH = 30
    cfg.gap = 10
    cfg.rows = STYLE.rows or 3
    local areaH = d[2] - 32 - 2 * SETTINGS_SIDE_MARGIN - cfg.titleH - 6
    cfg.coverH = (areaH - (cfg.rows + 1) * cfg.gap) // cfg.rows
    cfg.coverW = int(cfg.coverH / 1.4)
    cfg.cols = math.max(1, (d[1] - cfg.gap) // (cfg.coverW + cfg.gap))
    cfg.marginX = (d[1] - cfg.cols * (cfg.coverW + cfg.gap) + cfg.gap) // 2
    cfg.rowScroll = 0
    GamesView.setCoverSize(cfg.coverW, cfg.coverH)
end

local function drawCfgLayout(onFocus)
    local d = getDimensions()
    drawBackground()

    -- Titulo del juego seleccionado arriba
    if gamesCount > 0 then
        Gfx.pushMatrix()
        Gfx.translate(cfg.marginX, 4)
        Gfx.pushScissorBox(d[1] - 2 * cfg.marginX - 90, cfg.titleH)
        text(fonts[20], 0, 0, gameName(selectedGame), color(STYLE.titleText, WHITE))
        Gfx.popScissorBox()
        Gfx.popMatrix()
        local counter = string.format("%d / %d", selectedGame + 1, gamesCount)
        text(fonts[16], d[1] - cfg.marginX - Gfx.getTextWidth(fonts[16], counter), 8, counter, color(STYLE.textDim, WHITE))
    end

    local selRow = selectedGame // cfg.cols
    if selRow < cfg.rowScroll then
        cfg.rowScroll = selRow
    elseif selRow >= cfg.rowScroll + cfg.rows then
        cfg.rowScroll = selRow - cfg.rows + 1
    end

    local gridH = cfg.rows * (cfg.coverH + cfg.gap) + cfg.gap
    Gfx.pushMatrix()
    Gfx.translate(0, cfg.titleH + 4)
    Gfx.pushScissorBox(d[1], gridH)
    Gfx.translate(cfg.marginX, cfg.gap - cfg.rowScroll * (cfg.coverH + cfg.gap))

    local first = math.max(0, (cfg.rowScroll - 1) * cfg.cols)
    local last = math.min(gamesCount - 1, (cfg.rowScroll + cfg.rows + 1) * cfg.cols - 1)
    for i = first, last do
        local x = (i % cfg.cols) * (cfg.coverW + cfg.gap)
        local y = (i // cfg.cols) * (cfg.coverH + cfg.gap)
        if i == selectedGame and onFocus then
            Gfx.drawRectangle(x - 3, y - 3, cfg.coverW + 6, cfg.coverH + 6, selectorColor())
        end
        GamesView.drawGameCover(x, y, i)
    end
    Gfx.popScissorBox()
    Gfx.popMatrix()

    -- Indicador de desplazamiento
    local totalRows = (gamesCount + cfg.cols - 1) // cfg.cols
    if totalRows > cfg.rows then
        local barH = math.max(16, gridH * cfg.rows // totalRows)
        local barY = cfg.titleH + 4 + (gridH - barH) * cfg.rowScroll // math.max(1, totalRows - cfg.rows)
        Gfx.drawRectangle(d[1] - 6, barY, 3, barH, selectorColor())
    end
end

local function handleCfgLayout(down)
    if down.BUTTON_RIGHT then
        selectedGame = selectedGame + 1
    elseif down.BUTTON_LEFT then
        selectedGame = selectedGame - 1
    elseif down.BUTTON_DOWN then
        if selectedGame + cfg.cols < gamesCount then
            selectedGame = selectedGame + cfg.cols
        end
    elseif down.BUTTON_UP then
        if selectedGame - cfg.cols >= 0 then
            selectedGame = selectedGame - cfg.cols
        end
    end
    clampSelection()
end

-- ===================== Seleccion del acomodo =====================

function layoutInit()
    loadThemeAssets()
    if STYLE.gx then
        gxInit()
        return
    end
    if STYLE.layout == "cfg" then
        cfgSetup()
    end
end

function drawGamesLayout(onFocus)
    if STYLE.gx then
        gxDraw(onFocus)
        return
    end
    if STYLE.layout == "list" then
        drawListLayout(onFocus)
    elseif STYLE.layout == "flow" then
        drawFlowLayout(onFocus)
    elseif STYLE.layout == "cfg" then
        drawCfgLayout(onFocus)
    else
        if STYLE.bgTop or STYLE.bgBottom then
            drawBackground()
        end
        drawGridLayout(onFocus)
    end
end

function handleGamesLayout(down)
    if gamesCount == 0 then
        return
    end
    if STYLE.gx then
        gxHandle(down)
        return
    end
    if STYLE.layout == "list" then
        handleListLayout(down)
    elseif STYLE.layout == "flow" then
        handleFlowLayout(down)
    elseif STYLE.layout == "cfg" then
        handleCfgLayout(down)
    else
        handleGridLayout(down)
    end
end
