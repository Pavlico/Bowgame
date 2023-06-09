import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate
local MovingPatterns = {"line", "arc", "chaotic"} -- chaotic unit can only have 1 hp as we cant change their movement speed / status during game
local StateOfMovement = {"move", "attack"}
local tag = nil
class('DefaultEnemy').extends(gfx.sprite)
function DefaultEnemy:init(speed, startY, health, attackSpeed, attackReload)
    DefaultEnemy.super.init(self)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ENEMY_TAG)
    self:add()
    self.dmg = 1
    self.xSpeed = 0
    if speed > 0 then
        self.xSpeed = speed/10
    end
    self.ySpeed = self.xSpeed/2
    self.xSpeedStorage = self.xSpeed
    self.ySpeedStorage = self.ySpeed
    self.statuses = {}
    self.attackProjectileSpeed = 10/attackSpeed
    self.attackReload = 10/attackReload
    self.startY = startY
    self.startX = 200
    self.endX = 150 + math.random(1,100)
    self.endForArc = 150 + math.random(1,100)
    self.endY = nil
    self.health = health
    self.canBeDamaged = true
    self.movingPatterns = MovingPatterns
    self.movingPattern = nil
    self.deathAnimation = nil
    self.moveAnimation = nil
    self.attackAnimation = nil
    self.projectileAnimation = nil
    self.canUpdateDamage = true
    self.currentAnimation = self.moveAnimation
    self.currentState = StateOfMovement[1]
    self.frameStart = 1
    self.attackTimer = nil
    self.shootTimer = nil
    self.moveDuration = 3000
    self.flyTimer = nil
    self.damaged = false
    self.dead = false
    self.randomNumber = math.random(1,10)
    self.readyToFire = false
    self.startedFire = false
    self.stopped = false
    self.arc = 50
    self.scoreValue = 1
    self.endingX = 50
    self.countForEnd = true
    self.stop = false
    self.once = false
    self:setZIndex(100)
    self:moveTo(self.startX, self.startY)
    
end
function DefaultEnemy:watchForTimeStop()
    if GAME_OBJECT.enemiesStop == true then
        self.readyToFire = false
        return true
    end
    return false
end

function DefaultEnemy:update()
    DefaultEnemy.super.update(self)
    self:manageDamage()
    if self:watchForTimeStop() then
        return
    end
    
    self:setImage(self.currentAnimation:image())
    self:setVisible(true)
    if self.currentState == StateOfMovement[1] then
        if self.movingPattern == self.movingPatterns[1] then
            self:moveBy(-self.xSpeed,0)
        end
        if self.flyTimer and self.movingPattern == self.movingPatterns[2] then
            self:moveBy(-self.xSpeed, self.ySpeed)
        end
    end
    self:manageShooting()
    self:watchForMoveStop()
    self:watchForResumingMove()
    self:watchForEndGame()
end

function DefaultEnemy:watchForMoveStop()
    if GAME_OBJECT.enemiesStop == true and self.xSpeed ~= 0 then
        if self.standAnimation ~= nil then
            self.currentAnimation = self.standAnimation
        end
        self.ySpeed = 0
        self.xSpeed = 0
    end
    if GAME_OBJECT.enemiesDontAttack == true then
        self.readyToFire = false
    end
end

function DefaultEnemy:watchForResumingMove()
    if GAME_OBJECT.enemiesStop == false then
        -- if self.standAnimation ~= nil then
        --     self.currentAnimation = self.moveAnimation
        -- end
        self.ySpeed = self.ySpeedStorage
        self.xSpeed = self.xSpeedStorage
    end
    if GAME_OBJECT.enemiesDontAttack == false and self.stopped == true then
        self.readyToFire = true
    end
end

function DefaultEnemy:watchForEndGame()
    if GAME_OBJECT.gameEnded == true then
        self.readyToFire = false
        self.ySpeed = self.ySpeedStorage
        self.xSpeed = self.xSpeedStorage
        self.currentState = StateOfMovement[1]
        self.endingX = -50
    end
end

function DefaultEnemy:triggerDeath()
    self.readyToFire = false
    self.currentAnimation = self.deathAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame
    if GAME_OBJECT ~= nil and self.countForEnd == true then
        GAME_OBJECT.spawnedEnemiesCount = GAME_OBJECT.spawnedEnemiesCount - 1
    end
end

function DefaultEnemy:manageDamage()
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        tag = overlappingSprites[i]:getTag()
        if tag == TOWER_TAG or tag == LADDER_TAG or tag == HERO_PROJECTILE_TAG and overlappingSprites[i].hit == false and self.canBeDamaged == true and self.health > 0 then
            if tag == HERO_PROJECTILE_TAG then
                overlappingSprites[i]:removeOnHit()
            else 
                self.health = 0
            end
            overlappingSprites[i].hit = true
            self.health = self.health - 1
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
    if self.damaged == true and self.canUpdateDamage == true then
        self.canUpdateDamage = false
        local function damageUpdate()
            self.canBeDamaged = true
            self.canUpdateDamage = true
        end
        pd.timer.new(400, damageUpdate)
    end
    local function reverseBackImage()
        self:setImage(self:getImage():invertedImage())
        self.damaged = false
    end
    self:clearItself()
    if self.damaged then
        self:setImage(self.currentAnimation:image():invertedImage())
        -- pd.timer.new(200, reverseBackImage)
    end
