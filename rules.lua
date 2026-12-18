-- rules.lua — Classic OSR / BECMI / 1e-style Math (Open Mechanics, No IP Content)
local Rules = {}

Rules.ABILITIES = {
    { key = "STR", name = "Strength" },
    { key = "INT", name = "Intelligence" },
    { key = "WIS", name = "Wisdom" },
    { key = "DEX", name = "Dexterity" },
    { key = "CON", name = "Constitution" },
    { key = "CHA", name = "Charisma" },
}

-- All classic rolling methods from Rules Cyclopedia
Rules.ROLL_METHODS = {
    { id = "3d6_order",   label = "3d6 in Order (Classic)",      desc = "Roll 3d6 for each ability in order." },
    { id = "3d6_arrange", label = "3d6 (Arrange to Taste)",      desc = "Roll 6x 3d6, sorted high-to-low to assign." },
    { id = "4d6_drop",    label = "4d6 Drop Lowest (Heroic)",    desc = "Roll 4d6, drop lowest die, in order." },
    { id = "4d6_arrange", label = "4d6 Drop Lowest (Arrange)",   desc = "Roll 6x (4d6 drop lowest), sorted to assign." },
    { id = "3d6_best2",   label = "Best of Two 3d6",             desc = "Roll 3d6 twice per ability, keep higher." },
    { id = "2d6_plus6",   label = "2d6 + 6 (High-Powered)",      desc = "Roll 2d6 + 6 for each ability (8..18)." },
}

Rules.CLASSES = {
    { id = "Fighter",    hd = 8,  thac0Group = "warrior", saveGroup = "fighter" },
    { id = "Cleric",     hd = 6,  thac0Group = "priest",  saveGroup = "cleric" },
    { id = "Thief",      hd = 4,  thac0Group = "rogue",   saveGroup = "thief" },
    { id = "Magic-User", hd = 4,  thac0Group = "mage",    saveGroup = "mage" },
    { id = "Dwarf",      hd = 8,  thac0Group = "warrior", saveGroup = "dwarf" },
    { id = "Elf",        hd = 6,  thac0Group = "warrior", saveGroup = "elf" },
    { id = "Halfling",   hd = 6,  thac0Group = "warrior", saveGroup = "halfling" },
}

Rules.ALIGNMENTS = { "Lawful", "Neutral", "Chaotic" }

-- Classic -3 to +3 modifier scale (3..18)
function Rules.getModifier(score)
    score = math.floor(tonumber(score) or 10)
    if score <= 3 then return -3
    elseif score <= 5 then return -2
    elseif score <= 8 then return -1
    elseif score <= 12 then return 0
    elseif score <= 15 then return 1
    elseif score <= 17 then return 2
    else return 3 end
end

function Rules.formatMod(m)
    m = tonumber(m) or 0
    if m > 0 then return "+" .. tostring(m) end
    return tostring(m)
end

-- Classic THAC0 progression by archetype & level (1..20)
function Rules.calcTHAC0(classId, level)
    level = math.max(1, math.min(20, math.floor(tonumber(level) or 1)))
    local grp = "warrior"
    for _, c in ipairs(Rules.CLASSES) do
        if c.id == classId then grp = c.thac0Group; break end
    end

    if grp == "warrior" then
        return math.max(2, 20 - level)
    elseif grp == "priest" or grp == "rogue" then
        local tier = math.floor((level - 1) / 3)
        return math.max(5, 19 - tier * 2)
    else
        local tier = math.floor((level - 1) / 5)
        return math.max(9, 19 - tier * 2)
    end
end

