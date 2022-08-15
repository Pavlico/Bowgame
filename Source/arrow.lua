import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate


class('Arrow').extends(gfx.sprite)
function Arrow:init(y)
    Arrow.super.init(self)
    local arrowImg = gfx.image.new("images/hero/arrow.png")
    self:setImage(arrowImg)
    self.arrowLoad = true
    self.arrowFired = false
    self.arrowFlying = false
    self.minPower = 10
    self.maxPower = 100
    self.fallAngleStart = 0
    self.fallAngleEnd = 90
    self.fireX = 45
    self.powerMultiplayer = 30
    self.radiusMultiplayer = 100
    self.travelTimeMultiplayer = 3
    self.powerNormalizer = 10
    self.fallTime = 1500
    self.fallDistance = 500
    self.arrowCrankPowerup = 36
    self.arrowPower = 0
    self.startPower = 0
    self.currentY = y
    self:add()
    self:setVisible(false)
end

function Arrow:arrowArc(power, travelDistance, travelTime, x, y)
    local radius = self.radiusMultiplayer * power
    local y = radius + y
    local circle = 2*math.pi * radius
    local arcTravelTime = (circle/4)*travelTime / travelDistance
    local arc = pd.geometry.arc.new(x, y, radius, self.fallAngleStart, self.fallAngleEnd)
    return arc, arcTravelTime, x, y, radius
end

function Arrow:arrowLine(y, power)
    local endx = self.fireX + self.powerMultiplayer * power
    local lineSegment = pd.geometry.lineSegment.new(self.fireX, y, endx, y)
    local travelDistance = endx - self.fireX
    return lineSegment, travelDistance, endx
end

function Arrow:arrowFall(x,y)
    local lineSegment = pd.geometry.lineSegment.new(x, y, x, y + self.fallDistance)
    return lineSegment
end

function Arrow:fireArrow(power, currentPosition)
    local normalizedPower = power/self.powerNormalizer

    local lineSegment, travelDistance, endx = self.arrowLine(self, currentPosition, normalizedPower)

    local travelTime = travelDistance*self.travelTimeMultiplayer
    local arcSegment, arcTravelTime, x, y, radius = self.arrowArc(self, normalizedPower, travelDistance, travelTime, endx, currentPosition)

    local lineFallSegment = self.arrowFall(self, x + radius, y)


    local segments = {lineSegment, arcSegment, lineFallSegment}
    local durations = {travelTime, arcTravelTime, self.fallTime}
    local easingFunctions = {pd.easingFunctions.linear, pd.easingFunctions.linear, pd.easingFunctions.linear}
    local animatorArrow = gfx.animator.new(durations, segments, easingFunctions)
    return animatorArrow
end

function Arrow:resetPower()
    self.arrowPower = 0
end

function Arrow:update()
    Arrow.super.update(self)
    if self.arrowLoad then
        if pd.buttonIsPressed(pd.kButtonLeft) then
            local max = false
            local powerCount = PowerUp(self.arrowCrankPowerup)
            if self.arrowPower >= self.maxPower then
                max = true
            end
            if max ~= true then
                self.arrowPower = self.arrowPower + powerCount
                if self.arrowPower <= self.startPower then
                    self.arrowPower = self.startPower
                end
            end
        end
    end
    
    if self.arrowFired then
        if self.arrowPower > 10 then
            self:setVisible(true)
            arrowAnimator = self.fireArrow(self, self.arrowPower, self.currentY)
            self.resetPower(self)
            self.arrowFired = false
            self.arrowFlying = true
        end
    end
    
    if self.arrowFlying then
        self:moveTo(arrowAnimator:currentValue())
    end
end


  
function PowerUp(power)
    ticks = pd.getCrankTicks(power)
    return ticks
end
  
