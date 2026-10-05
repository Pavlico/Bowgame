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
chargeAnimation.shouldLoop = false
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
    self.inJump = false
    self.charged = false
    self.speedModifier = 0
    self.currentXSpeed = 0
    self.currentYSpeed = 0
    self.arc = 100
    self.fallMultiplayer = 0
    self.upMultiplayer = 0
    self.flyTime = 800
    self.exploded = false
    self.scoreValue = 2
    self.hit = false
    self.dmg = 10
    self.stands = false
    self.timers = {}
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower, COLLISION_GROUPS.arrow, COLLISION_GROUPS.aeon_shield})
    self:add()
    self:setTag(ENEMY_BODY_DMG_TAG)
    self:startCharge()
    self.endingX = -20
    self.chargeX = 0
end

function Hopper:update()
    Hopper.super.update(self)
    if self:watchForTimeStop() then
        return
    end

    -- The previous math-based proximity check (comparing self.x/self.y against hardcoded
    -- offsets from tower.x/ladder.y) didn't reliably match their actual geometry, so Hoppers
    -- could walk straight through without ever exploding. Use the real collide-rect overlap
    -- test instead (still throttled to every other frame to keep the cost down).
    self.hopperLogicPhase = ((self.hopperLogicPhase or 0) + 1) % 2
    if self.hopperLogicPhase == 0 and not self.exploded and self.health > 0 then
        local overlaps = self:overlappingSprites()
        for i = 1, #overlaps do
            if overlaps[i].className == "AeonShieldSprite" then
                -- Aeon Shield blocks the hopper before it can reach the tower/ladder:
                -- it gets destroyed on contact and deals no damage.
                self.exploded = true
                self.hit = true
                self.health = 0
                self:triggerDeath()
                return
            end
        end
        for i = 1, #overlaps do
            local tag = overlaps[i]:getTag()
            if tag == TOWER_TAG or tag == LADDER_TAG then
                self.exploded = true
                self.hit = true
                self.health = 0

                if GAME_OBJECT and GAME_OBJECT.tower then
                    GAME_OBJECT.tower:dealDmg(self.dmg or 5)
                end
                if tag == LADDER_TAG and GAME_OBJECT and GAME_OBJECT.ladder then
                    GAME_OBJECT.ladder:applyHit(self.dmg or 5)
                end
                self:triggerDeath()
                return
            end
        end
    end

    if self.health > 0 and self.x > self.endingX then
        function toStandingPos()
            self:removeAnimator()
            self.currentAnimation = self.standAnimation
            self.currentXSpeed = -0.01
            self.currentYSpeed = 0
            self.fallMultiplayer = 0
            self:moveTo(self.x, self.groundLvlY)
        end
        
        self.fallMultiplayer = self.fallMultiplayer + self.fallMultiplayer * 0.20
        self.upMultiplayer = self.upMultiplayer + self.upMultiplayer * 0.15
        self.ySpeed = self.currentYSpeed + self.fallMultiplayer + self.upMultiplayer
        self:moveBy(self.currentXSpeed, self.ySpeed)
        if self.y > self.groundLvlY and self.stands == false then
            self.stands = true
            self.chargeX = self.x - 1;
            toStandingPos()
        end
        if self.y < 260 and self.health > 0 and self.currentAnimation == self.upAnimation then
            self.stands = false
            self.currentAnimation = self.downAnimation
            self.currentYSpeed = 5
            self.fallMultiplayer = 0.1
            self.upMultiplayer = 0
        end
        if self.health > 0 and self.y > 361 then
            self.currentAnimation = self.upAnimation
            self.currentXSpeed = -3
            self.currentYSpeed = -5
            self.upMultiplayer = 0.1
            self.fallMultiplayer = 0
        end
        if self.chargeX > self.x then
            self.chargeX = 0
            self:startCharge()
        end
    end
end
function Hopper:startCharge()
    if self.health > 0 then
        self.chargeAnimation.frame = 1
        self.currentAnimation = self.chargeAnimation
        self.currentYSpeed = 0.05
        self.currentXSpeed = 0
    end
end


function Hopper:manageShooting()
end
