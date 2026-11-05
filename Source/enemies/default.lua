import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'

local gfx = playdate.graphics
local pd = playdate
local MOVING_PATTERNS = { "line", "arc", "chaotic" }
local STATES = { move = "move", attack = "attack" }
local displayWidth = playdate.display.getSize()

-- Shared base for ordinary enemies. Concrete enemies only supply their visuals
-- and special behavior; movement, damage, rewards, and cleanup stay consistent.
class('DefaultEnemy').extends(gfx.sprite)
function DefaultEnemy:init(speed, startY, health, attackSpeed, attackReload)
    DefaultEnemy.super.init(self)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ENEMY_TAG)
    self:add()

    -- Level spawn caps (ENEMY_MAX_ALIVE / ENEMY_FIRES_PROJECTILES in game.lua) track how
    -- many of each enemy type are alive at once. self.className is already set by the time
    -- init() runs, so this works for every DefaultEnemy subclass without extra bookkeeping.
    if GAME_OBJECT then
        GAME_OBJECT.enemyAliveCounts = GAME_OBJECT.enemyAliveCounts or {}
        GAME_OBJECT.enemyAliveCounts[self.className] = (GAME_OBJECT.enemyAliveCounts[self.className] or 0) + 1
        if ENEMY_FIRES_PROJECTILES and ENEMY_FIRES_PROJECTILES[self.className] then
            GAME_OBJECT.projectileEnemiesAlive = (GAME_OBJECT.projectileEnemiesAlive or 0) + 1
            self.countsAsProjectileEnemy = true
        end
    end

    self.dmg = 1
    self.xSpeed = (speed or 0) > 0 and speed / 10 or 0
    self.ySpeed = self.xSpeed / 2
    self.xSpeedStorage, self.ySpeedStorage = self.xSpeed, self.ySpeed
    self.attackProjectileSpeed = 180 + math.max(0, (attackSpeed or 1) * 18)
    self.attackReload = 10 / math.max(attackReload or 1, 0.01)
    -- Spawn slightly off the right edge so enemies don't appear instantly on-screen.
    self.startY, self.startX = startY, startX or displayWidth + math.random(30, 80)
    self.endX = 150 + math.random(1, 150)
    self.endForArc = 150 + math.random(1, 150)
    self.health = health or 1
    self.canBeDamaged, self.canUpdateDamage = true, true
    self.movingPatterns = MOVING_PATTERNS
    self.currentState = STATES.move
    self.attackTimer, self.shootTimer, self.flyTimer = nil, nil, nil
    self.moveDuration, self.arc = 3000, 50
    self.frameStart = 1
    self.logicStride = 2
    self.logicPhase = math.random(0, self.logicStride - 1)
    self.damaged, self.dead, self.hit = false, false, false
    self.readyToFire, self.startedFire, self.stopped = false, false, false
    self.resumeFire = false
    self.scoreValue, self.endingX, self.countForEnd = 1, 50, true
    self:setZIndex(1002)
    self:moveTo(self.startX, self.startY)

    -- Keep callbacks per enemy, rather than allocating new closures every frame.
    self.fireCallback = function() self:fireProjectile() end
    self.damageResetCallback = function()
        self.canBeDamaged, self.canUpdateDamage = true, true
    end
    self.damageFlashCallback = function() self.damaged = false end
end

function DefaultEnemy:watchForTimeStop()
    if GAME_OBJECT.enemiesStop then
        if self.readyToFire then self.resumeFire = true end
        self.readyToFire = false
        self.startedFire = false
        if self.shootTimer then
            self.shootTimer:remove()
            self.shootTimer = nil
        end
        return true
    end
    if self.resumeFire then
        self.resumeFire, self.readyToFire = false, true
        self.startedFire = false
    end
    return false
end

function DefaultEnemy:update()
    DefaultEnemy.super.update(self)
    self.logicPhase = (self.logicPhase + 1) % self.logicStride
    local shouldRunHeavyLogic = self.logicPhase == 0

    if self:watchForEndGame() then return end

    if shouldRunHeavyLogic and not self.endgameNoCollisions then
        self:manageDamage()
    end
    if self:watchForTimeStop() then return end

    if self.currentAnimation then
        -- Avoid an image inversion and a timer allocation on every damaged frame.
        if self.damaged and not self.damageImage then
            self.damageImage = self.currentAnimation:image():invertedImage()
        elseif not self.damaged then
            self.damageImage = nil
        end
        self:setImage(self.damageImage or self.currentAnimation:image())
    end
    self:setVisible(true)

    if self.currentState == STATES.move then
        if self.movingPattern == MOVING_PATTERNS[1] then
            self:moveBy(-self.xSpeed, 0)
        elseif self.flyTimer and self.movingPattern == MOVING_PATTERNS[2] then
            self:moveBy(-self.xSpeed, self.ySpeed)
        end
    end
    if shouldRunHeavyLogic and not self.endgameNoCollisions then
        self:manageShooting()
    end
