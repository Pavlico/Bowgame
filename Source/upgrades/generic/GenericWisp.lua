import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'


local gfx = playdate.graphics
local pd = playdate

class('GenericWispAbility').extends(gfx.sprite)
function GenericWispAbility:init()
    GenericWispAbility.super.init(self)
    
    self:add()
end

function GenericWispAbility:update()
    GenericWispAbility.super.update(self)
end