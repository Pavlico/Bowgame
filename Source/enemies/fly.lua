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
local flyImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureFly")
local flyAnimator = gfx.animation.loop.new(100, flyImageTable)
local explodeImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureExplode")
local explodeAnimator = gfx.animation.loop.new(100, explodeImageTable)
explodeAnimator.shouldLoop = false
class('Fly').extends(DefaultEnemy)
function Fly:init(speed, y, pattern, health)
    Fly.super.init(self, speed, y, health)
    self.deathAnimator = explodeAnimator
    self.flyingAnimator = flyAnimator
    self.currentAnimator = self.flyingAnimator
    self:setCollideRect(0, 5, 25, 19)
    self:setAnimator(self:generateFlyingPattern(pattern), false, true)
    self:add()
end
function Fly:update()
    Fly.super.update(self)
    self:setImage(self.currentAnimator:image())
    if self.currentAnimator:isValid() == false then
        self:remove()
    end
end
