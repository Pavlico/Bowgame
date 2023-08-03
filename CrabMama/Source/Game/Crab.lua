import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'

local gfx = playdate.graphics
local pd = playdate
local crabWalkTable = playdate.graphics.imagetable.new('images/crab-walk')

local crabIdleTable = playdate.graphics.imagetable.new('images/crab-idle')

class('Crab').extends(gfx.sprite)
function Crab:init(x,y)
    Crab.super.init(self)
    self.hasCrab = false
    self.crabWalkAnimation = gfx.animation.loop.new(100, crabWalkTable)
    self.idleAnimation = gfx.animation.loop.new(150, crabIdleTable)
    self:setImage(crabIdleTable:getImage(1))
    self:setZIndex(100)
    self.walks = false
    -- self:setImage(shellTable:getImage(1))
    self:moveTo(x,y)
    self:add()
end

function Crab:update()
    Crab.super.update(self)
    if self.walks then
        self:setImage(self.crabWalkAnimation:image())
    else
        self:setImage(self.idleAnimation:image())
    end
end