end

function DefaultEnemy:watchForEndGame()
    if GAME_OBJECT.gameEnded then
        if self.health <= 0 then
            self:releaseAliveSlot()
            self:remove()
            return true
        end
        if not self.endgameNoCollisions then
            self.endgameNoCollisions = true
            self:setCollidesWithGroups({})
            self:clearCollideRect()
            if self.shootTimer then
                self.shootTimer:remove()
                self.shootTimer = nil
            end
        end
        self.readyToFire = false
        self.startedFire = false
        self.resumeFire = false
        self.ySpeed, self.xSpeed = self.ySpeedStorage, self.xSpeedStorage
        self.currentState, self.endingX = STATES.move, -50
    end
    return false
end

function DefaultEnemy:triggerDeath()
    if self.dead then return end
    self.dead = true
    self.readyToFire = false
    self:clearCollideRect()
    self.currentAnimation = self.deathAnimation
    if self.currentAnimation then self.currentAnimation.frame = self.currentAnimation.startFrame end
    if GAME_OBJECT and self.countForEnd then
        GAME_OBJECT.spawnedEnemiesCount = math.max(0, GAME_OBJECT.spawnedEnemiesCount - 1)
        self.countForEnd = false
    end
    if self.shootTimer then self.shootTimer:remove(); self.shootTimer = nil end
    self:releaseAliveSlot()
end

-- Releases this enemy's slot in the per-type alive-count / projectile-count caps used by
-- Game's level spawn gating. Guarded so it only ever runs once per enemy, regardless of
-- whether it dies (triggerDeath) or simply leaves the wave uncounted (leaveWave).
function DefaultEnemy:releaseAliveSlot()
    if self.aliveSlotReleased then return end
    self.aliveSlotReleased = true
    if GAME_OBJECT and GAME_OBJECT.enemyAliveCounts and GAME_OBJECT.enemyAliveCounts[self.className] then
        GAME_OBJECT.enemyAliveCounts[self.className] = math.max(0, GAME_OBJECT.enemyAliveCounts[self.className] - 1)
    end
    if self.countsAsProjectileEnemy and GAME_OBJECT then
        GAME_OBJECT.projectileEnemiesAlive = math.max(0, (GAME_OBJECT.projectileEnemiesAlive or 1) - 1)
    end
end

function DefaultEnemy:manageDamage()
    -- Collision groups already narrow this list to relevant objects. Parentheses
    -- are important: every projectile must be unspent and the enemy alive.
    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        local isProjectile = tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG
        local isImpact = tag == LADDER_TAG
        local isGoldKill = isProjectile and other.isGoldArrow
        if self.health > 0 and self.canBeDamaged and (isImpact or (isProjectile and not other.hit)) then
            if isProjectile and other.removeOnHit then other:removeOnHit() end
            other.hit = true
            self.health = (isImpact or isGoldKill) and 0 or (self.health - 1)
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
            if tag == HERO_PROJECTILE_TAG and GAME_OBJECT then GAME_OBJECT:updateCombo() end
            self.canBeDamaged = false
            break -- one hit per update even if several sprites overlap
        end
    end

    if self.damaged and self.canUpdateDamage then
        self.canUpdateDamage = false
        pd.timer.new(400, self.damageResetCallback)
        pd.timer.new(200, self.damageFlashCallback)
    end
    if self.health <= 0 then self:clearItself() end
end

function DefaultEnemy:clearItself()
    if self.health > 0 or self.removeTimer then return end
    local function removeWhenAnimationEnds(timer)
        if not self.currentAnimation or not self.currentAnimation:isValid() then
            timer:remove()
            self.removeTimer = nil
            self:remove()
        end
    end
    self.removeTimer = pd.timer.keyRepeatTimerWithDelay(100, 100, removeWhenAnimationEnds)
end

function DefaultEnemy:fireProjectile()
    if self.health > 0 and self.projectileAnimation then
        Projectile(self.x, self.y, self.projectileAnimation, self.attackProjectileSpeed,
            self.attackReload, self.dmg, self.frameStart)
        if self.attackAnimation and self.attackAnimation.frame ~= nil then
            self.attackAnimation.frame = self.attackAnimation.startFrame or 1
        end
        self.currentAnimation = self.attackAnimation or self.currentAnimation
    end
