import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
arrowClass = "Arrow"
local moveImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureFly")
local moveAnimator = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureExplode")
local deathAnimator = gfx.animation.loop.new(100, deathImageTable)
deathAnimator.shouldLoop = false
class('Dreadlord').extends(DefaultEnemy)
function Dreadlord:init(speed, y, pattern, health)
    Dreadlord.super.init(self, speed, y, health)
    self.deathAnimator = deathAnimator
    self.moveAnimator = moveAnimator
    self.currentAnimator = self.moveAnimator
    self:setCollideRect(0, 5, 25, 19)
    self:setAnimator(self:generateMovingPattern(pattern), false, true)
    self:add()
end
function Dreadlord:update()
    Dreadlord.super.update(self)
    self:setImage(self.currentAnimator:image())
    if self.currentAnimator:isValid() == false then
        self:remove()
    end
end
