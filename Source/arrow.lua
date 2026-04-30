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
    self.posOneCollideRect = {13, 10, 11, 7}
    self.posOneCollidePath = "images/hero/arrow30.png"
    self.posTwoCollideRect = {13, 10, 9, 7}
    self.posTwoCollidePath = "images/hero/arrow45.png"
    self.posThreeCollideRect = {-2, 10, 14, 15}
    self.posThreeCollidePath = "images/hero/arrow90.png"
    self.minPower = 10
    self.maxPower = 70
    self.fallAngleStart = 0
    self.fallAngleEnd = 90
    self.fireX = 45
    self.powerMultiplayer = 30
    self.radiusMultiplayer = 100
    self.travelTimeMultiplayer = 2.9
    self.powerNormalizer = 10
    self.fallTime = 1500
    self.fallDistance = 500
    self.arrowPowerup = 4
    self.arrowPower = 4
    self.minPower = 5
    self.currentY = y - 2
    self.spriteAnimator = nil
    self.arrowTiming = false
    self.animationTimers = {}
    self.grounded = false
    self.fadedAlpha = 1
    self.groundY = 380
    self.hit = false
    self.previousX = -1
    self.previousY = -1
    self.charged = false
    self.chargeTimer = nil
    self.fullTime = 1200
    self:setCollideRect(10, 0, 15, 10)
    self:setTag(HERO_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.ground, COLLISION_GROUPS.buttons})
    self:setVisible(false)
end

function Arrow:arrowArc(power, travelDistance, travelTime, x, y)
    local radius = self.radiusMultiplayer * power
    local y = radius + y
    local circle = 2*math.pi * radius
    local arcTravelTime = (circle/4)*travelTime / travelDistance
    local arc = pd.geometry.arc.new(x, y, radius, self.fallAngleStart, self.fallAngleEnd)
    return arc, arcTravelTime - 0.05 * arcTravelTime, x, y, radius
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

function Arrow:update()
    Arrow.super.update(self)
    if pd.buttonIsPressed(pd.kButtonB) and GAME_OBJECT.hero.charged == true and GAME_OBJECT.pause == false then
        if self.chargeTimer == nil then
            self.chargeTimer = pd.timer.new(self.fullTime)
        end
        self.charged = true
    end
    if pd.buttonJustReleased(pd.kButtonB) and GAME_OBJECT.tower.hp > 0 and self.arrowFired == false and self.charged == true then
        self.arrowFired = true
        self.arrowTiming = true
        self.charged = false
        self:setPower()
        if self.arrowPower >= self.minPower then
            self:fire()
        end
    end
    self:manageImages()
    -- self:removeOnHit()
    self:removeWhenStop()
end

function Arrow:removeWhenStop()
    local function removeWithDelay()
        self:remove()
    end
    if self.arrowFired == true and self.grounded == false then
        if self.previousX == self.x and self.previousY == self.y then
            -- local image = self:getImage():fadedImage(self.fadedAlpha, 1)
            -- self:setImage(image)
            -- if self.fadedAlpha >= 0 then
            --     self.fadedAlpha = self.fadedAlpha - 0.1
            -- end
            self.hit = true
            self:setCollidesWithGroups(COLLISION_GROUPS.ground)
            pd.timer.new(250, removeWithDelay)
        end
        self.previousX = self.x
        self.previousY = self.y
    end
    
end

function Arrow:removeOnHit()
    local function removeWithDelay()
        self:remove()
    end
    self.hit = true
    pd.timer.new(2, removeWithDelay)
end

function Arrow:manageImages()
    local function changeImage(path, colX, colY, width, height)
        if self.y < self.groundY and self.hit == false then
            local arrowImg = gfx.image.new(path)
            self:setImage(arrowImg)
            self:setCollideRect(colX, colY, width, height)
        end
    end
    local function fadeOut()
        self:remove()
    end
    if self.y > self.groundY then
        if self.grounded == false and self.hit == false then
            pd.timer.new(250, fadeOut)
            self.grounded = true
            GAME_OBJECT:endCombo()
        end
        local image = self:getImage():fadedImage(self.fadedAlpha, 1)
        self:setImage(image)
        -- if self.fadedAlpha >= 0 then
        --     self.fadedAlpha = self.fadedAlpha - 0.1
        -- end
        self:setCollidesWithGroups(COLLISION_GROUPS.ground)
    end
    if self.x >= 30 then
        self:setVisible(true)
    end
    if self.spriteAnimator ~= nil then
        if self.arrowTiming == true then
            self.arrowTiming = false
            self.animationTimers = self.spriteAnimator.durationTotals
            pd.timer.new(
                self.animationTimers[2] - 4*self.animationTimers[1],
                changeImage,
                self.posOneCollidePath,
                self.posOneCollideRect[1],
                self.posOneCollideRect[2],
                self.posOneCollideRect[3],
                self.posOneCollideRect[4]
            )
            pd.timer.new(
                self.animationTimers[2] - self.animationTimers[1] - self.animationTimers[1],
                changeImage,
                self.posTwoCollidePath,
                self.posTwoCollideRect[1],
                self.posTwoCollideRect[2],
                self.posTwoCollideRect[3],
                self.posTwoCollideRect[4]
            )
            pd.timer.new(
                self.animationTimers[2],
                changeImage,
                self.posThreeCollidePath,
                self.posThreeCollideRect[1],
                self.posThreeCollideRect[2],
                self.posThreeCollideRect[3],
                self.posThreeCollideRect[4]
            )
        end
    end
end

function Arrow:setPower()
    local power = self.chargeTimer.timeLeft
    local powerLvl = 1 - power/self.fullTime
    self.arrowPower = powerLvl * self.maxPower + 10
end

function Arrow:fire()
    self.spriteAnimator = self.fireArrow(self, self.arrowPower, self.currentY)
    self:setAnimator(self.spriteAnimator, true, true)
end

function Arrow:collisionResponse(other)
    return "overlap"
end