end

function DefaultEnemy:manageShooting()
    if self.x <= self.endX and not self.stopped then
        self.stopped = true
        self.readyToFire = true
    end

    if self.readyToFire and self.health > 0 and self.currentState == STATES.move and not self.startedFire then
        self.currentState = STATES.attack
        self.startedFire = true
        self.currentAnimation = self.attackAnimation or self.currentAnimation
        if self.attackAnimation and self.attackAnimation.frame ~= nil then
            self.attackAnimation.frame = self.attackAnimation.startFrame or 1
        end
    end

    if self.health > 0 and self.currentState == STATES.attack and self.shootTimer == nil then
        local fireDelay = 2000 * self.attackReload * 1.5
        self.shootTimer = pd.timer.keyRepeatTimerWithDelay(fireDelay, fireDelay, self.fireCallback)
    end

    if self.currentState == STATES.attack and self.currentAnimation == self.attackAnimation and self.attackAnimation and
        self.attackAnimation.frame ~= nil and self.attackAnimation.frame >= self.attackAnimation.endFrame and self.health > 0 then
        self.currentAnimation = self.moveAnimation or self.currentAnimation
    end
end

function DefaultEnemy:startTimerForMovement()
    local function reverseVertical() self.ySpeed = -self.ySpeed end
    self.flyTimer = pd.timer.keyRepeatTimerWithDelay(self.moveDuration, self.moveDuration, reverseVertical)
end

-- Movement pattern factories are intentionally kept on the base class so new
-- enemy files can reuse them without copying trajectory setup code.
function DefaultEnemy:generateStraitMovingPattern()
    return gfx.animator.new(9000 * self.xSpeed,
        pd.geometry.lineSegment.new(self.startX, self.startY, self.endX, self.startY),
        pd.easingFunctions.linear)
end

