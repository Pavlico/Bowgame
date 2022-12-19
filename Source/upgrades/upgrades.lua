import "env"
import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "enemies/fly"
import "enemies/buzzin"
import "screen"
import "scenerio"
import "elevator"

local gfx = playdate.graphics
local pd = playdate

class('Upgrade').extends()
function Upgrade:init()
    self.id = nil
    self.upgradeType = nil
    self.active = false
    self.lvl = nil
    self.name = nil
    self.description = nil
    self.image = nil
end


