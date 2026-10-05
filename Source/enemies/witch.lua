import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
local STATES = { move = "move", attack = "attack" }

local function copyFrames(imageTable, startFrame, endFrame)
    local results = {}
    for index = startFrame, endFrame do
        results[#results + 1] = imageTable[index]
    end
    return results
end

local function moveToward(currentX, currentY, targetX, targetY, maxStep)
    local dx = targetX - currentX
    local dy = targetY - currentY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= 0.0001 then
        return 0, 0, 0
    end
    local step = math.min(maxStep, distance)
    return (dx / distance) * step, (dy / distance) * step, distance
end

local function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh)
    return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by
end

local function bubbleOverlapsTarget(bubble, targetX, targetY, targetW, targetH)
    if not targetX or not targetY or not targetW or not targetH then
        return false
    end

    local bubbleOffsetX, bubbleOffsetY, bubbleWidth, bubbleHeight
    if bubble.size == "small" then
        bubbleOffsetX, bubbleOffsetY, bubbleWidth, bubbleHeight = 25, 25, 18, 18
    else
        bubbleOffsetX, bubbleOffsetY, bubbleWidth, bubbleHeight = 10, 10, 46, 46
    end

    return rectsOverlap(
        bubble.x + bubbleOffsetX,
        bubble.y + bubbleOffsetY,
        bubbleWidth,
        bubbleHeight,
        targetX,
        targetY,
        targetW,
        targetH
    )
end

local witchImageTable, _ = gfx.imagetable.new("images/enemies/witch/witch-table-86-86")
local witchAttackImageTable = copyFrames(witchImageTable, 1, 4)
local witchMoveImageTable = copyFrames(witchImageTable, 5, 8)
local witchDeathImageTable = copyFrames(witchImageTable, 9, 10)

local witchAttackAnimation = gfx.animation.loop.new(150, witchAttackImageTable)
local witchMoveAnimation = gfx.animation.loop.new(100, witchMoveImageTable)
local witchDeathAnimation = gfx.animation.loop.new(120, witchDeathImageTable)
witchDeathAnimation.shouldLoop = false
local witchShieldHitboxImage = gfx.image.new(86, 86, gfx.kColorClear)
local witchShieldAbsorbImageTable, _ = gfx.imagetable.new("images/enemies/warlock/warlockAbsorb")

local bubbleImageTable, _ = gfx.imagetable.new("images/enemies/witch/bubble-table-64-64")
local bubbleBigCreateTable = copyFrames(bubbleImageTable, 10, 11)
local bubbleBigPopTable = copyFrames(bubbleImageTable, 12, 13)
local bubbleBigFlightTable = copyFrames(bubbleImageTable, 14, 17)
local bubbleSmallCreateTable = copyFrames(bubbleImageTable, 1, 2)
local bubbleSmallPopTable = copyFrames(bubbleImageTable, 3, 4)
local bubbleSmallFlightTable = copyFrames(bubbleImageTable, 5, 8)

local function buildBubbleAnimations(size)
    local isSmall = size == "small"
    local creationAnimation = gfx.animation.loop.new(160, isSmall and bubbleSmallCreateTable or bubbleBigCreateTable)
    local popAnimation = gfx.animation.loop.new(80, isSmall and bubbleSmallPopTable or bubbleBigPopTable)
    local flightAnimation = gfx.animation.loop.new(100, isSmall and bubbleSmallFlightTable or bubbleBigFlightTable)
    creationAnimation.shouldLoop = false
    popAnimation.shouldLoop = false
    return creationAnimation, popAnimation, flightAnimation
end

class('Witch').extends(DefaultEnemy)
function Witch:init(speed, y, pattern, health, attackSpeed, attackReload)
    y = 347
    Witch.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.startY = y
    self.endX = 250
    self.stopX = 250

    self.deathAnimation = witchDeathAnimation
    self.moveAnimation = witchMoveAnimation
    self.attackAnimation = witchAttackAnimation
    self.currentAnimation = self.moveAnimation
    self.movingPattern = pattern or "line"
    self.scoreValue = 2
    self.dmg = 2
    self.xSpeed = 0.5
    self.frontShield = WitchFrontShield(self)
    self:setCollideRect(38, 40, 25, 25)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self:setTag(ENEMY_TAG)
    self:moveTo(300,y)
    self:add()
end

function Witch:triggerDeath()
    if self.frontShield then self.frontShield:remove() end
    Witch.super.triggerDeath(self)
end

