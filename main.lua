-- main.lua — Old-School Character Forge (LightWave 3D / Wizardry Aesthetic)
local utf8  = require("utf8")
local Rules = require("rules")
local UI    = require("ui_lw")
local PDF   = require("pdf_export")

local resW, resH = 1360, 780
local scaleX, scaleY = 1, 1

local fontTitle, fontHdr, fontBody, fontBig, fontSmall

local char = {
    name = "Aldric",
    player = "Lucas",
    classId = "Fighter",
    level = 1,
    alignment = "Lawful",
    xp = "0",
    -- All abilities start neutral at 10 (modifier 0)
    abilities = { STR = "10", INT = "10", WIS = "10", DEX = "10", CON = "10", CHA = "10" },
    hp = "8",
    acBase = "9",
    acArmorMod = "0",
    armorNote = "",
    move = "120' (40')",
    thac0Override = "",
    useSkills = false, -- Optional General Skills toggle (appears in PDF when ON)
    weapons = { "", "", "", "" },
    equipment = { "", "", "", "", "", "", "", "", "", "", "", "" },
    spells = { "", "", "", "", "", "", "", "", "", "", "", "" },
    skills = { "", "", "", "", "", "", "", "", "", "", "", "" },
    notes = { "", "", "", "", "", "" },
}

local rollMethodIdx = 1
local activeRightTab = "equipment" -- "equipment", "spells", "skills", "notes"
local focusedField = nil
local diceLog = { "Dice Roller ready. Pick a method or die." }
local toast = { text = "Old-School Character Forge ready — Export clean 2-page PDF anytime.", timer = 5.0 }

local function showToast(msg, dur)
    toast.text = tostring(msg or "")
    toast.timer = dur or 4.5
end

local function logDice(msg)
    table.insert(diceLog, 1, msg)
    while #diceLog > 6 do table.remove(diceLog) end
end

