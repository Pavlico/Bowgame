import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
-- Images are immutable and shared by all arrows. Loading them per projectile (or
-- on every animation phase) creates avoidable disk lookups and garbage.
local arrowImages = {
    normal = gfx.image.new("images/hero/arrow")
}
local invertedArrowImage = arrowImages.normal:invertedImage()
local GOLD_ARROW_BLINK_MS = 100
local CURVED_ANGLE_COUNT = 12
local CURVED_ANGLE_STEP = 15
local CURVED_CRANK_STEP = 30
local RICOCHET_AIM_TIME_MS = 2000
local ARROW_HITBOX_LENGTH_RATIO = 0.35
local ARROW_HITBOX_SIZE_MULTIPLIER = 1.2


class('Arrow').extends(gfx.sprite)
function Arrow:init(y)
    Arrow.super.init(self)
    local arrowImg = arrowImages.normal
    self.arrowLoad = true
    self.arrowFired = false
    self.arrowFlying = false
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
    self.curvedArrow = false
    self.curvedLevel = 0
    self.curvedSpeedX = 0
    self.curvedSpeedY = 0
    self.curvedAngleIndex = 6
    self.curvedCrankRemainder = 0
    self.hitEnemies = {}
    self.flightAngle = 0
    self.previousFlightX = nil
    self.previousFlightY = nil
    self.currentBaseImage = arrowImg
    self:setArrowImage(arrowImg)
    self:setFlightAngle(0)
    self:setTag(HERO_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.ground, COLLISION_GROUPS.buttons})
    self:setVisible(false)
end

function Arrow:setArrowImage(image)
    self.currentBaseImage = image
    local displayImage = image
    if self.goldBlinkVisible then
        displayImage = invertedArrowImage
    end
    self:setImage(displayImage)
end

function Arrow:setGoldBlinkVisible(visible)
    self.goldBlinkVisible = visible
    if self.currentBaseImage then
        local displayImage = self.currentBaseImage
        if self.goldBlinkVisible then
            displayImage = invertedArrowImage
        end
        self:setImage(displayImage)
    end
end

function Arrow:updateArrowCollisionRect()
    local imageWidth, imageHeight = self.currentBaseImage:getSize()
    local angle = math.rad(self.flightAngle or 0)
    local hitboxLength = math.max(3, imageWidth * ARROW_HITBOX_LENGTH_RATIO) * ARROW_HITBOX_SIZE_MULTIPLIER
    local hitboxThickness = math.max(3, imageHeight * 0.4) * ARROW_HITBOX_SIZE_MULTIPLIER
    local hitboxCenter = (imageWidth - hitboxLength) / 2
    local centerOffsetX = math.cos(angle) * hitboxCenter
    local centerOffsetY = math.sin(angle) * hitboxCenter
    local absCos = math.abs(math.cos(angle))
    local absSin = math.abs(math.sin(angle))
    local rotatedImageWidth = absCos * imageWidth + absSin * imageHeight
    local rotatedImageHeight = absSin * imageWidth + absCos * imageHeight
    local hitboxWidth = absCos * hitboxLength + absSin * hitboxThickness
    local hitboxHeight = absSin * hitboxLength + absCos * hitboxThickness
    local left = rotatedImageWidth / 2 + centerOffsetX - hitboxWidth / 2
    local top = rotatedImageHeight / 2 + centerOffsetY - hitboxHeight / 2

    self:setCollideRect(left, top, hitboxWidth, hitboxHeight)
end

function Arrow:setFlightAngle(angle)
    self.flightAngle = angle
    self:setRotation(angle, 1, 1)
    self:updateArrowCollisionRect()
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
    if self.ricochetFlight then
        self:updateRicochetFlight()
        return
    end
    local fireButton = self.fireButton or pd.kButtonB
    if self.arrowFired == false and pd.buttonIsPressed(fireButton)
        and GAME_OBJECT.hero.charged == true and GAME_OBJECT.pause == false then
        if self.chargeTimer == nil then
            self.chargeTimer = pd.timer.new(self.fullTime)
        end
        self.charged = true
    end
    if pd.buttonJustReleased(fireButton) and GAME_OBJECT.tower.hp > 0
        and self.arrowFired == false and self.charged == true then
        self.arrowFired = true
        self.charged = false
        self:setPower()
        -- if self.arrowPower >= self.minPower then
            self:fire()
        -- end
    end
    if self.curvedArrow and self.arrowFired then
        self:updateCurvedFlight()
    elseif self.arrowFired then
        self:updateFlightAngle()
    end
    self:manageImages()
    self:manageGoldBlink()
    -- self:removeOnHit()
    self:removeWhenStop()
