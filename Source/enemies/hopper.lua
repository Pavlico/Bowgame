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
-- chargeAnimation.shouldLoop = false

class('BombBody').extends(gfx.sprite)
function BombBody:init(x, y)
    BombBody.super.init(self)
    self.x = x
    self.y = y
    self.currentAnimation = nil
    self.projectEndX = 10
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower})
    self:setCollideRect(-15, -22, 30, 44)
    self:add()

end

function BombBody:update()
    BombBody.super.update(self)
    if self.x < 10 then
        self:remove()
    end
    self:moveTo(HopperLocationX, HopperLocationY)
end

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
    self.bomb = BombBody(self.x, self.y)
    self.exploded = false
    self.scoreValue = 10
    self:add()
end
function Hopper:update()
    Hopper.super.update(self)
    if self.health <= 0 then
        self.bomb:remove()
    end
    if self.health > 0 and self.x > 20 then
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
        -- if self.x < 30 then
        --     self.health = 0
        -- end
    end
    if self.x <= 20 and self.exploded == false then
        self.health = 0
        self.damaged = false
        self.exploded = true
        self.currentAnimation = self.deathAnimation
        self.currentAnimation.frame = self.currentAnimation.startFrame
        if GAME_OBJECT ~= nil then
            GAME_OBJECT.spawnedEnemiesCount = GAME_OBJECT.spawnedEnemiesCount - 1
        end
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
