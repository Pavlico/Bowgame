import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate
arrowClass = "Arrow"

local flyingPatterns = {"line", "arc", "chaotic"}
class('DefaultEnemy').extends(gfx.sprite)
function DefaultEnemy:init(speed, y, health)
    DefaultEnemy.super.init(self)
    self:setGroups(2)
    self:setCollidesWithGroups(1)
    self:add()
    self.speed = 10/speed
    self.startY = y
    self.startX = 400
    self.endX = 100
    self.endForArc = 100
    self.endForChaotic = 140
    self.arc = 20
    self.health = health
    self.canBeDamaged = true
    self.flyingPatterns = flyingPatterns
    self.deathAnimator = nil
    self.flyingAnimator = nil
    self.canUpdateDamage = true
    self.currentAnimator = self.flyingAnimator
    
end
function DefaultEnemy:update()
    DefaultEnemy.super.update(self)
    local collided = self:overlappingSprites()
    
    for i = 1, #collided do
        if collided[i].className == arrowClass and self.canBeDamaged == true then
            self.health = self.health - 1
            if self.health == 0 then
                self.currentAnimator = self.deathAnimator
                self.currentAnimator.frame = self.currentAnimator.startFrame
            end
            self.canBeDamaged = false
        end
    end
    if self.canBeDamaged == false and self.canUpdateDamage == true then
        self.canUpdateDamage = false
        local function damageUpdate()
            self.canBeDamaged = true
            self.canUpdateDamage = true
            print("delay")
        end
        print("hited")
        pd.frameTimer.new(5, damageUpdate)
    end
end

function DefaultEnemy:generateFlyingPattern(type)
    if type == flyingPatterns[1] then
        return self:generateStraitFlyingPattern()
    end
    if type == flyingPatterns[2] then
        return self:generateArcFlyingPattern()
    end
    if type == flyingPatterns[3] then
        return self:generateChaoticPattern()
    end
end
function DefaultEnemy:generateStraitFlyingPattern()
    local segment = pd.geometry.lineSegment.new(self.startX, self.startY, self.endX, self.startY)
    local travelTime = 9000 * self.speed
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

function DefaultEnemy:generateArcFlyingPattern()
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
        table.insert(durations, 1100*self.speed)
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