import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/easing'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
ARROW_CLASS = "Arrow"
local StateOfMovement = {"move", "attack"}
local standImageTable, result = gfx.imagetable.new("images/enemies/hopper/stand")
local standAnimation = gfx.animation.loop.new(200, standImageTable)
local upImageTable, result = gfx.imagetable.new("images/enemies/hopper/up")
local upAnimation = gfx.animation.loop.new(100, upImageTable)
local downImageTable, result = gfx.imagetable.new("images/enemies/hopper/down")
local downAnimation = gfx.animation.loop.new(100, downImageTable)
local chargeImageTable, result = gfx.imagetable.new("images/enemies/hopper/charge")
local chargeAnimation = gfx.animation.loop.new(100, chargeImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/hopper/death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
deathAnimation.shouldLoop = false
HopperLocationX = 100
HopperLocationY = 100

class('Hopper').extends(DefaultEnemy)
function Hopper:init(speed, y, pattern, health, attackSpeed, attackReload)
    self.groundLvlY = 360
    Hopper.super.init(self, speed, self.groundLvlY, health, attackSpeed, attackReload)
    self.deathAnimation = deathAnimation
    self.standAnimation = standAnimation
    self.currentAnimation = self.standAnimation
    self:setCollideRect(2, 2, 30, 44)
    self.upAnimation = upAnimation
    self.downAnimation = downAnimation
    self.chargeAnimation = chargeAnimation
    self.jumpRange = 60
    self.moveCycleBlinker = nil
    self.chargeBlinker = nil
    self.flyBlinker = nil
    self.inJump = false
    self.charged = false
    self.speedModifier = 0
    self.currentXSpeed = 0
    self.currentYSpeed = 0
    self.arc = 100
    self.fallMultiplayer = 0
    self.upMultiplayer = 0
    self.cycle = 4000 + 10000 * self.speedModifier
    self.flyTime = 700
    self.exploded = false
    self.scoreValue = 2
    self.hit = false
    self.dmg = 5
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower, COLLISION_GROUPS.arrow})
    self:add()
    self:setTag(ENEMY_BODY_DMG_TAG)
    self.endingX = -20
end

function Hopper:update()
    Hopper.super.update(self)
    if self:watchForTimeStop() then
        if self.stop == false then
            self.stop = true
            self.moveCycleBlinker:stop()
            self.chargeBlinker:stop()
            self.moveCycleBlinker = nil
        end
        
        return
    end
    if self.health > 0 and self.x > self.endingX then
        if self.moveCycleBlinker == nil then
            self.moveCycleBlinker = gfx.animation.blinker.new()
            self.moveCycleBlinker.loop = false
            self.moveCycleBlinker.on = true
            self.moveCycleBlinker.onDuration = self.cycle
            self.moveCycleBlinker:start()
        end
        if self.moveCycleBlinker.on == false and self.health > 0 and self.currentState == StateOfMovement[1] then
            self.moveCycleBlinker = gfx.animation.blinker.new()
            self.moveCycleBlinker.on = true
            self.moveCycleBlinker.loop = false
            self.moveCycleBlinker.onDuration = self.cycle
            self.moveCycleBlinker:start()
            self:startCharge()
        end
        function toStandingPos()
            self:removeAnimator()
            self.currentAnimation = self.standAnimation
            self.currentXSpeed = 0
            self.currentYSpeed = 0
            self.fallMultiplayer = 0
            self:moveTo(self.x, self.groundLvlY)
        end
        
        self.fallMultiplayer = self.fallMultiplayer + self.fallMultiplayer * 0.20
        self.upMultiplayer = self.upMultiplayer + self.upMultiplayer * 0.15
        self.ySpeed = self.currentYSpeed + self.fallMultiplayer + self.upMultiplayer
        self:moveBy(self.currentXSpeed, self.ySpeed)
        if self.y > self.groundLvlY then
            toStandingPos()
        end
        HopperLocationX = self.x
        HopperLocationY = self.y
    end
end

function Hopper:watchForMoveStop()
    if GAME_OBJECT.enemiesStop == true then
        if self.moveCycleBlinker ~= nil then
            self.moveCycleBlinker:remove()
            self.moveCycleBlinker = nil
            self.stopped = true
        end
        
    end
end

function Hopper:watchForResumingMove()
    if GAME_OBJECT.enemiesStop == false then
        self.stopped = false
    end
end

function Hopper:startCharge()
    self.chargeBlinker = gfx.animation.blinker.new()
    self.chargeBlinker.loop = false
    self.chargeBlinker.on = true
    local chargeTime = 100 * self.chargeAnimation.endFrame
    self.chargeBlinker.onDuration = 100 * self.chargeAnimation.endFrame
    self.chargeAnimation.paused = false
    self.currentAnimation = self:initChargeAnimation()
    function startJump()
        if self.stopped == true then
            self.currentAnimation = self.standAnimation
            return
        end
        self:startJump()
    end
    pd.timer.new(chargeTime, startJump)
    self.chargeBlinker:start()
end

function Hopper:startJump()
    if self.health > 0 then
        self.currentAnimation = self.upAnimation
        self.currentXSpeed = -3
        self.currentYSpeed = -5
        self.upMultiplayer = 0.1
        self.fallMultiplayer = 0
        function startFall()
            if self.health > 0 then
                self.currentAnimation = self.downAnimation
                self.currentYSpeed = 5
                self.fallMultiplayer = 0.1
                self.upMultiplayer = 0
            end
        end
        pd.timer.new(self.flyTime, startFall)
    end
    
end

function Hopper:manageShooting()
end

function Hopper:initChargeAnimation()
    local chargeA = gfx.animation.loop.new(100 + self.speedModifier, chargeImageTable)
    chargeA.shouldLoop = false
    return chargeA
end
