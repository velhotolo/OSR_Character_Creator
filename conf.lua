-- conf.lua — Old-School Character Forge (LÖVE 11.5)
function love.conf(t)
    t.identity = "oldschool_charforge"
    t.version = "11.5"
    t.window.title = "Old-School Character Forge — Classic Fantasy RPG"
    t.window.width = 1360
    t.window.height = 780
    t.window.minwidth = 1120
    t.window.minheight = 680
    t.window.resizable = true
    t.window.vsync = 1
    t.modules.audio = false
    t.modules.sound = false
    t.modules.physics = false
    t.modules.joystick = false
end
