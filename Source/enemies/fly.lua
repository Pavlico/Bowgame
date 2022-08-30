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
local moveImageTable, result = gfx.imagetable.new("images/enemies/fly/move")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/fly/death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local attackImageTable, result = gfx.imagetable.new("images/enemies/fly/attack")
local attackAnimation = gfx.animation.loop.new(80, attackImageTable)
local projectileImageTable, result = gfx.imagetable.new("images/enemies/fly/projectile")
local projectileAnimation = gfx.animation.loop.new(80, projectileImageTable)
deathAnimation.shouldLoop = false
attackAnimation.shouldLoop = false
class('Fly').extends(DefaultEnemy)
function Fly:init(speed, y, pattern, health, attackSpeed, attackReload)
    Fly.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.currentAnimation = self.moveAnimation
    self:setCollideRect(0, 5, 25, 19)
    local currentAnimator = self:generateMovingPattern(pattern)

    self:setAnimator(currentAnimator, false, true)
    self.currentAnimator = currentAnimator
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self:add()
end
function Fly:update()
    Fly.super.update(self)
    self:setImage(self.currentAnimation:image())
    if self.currentAnimation:isValid() == false and self.health <= 0 then
        if self.shootTimer ~= nil then
            self.shootTimer:remove()
        end
        self:remove()
    end
end
