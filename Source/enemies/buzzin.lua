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
    self.buzzDistanceY = 20
    self.buzzDistanceX = 20
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.buzzAnimation = buzzAnimation
    self.chargeAnimation = chargeAnimation
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self.currentAnimation = self.moveAnimation
    self.charge = 150
    self.buzzinRange = 40
    self.dmg = 1
    self.xSpeed = 10/speed
    self.timers = {}
    self:setCollideRect(0, 10, 25, 15)
    -- self:startCycle()
    self.scoreValue = 2
    self:add()
end
function Buzzin:update()
    Buzzin.super.update(self)
    if self:watchForTimeStop() then
        return
    end
    -- local ended = self.currentAnimator:ended()
    if self.once == false and self.readyToFire == false and self.health > 0 and self.endX > self.x then
        self.once = true
        self.readyToFire = true
        self.currentAnimation = self.moveAnimation
    end
    if self.endX > self.x then
        self.currentState = StateOfMovement[1]
    end
end

function Buzzin:startCycle()
    function startCharge()
        local duration,segment = self:buzz()
        pd.gfx.animator.new(duration, segment)
        self.currentAnimation = self.chargeAnimation
    end
    function startBuzz()
        local duration,segment = self:buzz()
        self:setAnimator(pd.gfx.animator.new(duration, segment))
        self.currentAnimation = self.buzzAnimation
    end
    function startFly()
        self.currentAnimation = self.moveAnimation
    end
    local chargeTimer = pd.timer.new(600*self.xSpeed, startBuzz)
    local chargeTimer = pd.timer.new(1400*self.xSpeed, startBuzz)
end

function Buzzin:buzz()
    return 600*self.xSpeed, pd.geometry.lineSegment.new(self.x, self.buzzDistanceY + self.y, self.x + self.buzzDistanceX, self.startY)
end
function Buzzin:charge()
    return 1000*self.xSpeed, pd.geometry.lineSegment.new(newX, self.startY, newX + 1, self.startY)
end