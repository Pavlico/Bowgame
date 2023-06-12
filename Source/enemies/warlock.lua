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
local moveImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockwalk")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockdeath")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local standImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockstand")
local standAnimation = gfx.animation.loop.new(150, standImageTable)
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
    self.moveAnimation = moveAnimation
    self.standAnimation = standAnimation
    self.currentAnimation = self.moveAnimation
    self:setCollideRect(20, 42, 22, 25)
    self.movingPattern = pattern
    self:add()
    self.shield = WarlockShield()
    self.random = math.random(1,40)
end

function Warlock:update()
    Warlock.super.update(self)
    self.shield:moveTo(self.x - 10 - self.random, self.y - 120 - self.random)
    self.shield.warlockX = self.x
    self.shield.warlockY = self.y
    if self.stopped == true and self.dead == false then
        self.currentAnimation = self.standAnimation
    end
    if self.currentAnimation == self.deathAnimation then
        self.shield:remove()
    end
end

class('WarlockShield').extends(gfx.sprite)
function WarlockShield:init(x)
    WarlockShield.super.init(self)
    self:setImage(warlockBarrier)
    self:setCollideRect(10, 0, 5, 128)
    self:setGroups(COLLISION_GROUPS.warlock_barrier)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ARROW_BARRIER_TAG)
    self.warlockX = 0
    self.warlockY = 0
    self:setZIndex(101)
    self:add()
end

function WarlockShield:update()
    WarlockShield.super.update(self)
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
    -- print("testing 11")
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