-- Classic 5 Saving Throws (Death/Poison, Wands, Paralysis/Stone, Breath, Spells)
function Rules.calcSaves(classId, level)
    level = math.max(1, math.min(20, math.floor(tonumber(level) or 1)))
    local grp = "fighter"
    for _, c in ipairs(Rules.CLASSES) do
        if c.id == classId then grp = c.saveGroup; break end
    end

    local tier = math.floor((level - 1) / 3)
    if grp == "fighter" then
        return {
            death = math.max(4, 12 - tier * 2),
            wands = math.max(5, 13 - tier * 2),
            para  = math.max(6, 14 - tier * 2),
            breath= math.max(5, 15 - tier * 2),
            spells= math.max(6, 16 - tier * 2),
        }
    elseif grp == "cleric" then
        return {
            death = math.max(4, 11 - tier * 2),
            wands = math.max(5, 12 - tier * 2),
            para  = math.max(6, 14 - tier * 2),
            breath= math.max(7, 16 - tier * 2),
            spells= math.max(5, 15 - tier * 2),
        }
    elseif grp == "thief" then
        return {
            death = math.max(5, 13 - tier * 2),
            wands = math.max(5, 14 - tier * 2),
            para  = math.max(5, 13 - tier * 2),
            breath= math.max(6, 16 - tier * 2),
            spells= math.max(5, 15 - tier * 2),
        }
    elseif grp == "dwarf" or grp == "halfling" then
        return {
            death = math.max(2, 8 - tier * 2),
            wands = math.max(3, 9 - tier * 2),
            para  = math.max(4, 10 - tier * 2),
            breath= math.max(4, 13 - tier * 2),
            spells= math.max(3, 12 - tier * 2),
        }
    elseif grp == "elf" then
        return {
            death = math.max(4, 12 - tier * 2),
            wands = math.max(5, 13 - tier * 2),
            para  = math.max(5, 13 - tier * 2),
            breath= math.max(5, 15 - tier * 2),
            spells= math.max(5, 15 - tier * 2),
        }
    else
        local mTier = math.floor((level - 1) / 5)
        return {
            death = math.max(6, 13 - mTier * 2),
            wands = math.max(6, 14 - mTier * 2),
            para  = math.max(6, 13 - mTier * 2),
            breath= math.max(7, 16 - mTier * 2),
            spells= math.max(5, 15 - mTier * 2),
        }
    end
end

function Rules.getClassHD(classId)
    for _, c in ipairs(Rules.CLASSES) do
        if c.id == classId then return c.hd end
    end
    return 6
end

function Rules.rollDie(sides)
    return love.math.random(1, sides)
end

function Rules.rollDice(count, sides, mod)
    local total = mod or 0
    local rolls = {}
    for i = 1, count do
        local r = Rules.rollDie(sides)
        rolls[i] = r
        total = total + r
    end
    return total, rolls
end

local function roll3d6()
    local t, r = Rules.rollDice(3, 6, 0)
    return t, r
end

local function roll4d6DropLowest()
    local _, r = Rules.rollDice(4, 6, 0)
    table.sort(r)
    return r[2] + r[3] + r[4], r
end

function Rules.rollAbilitySet(methodId)
    local values = {}
    local detail = {}

    for i = 1, 6 do
        if methodId == "3d6_order" or methodId == "3d6_arrange" then
            local v = roll3d6()
            values[i] = v
            detail[i] = tostring(v)
        elseif methodId == "4d6_drop" or methodId == "4d6_arrange" then
            local v = roll4d6DropLowest()
            values[i] = v
            detail[i] = tostring(v)
        elseif methodId == "3d6_best2" then
            local a = roll3d6()
            local b = roll3d6()
            local best = math.max(a, b)
            values[i] = best
            detail[i] = string.format("%d(%d/%d)", best, a, b)
        elseif methodId == "2d6_plus6" then
            local v = Rules.rollDice(2, 6, 6)
            values[i] = v
            detail[i] = tostring(v)
        else
            local v = roll3d6()
            values[i] = v
            detail[i] = tostring(v)
        end
    end

    if methodId == "3d6_arrange" or methodId == "4d6_arrange" then
        table.sort(values, function(a, b) return a > b end)
    end

    return values, table.concat(detail, ", ")
end

return Rules