end
function DefaultEnemy:clearItself()
    if self.health <= 0 then
        function removeWithDelay()
            if self.currentAnimation:isValid() == false then
                self:remove()
            end
        end
        pd.timer.new(100, removeWithDelay)
        if self.shootTimer ~= nil then
            self.shootTimer:remove()
        end
    end
end
function DefaultEnemy:manageShooting()
    if self.x <= self.endX and self.stopped == false then
        self.stopped = true
        self.readyToFire = true
    end
    local function fire()
        if self.readyToFire == true and self.attackAnimation ~= nil then
            Projectile(self.x, self.y, self.projectileAnimation, self.attackProjectileSpeed, self.attackReload, self.dmg, self.frameStart)
            self.attackAnimation.frame = self.attackAnimation.startFrame
            self.currentAnimation = self.attackAnimation
        end
    end
    if self.startedFire == false and self.readyToFire and self.health > 0 and self.currentState == StateOfMovement[1] then
        self.currentState = StateOfMovement[2]
        self.startedFire = true
        self.shootTimer = pd.timer.keyRepeatTimerWithDelay(2000 * self.attackReload, 2000 * self.attackReload, fire)
    end
    if self.currentState == StateOfMovement[2] then
        if self.currentAnimation:isValid() == false and self.health > 0 then
            self.currentAnimation = self.moveAnimation
        end
    end
end

function DefaultEnemy:startTimerForMovement()
    local function fly()
        self.ySpeed = -self.ySpeed
    end
    self.flyTimer = pd.timer.keyRepeatTimerWithDelay(self.moveDuration, self.moveDuration, fly)
end

function DefaultEnemy:generateStraitMovingPattern()
    local segment = pd.geometry.lineSegment.new(self.startX, self.startY, self.endX, self.startY)
    local travelTime = 9000 * self.xSpeed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end


function DefaultEnemy:generateArcMovingPattern()
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = (self.startX - self.endForArc) / (2*self.arc)
    for i = 0, cycles, 1 do
        local direction = true
        if i%2 == 0 then
            direction = false
        end
        local newX = self.startX - i * 2*self.arc 
        table.insert(durations, 600*self.xSpeed)
        table.insert(easingFunctions, pd.easingFunctions.linear)
        table.insert(segments, pd.geometry.arc.new(newX, self.startY, self.arc, 90, 270, direction))
    end
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end

function DefaultEnemy:generateChaoticArcPattern()
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = (self.startX - self.endForArc) / (2*self.arc)
    for i = 0, cycles, 1 do
        local easingFunctionsPool = {pd.easingFunctions.inOutBack,pd.easingFunctions.inOutCubic,pd.easingFunctions.inOutQuad, pd.easingFunctions.inExpo}
        local direction = true
        if i%2 == 0 then
            direction = false
        end
        local newX = self.startX - i * 2*self.arc
        table.insert(durations, 1000*self.xSpeed)
        table.insert(easingFunctions, easingFunctionsPool[math.random(4)])
        table.insert(segments, pd.geometry.arc.new(newX, self.startY, self.arc, 90, 270, direction))
    end
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end

function DefaultEnemy:generateChaoticPattern()
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = (self.startX - self.endForChaotic) / 20
    local currentX = self.startX
    local points = {pd.geometry.point.new(self.startX, self.startY)}
    for i = 0, cycles, 1 do
        newY = math.random(1,10)
        currentX = currentX - 20
        table.insert(points, pd.geometry.point.new(currentX - 20, newY*15 + 20))
    end
    table.insert(durations, 9000*self.xSpeed)
    table.insert(easingFunctions, pd.easingFunctions.linear)
    table.insert(segments, pd.geometry.polygon.new(points))
    
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end

function DefaultEnemy:collisionResponse(other)
    return "overlap"
end

--- PROJECTILE LOGIC
class('Projectile').extends(gfx.sprite)
function Projectile:init(x, y, animation, attackProjectileSpeed, attackReload, dmg, frameStart)
    Projectile.super.init(self)
    self.currentAnimation = animation
    self.projectEndX = -5
    self.dmg = dmg
    self.hit = false
    self:setTag(ENEMY_PROJECTILE_TAG)
    self.attackProjectileSpeed = attackProjectileSpeed
    self.attackReload = attackReload
    local flyAnimator = self:generateProjectilePattern(x, y)
    self.currentAnimator = flyAnimator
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

function Projectile:generateProjectilePattern(x, y)
    local segment = pd.geometry.lineSegment.new(x, y, x - 350, y + math.random(10,40))
    local travelTime = 525 * self.attackProjectileSpeed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function Projectile:update()
    Projectile.super.update(self)
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.currentAnimator:currentValue())
    local function removeWithDelay()
        self:remove()
    end
    if self.hit == true or self.x < 0 then
        self:remove()
    end
    
    if self.currentAnimator:ended() then
        self:remove()
    end
end

function Projectile:collisionResponse(other)
    return "overlap"
end