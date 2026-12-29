import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate

class('Boss').extends(gfx.sprite)
function Boss:init(speed, startX, startY, health)
    Boss.super.init(self)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ENEMY_TAG)
    self:add()
    self:setZIndex(100)
    self.health = health
    self:moveTo(startX, startY)
    self.fire = false
    self.dead = false
    self.damaged = false
    self.scoreValue = 1
    self.canBeDamaged = true
    self.attackProjectileSpeed = 170
    self.frameStart = 1
    self.canUpdateDamage = true
    
end
function Boss:update()
    Boss.super.update(self)
    self:manageShooting()
    self:manageDamage()
end

function Boss:triggerDeath()
    self.currentAnimation = self.deathAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame
    if GAME_OBJECT ~= nil then
        GAME_OBJECT.spawnedEnemiesCount = GAME_OBJECT.spawnedEnemiesCount - 1
    end
end

function Boss:manageDamage()
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local other = overlappingSprites[i]
        tag = other:getTag()
        local isGoldKill = (tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG) and other.isGoldArrow
        local canHit = not other.hit
        if other.canDamageEnemy then canHit = other:canDamageEnemy(self) end
        if tag == HERO_SPECIAL_PROJECTILE_TAG or (tag == HERO_PROJECTILE_TAG and canHit and self.canBeDamaged == true and self.health > 0) then
            if tag == HERO_PROJECTILE_TAG then
                other:removeOnHit(self)
            end
            other.hit = true
            self.health = self.health - 1
            self.hit = true
            if self.health <= 0 and self.dead == false then
                self.dead = true
                self:triggerDeath()
                self.damaged = false
                GAME_OBJECT.score = GAME_OBJECT.score + self.scoreValue * GAME_OBJECT.streakValue
                if isGoldKill then
                    GAME_OBJECT.currentCoins = (GAME_OBJECT.currentCoins or 0) + (other.goldCoinValue or 0)
                end
            elseif self.health > 0 and self.dead == false then
                self.damaged = true
            end
            if other.className == ARROW_CLASS then
                GAME_OBJECT:updateCombo()
            end
            self.canBeDamaged = false
        end
    end
    if self.damaged == true and self.canBeDamaged == false then
        local function damageUpdate()
            self.canBeDamaged = true
        end
        pd.timer.new(400, damageUpdate)
    end
    -- Only invert the image (and schedule the revert timer) once per hit, instead of every
    -- single frame for as long as self.damaged stays true. Recomputing invertedImage() every
    -- frame is an expensive pixel operation and previously stacked up several redundant
    -- 150ms timers per hit.
    if self.damaged and self.canUpdateDamage then
        self.canUpdateDamage = false
        self:setImage(self.currentAnimation:image():invertedImage())
        local function reverseBackImage()
            self.damaged = false
            self.canUpdateDamage = true
        end
        pd.timer.new(150, reverseBackImage)
    end
    if self.damaged == false then
        self:setImage(self.currentAnimation:image())
        
    end
    self:clearItself()
    
end

function Boss:clearItself()
    if self.health <= 0 then
        if self.abilityTimer ~= nil then
            self.abilityTimer:remove()
            self.abilityTimer = nil
        end
        if self.removeTimer == nil then
            local function removeWithDelay(timer)
                if self.currentAnimation:isValid() == false then
                    timer:remove()
                    self:remove()
                end
            end
            self.removeTimer = pd.timer.keyRepeatTimerWithDelay(100, 100, removeWithDelay)
        end
    end
end

function Boss:manageShooting()
    if self.fire == true then
        self.fire = false
        self.attackAnimation.frame = self.attackAnimation.startFrame
        self.currentAnimation = self.attackAnimation
        BossProjectile(self.x, self.y, self.projectileAnimation, self.attackProjectileSpeed, self.dmg, self.frameStart)
    end
end

function Boss:collisionResponse(other)
    return "overlap"
end

--- PROJECTILE LOGIC
class('BossProjectile').extends(gfx.sprite)
function BossProjectile:init(x, y, animation, attackProjectileSpeed, dmg, frameStart)
    BossProjectile.super.init(self)
    self.currentAnimation = animation
    self.dmg = 5
    self.hit = false
    self:setTag(ENEMY_PROJECTILE_TAG)
    self.attackProjectileSpeed = math.max(150, (attackProjectileSpeed or 170) * 0.9)
    local flyAnimator = self:generateProjectilePattern(x  + 15, y - 10)
    self.currentAnimator = flyAnimator
    self:setAnimator(flyAnimator)
    self:setImage(self.currentAnimation:image())
    self:setCollideRect(0, 0, self:getSize())
    self:moveTo(x, y)
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder})
    function add()
        self:add()
    end
    pd.timer.new(80*frameStart, add)
end

function BossProjectile:generateProjectilePattern(x, y)
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local targetX = ladder and ladder.x or (x - 350)
    local targetY = ladder and ladder.y or y
    local segment = pd.geometry.lineSegment.new(x, y, targetX, targetY)

    local projectileSpeed = 180 -- pixels per second, tuned for a 400px-wide playfield
    local travelTime = math.max(700, (segment:length() / projectileSpeed) * 1000)
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function BossProjectile:update()
    BossProjectile.super.update(self)
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.currentAnimator:currentValue())
    if self.currentAnimator:ended() then
        self:remove()
        return
    end
    if self._collisionCheck == nil then self._collisionCheck = math.random(0, 1) end
    self._collisionCheck = (self._collisionCheck + 1) % 2
    if self._collisionCheck == 0 then
        local function removeWithDelay()
            self:remove()
        end
        local overlappingSprites =  self:overlappingSprites()
        for i = 1, #overlappingSprites do
            local currentClass = overlappingSprites[i].className
            if currentClass == TOWER_CLASS or currentClass == LADDER_CLASS then
                pd.timer.new(100, removeWithDelay)
            end
        end
    end
end

function Projectile:collisionResponse(other)
    return "overlap"
end