end

function Arrow:updateFlightAngle()
    if self.previousFlightX ~= nil then
        local dx = self.x - self.previousFlightX
        local dy = self.y - self.previousFlightY
        if dx ~= 0 or dy ~= 0 then
            self:setFlightAngle(math.deg(math.atan2(dy, dx)))
        end
    end
    self.previousFlightX = self.x
    self.previousFlightY = self.y
end

function Arrow:beginRicochetAim(enemy)
    if enemy == nil or self.specialKind ~= "ricochet" or self.ricochetTriggered then return end
    local level = self.ricochetLevel or 0
    if level <= 0 then return end

    self.ricochetTriggered = true
    local enemyX, enemyY, enemyWidth, enemyHeight = enemy:getBounds()
    RicochetAimIndicator(
        enemyX + enemyWidth / 2,
        enemyY + enemyHeight / 2,
        level,
        enemy
    )
end

function Arrow:updateRicochetFlight()
    if self.grounded then
        return
    end

    if GAME_OBJECT.pause == false then
        local now = pd.getCurrentTimeMilliseconds()
        local elapsed = math.min(now - self.ricochetLastTime, 50)
        self.ricochetLastTime = now
        self:moveBy(self.ricochetSpeedX * elapsed / 1000, self.ricochetSpeedY * elapsed / 1000)
    else
        self.ricochetLastTime = pd.getCurrentTimeMilliseconds()
    end
    self:updateArrowCollisionRect()
    self:manageImages()
    if self.grounded then
        return
    end

    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    local screenWidth, screenHeight = pd.display.getSize()
    if screenX > screenWidth + 24 or screenX < -24
        or screenY > screenHeight + 24 or screenY < -24 then
        self:remove()
    end
end

function Arrow.createRicochetFlight(x, y, angle, level, firstEnemy)
    local arrow = Arrow(y)
    local radians = math.rad(angle)
    local speed = 1000 / arrow.travelTimeMultiplayer
    arrow.ricochetFlight = true
    arrow.ricochetRemaining = level
    arrow.ricochetSpeedX = math.cos(radians) * speed
    arrow.ricochetSpeedY = math.sin(radians) * speed
    arrow.ricochetLastTime = pd.getCurrentTimeMilliseconds()
    arrow.hitEnemies = {[firstEnemy] = true}
    arrow.spriteAnimator = nil
    arrow:setArrowImage(arrowImages.normal)
    arrow:setTag(HERO_PROJECTILE_TAG)
    arrow:setGroups(COLLISION_GROUPS.arrow)
    arrow:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    arrow:setFlightAngle(angle)
    arrow:setZIndex(1003)
    arrow:moveTo(x, y)
    arrow:setVisible(true)
    arrow:add()
    return arrow
end

function Arrow:updateCurvedFlight()
    if self.grounded then
        return
    end

    if GAME_OBJECT.pause == false then
        local crankChange = pd.getCrankChange()
        self.curvedCrankRemainder = self.curvedCrankRemainder + crankChange
        while self.curvedCrankRemainder >= CURVED_CRANK_STEP do
            self.curvedAngleIndex = math.min(CURVED_ANGLE_COUNT, self.curvedAngleIndex + 1)
            self.curvedCrankRemainder = self.curvedCrankRemainder - CURVED_CRANK_STEP
        end
        while self.curvedCrankRemainder <= -CURVED_CRANK_STEP do
            self.curvedAngleIndex = math.max(1, self.curvedAngleIndex - 1)
            self.curvedCrankRemainder = self.curvedCrankRemainder + CURVED_CRANK_STEP
        end
        local angle = math.rad((self.curvedAngleIndex - 6.5) * CURVED_ANGLE_STEP)
        self.curvedSpeedX = math.cos(angle) * 6.5
        self.curvedSpeedY = math.sin(angle) * 6.5
        self:moveBy(self.curvedSpeedX, self.curvedSpeedY)
        self:setFlightAngle(math.deg(angle))
    end

    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    local screenWidth, screenHeight = pd.display.getSize()
    if screenX > screenWidth + 24 or screenX < -24
        or screenY > screenHeight + 24 or screenY < -24 then
        self:remove()
    end
end

