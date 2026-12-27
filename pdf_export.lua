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

    local boxH = 44
    for i, ab in ipairs(Rules.ABILITIES) do
        local by = abTop - 22 - i * (boxH + 6)
        local val = tonumber(char.abilities[ab.key]) or 10
        local mod = Rules.getModifier(val)

        setFill(p1, 0.97, 0.97, 0.98)
        setStroke(p1, 0.30, 0.32, 0.38, 0.9)
        drawRect(p1, abX, by, abW, boxH, true, true)

        setFill(p1, 0.22, 0.24, 0.29)
        drawRect(p1, abX, by, 54, boxH, true, false)
        setFill(p1, 0.96, 0.80, 0.32)
        drawText(p1, "F2", 13, abX + 12, by + 22, ab.key)
        setFill(p1, 0.82, 0.84, 0.88)
        drawText(p1, "F1", 7.2, abX + 6, by + 9, ab.name)

        setFill(p1, 0.08, 0.09, 0.12)
        drawText(p1, "F2", 18, abX + 70, by + 15, tostring(val))

        setFill(p1, 0.91, 0.92, 0.95)
        setStroke(p1, 0.55, 0.58, 0.64, 0.7)
        drawRect(p1, abX + 118, by + 7, 48, 30, true, true)
        setFill(p1, 0.10, 0.12, 0.18)
        drawText(p1, "F2", 13, abX + 130, by + 17, Rules.formatMod(mod))
    end

    local cbX = abX + abW + 16
    local cbW = (W - M) - cbX
    drawSectionBar(p1, cbX, abTop - 22, cbW, 22, "COMBAT & ARMOR CLASS")

    local cRow1Y = abTop - 22 - 64
    local statW = math.floor((cbW - 12) / 3)
    local function statBox(x, y, w, h, title, bigVal, sub)
        setFill(p1, 0.97, 0.97, 0.98)
        setStroke(p1, 0.30, 0.32, 0.38, 0.9)
        drawRect(p1, x, y, w, h, true, true)
        setFill(p1, 0.38, 0.40, 0.46)
        drawText(p1, "F2", 8, x + 8, y + h - 13, title)
        setFill(p1, 0.08, 0.09, 0.12)
        drawText(p1, "F2", 20, x + 10, y + 22, bigVal)
        setFill(p1, 0.45, 0.48, 0.54)
        drawText(p1, "F1", 7.8, x + 8, y + 7, sub)
    end

    local dexMod = Rules.getModifier(char.abilities.DEX)
    local acBase = tonumber(char.acBase) or 9
    local acArmor = tonumber(char.acArmorMod) or 0
    local acTotal = acBase - acArmor - dexMod
    local thac0 = char.thac0Override ~= "" and char.thac0Override or tostring(Rules.calcTHAC0(char.classId, char.level))
    local hd = Rules.getClassHD(char.classId)

    statBox(cbX,                 cRow1Y, statW, 58, "THAC0",       thac0, "Target AC = Roll - THAC0")
    statBox(cbX + statW + 6,     cRow1Y, statW, 58, "HIT POINTS",  char.hp ~= "" and char.hp or "___", "Hit Die: d" .. hd .. "  |  Current: ____")
    statBox(cbX + (statW + 6)*2, cRow1Y, cbW - (statW + 6)*2, 58, "ARMOR CLASS", tostring(acTotal), "Base " .. acBase .. " / Armor -" .. acArmor .. " / DEX " .. Rules.formatMod(-dexMod))

    local acNoteY = cRow1Y - 34
    setFill(p1, 0.98, 0.98, 0.99)
    setStroke(p1, 0.45, 0.48, 0.54, 0.7)
    drawRect(p1, cbX, acNoteY, cbW, 28, true, true)
    setFill(p1, 0.25, 0.27, 0.32)
    local armorLabel = (char.armorNote and char.armorNote ~= "") and char.armorNote or "_______________________________"
    drawText(p1, "F1", 9, cbX + 8, acNoteY + 10, "Armor / Shield Worn: " .. armorLabel .. "    |    Move: " .. (char.move ~= "" and char.move or "120' (40')"))

    local svTop = acNoteY - 14
    drawSectionBar(p1, cbX, svTop - 22, cbW, 22, "SAVING THROWS")
    local saves = Rules.calcSaves(char.classId, char.level)
    local saveItems = {
        { "Death / Poison", saves.death },
        { "Wands",          saves.wands },
        { "Paralysis/Stone",saves.para  },
        { "Dragon Breath",  saves.breath},
        { "Rods / Spells",  saves.spells},
    }
    local sw = math.floor((cbW - 16) / 5)
    local svY = svTop - 22 - 58
    for i, sv in ipairs(saveItems) do
        local sx = cbX + (i - 1) * (sw + 4)
        setFill(p1, 0.97, 0.97, 0.98)
        setStroke(p1, 0.35, 0.38, 0.44, 0.8)
        drawRect(p1, sx, svY, sw, 52, true, true)
        setFill(p1, 0.08, 0.09, 0.12)
        drawText(p1, "F2", 16, sx + math.floor(sw * 0.35), svY + 24, tostring(sv[2]))
        setFill(p1, 0.35, 0.38, 0.44)
        drawText(p1, "F1", 7.2, sx + 4, svY + 7, sv[1])
    end

    local wpTop = svY - 14
    drawSectionBar(p1, cbX, wpTop - 22, cbW, 22, "WEAPONS & ATTACKS (HANDWRITING READY)")
    local wpBoxH = 98
    setFill(p1, 1, 1, 1)
    setStroke(p1, 0.35, 0.38, 0.44, 0.8)
    drawRect(p1, cbX, wpTop - 22 - wpBoxH, cbW, wpBoxH, true, true)
    drawRuledRows(p1, cbX, wpTop - 22, cbW, 4, 24, char.weapons, cbX + 185)

    local ntTop = abTop - 22 - 6 * (boxH + 6) - 10
    drawSectionBar(p1, M, ntTop - 22, W - M * 2, 22, "CLASS ABILITIES, LANGUAGES & CAMPAIGN NOTES")
    local ntBoxH = ntTop - 22 - (M + 16)
    local ntRows = math.max(5, math.floor(ntBoxH / 22))
    setFill(p1, 1, 1, 1)
    setStroke(p1, 0.35, 0.38, 0.44, 0.8)
    drawRect(p1, M, M + 16, W - M * 2, ntBoxH, true, true)
    drawRuledRows(p1, M, ntTop - 22, W - M * 2, ntRows, math.floor(ntBoxH / ntRows), char.notes, nil)

    setFill(p1, 0.45, 0.48, 0.54)
    drawText(p1, "F1", 8, M, M + 3, "Generated by Old-School Character Forge — Blank lines provided for table play.")

    -- =====================================================================
    -- PAGE 2: EQUIPMENT, COINS, [OPTIONAL GENERAL SKILLS], & SPELLS
    -- =====================================================================
    setStroke(p2, 0.25, 0.27, 0.32, 1.2)
    drawRect(p2, M - 6, M - 6, W - (M - 6) * 2, H - (M - 6) * 2, false, true)

    setFill(p2, 0.15, 0.17, 0.21)
    drawRect(p2, M, H - 72, W - M * 2, 38, true, false)
    setFill(p2, 0.95, 0.78, 0.30)
    local p2Title = char.useSkills and "EQUIPMENT, GENERAL SKILLS & GRIMOIRE" or "EQUIPMENT, TREASURE & GRIMOIRE"
    drawText(p2, "F2", 14, M + 14, H - 51, p2Title)
    setFill(p2, 0.80, 0.83, 0.88)
    drawText(p2, "F1", 9, M + 14, H - 64, "Character: " .. (char.name ~= "" and char.name or "Unnamed") .. "  |  Page 2 of 2")

    local eqTop = H - 86
    drawSectionBar(p2, M, eqTop - 22, W - M * 2, 22, "EQUIPMENT & GEAR (ITEM / WEIGHT & NOTES)")
    local eqRows = char.useSkills and 10 or 14
    local eqRowH = 21
    local eqBoxH = eqRows * eqRowH + 4
    setFill(p2, 1, 1, 1)
    setStroke(p2, 0.35, 0.38, 0.44, 0.8)
    drawRect(p2, M, eqTop - 22 - eqBoxH, W - M * 2, eqBoxH, true, true)
    drawRuledRows(p2, M, eqTop - 22, W - M * 2, eqRows, eqRowH, char.equipment, M + 290)

    local trTop = eqTop - 22 - eqBoxH - 10
    drawSectionBar(p2, M, trTop - 20, W - M * 2, 20, "COINS & TREASURE")
    local trBoxH = 34
    setFill(p2, 0.98, 0.98, 0.99)
    setStroke(p2, 0.35, 0.38, 0.44, 0.8)
    drawRect(p2, M, trTop - 20 - trBoxH, W - M * 2, trBoxH, true, true)
    local coins = { "CP:", "SP:", "EP:", "GP:", "PP:" }
    local cw = math.floor((W - M * 2) / 5)
    for i, cLabel in ipairs(coins) do
        local cx = M + (i - 1) * cw
        if i > 1 then drawLine(p2, cx, trTop - 20 - trBoxH, cx, trTop - 20) end
        setFill(p2, 0.35, 0.38, 0.44)
        drawText(p2, "F2", 9.5, cx + 8, trTop - 20 - 22, cLabel)
    end

    local nextTop = trTop - 20 - trBoxH - 12

    -- OPTIONAL GENERAL SKILLS SECTION (Only printed if char.useSkills == true)
    if char.useSkills then
        drawSectionBar(p2, M, nextTop - 22, W - M * 2, 22, "GENERAL SKILLS (OPTIONAL RULE — SKILL / STAT & TARGET)")
        local skRows = 7
        local skRowH = 21
        local skBoxH = skRows * skRowH + 4
        setFill(p2, 1, 1, 1)
        setStroke(p2, 0.35, 0.38, 0.44, 0.8)
        drawRect(p2, M, nextTop - 22 - skBoxH, W - M * 2, skBoxH, true, true)
        drawRuledRows(p2, M, nextTop - 22, W - M * 2, skRows, skRowH, char.skills, M + 310)
        nextTop = nextTop - 22 - skBoxH - 12
    end

    -- SPELLS / GRIMOIRE SECTION
    drawSectionBar(p2, M, nextTop - 22, W - M * 2, 22, "SPELLS / GRIMOIRE (LVL & SPELL NAME  |  MEMORIZED / NOTES)")
    local spBoxH = nextTop - 22 - (M + 16)
    local spRows = math.max(7, math.floor(spBoxH / 21))
    setFill(p2, 1, 1, 1)
    setStroke(p2, 0.35, 0.38, 0.44, 0.8)
    drawRect(p2, M, M + 16, W - M * 2, spBoxH, true, true)
    drawRuledRows(p2, M, nextTop - 22, W - M * 2, spRows, math.floor(spBoxH / spRows), char.spells, M + 250)

    setFill(p2, 0.45, 0.48, 0.54)
    drawText(p2, "F1", 8, M, M + 3, "Open-format sheet — Fill in your own spells, skills, gear, and house rules by hand or in-app.")

    local s1 = table.concat(p1.cmds, "\n")
    local s2 = table.concat(p2.cmds, "\n")

    local objs = {
        "1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj",
        "2 0 obj << /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >> endobj",
        "3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> /Contents 7 0 R >> endobj",
        "4 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> /Contents 8 0 R >> endobj",
        "5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >> endobj",
        "6 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >> endobj",
        string.format("7 0 obj << /Length %d >> stream\n%s\nendstream endobj", #s1, s1),
        string.format("8 0 obj << /Length %d >> stream\n%s\nendstream endobj", #s2, s2),
    }

    local out = { "%PDF-1.4\n" }
    local offsets = {}
    local pos = #out[1]
    for i, obj in ipairs(objs) do
        offsets[i] = pos
        local chunk = obj .. "\n"
        out[#out + 1] = chunk
        pos = pos + #chunk
    end

    local xrefPos = pos
    out[#out + 1] = string.format("xref\n0 %d\n0000000000 65535 f \n", #objs + 1)
    for i = 1, #objs do
        out[#out + 1] = string.format("%010d 00000 n \n", offsets[i])
    end
    out[#out + 1] = string.format("trailer << /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n", #objs + 1, xrefPos)

    local pdfBytes = table.concat(out)
    local ok = love.filesystem.write(filename, pdfBytes)
    if ok then
        return true, love.filesystem.getSaveDirectory() .. "/" .. filename
    end
    return false, "Failed to write PDF file"
end

return PDF
