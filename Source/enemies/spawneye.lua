import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
local STATES = { move = "move", attack = "attack" }

local function copyFrames(imageTable, startFrame, endFrame)
    local results = {}
    for index = startFrame, endFrame do
        results[#results + 1] = imageTable[index]
    end
    return results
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

local function applyFadeOut(sprite)
    if not sprite or not sprite.currentAnimation or not sprite.currentAnimation.image then
        return false
    end
    sprite.fadedAlpha = sprite.fadedAlpha or 1
    if sprite.disappearing then
        sprite.fadedAlpha = math.max(0, sprite.fadedAlpha - 0.04)
        sprite:setImage(sprite.currentAnimation:image():fadedImage(sprite.fadedAlpha, 1))
        return sprite.fadedAlpha <= 0
    end
    return false
end

local spawneyeImageTable, _ = gfx.imagetable.new("images/enemies/spawneye/spawneye-table-64-64")

local spawneyeMoveTable = copyFrames(spawneyeImageTable, 1, 4)
local spawneyeIdleMoveTable = copyFrames(spawneyeImageTable, 5, 8)
local spawneyeAttackTable = copyFrames(spawneyeImageTable, 9, 13)
local spawneyeCocoonSpawnTable = copyFrames(spawneyeImageTable, 14, 16)
local spawneyeCocoonFallTable = copyFrames(spawneyeImageTable, 17, 18)
local spawneyeCocoonGroundTable = copyFrames(spawneyeImageTable, 19, 20)
local spawneyeImpactTable = copyFrames(spawneyeImageTable, 16, 17)
local spawneyeChaseTable = copyFrames(spawneyeImageTable, 19, 20)
local spawneyeBossDeathTable = copyFrames(spawneyeImageTable, 19, 20)
local spawneyeMinionDeathTable = copyFrames(spawneyeImageTable, 21, 22)
local spawneyeShieldAbsorbTable = #spawneyeImageTable >= 24 and copyFrames(spawneyeImageTable, 23, 24) or spawneyeImpactTable

local SPAWNEYE_IDLE_SPAWN_FRAME_MS = 200

local spawneyeIdleAnimation = gfx.animation.loop.new(SPAWNEYE_IDLE_SPAWN_FRAME_MS, spawneyeMoveTable)
local spawneyeReadyAnimation = gfx.animation.loop.new(200, spawneyeAttackReadyTable)
local spawneyeAttackAnimation = gfx.animation.loop.new(200, spawneyeAttackTable)
local spawneyeCocoonSpawnAnimation = gfx.animation.loop.new(SPAWNEYE_IDLE_SPAWN_FRAME_MS, spawneyeCocoonSpawnTable)
local spawneyeCocoonFallAnimation = gfx.animation.loop.new(180, spawneyeCocoonFallTable)
local spawneyeCocoonGroundAnimation = gfx.animation.loop.new(120, spawneyeCocoonGroundTable)
local spawneyeImpactAnimation = gfx.animation.loop.new(120, spawneyeImpactTable)
local spawneyeChaseAnimation = gfx.animation.loop.new(200, spawneyeChaseTable)
local spawneyeShieldAnimation = gfx.animation.loop.new(60, spawneyeShieldAbsorbTable)

spawneyeAttackAnimation.shouldLoop = false
spawneyeCocoonSpawnAnimation.shouldLoop = false
spawneyeCocoonFallAnimation.shouldLoop = true
spawneyeCocoonGroundAnimation.shouldLoop = false
spawneyeImpactAnimation.shouldLoop = false
spawneyeShieldAnimation.shouldLoop = false

SPAWNEYE_ATTACK_INTERVAL = 4000
SPAWNEYE_SPAWN_INTERVAL_MS = 12000
SPAWNEYE_COCOON_SPAWN_DELAY_MS = SPAWNEYE_IDLE_SPAWN_FRAME_MS * #spawneyeCocoonSpawnTable
SPAWNEYE_COCOON_TRANSFORM_DELAY_MS = 1000
SPAWNEYE_ATTACK_RATIO_SMALL = 0.7
SPAWNEYE_ATTACK_RATIO_BIG = 0.3
SPAWNEYE_SMALL_MOVEMENT = 0.2
SPAWNEYE_BIG_MOVEMENT = 0.3

class('SpawnEye').extends(DefaultEnemy)
function SpawnEye:init(speed, y, pattern, health, attackSpeed, attackReload)
    local battleY = 240 + math.random(-40, 40)
    y = battleY
    pattern = "line"
    SpawnEye.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.startY = y
    local endX = 300 + math.random(-10, 40)
    self.endX = endX
    self.stopX = endX
    self.movingPattern = pattern
    self.moveAnimation = spawneyeIdleAnimation
    self.deathAnimation = gfx.animation.loop.new(SPAWNEYE_IDLE_SPAWN_FRAME_MS, spawneyeMoveTable)
    self.deathAnimation.shouldLoop = true
    self.readyAnimation = spawneyeReadyAnimation
    self.attackAnimation = spawneyeAttackAnimation
    self.currentAnimation = self.moveAnimation
    self.scoreValue = 2
    self.dmg = 1
    self.entryXSpeed = 0.7 * SPAWNEYE_SMALL_MOVEMENT
    self.xSpeed = self.entryXSpeed
    self.wanderSpeed = self.xSpeed
    self:setCollidesWithGroups({})
    self:setTag(ENEMY_TAG)
    self:setZIndex(1002)
    self:moveTo(300, y)
    self:add()

    self.vulnerableSpot = SpawnEyeVulnerableSpot(self)
    self.leftShield = SpawnEyeShield(self, "left")
    self.rightShield = SpawnEyeShield(self, "right")
    self.attackDelay = SPAWNEYE_SPAWN_INTERVAL_MS
    self.nextSpawnAt = nil
    self.spawnedThisAttack = false
    self.disappearing = false
    self.fadedAlpha = 1
    self.spawnWanderMinX = self.stopX - 50
    self.spawnWanderMaxX = self.stopX
    self.spawnWanderDirection = -1
end

function SpawnEye:triggerDeath()
    if self.leftShield then self.leftShield:remove() end
    if self.rightShield then self.rightShield:remove() end
    if self.vulnerableSpot then self.vulnerableSpot:remove() end
    self.disappearing = true
    self.fadedAlpha = 1
    SpawnEye.super.triggerDeath(self)
end

function SpawnEye:manageDamage()
    if self.health <= 0 or not self.vulnerableSpot or self.canBeDamaged == false then
        return
    end

    local overlaps = self.vulnerableSpot:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        local isProjectile = tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG
        local canHit = not other.hit
        if other.canDamageEnemy then canHit = other:canDamageEnemy(self) end
        if self.health > 0 and self.canBeDamaged and (isProjectile and canHit) then
            if other.removeOnHit then other:removeOnHit(self) end
            other.hit = true
            self.health = self.health - 1
            if self.health <= 0 then
                self:triggerDeath()
                self.damaged = false
                if GAME_OBJECT then
                    GAME_OBJECT.score = GAME_OBJECT.score + self.scoreValue + GAME_OBJECT.streakValue
                end
            else
                self.damaged = true
            end
            if tag == HERO_PROJECTILE_TAG and GAME_OBJECT then GAME_OBJECT:updateCombo() end
            self.canBeDamaged = false
            break
        end
    end

    if self.damaged and self.canUpdateDamage then
        self.canUpdateDamage = false
        pd.timer.new(400, function() self.canBeDamaged, self.canUpdateDamage = true, true end)
        pd.timer.new(200, function() self.damaged = false end)
    end
end

function SpawnEye:manageShooting()
    if self.x <= self.stopX and not self.stopped then
        self:moveTo(self.stopX, self.y)
        self.stopped = true
        self.xSpeed = 0
        self.nextSpawnAt = pd.getCurrentTimeMilliseconds() + self.attackDelay
    end

    if self.stopped and self.health > 0 and not self.readyToFire and self.currentState == STATES.move and
        self.nextSpawnAt and pd.getCurrentTimeMilliseconds() >= self.nextSpawnAt then
        self.readyToFire = true
    end

    if self.readyToFire and self.health > 0 and self.currentState == STATES.move and not self.startedFire then
        self.currentState = STATES.attack
        self.startedFire = true
        self.spawnedThisAttack = false
        self.currentAnimation = self.readyAnimation or self.moveAnimation
        if self.readyAnimation and self.readyAnimation.frame ~= nil then
            self.readyAnimation.frame = self.readyAnimation.startFrame or 1
        end
    end

    if self.currentState == STATES.attack and self.health > 0 and self.currentAnimation ~= self.attackAnimation then
        self.currentAnimation = self.readyAnimation
    end

    if self.currentState == STATES.attack and self.currentAnimation == self.readyAnimation and self.readyAnimation and
        self.readyAnimation.frame ~= nil and self.readyAnimation.frame >= self.readyAnimation.endFrame and self.health > 0 then
        self.currentAnimation = self.attackAnimation
        if self.currentAnimation and self.currentAnimation.frame ~= nil then
            self.currentAnimation.frame = self.currentAnimation.startFrame or 1
        end
    end

    if self.currentState == STATES.attack and self.currentAnimation == self.attackAnimation and self.attackAnimation and
        self.attackAnimation.frame ~= nil and self.attackAnimation.frame >= self.attackAnimation.endFrame and self.health > 0 then
        if not self.spawnedThisAttack then
            self.spawnedThisAttack = true
            self:fireSpawn()
        end
        self.currentAnimation = self.moveAnimation or self.currentAnimation
        self.currentState = STATES.move
        self.readyToFire = false
        self.startedFire = false
        self.spawnedThisAttack = false
        self.nextSpawnAt = pd.getCurrentTimeMilliseconds() + self.attackDelay
    end
end

function SpawnEye:fireSpawn()
    if self.health <= 0 then return end
    local size = "small"
    local startX, startY = self:getCocoonSpawnPoint()
    SpawnEyeCocoon(startX, startY, size)
end

function SpawnEye:getCocoonSpawnPoint()
    return self.x, self.y + 13
end

function SpawnEye:update()
    if self.stopped and self.health > 0 then
        self.xSpeed = 0
    elseif self.x > self.stopX then
        self.xSpeed = self.entryXSpeed
    else
        self.xSpeed = 0
    end

    SpawnEye.super.update(self)

    if self.disappearing and applyFadeOut(self) then
        self:remove()
        return
    end

    if not self.stopped and self.x > self.stopX then
        self:moveBy(-self.entryXSpeed, 0)
    elseif self.stopped and self.health > 0 then
        local targetX = self.spawnWanderDirection < 0 and self.spawnWanderMinX or self.spawnWanderMaxX
        local nextX = self.x + self.spawnWanderDirection * self.wanderSpeed

        if self.spawnWanderDirection < 0 and nextX <= self.spawnWanderMinX then
            nextX = self.spawnWanderMinX
            self.spawnWanderDirection = 1
        elseif self.spawnWanderDirection > 0 and nextX >= self.spawnWanderMaxX then
            nextX = self.spawnWanderMaxX
            self.spawnWanderDirection = -1
        end

        self:moveTo(nextX, self.y)
    end

    if self.currentAnimation and self.currentAnimation.frame ~= nil and self.currentAnimation.frame >= self.currentAnimation.endFrame and
        self.currentAnimation == self.readyAnimation and self.health > 0 then
        self.currentAnimation = self.attackAnimation
        self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    end

    if self.currentState == STATES.attack and self.health > 0 and self.currentAnimation ~= self.attackAnimation then
        self.currentAnimation = self.readyAnimation
    end
end

class('SpawnEyeVulnerableSpot').extends(gfx.sprite)
function SpawnEyeVulnerableSpot:init(owner)
    SpawnEyeVulnerableSpot.super.init(self)
    self.owner = owner
    self:setImage(gfx.image.new(64, 64, gfx.kColorClear))
    self:setTag(ENEMY_TAG)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.projectiles})
    self:setCollideRect(20, 22, 26, 18)
    self:setVisible(false)
    self:setZIndex(1003)
    self:add()