function Arrow:canDamageEnemy(enemy)
    if self.ricochetFlight then
        return self.ricochetRemaining > 0 and self.hitEnemies[enemy] ~= true
    end
    if self.curvedArrow and self.curvedLevel >= 2 then
        return self.hitEnemies[enemy] ~= true
    end
    return not self.hit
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

function Arrow:removeOnHit(enemy)
    if self.ricochetFlight then
        if enemy == nil then
            self:remove()
            return
        end
        self.hitEnemies[enemy] = true
        self.ricochetRemaining = self.ricochetRemaining - 1
        if self.ricochetRemaining <= 0 then
            self:remove()
            return
        end

        local arrowX, arrowY, arrowWidth, arrowHeight = self:getBounds()
        local enemyX, enemyY, enemyWidth, enemyHeight = enemy:getBounds()
        local overlapX = math.min(arrowX + arrowWidth, enemyX + enemyWidth) - math.max(arrowX, enemyX)
        local overlapY = math.min(arrowY + arrowHeight, enemyY + enemyHeight) - math.max(arrowY, enemyY)
        if overlapX <= overlapY then
            self.ricochetSpeedX = -self.ricochetSpeedX
        else
            self.ricochetSpeedY = -self.ricochetSpeedY
        end
        self:setFlightAngle(math.deg(math.atan2(self.ricochetSpeedY, self.ricochetSpeedX)))
        return
    end

    self:beginRicochetAim(enemy)
    if self.curvedArrow and self.curvedLevel >= 2 and enemy ~= nil then
        self.hitEnemies[enemy] = true
        return
    end
    self:explode()
    local function removeWithDelay()
        self:remove()
    end
    self.hit = true
    pd.timer.new(2, removeWithDelay)
end

function Arrow:manageImages()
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
    if self.specialKind == "curved" then
        self.curvedArrow = true
        self.curvedSpeedX = 6.5
        self.curvedSpeedY = 0
        self.curvedAngleIndex = 6
        self.curvedCrankRemainder = 0
        self.hitEnemies = {}
        self.spriteAnimator = nil
        self:moveTo(self.fireX, self.currentY)
        self:setVisible(true)
        self:setFlightAngle(0)
    else
        self.previousFlightX = nil
        self.previousFlightY = nil
        self:setFlightAngle(0)
        self.spriteAnimator = self.fireArrow(self, self.arrowPower, self.currentY)
        self:setAnimator(self.spriteAnimator, true, true)
    end
end

function Arrow:collisionResponse(other)
    return "overlap"
end

local function makeRicochetIndicatorImage()
    local image = gfx.image.new(64, 64)
    gfx.pushContext(image)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillTriangle(56, 32, 8, 20, 8, 44)
    gfx.setColor(gfx.kColorBlack)
    gfx.setLineWidth(4)
    gfx.drawTriangle(56, 32, 8, 20, 8, 44)
    gfx.popContext()
    gfx.setLineWidth(1)
    return image
end

local ricochetIndicatorImage = makeRicochetIndicatorImage()
local activeRicochetIndicators = {}
class('RicochetAimIndicator').extends(gfx.sprite)
function RicochetAimIndicator:init(x, y, level, firstEnemy)
    RicochetAimIndicator.super.init(self)
    self.level = level
    self.firstEnemy = firstEnemy
    self.angle = 0
    self.elapsed = 0
    self.lastUpdateTime = pd.getCurrentTimeMilliseconds()
    self:setImage(ricochetIndicatorImage)
    self:setZIndex(1100)
    self:moveTo(x, y)
    self:add()
    activeRicochetIndicators[self] = true
end

function RicochetAimIndicator.removeAll()
    for indicator in pairs(activeRicochetIndicators) do
        indicator:remove()
    end
end

function RicochetAimIndicator:remove()
    activeRicochetIndicators[self] = nil
    RicochetAimIndicator.super.remove(self)
end

function RicochetAimIndicator:update()
    RicochetAimIndicator.super.update(self)
    if GAME_OBJECT.gameEnded or GAME_OBJECT.lvlEnded then
        self:remove()
        return
    end

    local now = pd.getCurrentTimeMilliseconds()
    if GAME_OBJECT.pause == false then
        self.elapsed = self.elapsed + math.max(0, now - self.lastUpdateTime)
        self.angle = (self.angle + pd.getCrankChange()) % 360
        self:setRotation(self.angle)
    end
    self.lastUpdateTime = now

    if self.elapsed >= RICOCHET_AIM_TIME_MS then
        Arrow.createRicochetFlight(self.x, self.y, self.angle, self.level, self.firstEnemy)
        self:remove()
    end
end
