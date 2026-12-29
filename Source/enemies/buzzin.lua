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

local BUZZIN_STATES = {
    approach = "approach",
    buzz = "buzz",
    charge = "charge",
    retreat = "retreat"
}

local function clamp(value, minValue, maxValue)
    if value < minValue then return minValue end
    if value > maxValue then return maxValue end
    return value
end

local function moveToward(currentX, currentY, targetX, targetY, maxStep)
    local dx = targetX - currentX
    local dy = targetY - currentY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= 0.0001 then
        return 0, 0, 0
    end
    local step = math.min(maxStep, distance)
    return (dx / distance) * step, (dy / distance) * step, distance
end

local moveImageTable, _ = gfx.imagetable.new("images/enemies/buzzin/move")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local chargeImageTable, _ = gfx.imagetable.new("images/enemies/buzzin/charge")
local chargeAnimation = gfx.animation.loop.new(100, chargeImageTable)
local buzzImageTable, _ = gfx.imagetable.new("images/enemies/buzzin/buzz")
local buzzAnimation = gfx.animation.loop.new(20, buzzImageTable)
local deathImageTable, _ = gfx.imagetable.new("images/enemies/buzzin/death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
deathAnimation.shouldLoop = false

class('Buzzin').extends(DefaultEnemy)

function Buzzin:init(speed, y, pattern, health, attackSpeed, attackReload)
    while y < 250 do
        y = y + 80
    end

    Buzzin.super.init(self, speed, y, health, attackSpeed, attackReload)

    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.buzzAnimation = buzzAnimation
    self.chargeAnimation = chargeAnimation
    self.projectileAnimation = nil
    self.attackAnimation = nil
    self.currentAnimation = self.moveAnimation

    self.endX = 250 + math.random(1, 50)
    self.dmg = 3
    self.scoreValue = 2

    self.buzzRange = 120
    self.chargeAngleLimit = 60
    self.approachSpeed = math.max(2.4, self.xSpeed * 1.3)
    self.buzzSpeed = 1.4
    self.chargeSpeed = 5
    self.retreatSpeed = 2.4

    self.attackSpotX = nil
    self.attackSpotY = nil
    self.buzzTargetY = nil
    self.chargeTargetX = nil
    self.chargeTargetY = nil
    self.retreatTargetX = nil
    self.retreatTargetY = nil
    self.touchingElevator = false

    self.state = BUZZIN_STATES.approach
    self.readyToFire = false
    self.startedFire = false
    self.stopped = true

    self:setCollideRect(0, 10, 25, 15)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
end

function Buzzin:manageShooting()
    -- Buzzin only deals contact damage with charge attacks.
end

function Buzzin:pickBuzzTargetY()
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local baseY = self.attackSpotY or self.y
    local ladderY = ladder and ladder.y or baseY
    self.buzzTargetY = clamp(ladderY, baseY - self.buzzRange, baseY + self.buzzRange)
end

function Buzzin:startBuzzPhase()
    self.state = BUZZIN_STATES.buzz
    self.currentAnimation = self.buzzAnimation
    self:pickBuzzTargetY()
end

function Buzzin:startChargePhase()
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local fallbackChargeX = (self.attackSpotX or self.x) - 120

    self.state = BUZZIN_STATES.charge
    self.currentAnimation = self.chargeAnimation
    self.chargeTargetX = ladder and ladder.x or fallbackChargeX

    -- Charge aims at the elevator's live Y, but only with a bounded vertical angle.
    local desiredY = ladder and ladder.y or self.y
    self.chargeTargetY = clamp(desiredY, self.y - self.chargeAngleLimit, self.y + self.chargeAngleLimit)

    self.retreatTargetX = self.attackSpotX or self.x
    self.retreatTargetY = self.attackSpotY or self.y
end

function Buzzin:startRetreatPhase()
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local ladderY = ladder and ladder.y or (self.attackSpotY or self.y)
    self.retreatTargetX = self.attackSpotX or self.x
    self.retreatTargetY = ladderY + math.random(-50, 50)
    self.state = BUZZIN_STATES.retreat
    self.currentAnimation = self.moveAnimation
end

function Buzzin:tryHitElevator()
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    if not ladder or self.health <= 0 then
        self.touchingElevator = false
        return
    end

    local nearX = math.abs(self.x - ladder.x) <= 13
    local nearY = math.abs(self.y - ladder.y) <= 26
    local isTouching = nearX and nearY

    if isTouching and not self.touchingElevator then
        ladder:applyHit(self.dmg)
    end
    self.touchingElevator = isTouching
end

function Buzzin:updateApproach()
    self.currentAnimation = self.moveAnimation
    self:moveBy(-self.approachSpeed, 0)

    if self.x <= self.endX then
        self.attackSpotX = self.x
        self.attackSpotY = self.y
        self:startBuzzPhase()
    end
end

function Buzzin:updateBuzz()
    local dx = (self.attackSpotX or self.x) - self.x
    local dy = (self.buzzTargetY or self.y) - self.y

    local stepX = clamp(dx, -self.buzzSpeed, self.buzzSpeed)
    local stepY = clamp(dy, -self.buzzSpeed, self.buzzSpeed)
    self:moveBy(stepX, stepY)

    if math.abs(dx) <= 1 and math.abs(dy) <= 1 then
        self:startChargePhase()
    end
end

function Buzzin:updateCharge()
    local dx = (self.chargeTargetX or self.x) - self.x
    local dy = (self.chargeTargetY or self.y) - self.y

    local xStep, yStep = moveToward(self.x, self.y,
        self.chargeTargetX or self.x,
        self.chargeTargetY or self.y,
        self.chargeSpeed)
    self:moveBy(xStep, yStep)

    self:tryHitElevator()

    if math.abs(dx) <= 2 and math.abs(dy) <= 2 then
        self:startRetreatPhase()
    end
end

function Buzzin:updateRetreat()
    local dx = (self.retreatTargetX or self.x) - self.x
    local dy = (self.retreatTargetY or self.y) - self.y

    local stepX, stepY = moveToward(self.x, self.y,
        self.retreatTargetX or self.x,
        self.retreatTargetY or self.y,
        self.retreatSpeed)
    self:moveBy(stepX, stepY)

    if math.abs(dx) <= 1 and math.abs(dy) <= 1 then
        self.attackSpotY = self.retreatTargetY or self.y
        self:startBuzzPhase()
    end
end

function Buzzin:update()
    Buzzin.super.update(self)

    if self:watchForTimeStop() then
        return
    end

    if self.health < 1 then
        return
    end

    if self.state == BUZZIN_STATES.approach then
        self:updateApproach()
    elseif self.state == BUZZIN_STATES.buzz then
        self:updateBuzz()
    elseif self.state == BUZZIN_STATES.charge then
        self:updateCharge()
    elseif self.state == BUZZIN_STATES.retreat then
        self:updateRetreat()
    end
end

function Buzzin:manageDamage()
    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        local isProjectile = tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG
        local isGoldKill = isProjectile and other.isGoldArrow
        local canHit = not other.hit
        if other.canDamageEnemy then canHit = other:canDamageEnemy(self) end

        if self.health > 0 and self.canBeDamaged and isProjectile and canHit then
            if other.removeOnHit then other:removeOnHit(self) end
            other.hit = true
            self.health = self.health - 1

            if self.health <= 0 then
                self:triggerDeath()
                self.damaged = false
                if GAME_OBJECT then
                    GAME_OBJECT.score = GAME_OBJECT.score + self.scoreValue + GAME_OBJECT.streakValue
                    if isGoldKill then
                        GAME_OBJECT.currentCoins = (GAME_OBJECT.currentCoins or 0) + (other.goldCoinValue or 0)
                    end
                end
            else
                self.damaged = true
            end

            if tag == HERO_PROJECTILE_TAG and GAME_OBJECT then
                GAME_OBJECT:updateCombo()
            end

            self.canBeDamaged = false
            break
        end
    end

    if self.damaged and self.canUpdateDamage then
        self.canUpdateDamage = false
        pd.timer.new(400, self.damageResetCallback)
        pd.timer.new(200, self.damageFlashCallback)
    end

    if self.health <= 0 then
        self:clearItself()
    end
end