end

function SpawnEyeVulnerableSpot:update()
    SpawnEyeVulnerableSpot.super.update(self)
    if not self.owner or self.owner.health <= 0 then
        self:remove()
        return
    end
    self:moveTo(self.owner.x, self.owner.y)
end

class('SpawnEyeShield').extends(gfx.sprite)
function SpawnEyeShield:init(owner, side)
    SpawnEyeShield.super.init(self)
    self.owner = owner
    self.side = side or "left"
    self:setImage(gfx.image.new(64, 64, gfx.kColorClear))
    self:setTag(ENEMY_BODY_DMG_TAG)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.projectiles})
    self:setVisible(false)
    self:setZIndex(1003)
    self:setCollideRect(self.side == "left" and 30 or 28, 14, 5, 24)
    self:add()
end

function SpawnEyeShield:update()
    SpawnEyeShield.super.update(self)
    if not self.owner or self.owner.health <= 0 then
        self:remove()
        return
    end

    local offsetX = self.side == "left" and -17 or 17
    self:moveTo(self.owner.x + offsetX, self.owner.y + 6)

    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        if (tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG) and other.hit == false then
            local spawnX, spawnY = self.owner:getCocoonSpawnPoint()
            SpawnEyeShieldAbsorb(other.x, other.y, spawnX, spawnY, "small")
            other.hit = true
            if other.remove then
                other:remove()
            elseif other.removeOnHit then
                other:removeOnHit()
            end
            return
        end
    end
