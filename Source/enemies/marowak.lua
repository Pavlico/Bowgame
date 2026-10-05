import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate

local function copyFrames(imageTable, startFrame, endFrame)
    local results = {}
    for index = startFrame, endFrame do
        results[#results + 1] = imageTable[index]
    end
    return results
end

local function clamp(value, minValue, maxValue)
    if value < minValue then return minValue end
    if value > maxValue then return maxValue end
    return value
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

local function randomSpawnPoint()
    return math.random(200, 350), math.random(150, 250)
end

local marowakImageTable, _ = gfx.imagetable.new("images/enemies/marowak/marowak-table-64-64")
local marowakIdleTable = copyFrames(marowakImageTable, 1, 2)
local marowakThrowTable = copyFrames(marowakImageTable, 3, 7)
local marowakReturnTable = copyFrames(marowakImageTable, 8, 9)
local marowakRunTable = copyFrames(marowakImageTable, 10, 12)
local marowakDeathTable = copyFrames(marowakImageTable, 13, 14)
local marowakBoomerangTable = copyFrames(marowakImageTable, 15, 18)

local marowakIdleAnimation = gfx.animation.loop.new(220, marowakIdleTable)
local marowakThrowAnimation = gfx.animation.loop.new(90, marowakThrowTable)
local marowakReturnAnimation = gfx.animation.loop.new(140, marowakReturnTable)
local marowakRunAnimation = gfx.animation.loop.new(90, marowakRunTable)
local marowakDeathAnimation = gfx.animation.loop.new(120, marowakDeathTable)
local marowakBoomerangAnimation = gfx.animation.loop.new(70, marowakBoomerangTable)

marowakThrowAnimation.shouldLoop = false
marowakRunAnimation.shouldLoop = false
marowakDeathAnimation.shouldLoop = false

class('Marowak').extends(DefaultEnemy)
function Marowak:init(speed, y, pattern, health, attackSpeed, attackReload)
    local startX, startY = randomSpawnPoint()

    Marowak.super.init(self, 0, startY, health or 4, attackSpeed, attackReload)

    self.spawnX = startX
    self.spawnY = startY
    self.startX = startX
    self.startY = startY
    self:moveTo(startX, startY)

    self.deathAnimation = marowakDeathAnimation
    self.idleAnimation = marowakIdleAnimation
    self.throwAnimation = marowakThrowAnimation
    self.returnAnimation = marowakReturnAnimation
    self.runAnimation = marowakRunAnimation
    self.currentAnimation = self.idleAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1

    self.state = "idle"
    self.idleFramesRemaining = 180
    self.returnTargetX = nil
    self.returnTargetY = nil
    self.projectile = nil
    self.returnSpeed = 2.8
    self.returnCatchStartDistance = 10
    self.returnCatchSnapFrameOffset = 1
    self.returnSnapDelay = 90
    self.postThrowVisibleFrames = 15
    self.postCatchVisibleFrames = 15
    self.visibilityHoldFramesRemaining = nil
    self.returnLandingTriggered = false
    self.returnSnapTimer = nil
    self.respawnFramesRemaining = nil
    self.projectileDamage = 1
    self.scoreValue = 3
    self.dmg = 1
    self:setTag(ENEMY_TAG)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.projectiles})
    self:setCollideRect(18, 20, 28, 28)
    self:setZIndex(1002)
end

function Marowak:triggerDeath()
    self.state = "dead"
    if self.projectile then
        self.projectile:remove()
        self.projectile = nil
    end
    if self.returnSnapTimer then
        self.returnSnapTimer:remove()
        self.returnSnapTimer = nil
    end
    self:setVisible(true)
    Marowak.super.triggerDeath(self)
end

function Marowak:manageDamage()
    if self.state == "hidden" or self.state == "dead" then
        return
    end
    DefaultEnemy.manageDamage(self)
end

function Marowak:spawnBoomerang()
    if self.projectile or self.health <= 0 then
        return
    end

    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local targetX = ladder and ladder.x or (self.x - 120)
    local targetY = ladder and ladder.y or self.y
    self.returnTargetX, self.returnTargetY = randomSpawnPoint()
    self.returnLandingTriggered = false
    self.projectile = MarowakBoomerang(self, self.x + 10, self.y, targetX, targetY,
        self.returnTargetX, self.returnTargetY, marowakBoomerangAnimation, self.projectileDamage)
end

function Marowak:startThrow()
    if self.health <= 0 or self.state ~= "idle" then
        return
    end

    self.state = "throw"
    self.currentAnimation = self.throwAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    self:setVisible(true)
    self:setCollideRect(18, 20, 28, 28)
end

function Marowak:hideAfterThrow()
    if self.state ~= "throw" then
        return
    end

    self.state = "throw_hold"
    self.visibilityHoldFramesRemaining = self.postThrowVisibleFrames or 15
