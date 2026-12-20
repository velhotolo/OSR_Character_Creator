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
    love.graphics.rectangle("fill", x, y, w, h)

    local hi = pressed and UI.PAL.bevelDark or UI.PAL.bevelLight
    local lo = pressed and UI.PAL.bevelLight or UI.PAL.bevelDark
    love.graphics.setLineWidth(1)
    love.graphics.setColor(hi)
    love.graphics.line(x + 0.5, y + 0.5, x + w - 0.5, y + 0.5)
    love.graphics.line(x + 0.5, y + 0.5, x + 0.5, y + h - 0.5)
    love.graphics.setColor(lo)
    love.graphics.line(x + 0.5, y + h - 0.5, x + w - 0.5, y + h - 0.5)
    love.graphics.line(x + w - 0.5, y + 0.5, x + w - 0.5, y + h - 0.5)

    if borderCol then
        love.graphics.setColor(borderCol)
        love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)
    end
end

function UI.drawPanel(r, title, fontHdr)
    UI.drawBevel(r.x, r.y, r.w, r.h, UI.PAL.panel, false, UI.PAL.seam)
    love.graphics.setColor(UI.PAL.gold)
    love.graphics.rectangle("fill", r.x + 2, r.y + 2, r.w - 4, 2)
    if title then
        local oldF = love.graphics.getFont()
        if fontHdr then love.graphics.setFont(fontHdr) end
        UI.printShadow(title, r.x + 12, r.y + 9, UI.PAL.gold)
        love.graphics.setFont(oldF)
    end
end

function UI.printShadow(text, x, y, col, limit, align)
    text = tostring(text or "")
    x, y = math.floor(x), math.floor(y)
    love.graphics.setColor(0, 0, 0, 0.72)
    if limit then
        love.graphics.printf(text, x + 1, y + 1, limit, align or "left")
        love.graphics.setColor(col or UI.PAL.text)
        love.graphics.printf(text, x, y, limit, align or "left")
    else
        love.graphics.print(text, x + 1, y + 1)
        love.graphics.setColor(col or UI.PAL.text)
        love.graphics.print(text, x, y)
    end
end

function UI.drawButton(r, label, mx, my, accent, active)
    local hov = UI.hit(mx, my, r)
    local fill = UI.PAL.card
    local txtCol = UI.PAL.text
    if accent == "gold" then
        fill = hov and UI.PAL.goldHover or UI.PAL.gold
        txtCol = UI.PAL.textDark
    elseif accent == "emerald" then
        fill = hov and { 0.42, 0.84, 0.56, 1 } or UI.PAL.emerald
        txtCol = UI.PAL.textDark
    elseif active then
        fill = UI.PAL.gold
        txtCol = UI.PAL.textDark
    elseif hov then
        fill = { 0.34, 0.36, 0.42, 1.0 }
    end

    UI.drawBevel(r.x, r.y, r.w, r.h, fill, active == true, UI.PAL.seam)
    local fh = love.graphics.getFont():getHeight()
    local ty = r.y + math.floor((r.h - fh) * 0.5)
    love.graphics.setColor(txtCol)
    love.graphics.printf(label, r.x + 4, ty, r.w - 8, "center")
end

function UI.drawField(r, value, focused, mx, my, placeholder, align)
    local hov = UI.hit(mx, my, r)
    local border = focused and UI.PAL.gold or (hov and UI.PAL.cyan or UI.PAL.seam)
    UI.drawBevel(r.x, r.y, r.w, r.h, UI.PAL.well, true, border)

    local txt = tostring(value or "")
    local isPlaceholder = (txt == "" and not focused and placeholder)
    local show = isPlaceholder and placeholder or txt
    if focused and (math.floor(love.timer.getTime() * 2) % 2 == 0) then
        show = show .. "_"
    end

    local fh = love.graphics.getFont():getHeight()
    local ty = r.y + math.floor((r.h - fh) * 0.5)
    UI.setScaledScissor(r.x + 4, r.y + 2, math.max(1, r.w - 8), math.max(1, r.h - 4))
    love.graphics.setColor(isPlaceholder and UI.PAL.textDim or UI.PAL.text)
    love.graphics.printf(show, r.x + 6, ty, math.max(1, r.w - 12), align or "left")
    love.graphics.setScissor()
end

return UI
