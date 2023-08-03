import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'Crab'

local gfx = playdate.graphics
local pd = playdate
local shellTable = playdate.graphics.imagetable.new('images/shells')
SHELL_MAP = {
    {
    
    }
}

class('Shell').extends(gfx.sprite)
function Shell:init(i, j, shellNumber)
    Shell.super.init(self)
    self.hasCrab = math.random(1,20)
    self.shellType = shellNumber
    self.shellPreviousType = shellNumber
    self:setImage(shellTable:getImage(self.shellType))
    self:setZIndex(200)
    self.x = 12 + 26*i
    self.y = 14 + 26*j
    self:setTag(1)
    self.indicator = i .. j
    self:moveTo(self.x, self.y)
    if self.hasCrab > 19 then
        Crab(self.x,self.y - 3)
    end
    self:add()
end

function Shell:update()
    Shell.super.update(self)
    if self.shellType ~= self.shellPreviousType then
        self:setImage(shellTable:getImage(self.shellType))
    end
end
