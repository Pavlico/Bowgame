import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'


local gfx = playdate.graphics
local pd = playdate

local destroyTable, result = gfx.imagetable.new("images/upgrades/generic/destroyWisp")
local destroyAnimation = gfx.animation.loop.new(100, destroyTable)
destroyAnimation.shouldLoop = false

class('GenericWispAbility').extends(gfx.sprite)
function GenericWispAbility:init()
    GenericWispAbility.super.init(self)
    self.currentAnimation = nil
    self.destroyAnimation = destroyAnimation
    self.x = 400
    self.y = 350
    self.startX = self.x
    self.startY = self.y
    self.endX = self.x - 200
    self.speed = 20000
    self.cycles = (self.startX - self.endX) / 30
    self.modifier = -1
    self.touched = false
    self.animator = self:generateChaoticPattern(self.modifier)
    self.cd = nil
    self:setCollideRect(0,0,24,24)
    self:setGroups({COLLISION_GROUPS.wisp})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self:setAnimator(self.animator)
end

function GenericWispAbility:update()
    GenericWispAbility.super.update(self)
    if self.animator:ended() then
        self.startX = self.x
        self.startY = self.y
        self.modifier = self.modifier * -1
        self.animator = self:generateChaoticPattern(self.modifier)
        self:setAnimator(self.animator)
    end
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == ARROW_CLASS and self.touched == false then
            overlappingSprites[i]:remove()
            self.touched = true
            self.destroyAnimation.frame = 1
            self.currentAnimation = self.destroyAnimation
            function removeWithDelay()
                self:remove()
            end
            pd.timer.new(300, removeWithDelay)
            self:applyUpgrade()
        end
    end
end

function GenericWispAbility:applyUpgrade()
end

function GenericWispAbility:generateChaoticPattern(modifier)
    local durations = {}
    local easingFunctions = {}
    local segments = {}    
    local currentX = self.startX
    local points = {pd.geometry.point.new(self.startX, self.startY)}
    for i = 0, self.cycles, 1 do
        local newY = math.random(2,6)
        currentX = currentX + 30 * modifier
        table.insert(points, pd.geometry.point.new(currentX, newY*50))
    end
    table.insert(durations, self.speed)
    table.insert(easingFunctions, pd.easingFunctions.linear)
    table.insert(segments, pd.geometry.polygon.new(points))
    
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end