import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
local StateOfMovement = {"move", "attack"}
local moveImageTable, result = gfx.imagetable.new("images/enemies/buzzin/move")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local chargeImageTable, result = gfx.imagetable.new("images/enemies/buzzin/charge")
local chargeAnimation = gfx.animation.loop.new(100, chargeImageTable)
local buzzImageTable, result = gfx.imagetable.new("images/enemies/buzzin/buzz")
local buzzAnimation = gfx.animation.loop.new(20, buzzImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/buzzin/death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local attackImageTable, result = gfx.imagetable.new("images/enemies/buzzin/attack")
local attackAnimation = gfx.animation.loop.new(80, attackImageTable)
local projectileImageTable, result = gfx.imagetable.new("images/enemies/buzzin/projectile")
local projectileAnimation = gfx.animation.loop.new(80, projectileImageTable)
deathAnimation.shouldLoop = false
attackAnimation.shouldLoop = false
class('Buzzin').extends(DefaultEnemy)
function Buzzin:init(speed, y, pattern, health, attackSpeed, attackReload)
    while y < 250 do
        y = y + 80
    end
    Buzzin.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.readyToFire = false
    self.buzzDistanceY = 30
    self.buzzDistanceX = 20
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.buzzAnimation = buzzAnimation
    self.chargeAnimation = chargeAnimation
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self.currentAnimation = self.moveAnimation
    self.charge = 150
    self.endX = 250 + math.random(1,50)
    self.buzzinRange = 40
    self.dmg = 1
    self.xSpeed = 10/speed
    self.timers = {}
    self:setCollideRect(0, 10, 25, 15)
    self:startCycle()
    self.scoreValue = 2
    self.canResume = false
    self.xMoveBy = 0
    self.yMoveBy = 0
    self.cycleX = 0
    self:add()
end
function Buzzin:update()
    Buzzin.super.update(self)
    if self:watchForTimeStop() then
        return
    end
    if self.health < 1 then
        return
    end
    self:moveBy(self.xMoveBy, self.yMoveBy)
    -- local ended = self.currentAnimator:ended()
    
    if self.endX > self.x then
        self.cycleTimer:pause()
        self.cycleTimer:remove()
        self.currentState = StateOfMovement[1]
    end
    if (self.currentAnimation == self.chargeAnimation and self.cycleX >= self.x) or self.endX > self.x then
        self.xMoveBy = 0
        self.yMoveBy = 0
        self.currentAnimation = self.moveAnimation
    end
    if self.once == false and self.readyToFire == false and self.currentAnimation == self.moveAnimation and self.endX > self.x then
        self.once = true
        self.readyToFire = true
        self.xMoveBy = 0
        self.yMoveBy = 0
    end
    if self.attackAnimation:isValid() == false then
        self.currentAnimation = self.moveAnimation
    end
    
end

function Buzzin:startCycle()
    function cycle()
        if self.health < 1 then
            return
        end
        local duration,segment
        function startCharge()
            if self.health < 1 then
                return
            end
            self.cycleX = self.x - 120
            self.xMoveBy = -4
            self.yMoveBy = 0
            self.currentAnimation = self.chargeAnimation
        end
        self.xMoveBy = 0.4
        self.yMoveBy = -0.2
        self.currentAnimation = self.buzzAnimation
        local chargeTimer = pd.timer.new(2000, startCharge)
    end
    self.cycleTimer = pd.timer.keyRepeatTimerWithDelay(6000, 6000, cycle)
end
