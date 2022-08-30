import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate
arrowClass = "Arrow"

local MovingPatterns = {"line", "arc", "chaotic"}
StateOfMovement = {"fly", "attack"}
class('DefaultEnemy').extends(gfx.sprite)
function DefaultEnemy:init(speed, y, health, attackSpeed, attackReload)
    DefaultEnemy.super.init(self)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:add()
    self.speed = 10/speed
    self.attackProjectileSpeed = 10/attackSpeed
    self.attackReload = 10/attackReload
    self.startY = y
    self.startX = 750
    self.endX = 100 + math.random(1,20)
    self.endForArc = 100 + math.random(1,20)
    self.endForChaotic = 140 + math.random(1,20)
    self.endY = nil
    self.arc = 20
    self.health = health
    self.canBeDamaged = true
    self.movingPatterns = MovingPatterns
    self.deathAnimation = nil
    self.moveAnimation = nil
    self.attackAnimation = nil
    self.projectileAnimation = nil
    self.canUpdateDamage = true
    self.currentAnimator = nil
    self.currentAnimation = self.moveAnimation
    self.currentState = StateOfMovement[1]
    self.attackTimer = nil
    self.shootTimer = nil
    
end
function DefaultEnemy:update()
    DefaultEnemy.super.update(self)
    local collided = self:overlappingSprites()
    self:setVisible(true)
    for i = 1, #collided do
        if collided[i].className == arrowClass and self.canBeDamaged == true then
            self.health = self.health - 1
            if self.health <= 0 then
                self.currentAnimation = self.deathAnimation
                self.currentAnimation.frame = self.currentAnimation.startFrame
            else 
                self:setVisible(false)
            end
            self.canBeDamaged = false
        end
    end
    if self.canBeDamaged == false and self.canUpdateDamage == true then
        self.canUpdateDamage = false
        local function damageUpdate()
            self.canBeDamaged = true
            self.canUpdateDamage = true
        end
        pd.frameTimer.new(5, damageUpdate)
    end
    local function fire()
        Projectile(self.x, self.y, self.projectileAnimation, self.attackProjectileSpeed, self.attackReload)
        self.attackAnimation.frame = self.attackAnimation.startFrame
        self.currentAnimation = self.attackAnimation
    end
    if self.currentAnimator:ended() and self.health > 0 and self.currentState == StateOfMovement[1] then
        self.currentState = StateOfMovement[2]
        self.shootTimer = pd.timer.keyRepeatTimerWithDelay(2000 * self.attackReload, 2000 * self.attackReload, fire)
    end
    if self.currentState == StateOfMovement[2] then
        if self.currentAnimation:isValid() == false and self.health > 0 then
            self.currentAnimation = self.moveAnimation
        end
    end
end

function DefaultEnemy:generateMovingPattern(type)
    if type == MovingPatterns[1] then
        return self:generateStraitMovingPattern()
    end
    if type == MovingPatterns[2] then
        return self:generateArcMovingPattern()
    end
    if type == MovingPatterns[3] then
        return self:generateChaoticPattern()
    end
end

function DefaultEnemy:generateStraitMovingPattern()
    local segment = pd.geometry.lineSegment.new(self.startX, self.startY, self.endX, self.startY)
    local travelTime = 9000 * self.speed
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
        table.insert(durations, 600*self.speed)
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
        table.insert(durations, 1000*self.speed)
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
    table.insert(durations, 9000*self.speed)
    table.insert(easingFunctions, pd.easingFunctions.linear)
    table.insert(segments, pd.geometry.polygon.new(points))
    
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end
--- PROJECTILE LOGIC
class('Projectile').extends(gfx.sprite)
function Projectile:init(x, y, animation, attackProjectileSpeed, attackReload)
    Projectile.super.init(self)
    self.currentAnimation = animation
    self.projectEndX = 15
    self.attackProjectileSpeed = attackProjectileSpeed
    self.attackReload = attackReload
    local flyAnimator = self:generateProjectilePattern(x, y)
    self.currentAnimator = flyAnimator
    self:setImage(self.currentAnimation:image())
    self:setCollideRect(0, 0, self:getSize())
    self:moveTo(x, y)
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups(COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower, COLLISION_GROUPS.aeon_barrier)
    self:add()
end

function Projectile:generateProjectilePattern(x, y)
    local segment = pd.geometry.lineSegment.new(x, y, self.projectEndX, y + math.random(10,40))
    local travelTime = 500 * self.attackProjectileSpeed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function Projectile:update()
    Projectile.super.init(self)
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.currentAnimator:currentValue())
    if self.currentAnimator:ended() then
        self:remove()
    end
end