function Witch:manageShooting()
    if self.x <= self.stopX and not self.stopped then
        self:moveTo(self.stopX, self.y)
        self.stopped = true
        self.readyToFire = true
    end

    if self.readyToFire and self.health > 0 and self.currentState == STATES.move and not self.startedFire then
        self.currentState = STATES.attack
        self.startedFire = true
        self.currentAnimation = self.attackAnimation or self.currentAnimation
        if self.attackAnimation and self.attackAnimation.frame ~= nil then
            self.attackAnimation.frame = self.attackAnimation.startFrame or 1
        end
    end

    if self.health > 0 and self.currentState == STATES.attack and self.shootTimer == nil then
        self.shootTimer = pd.timer.keyRepeatTimerWithDelay(4000, 4000, function()
            if self.health > 0 then
                self:fireBubble()
            end
        end)
    end
    if self.currentState == STATES.attack and self.health > 0 and self.attackAnimation then
        self.currentAnimation = self.attackAnimation
    end
end

function Witch:fireBubble()
    if self.health <= 0 then return end
    local targetX = (GAME_OBJECT and GAME_OBJECT.ladder and GAME_OBJECT.ladder.x) or (self.x - 120)
    local targetY = (GAME_OBJECT and GAME_OBJECT.ladder and (GAME_OBJECT.ladder.y + math.random(-15, 15))) or (self.y - 70)
    WitchBubble(self.x + 30, self.y + 55, "big", targetX, targetY)
end

function Witch:update()
    Witch.super.update(self)

    if self.xSpeed <= 0 then
        self.xSpeed = 0.8
    end

    if not self.stopped and self.x > self.stopX then
        self:moveBy(-self.xSpeed, 0)
    elseif self.stopped and self.x ~= self.stopX then
        self:moveTo(self.stopX, self.y)
    end

    if self.currentState == STATES.attack and self.health > 0 and self.attackAnimation then
        self.currentAnimation = self.attackAnimation
    end
end

class('WitchFrontShield').extends(gfx.sprite)
function WitchFrontShield:init(owner)
    WitchFrontShield.super.init(self)
    self.owner = owner
    self:setImage(witchShieldHitboxImage)
    self:setTag(ENEMY_BODY_DMG_TAG)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.projectiles})
    self:setCollideRect(5, 30, 6, 44)
    self:setVisible(true)
    self:setZIndex(1003)
    self:moveTo(owner.x, owner.y)
    self:add()
end

function WitchFrontShield:update()
    WitchFrontShield.super.update(self)
    if not self.owner or self.owner.health <= 0 then
        self:remove()
        return
    end
    self:moveTo(self.owner.x, self.owner.y)
    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        if (tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG) and other.hit == false then
            WitchShieldAbsorb(other.x, other.y, self.owner)
            other.hit = true
            if other.remove then
                other:remove()
            elseif other.removeOnHit then
                other:removeOnHit()
            end
            return
        end
    end
end

class('WitchShieldAbsorb').extends(gfx.sprite)
function WitchShieldAbsorb:init(x, y, owner)
    WitchShieldAbsorb.super.init(self)
    self.owner = owner
    self.speed = 5.5

    local absorbImage = gfx.image.new(18, 18)
    gfx.pushContext(absorbImage)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillCircleAtPoint(9, 9, 8)
    gfx.popContext()

    self:setImage(absorbImage)
    self:moveTo(x, y)
    self:setZIndex(1004)
    self:add()
end

function WitchShieldAbsorb:update()
    WitchShieldAbsorb.super.update(self)
    if not self.owner or self.owner.health <= 0 then
        self:remove()
        return
    end
    local targetX = self.owner.x - 15
    local targetY = self.owner.y
    local stepX, stepY, distance = moveToward(self.x, self.y, targetX, targetY, self.speed)
    self:moveBy(stepX, stepY)
    if distance <= self.speed then
        self:remove()
        return
    end
end

class('WitchBubble').extends(gfx.sprite)
function WitchBubble:init(x, y, size, targetX, targetY)
    WitchBubble.super.init(self)
    self.size = size or "big"
    if size ~= "small" then
        x = x - 46
        y = y - 70
    end
    self.targetX = targetX or x 
    self.targetY = targetY or y
    self.hit = false
    self.removed = false
    self.splitFinished = false
    self.creationAnimation, self.popAnimation, self.flightAnimation = buildBubbleAnimations(self.size)
    self.currentAnimation = self.creationAnimation
    self.currentAnimation.frame = self.creationAnimation.startFrame or 1
    self.state = "creating"
    self.maxRise = self.size == "small" and 30 or math.random(30, 70)
    self.peakY = y - self.maxRise
    self.moveSpeed = 1
    self.dmg = self.size == "small" and 1 or 2
    self.prevX = 0
    self.prevY = 0
    self:setImage(self.currentAnimation:image())
    self:moveTo(x, y)
    self:setTag(ENEMY_DESTROYABLE_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.destroyable_projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.ladder, COLLISION_GROUPS.tower, COLLISION_GROUPS.aeon_shield})
    if self.size == "small" then
        self:setCollideRect(17, 30, 22, 20)
    else
        self:setCollideRect(11, 10, 44, 44)
    end
    self:setZIndex(1001)
    self:add()
end