function DefaultEnemy:generateArcMovingPattern()
    local durations, easings, segments = {}, {}, {}
    local cycles = math.max(1, math.floor((self.startX - self.endForArc) / (2 * self.arc)))
    for i = 0, cycles do
        durations[#durations + 1] = 600 * math.max(self.xSpeed, 0.1)
        easings[#easings + 1] = pd.easingFunctions.linear
        segments[#segments + 1] = pd.geometry.arc.new(self.startX - i * 2 * self.arc,
            self.startY, self.arc, 90, 270, i % 2 == 0)
    end
    return gfx.animator.new(durations, segments, easings)
end

function DefaultEnemy:generateChaoticArcPattern()
    local curves = { pd.easingFunctions.inOutBack, pd.easingFunctions.inOutCubic,
        pd.easingFunctions.inOutQuad, pd.easingFunctions.inExpo }
    local durations, easings, segments = {}, {}, {}
    local cycles = math.max(1, math.floor((self.startX - self.endForArc) / (2 * self.arc)))
    for i = 0, cycles do
        durations[#durations + 1] = 1000 * math.max(self.xSpeed, 0.1)
        easings[#easings + 1] = curves[math.random(#curves)]
        segments[#segments + 1] = pd.geometry.arc.new(self.startX - i * 2 * self.arc,
            self.startY, self.arc, 90, 270, i % 2 == 0)
    end
    return gfx.animator.new(durations, segments, easings)
end

function DefaultEnemy:generateChaoticPattern()
    local points, currentX = { pd.geometry.point.new(self.startX, self.startY) }, self.startX
    local cycles = math.max(1, math.floor((self.startX - self.endX) / 20))
    for _ = 1, cycles do
        currentX = currentX - 20
        points[#points + 1] = pd.geometry.point.new(currentX, math.random(1, 10) * 15 + 20)
    end
    return gfx.animator.new(9000 * math.max(self.xSpeed, 0.1),
        pd.geometry.polygon.new(points), pd.easingFunctions.linear)
end

-- Kept as the single dispatch point used by simple enemy definitions.
function DefaultEnemy:generateMovingPattern(pattern)
    if pattern == MOVING_PATTERNS[2] then return self:generateArcMovingPattern() end
    if pattern == MOVING_PATTERNS[3] then return self:generateChaoticPattern() end
    return self:generateStraitMovingPattern()
end

function DefaultEnemy:leaveWave()
    -- Some lightweight flying enemies finish their animator instead of dying.
    -- They still need to release their wave slot or the round can never finish.
    if self.countForEnd and GAME_OBJECT then
        GAME_OBJECT.spawnedEnemiesCount = math.max(0, GAME_OBJECT.spawnedEnemiesCount - 1)
        self.countForEnd = false
    end
    self:releaseAliveSlot()
end

-- Enemy projectiles are independent sprites and remove themselves exactly once.
class('Projectile').extends(gfx.sprite)
function Projectile:init(x, y, animation, attackProjectileSpeed, attackReload, dmg, frameStart)
    Projectile.super.init(self)
    self.currentAnimation, self.dmg, self.hit = animation, dmg, false
    self:setTag(ENEMY_PROJECTILE_TAG)

    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local displayWidth, displayHeight = playdate.display.getSize()

    local ladderHeight = ladder and 80 or 80
    local impactHalf = math.floor(ladderHeight / 2)
    self.impactOffset = ladder and math.random(-impactHalf, impactHalf) or 0

    local aimX = ladder and ladder.x or x
    local aimY = ladder and (ladder.y + self.impactOffset) or (y + math.random(10, 40))

    local dx = aimX - x
    local dy = aimY - y
    local length = math.max(1, math.sqrt(dx * dx + dy * dy))
    local extend = math.max(displayWidth + 200, length * 2)
    local targetX = aimX + (dx / length) * extend
    local targetY = aimY + (dy / length) * extend
    local target = pd.geometry.lineSegment.new(x, y, targetX, targetY)

    -- In Playdate, gfx.animator.new() uses milliseconds, not velocity. For a ~400px wide game,
    -- a projectile should usually traverse its target line in roughly 0.7-1.2s.
    local projectileSpeed = tonumber(attackProjectileSpeed) and math.max(120, math.min(320, attackProjectileSpeed)) or 200
    local travelTime = math.max(650, (target:length() / projectileSpeed) * 1000)
    self.currentAnimator = gfx.animator.new(travelTime, target, pd.easingFunctions.linear)

    self.collisionActive = false
    self.collisionXMin = ladder and (ladder.x - 18) or (x - 18)
    self.collisionXMax = ladder and (ladder.x + 12) or (x + 12)

    self.collisionYMin = ladder and (ladder.y + self.impactOffset - 24) or (y - 30)
    self.collisionYMax = ladder and (ladder.y + self.impactOffset + 24) or (y + 30)

    self:setImage(animation:image())
    self:setCollideRect(0, 0, self:getSize())
    self:setZIndex(1001)
    self:moveTo(x, y)
    self:setVisible(true)
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({})
    self:add()
end

function Projectile:update()
    Projectile.super.update(self)
    if self.currentAnimator then
        self:moveTo(self.currentAnimator:currentValue())
    end

    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    if ladder then
        local ladderHitY = ladder.y + (self.impactOffset or 0)
        local xInApproachZone = self.x <= self.collisionXMax + 45 and self.x >= self.collisionXMin - 45
        local yInApproachZone = math.abs((self.y or 0) - ladderHitY) <= 90

        if xInApproachZone and yInApproachZone then
            self.collisionActive = true
        elseif self.collisionActive then
            local leftWindow = self.x < self.collisionXMin - 8
            local rightWindow = self.x > self.collisionXMax + 8
            local yOutside = math.abs((self.y or 0) - ladderHitY) > 72
            if leftWindow or rightWindow or yOutside then
                self.collisionActive = false
            end
        end

        if self.collisionActive then
            local xWindow = self.x <= self.collisionXMax + 6 and self.x >= self.collisionXMin - 6
            -- Test against the ladder's real extent. Using ladderHitY (ladder.y + random impactOffset
            -- of up to +-40) with a +-30 window let shots hit up to 70px away from the ladder center.
            local _, ladderTop, _, ladderFullHeight = ladder:getBounds()
            local yWindow = (self.y or 0) >= ladderTop and (self.y or 0) <= ladderTop + ladderFullHeight
            if xWindow and yWindow then
                self.hit = true
                ladder:applyHit(self.dmg)
                self:remove()
                return
            end
        end
    end

    -- Sprite x/y are world-space, but the camera scrolls vertically (see Ladder:moveCamera),
    -- so the ladder can sit at a world y far outside the raw screen height while still being
    -- on-screen. Comparing self.y directly against displayHeight cut projectiles flying
    -- top-to-bottom before they ever reached the ladder. Convert to screen space first.
    local displayWidth, displayHeight = playdate.display.getSize()
    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    if self.hit or screenX < -80 or screenX > displayWidth + 80 or screenY < -80 or screenY > displayHeight + 80 then
        self:remove()
        return
    end

    if self.currentAnimator and self.currentAnimator:ended() then
        self:remove()
    end
end
