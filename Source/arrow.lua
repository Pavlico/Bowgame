import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
-- Images are immutable and shared by all arrows. Loading them per projectile (or
-- on every animation phase) creates avoidable disk lookups and garbage.
local arrowImages = {
    normal = gfx.image.new("images/hero/arrow"),
    shallow = gfx.image.new("images/hero/arrow30"),
    medium = gfx.image.new("images/hero/arrow45"),
    steep = gfx.image.new("images/hero/arrow90")
}
local invertedArrowImages = {
    normal = arrowImages.normal:invertedImage(),
    shallow = arrowImages.shallow:invertedImage(),
    medium = arrowImages.medium:invertedImage(),
    steep = arrowImages.steep:invertedImage()
}
local invertedByBaseImage = {
    [arrowImages.normal] = invertedArrowImages.normal,
    [arrowImages.shallow] = invertedArrowImages.shallow,
    [arrowImages.medium] = invertedArrowImages.medium,
    [arrowImages.steep] = invertedArrowImages.steep
}
local GOLD_ARROW_BLINK_MS = 100


class('Arrow').extends(gfx.sprite)
function Arrow:init(y)
    Arrow.super.init(self)
    local arrowImg = arrowImages.normal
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
    self.minPower = 1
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
    self.isGoldArrow = false
    self.goldCoinValue = 0
    self.goldBlinkVisible = false
    self.goldBlinkTimer = nil
    self.currentBaseImage = arrowImg
    self:setArrowImage(arrowImg)
    self:setCollideRect(10, 0, 15, 10)
    self:setTag(HERO_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.ground, COLLISION_GROUPS.buttons})
    self:setVisible(false)
end

function Arrow:setArrowImage(image)
    self.currentBaseImage = image
    local displayImage = image
    if self.goldBlinkVisible then
        displayImage = invertedByBaseImage[image] or image
    end
    self:setImage(displayImage)
end

function Arrow:setGoldBlinkVisible(visible)
    self.goldBlinkVisible = visible
    if self.currentBaseImage then
        local displayImage = self.currentBaseImage
        if self.goldBlinkVisible then
            displayImage = invertedByBaseImage[self.currentBaseImage] or self.currentBaseImage
        end
        self:setImage(displayImage)
    end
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
        -- if self.arrowPower >= self.minPower then
            self:fire()
        -- end
    end
    self:manageImages()
    self:manageGoldBlink()
    -- self:removeOnHit()
    self:removeWhenStop()
end

function Arrow:manageGoldBlink()
    local shouldBlink = self.isGoldArrow == true and self.arrowFired == true and self.hit == false
    if shouldBlink == false then
        if self.goldBlinkTimer then
            self.goldBlinkTimer:remove()
            self.goldBlinkTimer = nil
        end
        if self.goldBlinkVisible then
            self:setGoldBlinkVisible(false)
        end
        return
    end

    if self.goldBlinkTimer == nil then
        local self_ = self
        self:setGoldBlinkVisible(true)
        self.goldBlinkTimer = pd.timer.keyRepeatTimerWithDelay(GOLD_ARROW_BLINK_MS, GOLD_ARROW_BLINK_MS, function()
            self_:setGoldBlinkVisible(not self_.goldBlinkVisible)
        end)
    end
end

function Arrow:removeWhenStop()
    if self.arrowFired == true and self.grounded == false then
        if self.previousX == self.x and self.previousY == self.y then
            if self.stopTimerSet ~= true then
                self.stopTimerSet = true
                self:setImage(self:getImage():fadedImage(0.5, 1))
                self.hit = true
                self:explode()
                self:setCollidesWithGroups(COLLISION_GROUPS.ground)
                local function removeWithDelay()
                    self:remove()
                end
                pd.timer.new(250, removeWithDelay)
            end
        end
        self.previousX = self.x
        self.previousY = self.y
    end
end

function Arrow:explode()
    if self.bombRadius == nil or self.exploded then return end
    self.exploded = true
    local x, y, radius = self.x, self.y, self.bombRadius
    -- When the arrow hits an enemy, the explosion is centered on that enemy.
    local ax, ay, aw, ah = self:getBounds()
    local best, bestDist
    local nearby = gfx.sprite.querySpritesInRect(ax, ay, aw, ah)
    for i = 1, #nearby do
        local s = nearby[i]
        local r = s:getCollideRect()
        if s ~= self and s.health ~= nil and r ~= nil then
            local sx, sy = s:getBounds()
            local cx, cy = sx + r.x + r.width / 2, sy + r.y + r.height / 2
            local d = (cx - x) ^ 2 + (cy - y) ^ 2
            if bestDist == nil or d < bestDist then
                best, bestDist = {cx, cy}, d
            end
        end
    end
    if best then x, y = best[1], best[2] end
    -- Wait a moment so the enemy hit directly is already immune to damage.
    pd.timer.new(20, function()
        BombShot.explode(x, y, radius)
    end)
end

function Arrow:removeOnHit()
    self:explode()
    local function removeWithDelay()
        self:remove()
    end
    self.hit = true
    pd.timer.new(2, removeWithDelay)
end

function Arrow:manageImages()
    local function changeImage(path, colX, colY, width, height)
        if self.y < self.groundY and self.hit == false then
            local arrowImg = path == self.posOneCollidePath and arrowImages.shallow or
                (path == self.posTwoCollidePath and arrowImages.medium or arrowImages.steep)
            self:setArrowImage(arrowImg)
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
            self:explode()
            GAME_OBJECT:endCombo()
        end
        if self.grounded == false then
            self:setImage(self:getImage():fadedImage(0.5, 1))
        end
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

function Arrow:remove()
    if self.goldBlinkTimer then
        self.goldBlinkTimer:remove()
        self.goldBlinkTimer = nil
    end
    Arrow.super.remove(self)
end

function Arrow:setPower()
    local power = self.chargeTimer.timeLeft
    local powerLvl = 1 - power/self.fullTime
    self.arrowPower = powerLvl * self.maxPower +2
end

function Arrow:fire()
    self.spriteAnimator = self.fireArrow(self, self.arrowPower, self.currentY)
    self:setAnimator(self.spriteAnimator, true, true)
end

function Arrow:collisionResponse(other)
    return "overlap"
end
