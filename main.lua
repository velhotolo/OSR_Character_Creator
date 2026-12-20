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