end

class('SpawnEyeShieldAbsorb').extends(gfx.sprite)
function SpawnEyeShieldAbsorb:init(x, y, targetX, targetY, cocoonSize)
    SpawnEyeShieldAbsorb.super.init(self)
    self.targetX = targetX
    self.targetY = targetY
    self.cocoonSize = cocoonSize or "small"
    self.speed = 5.5

    local absorbImage = gfx.image.new(16, 16)
    gfx.pushContext(absorbImage)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillCircleAtPoint(8, 8, 6)
    gfx.popContext()

    self:setImage(absorbImage)
    self:moveTo(x, y)
    self:setZIndex(1004)
    self:add()
end

function SpawnEyeShieldAbsorb:update()
    SpawnEyeShieldAbsorb.super.update(self)
    if not self.targetX or not self.targetY then
        self:remove()
        return
    end
    local stepX, stepY, distance = moveToward(self.x, self.y, self.targetX, self.targetY, self.speed)
    self:moveBy(stepX, stepY)
    if distance <= self.speed then
        SpawnEyeCocoon(self.targetX, self.targetY, self.cocoonSize)
        self:remove()
        return
    end
end

class('SpawnEyeCocoon').extends(gfx.sprite)
function SpawnEyeCocoon:init(x, y, size)
    SpawnEyeCocoon.super.init(self)
    self.size = size or "small"
    self.state = "spawn"
    self.health = 1
    self.disappearing = false
    self.fadedAlpha = 1
    self.impactAnimation = spawneyeImpactAnimation
    self.spawnAnimation = spawneyeCocoonSpawnAnimation
    self.fallAnimation = spawneyeCocoonFallAnimation
    self.groundAnimation = spawneyeCocoonGroundAnimation
    self.currentAnimation = self.spawnAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    self:setImage(self.currentAnimation:image())
    self:setZIndex(1002)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setTag(ENEMY_TAG)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.projectiles})
    self:setCollideRect(20, 28, 14, 20)
    self:moveTo(x, y)
    self:add()

    if GAME_OBJECT then
        GAME_OBJECT.spawnedEnemiesCount = GAME_OBJECT.spawnedEnemiesCount + 1
    end
    self.dropAnimator = gfx.animator.new((GROUND_LEVEL_Y - y) * 20, pd.geometry.lineSegment.new(x, y, x, GROUND_LEVEL_Y), pd.easingFunctions.easeInQuart)

    self.spawnDelay = pd.timer.new(SPAWNEYE_COCOON_SPAWN_DELAY_MS, function()
        if self.state ~= "spawn" then
            return
        end

        self.state = "drop"
        self.currentAnimation = self.fallAnimation
        self.currentAnimation.frame = self.currentAnimation.startFrame or 1
        self:setImage(self.currentAnimation:image())
    end)