end

function Marowak:startReturnPhase(targetX, targetY)
    if self.health <= 0 or self.state == "dead" then
        return
    end

    self.returnTargetX = targetX
    self.returnTargetY = targetY -20
    self.state = "returning"
    self:setVisible(true)
    self.currentAnimation = self.returnAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    self.returnLandingTriggered = false
    self.visibilityHoldFramesRemaining = nil
    self:setCollideRect(18, 20, 28, 28)
    self:moveTo(targetX, targetY -20)
end

function Marowak:triggerReturnLanding()
    if self.returnLandingTriggered or self.state ~= "returning" then
        return
    end

    self.returnLandingTriggered = true
    self.currentAnimation = self.runAnimation
    if self.currentAnimation then
        self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    end

    if self.returnSnapTimer then
        self.returnSnapTimer:remove()
        self.returnSnapTimer = nil
    end
end

function Marowak:updateReturnPhase()
    if not self.returnTargetX or not self.returnTargetY then
        return
    end

    if self.currentAnimation then
        self:setImage(self.currentAnimation:image())
    end
end

function Marowak:finishReturnPhase()
    if self.health <= 0 or self.state == "dead" then
        return
    end

    self.state = "catch_hold"
    self.returnLandingTriggered = false
    if self.returnSnapTimer then
        self.returnSnapTimer:remove()
        self.returnSnapTimer = nil
    end
    self.visibilityHoldFramesRemaining = self.postCatchVisibleFrames or 15
    self:setVisible(true)
    self:setCollideRect(18, 20, 28, 28)
    self.projectile = nil
    self.respawnFramesRemaining = nil
end

function Marowak:respawnAndThrow()
    if self.health <= 0 or self.state == "dead" then
        return
    end

    local startX, startY = randomSpawnPoint()
    self:moveTo(startX, startY)
    self.state = "idle"
    self.currentAnimation = self.idleAnimation
    self.currentAnimation.frame = self.currentAnimation.startFrame or 1
    self.idleFramesRemaining = 180
    self.respawnFramesRemaining = nil
    self:setVisible(true)
    self:setCollideRect(18, 20, 28, 28)
end

function Marowak:update()
    Marowak.super.update(self)

    if self.health <= 0 then
        return
    end

    if self:watchForEndGame() then
        if self.projectile then
            self.projectile:remove()
            self.projectile = nil
        end
        return
    end

    if self:watchForTimeStop() then
        return
    end

    if self.state == "idle" then
        self:setVisible(true)
        self.currentAnimation = self.idleAnimation
        self.idleFramesRemaining = math.max(0, (self.idleFramesRemaining or 180) - 1)
        if self.currentAnimation then
            self:setImage(self.currentAnimation:image())
        end
        if self.idleFramesRemaining <= 0 then
            self:startThrow()
        end
    elseif self.state == "throw" then
        self:setVisible(true)
        if self.currentAnimation then
            self:setImage(self.currentAnimation:image())
            if self.currentAnimation.frame ~= nil and self.currentAnimation.frame >= self.currentAnimation.endFrame then
                self:spawnBoomerang()
                self:hideAfterThrow()
            end
        end
    elseif self.state == "throw_hold" then
        self:setVisible(true)
        if self.currentAnimation then
            self:setImage(self.currentAnimation:image())
        end
        self.visibilityHoldFramesRemaining = math.max(0, (self.visibilityHoldFramesRemaining or 0) - 1)
        if self.visibilityHoldFramesRemaining <= 0 then
            self.state = "hidden"
            self.currentAnimation = nil
            self:setVisible(false)
            self:clearCollideRect()
            self.visibilityHoldFramesRemaining = nil
        end
    elseif self.state == "hidden" then
        self:setVisible(false)
        if self.respawnFramesRemaining ~= nil then
            self.respawnFramesRemaining = math.max(0, self.respawnFramesRemaining - 1)
            if self.respawnFramesRemaining <= 0 then
                self:respawnAndThrow()
            end
        end
    elseif self.state == "returning" then
        self:setVisible(true)
        self:updateReturnPhase()
    elseif self.state == "catch_hold" then
        self:setVisible(true)
        if self.currentAnimation then
            self:setImage(self.currentAnimation:image())
        end
        self.visibilityHoldFramesRemaining = math.max(0, (self.visibilityHoldFramesRemaining or 0) - 1)
        if self.visibilityHoldFramesRemaining <= 0 then
            self.state = "hidden"
            self.currentAnimation = nil
            self:setVisible(false)
            self:clearCollideRect()
            self.visibilityHoldFramesRemaining = nil
            self.respawnFramesRemaining = 180
        end
    elseif self.state == "dead" then
        self:setVisible(true)
        if self.currentAnimation then
            self:setImage(self.currentAnimation:image())
        end
    end

    if self.state ~= "hidden" and self.state ~= "dead" then
        self:manageDamage()
    end
