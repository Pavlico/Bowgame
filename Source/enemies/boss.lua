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
    self.attackProjectileSpeed = 7
    self.frameStart = 1
    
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
        tag = overlappingSprites[i]:getTag()
        if tag == HERO_SPECIAL_PROJECTILE_TAG or tag == HERO_PROJECTILE_TAG and overlappingSprites[i].hit == false and self.canBeDamaged == true and self.health > 0 then
            if tag == HERO_PROJECTILE_TAG then
                overlappingSprites[i]:removeOnHit()
            end
            overlappingSprites[i].hit = true
            self.health = self.health - 1
            self.hit = true
            if self.health <= 0 and self.dead == false then
                self.dead = true
                self:triggerDeath()
                self.damaged = false
                GAME_OBJECT.score = GAME_OBJECT.score + self.scoreValue * GAME_OBJECT.streakValue
            elseif self.health > 0 and self.dead == false then
                self.damaged = true
            end
            if overlappingSprites[i].className == ARROW_CLASS then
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
    local function reverseBackImage()
        self:setImage(self:getImage():invertedImage())
        self.damaged = false
    end
    if self.damaged then
        self:setImage(self.currentAnimation:image():invertedImage())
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
        end
        function removeWithDelay()
            if self.currentAnimation:isValid() == false then
                self:remove()
            end
        end
        pd.timer.new(100, removeWithDelay)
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
    self.attackProjectileSpeed = attackProjectileSpeed  + (x / 100)
    local flyAnimator = self:generateProjectilePattern(x  + 15, y - 10)
    self.currentAnimator = flyAnimator
    self:setAnimator(flyAnimator)
    self:setImage(self.currentAnimation:image())
    self:setCollideRect(0, 0, self:getSize())
    self:moveTo(x, y)
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower})
    function add()
        self:add()
    end
    pd.timer.new(80*frameStart, add)
end

function BossProjectile:generateProjectilePattern(x, y)
    local segment = pd.geometry.lineSegment.new(x, y, y - 400, y + math.random(10,40))
    local travelTime = 400 * self.attackProjectileSpeed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function BossProjectile:update()
    BossProjectile.super.update(self)
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.currentAnimator:currentValue())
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
    
    if self.currentAnimator:ended() then
        self:remove()
    end
end

function Projectile:collisionResponse(other)
    return "overlap"
end