end

function SpawnEyeCocoon:triggerDestroy()
    if self.disappearing then
        return
    end
    self.disappearing = true
    self.fadedAlpha = 1
    self.state = "destroyed"
    self:clearCollideRect()
    if GAME_OBJECT then
        GAME_OBJECT.spawnedEnemiesCount = math.max(0, GAME_OBJECT.spawnedEnemiesCount - 1)
    end
    if self.spawnDelay then
        self.spawnDelay:remove()
        self.spawnDelay = nil
    end
    if self.dropAnimator then
        self.dropAnimator = nil
    end
end

function SpawnEyeCocoon:update()
    SpawnEyeCocoon.super.update(self)

    if self.disappearing then
        if applyFadeOut(self) then
            self:remove()
            return
        end
    end

    if self.state ~= "destroyed" and self.dropAnimator then
        self:moveTo(self.dropAnimator:currentValue())
    end

    if self.state == "drop" and self.dropAnimator then
        if self.dropAnimator:ended() then
            self.state = "impact"
            self.currentAnimation = self.groundAnimation
            self.currentAnimation.frame = self.currentAnimation.startFrame or 1
            self:setImage(self.currentAnimation:image())
            self:spawnMinion()
            if GAME_OBJECT then
                GAME_OBJECT.spawnedEnemiesCount = math.max(0, GAME_OBJECT.spawnedEnemiesCount - 1)
            end
            self:remove()
        end
    end

    if self.state ~= "destroyed" and self.currentAnimation then
        self:setImage(self.currentAnimation:image())
    end

    if self.health <= 0 and not self.disappearing then
        self:triggerDestroy()
    end

    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        if other and (other:getTag() == HERO_PROJECTILE_TAG or other:getTag() == HERO_SPECIAL_PROJECTILE_TAG) and not other.hit then
            if other.removeOnHit then other:removeOnHit() end
            other.hit = true
            self.health = 0
            self:triggerDestroy()
            return
        end
    end