end

class('MarowakBoomerang').extends(gfx.sprite)
function MarowakBoomerang:init(owner, startX, startY, outTargetX, outTargetY, returnTargetX, returnTargetY, animation, damage)
    MarowakBoomerang.super.init(self)
    self.owner = owner
    self.startX = startX
    self.startY = startY
    self.outTargetX = outTargetX
    self.outTargetY = outTargetY
    self.returnTargetX = returnTargetX
    self.returnTargetY = returnTargetY
    self.damage = damage or 1
    self.currentAnimation = animation or marowakBoomerangAnimation
    self.phase = "out"
    self.phaseFrame = 0
    self.outDistance = math.sqrt((self.outTargetX - self.startX) * (self.outTargetX - self.startX) +
        (self.outTargetY - self.startY) * (self.outTargetY - self.startY))
    self.returnDistance = math.sqrt((self.returnTargetX - self.outTargetX) * (self.returnTargetX - self.outTargetX) +
        (self.returnTargetY - self.outTargetY) * (self.returnTargetY - self.outTargetY))
    self.outFrames = math.max(18, math.floor(self.outDistance / 7))
    self.returnFrames = math.max(18, math.floor(self.returnDistance / 7))
    self.arcHeight = math.min(60, math.max(20, math.floor(self.outDistance / 4)))
    self:setTag(ENEMY_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({})
    self:setZIndex(1003)
    self:setImage(self.currentAnimation:image())
    self:moveTo(startX, startY)
    self:setVisible(true)
    self:add()
end

function MarowakBoomerang:update()
    MarowakBoomerang.super.update(self)

    if GAME_OBJECT and GAME_OBJECT.enemiesStop then
        return
    end

    if not self.owner or self.owner.health <= 0 then
        self:remove()
        return
    end

    if self.currentAnimation then
        self:setImage(self.currentAnimation:image())
    end

    self.phaseFrame = self.phaseFrame + 1

    if self.phase == "out" then
        local progress = clamp(self.phaseFrame / self.outFrames, 0, 1)
        local x = self.startX + (self.outTargetX - self.startX) * progress
        local y = self.startY + (self.outTargetY - self.startY) * progress - math.sin(progress * math.pi) * self.arcHeight
        self:moveTo(x, y)

        if progress >= 1 then
            local ladder = GAME_OBJECT and GAME_OBJECT.ladder
            if ladder and GAME_OBJECT and GAME_OBJECT.gameEnded == false then
                ladder:applyHit(self.damage)
            end
            if self.owner then
                self.owner:startReturnPhase(self.returnTargetX, self.returnTargetY)
            end
            self.phase = "return"
            self.phaseFrame = 0
            self.startX = x
            self.startY = y
        end
    elseif self.phase == "return" then
        local progress = clamp(self.phaseFrame / self.returnFrames, 0, 1)
        local x = self.startX + (self.returnTargetX - self.startX) * progress
        local y = self.startY + (self.returnTargetY - self.startY) * progress + math.sin(progress * math.pi) * (self.arcHeight * 0.8)
        self:moveTo(x, y)

        if not self.owner then
            return
        end

        local distanceToOwner = math.sqrt((self.owner.x - x) * (self.owner.x - x) + (self.owner.y - y) * (self.owner.y - y))
        if not self.owner.returnLandingTriggered and distanceToOwner <= (self.owner.returnCatchStartDistance or 18) then
            self.owner:triggerReturnLanding()
        end

        if progress >= 1 and not self.owner.returnLandingTriggered then
            self.owner:triggerReturnLanding()
        end

        if self.owner.returnLandingTriggered then
            local currentFrame = self.owner.currentAnimation and self.owner.currentAnimation.frame
            local startFrame = self.owner.currentAnimation and self.owner.currentAnimation.startFrame or 1
            local snapFrameOffset = self.owner.returnCatchSnapFrameOffset or 1
            local snapFrame = startFrame + snapFrameOffset
            local endFrame = self.owner.currentAnimation and self.owner.currentAnimation.endFrame
            if currentFrame ~= nil and currentFrame >= snapFrame then
                self:moveTo(self.owner.x, self.owner.y)
            end
            if currentFrame ~= nil and endFrame ~= nil and currentFrame >= endFrame then
                self.owner:finishReturnPhase()
                self:remove()
                return
            end
        end
    end

    local displayWidth, displayHeight = playdate.display.getSize()
    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    if screenX < -80 or screenX > displayWidth + 80 or screenY < -80 or screenY > displayHeight + 80 then
        self:remove()
    end
end