import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate
arrowClass = "Arrow"
local flyImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureFly")
local flyAnimator = gfx.animation.loop.new(100, flyImageTable)
local explodeImageTable, result = gfx.imagetable.new("images/enemies/smallcreatureExplode")
local explodeAnimator = gfx.animation.loop.new(100, explodeImageTable)
explodeAnimator.shouldLoop = false

class('DefaultEnemy').extends(gfx.sprite)
function DefaultEnemy:init(speed, y)
    DefaultEnemy.super.init(self)
    self:setCollideRect(0, 5, 25, 19)
    self:setGroups(2)
    self:setCollidesWithGroups(1)
    self:add()
    self.speed = 10/speed
    self.startingY = y
    self:setAnimator(self:generateStraitFlyingPattern(), false, true)
    self.currentAnimator = flyAnimator
    
end
function DefaultEnemy:update()
    DefaultEnemy.super.update(self)
    self:setImage(self.currentAnimator:image())
    local collided = self:overlappingSprites()
    for i = 1, #collided do
        if collided[i].className == arrowClass then
            self.currentAnimator = explodeAnimator
            self.currentAnimator.frame = self.currentAnimator.startFrame
        end
    end
    if self.currentAnimator:isValid() == false then
        self:remove()
    end
end


function DefaultEnemy:generateStraitFlyingPattern()
    print(self.startingY)
    local segment = pd.geometry.lineSegment.new(450, self.startingY, 40, self.startingY)
    local travelTime = 10000 * self.speed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function DefaultEnemy:generateArcFlyingPattern()
    print(self.startingY)
    local segment = pd.geometry.lineSegment.new(450, self.startingY, 40, self.startingY)
    local travelTime = 10000 * self.speed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end