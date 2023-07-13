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

class('GenericWispAbility').extends(gfx.sprite)
function GenericWispAbility:init()
    GenericWispAbility.super.init(self)
    self.currentAnimation = nil
    self.x = 400
    self.y = 350
    self.startX = self.x
    self.startY = self.y
    self.endX = self.x - 200
    self.speed = 20000
    self.cycles = (self.startX - self.endX) / 30
    self.modifier = -1
    self.animator = self:generateChaoticPattern(self.modifier)
    self:setCollideRect(0,0,24,24)
    self:setGroups({COLLISION_GROUPS.buttons})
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
        if currentClass == ARROW_CLASS then
            self:remove()
            -- self.currentAnimation = self.activateAnimation
            -- self.activateAnimation.frame = self.activateAnimation.startFrame
            -- self.activated = true
            -- function startShield()
            --     AeonShieldSprite(self.modifier)
            -- end
            -- function showButton()
            --     self:setCollideRect(15, 10, 10, 22)
            -- end
            -- pd.timer.new(600, startShield)
            -- pd.timer.new(self.cooldown * 1000, showButton)
        end
    end
    
end

function GenericWispAbility:generateChaoticPattern(modifier)
    local durations = {}
    local easingFunctions = {}
    local segments = {}    
    local currentX = self.startX
    local points = {pd.geometry.point.new(self.startX, self.startY)}
    for i = 0, self.cycles, 1 do
        local newY = math.random(2,13)
        currentX = currentX + 30 * modifier
        table.insert(points, pd.geometry.point.new(currentX, newY*25))
    end
    table.insert(durations, self.speed)
    table.insert(easingFunctions, pd.easingFunctions.linear)
    table.insert(segments, pd.geometry.polygon.new(points))
    
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end