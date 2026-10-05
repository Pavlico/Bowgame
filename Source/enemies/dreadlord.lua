import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
local moveImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureFly")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureExplode")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
deathAnimation.shouldLoop = false

class('Dreadlord').extends(DefaultEnemy)
function Dreadlord:init(speed, y, pattern, health)
    Dreadlord.super.init(self, speed, y, health)
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.currentAnimation = self.moveAnimation
    self:setCollideRect(0, 5, 25, 19)
    self:setAnimator(self:generateMovingPattern(pattern), false, true)
    self:add()
end
function Dreadlord:update()
    Dreadlord.super.update(self)
    self:setImage(self.currentAnimation:image())
    if self.currentAnimation:isValid() == false then
        self:leaveWave()
        self:remove()
    end
end
