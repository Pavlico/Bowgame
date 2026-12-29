import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
ARROW_CLASS = "Arrow"
local idleImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockidle")
local idleAnimation = gfx.animation.loop.new(100, idleImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockdeath")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local warlockBarrier = gfx.image.new("images/enemies/warlock/barrier")
local absorbImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockAbsorb")
local absorbAnimation = gfx.animation.loop.new(50, absorbImageTable)
deathAnimation.shouldLoop = false
class('Warlock').extends(DefaultEnemy)
function Warlock:init(speed, y, pattern, health, attackSpeed, attackReload)
    y = 351
    pattern = "line"
    Warlock.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.deathAnimation = deathAnimation
    self.idleAnimation = idleAnimation
    self.currentAnimation = self.idleAnimation
    self:setCollideRect(20, 32, 22, 25)
    self.movingPattern = pattern
    self.shield = WarlockShield()
    self.random = math.random(1,40)
    self:add()
end

function Warlock:update()
    Warlock.super.update(self)
    if self.shield ~= nil then
        self.shield:moveTo(self.x - 10 - self.random, self.y - 120 - self.random)
        self.shield.warlockX = self.x
        self.shield.warlockY = self.y
        if self.currentAnimation == self.deathAnimation then
            self.shield:remove()
        end
    end
end

class('WarlockShield').extends(gfx.sprite)
function WarlockShield:init(x)
    WarlockShield.super.init(self)
    self:setImage(warlockBarrier)
    self:moveTo(-100,0)
    self:setCollideRect(10, 0, 5, 128)
    self:setGroups(COLLISION_GROUPS.warlock_barrier)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ARROW_BARRIER_TAG)
    self.warlockX = 0
    self.warlockY = 0
    self:setZIndex(101)
    -- overlappingSprites() is costly; only check every other frame like DefaultEnemy does.
    self.logicStride = 2
    self.logicPhase = math.random(0, self.logicStride - 1)
    self:add()
end

function WarlockShield:update()
    WarlockShield.super.update(self)
    self.logicPhase = (self.logicPhase + 1) % self.logicStride
    if self.logicPhase ~= 0 then return end
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        tag = overlappingSprites[i]:getTag()
        if tag == HERO_PROJECTILE_TAG then
            if overlappingSprites[i].hit == false then
                overlappingSprites[i].hit = true
                WarlockAbsorb(overlappingSprites[i].x, overlappingSprites[i].y, self.warlockX, self.warlockY)
                overlappingSprites[i]:remove()
            end
        end
    end
end

class('WarlockAbsorb').extends(gfx.sprite)
function WarlockAbsorb:init(x, y, wx, wy)
    WarlockAbsorb.super.init(self)
    self:moveTo(x,y)
    absorbAnimation.shouldLoop = false
    absorbAnimation.frame = 1
    self.currentAnimation = absorbAnimation
    local lineSegment = pd.geometry.lineSegment.new(x, y, wx, wy)
    local flyTime = 600
    moveAnimator = gfx.animator.new(flyTime, lineSegment, pd.easingFunctions.inExpo)
    function remove()
        self:remove()
    end
    pd.timer.new(flyTime, remove)
    self:setAnimator(moveAnimator)
    self:setZIndex(101)
    self:add()
end

function WarlockAbsorb:update()
    WarlockAbsorb.super.update(self)
    self:setImage(self.currentAnimation:image())
end