local function popUTF8(s)
    s = tostring(s or "")
    if s == "" then return "" end
    local ok, off = pcall(utf8.offset, s, -1)
    if ok and off then return s:sub(1, off - 1) end
    return s:sub(1, #s - 1)
end

local hitboxes = {}
local function addHit(r, fn)
    hitboxes[#hitboxes + 1] = { r = r, fn = fn }
end

local function exportPDF()
    local safe = (char.name or "character"):gsub("[^%w_%-]", "_"):gsub("_+", "_")
    if safe == "" then safe = "character" end
    local fname = safe .. "_ClassicSheet.pdf"
    local ok, pathOrErr = PDF.generate(char, fname)
    if ok then
        showToast("PDF saved: " .. pathOrErr, 7.0)
        if love.system and love.system.openURL then
            pcall(love.system.openURL, "file://" .. pathOrErr)
        end
    else
        showToast("PDF Error: " .. tostring(pathOrErr), 6.0)
    end
end

function love.load()
    love.keyboard.setKeyRepeat(true)
    fontTitle = love.graphics.newFont(19)
    fontHdr   = love.graphics.newFont(14)
    fontBody  = love.graphics.newFont(15)
    fontBig   = love.graphics.newFont(22)
    fontSmall = love.graphics.newFont(12)
end

function love.update(dt)
    scaleX = love.graphics.getWidth() / resW
    scaleY = love.graphics.getHeight() / resH
    UI.setScale(scaleX, scaleY)
    if toast.timer > 0 then toast.timer = math.max(0, toast.timer - dt) end
end

function love.textinput(t)
    if not focusedField then return end
    local cur = tostring(focusedField.get() or "")
    if focusedField.numeric then
        if not t:match("^[%d%-]$") then return end
    end
    if focusedField.maxLen and #cur >= focusedField.maxLen then return end
    focusedField.set(cur .. t)
end

function love.keypressed(key)
    if focusedField then
        if key == "backspace" then
            focusedField.set(popUTF8(focusedField.get()))
        elseif key == "return" or key == "kpenter" or key == "escape" then
            focusedField = nil
        end
        return
    end
    if key == "escape" then love.event.quit() end
end

function love.mousepressed(x, y, button)
    if button ~= 1 then return end
    local mx, my = x / scaleX, y / scaleY
    focusedField = nil
    for i = #hitboxes, 1, -1 do
        local hb = hitboxes[i]
        if UI.hit(mx, my, hb.r) then
            hb.fn()
            return
        end
    end
end

function love.draw()
    hitboxes = {}
    scaleX = love.graphics.getWidth() / resW
    scaleY = love.graphics.getHeight() / resH
    UI.setScale(scaleX, scaleY)

    love.graphics.scale(scaleX, scaleY)
    love.graphics.clear(UI.PAL.bg)

    local mx = love.mouse.getX() / scaleX
    local my = love.mouse.getY() / scaleY

    -- 1. TOP BAR (Identity + Optional Skills Toggle + Export PDF)
    local rTop = { x = 14, y = 12, w = resW - 28, h = 76 }
    UI.drawPanel(rTop, nil)

    love.graphics.setFont(fontSmall)
    UI.printShadow("CHARACTER NAME", 28, 22, UI.PAL.gold)
    local rName = { x = 28, y = 40, w = 205, h = 34 }
    love.graphics.setFont(fontBody)
    local fName = { id = "name", get = function() return char.name end, set = function(v) char.name = v end, maxLen = 28 }
    UI.drawField(rName, char.name, focusedField and focusedField.id == "name", mx, my, "Name...")
    addHit(rName, function() focusedField = fName end)

    love.graphics.setFont(fontSmall)
    UI.printShadow("PLAYER", 245, 22, UI.PAL.gold)
    local rPlayer = { x = 245, y = 40, w = 145, h = 34 }
    love.graphics.setFont(fontBody)
    local fPlayer = { id = "player", get = function() return char.player end, set = function(v) char.player = v end, maxLen = 22 }
    UI.drawField(rPlayer, char.player, focusedField and focusedField.id == "player", mx, my, "Player...")
    addHit(rPlayer, function() focusedField = fPlayer end)

    -- Class cycler
    love.graphics.setFont(fontSmall)
    UI.printShadow("CLASS", 402, 22, UI.PAL.gold)
    local rClass = { x = 402, y = 40, w = 140, h = 34 }
    love.graphics.setFont(fontBody)
    UI.drawButton(rClass, char.classId, mx, my)
    addHit(rClass, function()
        local idx = 1
        for i, c in ipairs(Rules.CLASSES) do if c.id == char.classId then idx = i; break end end
        char.classId = Rules.CLASSES[(idx % #Rules.CLASSES) + 1].id
    end)

    -- Level - / +
    love.graphics.setFont(fontSmall)
    UI.printShadow("LEVEL", 554, 22, UI.PAL.gold)
    local rLvlDn = { x = 554, y = 40, w = 30, h = 34 }
    local rLvlVal= { x = 587, y = 40, w = 42, h = 34 }
    local rLvlUp = { x = 632, y = 40, w = 30, h = 34 }
    love.graphics.setFont(fontBody)
    UI.drawButton(rLvlDn, "-", mx, my)
    UI.drawBevel(rLvlVal.x, rLvlVal.y, rLvlVal.w, rLvlVal.h, UI.PAL.well, true, UI.PAL.seam)
    UI.printShadow(tostring(char.level), rLvlVal.x, rLvlVal.y + 8, UI.PAL.cyan, rLvlVal.w, "center")
    UI.drawButton(rLvlUp, "+", mx, my)
    addHit(rLvlDn, function() char.level = math.max(1, char.level - 1) end)
    addHit(rLvlUp, function() char.level = math.min(20, char.level + 1) end)

    -- Alignment cycler
    love.graphics.setFont(fontSmall)
    UI.printShadow("ALIGNMENT", 674, 22, UI.PAL.gold)
    local rAlign = { x = 674, y = 40, w = 108, h = 34 }
    love.graphics.setFont(fontBody)
    UI.drawButton(rAlign, char.alignment, mx, my)
    addHit(rAlign, function()
        local idx = 1
        for i, a in ipairs(Rules.ALIGNMENTS) do if a == char.alignment then idx = i; break end end
        char.alignment = Rules.ALIGNMENTS[(idx % #Rules.ALIGNMENTS) + 1]
    end)

    -- XP field
    love.graphics.setFont(fontSmall)
    UI.printShadow("XP", 794, 22, UI.PAL.gold)
    local rXP = { x = 794, y = 40, w = 96, h = 34 }
    love.graphics.setFont(fontBody)
    local fXP = { id = "xp", numeric = true, maxLen = 10, get = function() return char.xp end, set = function(v) char.xp = v end }
    UI.drawField(rXP, char.xp, focusedField and focusedField.id == "xp", mx, my, "0", "center")
    addHit(rXP, function() focusedField = fXP end)

    -- Optional Skills Toggle (ON / OFF)
    love.graphics.setFont(fontSmall)
    UI.printShadow("OPTIONAL RULE", 904, 22, UI.PAL.gold)
    local rSkillsToggle = { x = 904, y = 40, w = 186, h = 34 }
    love.graphics.setFont(fontSmall)
    UI.drawButton(rSkillsToggle, char.useSkills and "SKILLS: ON (IN PDF)" or "SKILLS: OFF", mx, my, char.useSkills and "gold" or nil)
    addHit(rSkillsToggle, function()
        char.useSkills = not char.useSkills
        if char.useSkills then
            activeRightTab = "skills"
            showToast("Optional General Skills enabled (will print on PDF Page 2).")
        else
            if activeRightTab == "skills" then activeRightTab = "equipment" end
            showToast("Optional General Skills disabled (hidden from PDF).")
        end
    end)

    -- Export PDF button
    local rPDF = { x = resW - 246, y = 26, w = 218, h = 48 }
    love.graphics.setFont(fontHdr)
    UI.drawButton(rPDF, "[ EXPORT 2-PAGE PDF ]", mx, my, "emerald")
    addHit(rPDF, exportPDF)

    -- 2. LEFT COLUMN: ABILITIES + RULES CYCLOPEDIA DICE ROLLER
    local rAbPanel = { x = 14, y = 102, w = 360, h = 344 }
    UI.drawPanel(rAbPanel, "ABILITY SCORES (3 - 18)", fontHdr)

    for i, ab in ipairs(Rules.ABILITIES) do
        local ay = 138 + (i - 1) * 50
        local val = tonumber(char.abilities[ab.key]) or 10
        local mod = Rules.getModifier(val)

        UI.drawBevel(26, ay, 118, 40, UI.PAL.panelDark, false, UI.PAL.seam)
        love.graphics.setFont(fontBody)
        UI.printShadow(ab.key, 34, ay + 4, UI.PAL.gold)
        love.graphics.setFont(fontSmall)
        UI.printShadow(ab.name, 34, ay + 22, UI.PAL.textDim)

        local rScore = { x = 152, y = ay, w = 78, h = 40 }
        love.graphics.setFont(fontBig)
        local fid = "ab_" .. ab.key
        local fObj = { id = fid, numeric = true, maxLen = 2,
            get = function() return char.abilities[ab.key] end,
            set = function(v) char.abilities[ab.key] = v end }
        UI.drawField(rScore, char.abilities[ab.key], focusedField and focusedField.id == fid, mx, my, "10", "center")
        addHit(rScore, function() focusedField = fObj end)

        local rMod = { x = 238, y = ay, w = 64, h = 40 }
        UI.drawBevel(rMod.x, rMod.y, rMod.w, rMod.h, UI.PAL.well, true, UI.PAL.seam)
        love.graphics.setFont(fontBody)
        local mCol = mod > 0 and UI.PAL.emerald or (mod < 0 and UI.PAL.crimson or UI.PAL.textDim)
        UI.printShadow(Rules.formatMod(mod), rMod.x, rMod.y + 10, mCol, rMod.w, "center")

        if i < 6 then
            local rSw = { x = 310, y = ay + 6, w = 50, h = 28 }
            love.graphics.setFont(fontSmall)
            UI.drawButton(rSw, "Swap", mx, my)
            addHit(rSw, function()
                local nextKey = Rules.ABILITIES[i + 1].key
                char.abilities[ab.key], char.abilities[nextKey] = char.abilities[nextKey], char.abilities[ab.key]
            end)
        end
    end

    -- DICE ROLLER PANEL (Bottom-Left)
    local rDice = { x = 14, y = 458, w = 360, h = 278 }
    UI.drawPanel(rDice, "RULES CYCLOPEDIA DICE ROLLER", fontHdr)

    local method = Rules.ROLL_METHODS[rollMethodIdx]
    local rMeth = { x = 26, y = 492, w = 336, h = 32 }
    love.graphics.setFont(fontSmall)
    UI.drawButton(rMeth, "Method: " .. method.label, mx, my)
    addHit(rMeth, function()
        rollMethodIdx = (rollMethodIdx % #Rules.ROLL_METHODS) + 1
    end)

    local rRollAll = { x = 26, y = 532, w = 336, h = 36 }
    love.graphics.setFont(fontHdr)
    UI.drawButton(rRollAll, "[ ROLL ALL 6 ABILITIES ]", mx, my, "gold")
    addHit(rRollAll, function()
        local vals, detail = Rules.rollAbilitySet(method.id)
        for i, ab in ipairs(Rules.ABILITIES) do
            char.abilities[ab.key] = tostring(vals[i])
        end
        logDice(method.label .. " -> " .. detail)
        showToast("Rolled abilities using " .. method.label)
    end)

    local diceTypes = { 4, 6, 8, 10, 12, 20, 100 }
    for i, sides in ipairs(diceTypes) do
        local dx = 26 + (i - 1) * 48
        local rd = { x = dx, y = 578, w = 44, h = 30 }
        love.graphics.setFont(fontSmall)
        UI.drawButton(rd, "d" .. sides, mx, my)
        addHit(rd, function()
            local res = Rules.rollDie(sides)
            logDice(string.format("Rolled 1d%d -> %d", sides, res))
        end)
    end

    -- Dice Log Well (Properly clipped with scaled scissor & wrapped to fit inside box)
    local logRect = { x = 26, y = 616, w = 336, h = 108 }
    UI.drawBevel(logRect.x, logRect.y, logRect.w, logRect.h, UI.PAL.well, true, UI.PAL.seam)
    UI.setScaledScissor(logRect.x + 4, logRect.y + 4, logRect.w - 8, logRect.h - 8)
    love.graphics.setFont(fontSmall)
    local ly = logRect.y + 6
    for i, line in ipairs(diceLog) do
        local col = (i == 1) and UI.PAL.cyan or UI.PAL.textDim
        local _, wrapped = fontSmall:getWrap(line, logRect.w - 16)
        UI.printShadow(line, logRect.x + 8, ly, col, logRect.w - 16, "left")
        ly = ly + math.max(1, #wrapped) * 16
        if ly > logRect.y + logRect.h - 8 then break end
    end
    love.graphics.setScissor()

    -- 3. CENTER COLUMN: THAC0, HP, AC & SAVES
    local rMid = { x = 388, y = 102, w = 450, h = 634 }
    UI.drawPanel(rMid, "COMBAT, THAC0, ARMOR & SAVES", fontHdr)

    local autoThac0 = Rules.calcTHAC0(char.classId, char.level)
    local hd = Rules.getClassHD(char.classId)
    local dexMod = Rules.getModifier(char.abilities.DEX)
    local conMod = Rules.getModifier(char.abilities.CON)
    local acBase = tonumber(char.acBase) or 9
    local acArmor = tonumber(char.acArmorMod) or 0
    local acTotal = acBase - acArmor - dexMod

    UI.drawBevel(402, 138, 204, 86, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow("THAC0 (AUTO: " .. autoThac0 .. ")", 412, 146, UI.PAL.gold)
    local rThac = { x = 412, y = 166, w = 184, h = 44 }
    love.graphics.setFont(fontBig)
    local fThac = { id = "thac0", numeric = true, maxLen = 2, get = function() return char.thac0Override end, set = function(v) char.thac0Override = v end }
    UI.drawField(rThac, char.thac0Override, focusedField and focusedField.id == "thac0", mx, my, tostring(autoThac0), "center")
    addHit(rThac, function() focusedField = fThac end)

    UI.drawBevel(618, 138, 206, 86, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow("HIT POINTS (d" .. hd .. " / CON " .. Rules.formatMod(conMod) .. ")", 628, 146, UI.PAL.gold)
    local rHP = { x = 628, y = 166, w = 96, h = 44 }
    love.graphics.setFont(fontBig)
    local fHP = { id = "hp", numeric = true, maxLen = 3, get = function() return char.hp end, set = function(v) char.hp = v end }
    UI.drawField(rHP, char.hp, focusedField and focusedField.id == "hp", mx, my, "8", "center")
    addHit(rHP, function() focusedField = fHP end)

    local rRollHP = { x = 732, y = 166, w = 82, h = 44 }
    love.graphics.setFont(fontSmall)
    UI.drawButton(rRollHP, "Roll HP", mx, my, "gold")
    addHit(rRollHP, function()
        local total = 0
        for _ = 1, char.level do
            total = total + math.max(1, Rules.rollDie(hd) + conMod)
        end
        char.hp = tostring(total)
        logDice(string.format("Rolled %dd%d (%s/lvl) -> %d HP", char.level, hd, Rules.formatMod(conMod), total))
    end)

    UI.drawBevel(402, 238, 422, 128, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow("ARMOR CLASS (DESCENDING) — SET YOUR OWN GEAR BONUS", 412, 246, UI.PAL.gold)

    UI.printShadow("BASE AC", 412, 268, UI.PAL.textDim)
    local rAcBase = { x = 412, y = 284, w = 78, h = 34 }
    love.graphics.setFont(fontBody)
    local fAcBase = { id = "acBase", numeric = true, maxLen = 2, get = function() return char.acBase end, set = function(v) char.acBase = v end }
    UI.drawField(rAcBase, char.acBase, focusedField and focusedField.id == "acBase", mx, my, "9", "center")
    addHit(rAcBase, function() focusedField = fAcBase end)

    love.graphics.setFont(fontSmall)
    UI.printShadow("ARMOR/SHIELD BONUS", 502, 268, UI.PAL.textDim)
    local rAcArm = { x = 502, y = 284, w = 128, h = 34 }
    love.graphics.setFont(fontBody)
    local fAcArm = { id = "acArm", numeric = true, maxLen = 2, get = function() return char.acArmorMod end, set = function(v) char.acArmorMod = v end }
    UI.drawField(rAcArm, char.acArmorMod, focusedField and focusedField.id == "acArm", mx, my, "0", "center")
    addHit(rAcArm, function() focusedField = fAcArm end)

    love.graphics.setFont(fontSmall)
    UI.printShadow("FINAL AC (w/ DEX " .. Rules.formatMod(-dexMod) .. ")", 644, 268, UI.PAL.cyan)
    UI.drawBevel(644, 284, 168, 34, UI.PAL.well, true, UI.PAL.cyan)
    love.graphics.setFont(fontBig)
    UI.printShadow(tostring(acTotal), 644, 288, UI.PAL.cyan, 168, "center")

    local rArmNote = { x = 412, y = 326, w = 400, h = 30 }
    love.graphics.setFont(fontSmall)
    local fArmNote = { id = "armNote", maxLen = 46, get = function() return char.armorNote end, set = function(v) char.armorNote = v end }
    UI.drawField(rArmNote, char.armorNote, focusedField and focusedField.id == "armNote", mx, my, "Armor / Shield description (optional, blank = line on PDF)...")
    addHit(rArmNote, function() focusedField = fArmNote end)

    UI.drawBevel(402, 380, 422, 114, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow("SAVING THROWS (" .. char.classId:upper() .. " LVL " .. char.level .. ")", 412, 388, UI.PAL.gold)
    local saves = Rules.calcSaves(char.classId, char.level)
    local svList = {
        { "Death",  saves.death },
        { "Wands",  saves.wands },
        { "Para.",  saves.para  },
        { "Breath", saves.breath},
        { "Spells", saves.spells},
    }
    for i, sv in ipairs(svList) do
        local sx = 412 + (i - 1) * 81
        UI.drawBevel(sx, 410, 76, 72, UI.PAL.well, true, UI.PAL.seam)
        love.graphics.setFont(fontBig)
        UI.printShadow(tostring(sv[2]), sx, 422, UI.PAL.text, 76, "center")
        love.graphics.setFont(fontSmall)
        UI.printShadow(sv[1], sx, 456, UI.PAL.textDim, 76, "center")
    end

    UI.drawBevel(402, 508, 422, 214, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow("WEAPONS & ATTACKS (EMPTY SLOTS = BLANK LINES ON PDF)", 412, 516, UI.PAL.gold)
    for i = 1, 4 do
        local wy = 540 + (i - 1) * 42
        local rw = { x = 412, y = wy, w = 400, h = 34 }
        love.graphics.setFont(fontBody)
        local fid = "wp_" .. i
        local fObj = { id = fid, maxLen = 46, get = function() return char.weapons[i] end, set = function(v) char.weapons[i] = v end }
        UI.drawField(rw, char.weapons[i], focusedField and focusedField.id == fid, mx, my, "Weapon " .. i .. " (e.g. Longsword — 1d8)...")
        addHit(rw, function() focusedField = fObj end)
    end

    -- 4. RIGHT COLUMN: TABBED EQUIPMENT / SPELLS / OPTIONAL SKILLS / NOTES
    local rRight = { x = 852, y = 102, w = 494, h = 634 }
    UI.drawPanel(rRight, nil)

    local tabDefs = {
        { id = "equipment", label = "EQUIPMENT" },
        { id = "spells",    label = "SPELLS" },
        { id = "skills",    label = char.useSkills and "SKILLS (ON)" or "SKILLS (OFF)" },
        { id = "notes",     label = "NOTES" },
    }
    for i, td in ipairs(tabDefs) do
        local rt = { x = 864 + (i - 1) * 119, y = 114, w = 113, h = 32 }
        love.graphics.setFont(fontSmall)
        UI.drawButton(rt, td.label, mx, my, nil, activeRightTab == td.id)
        addHit(rt, function() activeRightTab = td.id end)
    end

    love.graphics.setFont(fontSmall)
    local hintTxt = (activeRightTab == "skills" and not char.useSkills)
        and "Skills are currently OFF — click [SKILLS: OFF] above to include them in the PDF."
        or "Leave rows blank to print clean handwriting lines on Page 2 of the PDF."
    UI.printShadow(hintTxt, 866, 154, (activeRightTab == "skills" and not char.useSkills) and UI.PAL.gold or UI.PAL.textDim)

    local list = char[activeRightTab]
    local maxVisible = math.min(#list, 12)
    for i = 1, maxVisible do
        local ry = 178 + (i - 1) * 44
        local rRow = { x = 864, y = ry, w = 470, h = 36 }
        love.graphics.setFont(fontBody)
        local fid = activeRightTab .. "_" .. i
        local fObj = { id = fid, maxLen = 54, get = function() return list[i] end, set = function(v) list[i] = v end }
        local ph
        if activeRightTab == "spells" then
            ph = "Spell slot " .. i .. " (Level / Name / Notes)..."
        elseif activeRightTab == "skills" then
            ph = "General Skill " .. i .. " (Name / Stat / Target)..."
        elseif activeRightTab == "equipment" then
            ph = "Gear item " .. i .. "..."
        else
            ph = "Note / Ability " .. i .. "..."
        end
        UI.drawField(rRow, list[i], focusedField and focusedField.id == fid, mx, my, ph)
        addHit(rRow, function() focusedField = fObj end)
    end

    -- 5. BOTTOM STATUS BAR
    UI.drawBevel(0, resH - 30, resW, 30, UI.PAL.panelDark, false, UI.PAL.seam)
    love.graphics.setFont(fontSmall)
    UI.printShadow(toast.text, 16, resH - 22, UI.PAL.gold)
    UI.printShadow("Old-School Character Forge | LightWave / Wizardry Edition", resW - 360, resH - 22, UI.PAL.textDim, 344, "right")
end
