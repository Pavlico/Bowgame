import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
local moveImageTable, result = gfx.imagetable.new("images/enemies/krobelus/idle")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/krobelus/death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local attackImageTable, result = gfx.imagetable.new("images/enemies/krobelus/attack")
local attackAnimation = gfx.animation.loop.new(50, attackImageTable)
local projectileImageTable, result = gfx.imagetable.new("images/enemies/krobelus/projectile")
local projectileAnimation = gfx.animation.loop.new(80, projectileImageTable)
local roseImageTable, result = gfx.imagetable.new("images/enemies/krobelus/rose")
local roseAnimation = gfx.animation.loop.new(80, roseImageTable)
local roseDeathImageTable, result = gfx.imagetable.new("images/enemies/krobelus/rose-death")
local roseDeathAnimation = gfx.animation.loop.new(80, roseDeathImageTable)
local absorbImageTable, result = gfx.imagetable.new("images/enemies/krobelus/absorb")
local absorbAnimation = gfx.animation.loop.new(80, absorbImageTable)
deathAnimation.shouldLoop = false
attackAnimation.shouldLoop = false
roseDeathAnimation.shouldLoop = false
class('Krobelus').extends(DefaultEnemy)
function Krobelus:init(speed, y, pattern, health, attackSpeed, attackReload)
    speed = 5
    Krobelus.super.init(self, speed, y, health, attackSpeed, attackReload)
    
    if pattern == self.movingPatterns[2] then
        self:startTimerForMovement()
    end
    self.stopY = 0
    self.endTriggered = false
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.currentAnimation = self.moveAnimation
    self:setCollideRect(20, 20, 25, 35)
    self.movingPattern = pattern
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self.dmg = 5
    self.spawn = false
    self.roses = {}
    function spawnRose()
        if self.spawn == true then
            if #self.roses > 3 then
                self.roseTimer:remove()
            end
            table.insert(self.roses, Rose(self.x, self.y, self.endX, self))
        end
    end
    self.roseTimer = pd.timer.keyRepeatTimerWithDelay(7500, 7500, spawnRose)
    self:add()
end
function Krobelus:update()
    Krobelus.super.update(self)
    if self:watchForTimeStop() then
        self.spawn = false
        return
    end
    if self.spawn == false then
        self.spawn = true
    end
    if self.currentState == 'attack' then
        if self.endTriggered == false then
            self.stopY = self.y
        end
        self:endMove()
    end
end

function Krobelus:endMove()
    self.endTriggered = true
    
    if self.stopY + 40 < self.y or self.stopY - 40 > self.y then
        self.ySpeedStorage = -self.ySpeedStorage
    end
    if self.endX + 8 < self.x or self.endX - 8 > self.x then
        self.xSpeedStorage = -self.xSpeedStorage
    end
    self.ySpeed = self.ySpeedStorage
    self:moveBy(self.xSpeedStorage / 3, self.ySpeed * 1.2)
end

function Krobelus:triggerDeath()
    for i=1, #self.roses do
        roseDeathAnimation.frame = 1
        self.roses[i].hit = true
        self.roses[i].animation = roseDeathAnimation
    end
    self.roseTimer:remove()
    Krobelus.super.triggerDeath(self);
end
class('Rose').extends(gfx.sprite)
function Rose:init(x,y,endX, krobelus)
    Rose.super.init(self)
    self.endTriggered = false
    self.animation = roseAnimation
    self.stopY = 0
    self:setImage(self.animation:image())
    self:moveTo(x, y)
    self.radius = 45
    self.angle = 1
    self.hit = false
    self.krobelus = krobelus
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self:setTag(ENEMY_TAG)
    self:setCollideRect(1,0,23,20)
    self:setZIndex(101)
    -- overlappingSprites() is costly and scales with how many roses/Krobelus are
    -- alive at once; only check every other frame like DefaultEnemy does.
    self.logicStride = 2
    self.logicPhase = math.random(0, self.logicStride - 1)
    self:add()
end

function Rose:watchForTimeStop()
    if GAME_OBJECT.enemiesStop == true then
        return true
    end
    return false
end

function Rose:update()
    Rose.super.update(self)
    self.logicPhase = (self.logicPhase + 1) % self.logicStride
    if self.logicPhase == 0 then
        self:watchForDestroy()
    end
    if self.hit == true then
        self:setImage(self.animation:image())
    end
    if self:watchForTimeStop() then
        return
    end
    if self.currentState == 'attack' then
        if self.endTriggered == false then
            self.stopY = self.y
        end
    end
    if self.hit == false then
        self:setImage(self.animation:image())
    end
    if self.animation == roseDeathAnimation and self.animation.endFrame == self.animation.frame then
        self:remove()
    end
    -- Orbit around this rose's own Krobelus, not a shared module-level position
    -- (previously all roses from every Krobelus orbited whichever Krobelus updated last).
    local x = self.krobelus.x + self.radius * math.cos(self.angle)
    local y = self.krobelus.y + 3 + self.radius * math.sin(self.angle)
    self:moveTo(x,y)
    self.angle = self.angle + 0.06
    
end
function Rose:watchForDestroy()
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        tag = overlappingSprites[i]:getTag()
        if (tag == HERO_SPECIAL_PROJECTILE_TAG or tag == HERO_PROJECTILE_TAG) and self.hit == false then
            roseDeathAnimation.frame = 1
            self:clearCollideRect()
            self.krobelus.health = self.krobelus.health + 1
            AbsorbKrobelus(self.x, self.y, self.krobelus.x, self.krobelus.y)
            self.animation = roseDeathAnimation
            self.hit = true
            overlappingSprites[i]:removeOnHit()
            overlappingSprites[i].hit = true
        end
    end
end
class('AbsorbKrobelus').extends(gfx.sprite)
function AbsorbKrobelus:init(x,y, kx, ky)
    kx = kx - 10
    ky = ky - 2
    self:setImage(absorbAnimation:image())
    self:moveTo(x,y)
    local lineSegment = pd.geometry.lineSegment.new(x, y, kx, ky)
    local flyTime = 600
    moveAnimator = gfx.animator.new(flyTime, lineSegment)
    function remove()
        self:remove()
    end
    pd.timer.new(flyTime, remove)
    self:setAnimator(moveAnimator)
    self:add()
end

function AbsorbKrobelus:update()
    self:setImage(absorbAnimation:image())
end



