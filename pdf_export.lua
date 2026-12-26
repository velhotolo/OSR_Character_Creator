-- pdf_export.lua — Spacious 2-Page A4 Printable Classic RPG Character Sheet (with Optional Skills)
local PDF = {}
local Rules = require("rules")

local function esc(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\"):gsub("%(", "\\("):gsub("%)", "\\)")
    return s
end

local function newPage()
    return { cmds = {} }
end

local function add(pg, s)
    pg.cmds[#pg.cmds + 1] = s
end

local function setFill(pg, r, g, b)
    add(pg, string.format("%.3f %.3f %.3f rg", r, g, b))
end

local function setStroke(pg, r, g, b, lw)
    add(pg, string.format("%.3f %.3f %.3f RG %.2f w", r, g, b, lw or 0.8))
end

local function drawRect(pg, x, y, w, h, fill, stroke)
    if fill and stroke then
        add(pg, string.format("%.2f %.2f %.2f %.2f re B", x, y, w, h))
    elseif fill then
        add(pg, string.format("%.2f %.2f %.2f %.2f re f", x, y, w, h))
    else
        add(pg, string.format("%.2f %.2f %.2f %.2f re S", x, y, w, h))
    end
end

local function drawLine(pg, x1, y1, x2, y2)
    add(pg, string.format("%.2f %.2f m %.2f %.2f l S", x1, y1, x2, y2))
end

local function drawText(pg, fontKey, size, x, y, txt)
    add(pg, string.format("BT /%s %.1f Tf %.2f %.2f Td (%s) Tj ET", fontKey, size, x, y, esc(txt)))
end

local function drawSectionBar(pg, x, y, w, h, title)
    setFill(pg, 0.18, 0.20, 0.24)
    setStroke(pg, 0.12, 0.13, 0.16, 1.0)
    drawRect(pg, x, y, w, h, true, true)
    setFill(pg, 0.96, 0.82, 0.36)
    drawText(pg, "F2", 10.5, x + 8, y + 6, title)
    setFill(pg, 0.10, 0.10, 0.12)
end

local function drawRuledRows(pg, x, topY, w, rowCount, rowH, items, colSplitX)
    for i = 1, rowCount do
        local ry = topY - (i * rowH)
        if i % 2 == 0 then
            setFill(pg, 0.96, 0.96, 0.97)
            drawRect(pg, x + 1, ry, w - 2, rowH, true, false)
        end
        setStroke(pg, 0.72, 0.74, 0.78, 0.6)
        drawLine(pg, x + 6, ry + 2, x + w - 6, ry + 2)

        if colSplitX then
            drawLine(pg, colSplitX, ry, colSplitX, ry + rowH)
        end

        local item = items and items[i]
        if item and item ~= "" then
            setFill(pg, 0.12, 0.13, 0.16)
            if type(item) == "table" then
                drawText(pg, "F2", 9.5, x + 8, ry + 6, item[1] or "")
                if colSplitX and item[2] then
                    drawText(pg, "F1", 9.5, colSplitX + 8, ry + 6, item[2] or "")
                end
            else
                drawText(pg, "F1", 9.5, x + 8, ry + 6, item)
            end
        end
    end
end

function PDF.generate(char, filename)
    local p1 = newPage()
    local p2 = newPage()
    local W, H = 595, 842
    local M = 32

    -- =====================================================================
    -- PAGE 1: IDENTITY, ABILITIES, COMBAT, THAC0, SAVES & WEAPONS
    -- =====================================================================
    setStroke(p1, 0.25, 0.27, 0.32, 1.2)
    drawRect(p1, M - 6, M - 6, W - (M - 6) * 2, H - (M - 6) * 2, false, true)

    setFill(p1, 0.15, 0.17, 0.21)
    drawRect(p1, M, H - 84, W - M * 2, 50, true, false)
    setFill(p1, 0.95, 0.78, 0.30)
    drawText(p1, "F2", 18, M + 14, H - 56, "CLASSIC FANTASY CHARACTER SHEET")
    setFill(p1, 0.80, 0.83, 0.88)
    drawText(p1, "F1", 9, M + 14, H - 72, "Old-School Character Forge  |  Page 1 of 2: Character & Combat")

    local idY = H - 150
    setFill(p1, 0.98, 0.98, 0.99)
    setStroke(p1, 0.35, 0.38, 0.44, 0.8)
    drawRect(p1, M, idY, W - M * 2, 58, true, true)
    drawLine(p1, M, idY + 29, W - M, idY + 29)
    drawLine(p1, M + 195, idY, M + 195, idY + 58)
    drawLine(p1, M + 375, idY, M + 375, idY + 58)

    local function idCell(x, y, lbl, val)
        setFill(p1, 0.42, 0.45, 0.52)
        drawText(p1, "F2", 7.5, x + 6, y + 18, lbl)
        setFill(p1, 0.08, 0.09, 0.12)
        drawText(p1, "F2", 11.5, x + 6, y + 5, val ~= "" and val or "____________________")
    end

    idCell(M,       idY + 29, "CHARACTER NAME", char.name or "")
    idCell(M + 195, idY + 29, "CLASS",          char.classId or "Fighter")
    idCell(M + 375, idY + 29, "LEVEL",          tostring(char.level or 1))
    idCell(M,       idY,      "PLAYER",         char.player or "")
    idCell(M + 195, idY,      "ALIGNMENT",      char.alignment or "Neutral")
    idCell(M + 375, idY,      "EXPERIENCE (XP)",char.xp ~= "" and char.xp or "0")

    local abX, abW = M, 175
    local abTop = idY - 14
    drawSectionBar(p1, abX, abTop - 22, abW, 22, "ABILITY SCORES")