end

function SpawnEyeCocoon:spawnMinion()
    local size = self.size or "small"
    local moveSpeed = size == "big" and SPAWNEYE_BIG_MOVEMENT or SPAWNEYE_SMALL_MOVEMENT
    SpawnEyeMinion(self.x, self.y + 8, size, moveSpeed)
end

class('SpawnEyeMinion').extends(DefaultEnemy)
function SpawnEyeMinion:init(x, y, size, speed)
    local moveSpeed = tonumber(speed) and speed or (size == "big" and SPAWNEYE_BIG_MOVEMENT or SPAWNEYE_SMALL_MOVEMENT)
    SpawnEyeMinion.super.init(self, moveSpeed, y, 1, 1, 1)
    if GAME_OBJECT then
        GAME_OBJECT.spawnedEnemiesCount = GAME_OBJECT.spawnedEnemiesCount + 1
    end
    self.size = size or "small"
    self.endX = 80
    self.stopX = 80
    self.scoreValue = 1
    self.dmg = 1
    self.movingPattern = "line"
    self.moveAnimation = spawneyeChaseAnimation
    self.deathAnimation = gfx.animation.loop.new(120, spawneyeMinionDeathTable)
    self.deathAnimation.shouldLoop = false
    self.currentAnimation = self.moveAnimation

    -- Keep the minion speed constant and linear instead of deriving it from a
    -- shrinking / recalculated value that can slow down over time.
    local linearSpeed = (size == "big" and SPAWNEYE_BIG_MOVEMENT or SPAWNEYE_SMALL_MOVEMENT) * 1.2
    self.xSpeed = linearSpeed
    self.xSpeedStorage = self.xSpeed
    self:setCollideRect(18, 30, 22, 10)
    self:setTag(ENEMY_BODY_DMG_TAG)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.tower})
    self:setZIndex(1002)
    self:moveTo(x, y)
    self:add()
end

function SpawnEyeMinion:hitBaseIfTouching()
    if self.health <= 0 or not GAME_OBJECT then
        return false
    end

    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other and other:getTag() or nil
        if tag == TOWER_TAG then
            self.health = 0
            self.hit = true
            if GAME_OBJECT.tower then
                GAME_OBJECT.tower:dealDmg(self.dmg or 1)
            end
            self:triggerDeath()
            return true
        end
    end

    return false
end

-- SpawnEye minions are melee runners; they should never stop to enter inherited
-- attack state logic from DefaultEnemy.
function SpawnEyeMinion:manageShooting()
end

function SpawnEyeMinion:update()
    SpawnEyeMinion.super.update(self)
    self:moveBy(-0.5, 0)
    if self:hitBaseIfTouching() then
        return
    end

    if self.currentAnimation then
        self:setImage(self.currentAnimation:image())
    end
end