function WitchBubble:impactTarget(target)
    if self.hit then
        if not self.removed then
            self:pop(false)
        end
        return
    end
    local bubbleDmg = self.dmg or 0
    self:pop(false)
    if bubbleDmg <= 0 then
        return
    end

    local tag = target and target.getTag and target:getTag() or nil
    if (tag == LADDER_TAG or (GAME_OBJECT and target == GAME_OBJECT.ladder)) and target and target.applyHit then
        target:applyHit(bubbleDmg)
        return
    end
    if (tag == TOWER_TAG or (GAME_OBJECT and target == GAME_OBJECT.tower)) and GAME_OBJECT and GAME_OBJECT.tower then
        GAME_OBJECT.tower:dealDmg(bubbleDmg)
        return
    end

    if target and target.dealDmg then
        target:dealDmg(bubbleDmg)
        return
    end
end

function WitchBubble:update()
    WitchBubble.super.update(self)

    if self.hit and not self.removed then
        print("WitchBubble hit and not removed")
        self.hit = false
        self:pop(false)
        return
    end

    if self.removed and self.currentAnimation == self.popAnimation and self.popAnimation and self.popAnimation.frame ~= nil and self.popAnimation.endFrame ~= nil and self.popAnimation.frame >= self.popAnimation.endFrame then
        print("WitchBubble removed and pop animation finished")
        self:remove()
        return
    end
    
    local towerOverlap = nil
    local ladderOverlap = nil
    if self.state ~= "creating" then
    self.prevX = self.x
    self.prevY = self.y
    end
    local overlaps = self:overlappingSprites()
    for i = 1, #overlaps do
        local other = overlaps[i]
        local tag = other:getTag()
        if (tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG) and other.hit == false then
            if self.size == "small" and self.state == "creating" then
                goto continueOverlap
            end
            self:pop(true)
            return
        end
        if tag == TOWER_TAG then
            towerOverlap = other
        elseif tag == LADDER_TAG then
            ladderOverlap = other
        end
        ::continueOverlap::
    end

    if towerOverlap then
        self:impactTarget(towerOverlap)
        return
    end
    if ladderOverlap then
        self:impactTarget(ladderOverlap)
        return
    end

    if self.state == "creating" then
        if self.currentAnimation and self.currentAnimation.frame ~= nil and self.currentAnimation.frame >= self.currentAnimation.endFrame then
            self.currentAnimation = self.flightAnimation
            self.currentAnimation.frame = self.currentAnimation.startFrame or 1
            self.state = "flight"
        end
    end

    if self.state == "flight" and not self.hit then
        if self.size == "big" then
            if self.y > self.peakY then
                self:moveBy(-0.1, -self.moveSpeed)
            else
                self:moveBy(-self.moveSpeed, -0.7)
            end
        else
            local stepX, stepY, distance = moveToward(self.x, self.y, self.targetX, self.targetY, 1.1)
            self:moveBy(stepX, stepY)
        end
    end

    if self.currentAnimation and self.currentAnimation.imageTable and self.currentAnimation.frame ~= nil then
        self:setImage(self.currentAnimation:image())
    end

    if self.hit == false then
        local tower = GAME_OBJECT and GAME_OBJECT.tower
        local ladder = GAME_OBJECT and GAME_OBJECT.ladder
        local towerHit = tower and bubbleOverlapsTarget(self, tower.x, tower.y + 30, 17, 355)
        local ladderHit = ladder and bubbleOverlapsTarget(self, ladder.x, ladder.y + 30, 17, 355)
        if towerHit then
            self:impactTarget(tower)
            return
        end
        if ladderHit then
            self:impactTarget(ladder)
            return
        end
    end
end

function WitchBubble:pop(shouldSplit)
    if self.hit then
        return
    end

    self.hit = true
    self.removed = true
    self:clearCollideRect()
    self.currentAnimation = self.popAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    self:setImage(self.currentAnimation:image())

    if self.size == "big" and shouldSplit ~= false and not self.splitFinished then
        self.splitFinished = true
        local leftTargetX = (GAME_OBJECT and GAME_OBJECT.ladder and GAME_OBJECT.ladder.x) or (self.x - 80)
        local leftTargetY = self.y - 50
        local rightTargetY = self.y + 50
        WitchBubble(self.x, self.y -15, "small", leftTargetX, leftTargetY, "up")
        WitchBubble(self.x, self.y -11, "small", leftTargetX, rightTargetY, "down")
    end

    local function removeBubble()
        self:remove()
    end
    if self.removeTimer then
        self.removeTimer:remove()
    end
    self.removeTimer = pd.timer.new(80 * (self.popAnimation.endFrame or 2), removeBubble)
end

class('WitchBubbleSplit').extends(WitchBubble)
function WitchBubbleSplit:init(x, y, size, targetX, targetY, direction)
    WitchBubbleSplit.super.init(self, x, y, size, targetX, targetY)
    self.direction = direction or "up"
    self.targetY = direction == "up" and (self.y - 50) or (self.y + 50)
    self.peakY = nil
    self.state = "flight"
    self.currentAnimation = self.flightAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
end
