import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'

local gfx = playdate.graphics
local pd = playdate

class('ShowGameMenu').extends(gfx.sprite)
function ShowGameMenu:init()
    ShowGameMenu.super.init(self)
end

function ShowGameMenu:update()
    ShowGameMenu.super.update(self)
end

