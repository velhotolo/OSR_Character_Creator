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
