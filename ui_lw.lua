-- ui_lw.lua — LightWave 3D / Wizardry Hybrid UI Primitives (Scale-Aware Scissor)
local UI = {
    sx = 1,
    sy = 1,
}

UI.PAL = {
    bg          = { 0.14, 0.15, 0.18, 1.0 },
    panel       = { 0.23, 0.24, 0.28, 1.0 },
    panelDark   = { 0.18, 0.19, 0.22, 1.0 },
    card        = { 0.27, 0.29, 0.33, 1.0 },
    well        = { 0.11, 0.12, 0.14, 1.0 },
    bevelLight  = { 0.48, 0.50, 0.56, 1.0 },
    bevelDark   = { 0.08, 0.09, 0.11, 1.0 },
    seam        = { 0.06, 0.07, 0.09, 1.0 },
    gold        = { 0.92, 0.70, 0.20, 1.0 },
    goldHover   = { 0.98, 0.78, 0.30, 1.0 },
    cyan        = { 0.38, 0.84, 0.92, 1.0 },
    emerald     = { 0.34, 0.76, 0.48, 1.0 },
    crimson     = { 0.86, 0.32, 0.30, 1.0 },
    text        = { 0.93, 0.94, 0.96, 1.0 },
    textDim     = { 0.66, 0.69, 0.75, 1.0 },
    textDark    = { 0.08, 0.09, 0.11, 1.0 },
}

function UI.setScale(sx, sy)
    UI.sx = sx or 1
    UI.sy = sy or 1
end

function UI.setScaledScissor(x, y, w, h)
    local sx = math.floor(x * UI.sx)
    local sy = math.floor(y * UI.sy)
    local sw = math.max(1, math.floor(w * UI.sx))
    local sh = math.max(1, math.floor(h * UI.sy))
    love.graphics.setScissor(sx, sy, sw, sh)
end

function UI.hit(mx, my, r)
    return r and mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
end

function UI.drawBevel(x, y, w, h, fill, pressed, borderCol)
    x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
    love.graphics.setColor(fill)
