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
