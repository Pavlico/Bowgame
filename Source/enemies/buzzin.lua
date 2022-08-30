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
arrowClass = "Arrow"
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
    Buzzin.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.buzzDistanceY = 20
    self.buzzDistanceX = 20
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.buzzAnimation = buzzAnimation
    self.chargeAnimation = chargeAnimation
    self.currentAnimation = self.moveAnimation
    self.buzzBlinker = nil
    self.chargeBlinker = nil
    self.charge = 150
    self.buzzinRange = 30
    local currentAnimator = self:generateBuzzinMovingPattern()
    self.currentAnimator = currentAnimator
    self.animationTimers= {
        self.currentAnimator.durations[1], -- charge
        self.currentAnimator.durations[2], -- fly
        self.currentAnimator.durations[3] -- buzz
    }
    self.animationCycle = self.currentAnimator.durationTotals[2]
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self:setCollideRect(0, 5, 25, 25)
    self:setAnimator(self:generateBuzzinMovingPattern(), false, true)
    self:manageAnimations()
    self:add()
end
function Buzzin:update()
    Buzzin.super.update(self)
    local ended = self.currentAnimator:ended()
    if ended == false and self.health > 0 and self.currentState == StateOfMovement[1] then
        if self.buzzBlinker.on == true then
            self.currentAnimation = self.buzzAnimation
        end
        if self.chargeBlinker.on == false and self.buzzBlinker.on == false then
            self.currentAnimation = self.moveAnimation
        end
        if self.chargeBlinker.on == true then
            self.currentAnimation = self.chargeAnimation
        end
    end
    if ended == true and self.health > 0 and self.currentState == StateOfMovement[1] then
        self.currentAnimation = self.moveAnimation
    end
    self:setImage(self.currentAnimation:image())
    if self.currentAnimation:isValid() == false and self.health <= 0 then
        if self.shootTimer ~= nil then
            self.shootTimer:remove()
        end
        self:remove()
    end
end

function Buzzin:manageAnimations()
    self.buzzBlinker = gfx.animation.blinker.new()
    self.buzzBlinker.cycles = 10
    self.buzzBlinker.onDuration = self.currentAnimator.durations[3]
    self.buzzBlinker.offDuration = self.currentAnimator.durations[1] + self.currentAnimator.durations[2]
    self.buzzBlinker.on = false
    self.buzzBlinker:start()
    self.chargeBlinker = gfx.animation.blinker.new()
    self.chargeBlinker.cycles = 10
    self.chargeBlinker.onDuration = self.currentAnimator.durations[1]
    self.chargeBlinker.offDuration = self.currentAnimator.durations[2] + self.currentAnimator.durations[3]
    self.chargeBlinker:start()
end

function Buzzin:generateBuzzinMovingPattern()
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = (self.startX - self.endX) / self.charge
    for i = 0, cycles, 1 do
        local newX = self.startX - i * self.charge
        table.insert(durations, 250*self.speed)
        table.insert(easingFunctions, pd.easingFunctions.linear)
        table.insert(segments, pd.geometry.lineSegment.new(newX + self.charge, self.startY, newX, self.startY))
        local flyDuration, flyEasing, flySegment = self:fly(newX)
        table.insert(durations, flyDuration)
        table.insert(easingFunctions, flyEasing)
        table.insert(segments, flySegment)
        local buzzDuration, buzzEasing, buzzSegment = self:buzz(newX)
        table.insert(durations, buzzDuration)
        table.insert(easingFunctions, buzzEasing)
        table.insert(segments, buzzSegment)
    end
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end

function Buzzin:buzz(newX)
    local oldY = self.startY
    self.startY = self.startY - self.buzzDistanceY
    return 600*self.speed, pd.easingFunctions.linear, pd.geometry.lineSegment.new(newX, oldY, newX + self.buzzDistanceX, self.startY)
end

function Buzzin:fly(newX)
    return 1400*self.speed, pd.easingFunctions.linear, pd.geometry.lineSegment.new(newX, self.startY, newX + 1, self.startY)
end