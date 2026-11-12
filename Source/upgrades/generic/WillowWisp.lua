import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'upgrades/generic/GenericWisp'

local gfx = playdate.graphics
local pd = playdate

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/willowWisp/willowWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)
local WISP_MIN_X = 330
local WISP_MAX_X = 380
local WISP_MARGIN = 14

local existingButtonSprite = nil

class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active, lvl)
    self.id = "ww"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Appears once per level, 10-20 sec after it starts. Shoot it for free upgrade rerolls."
    self.active = active
    self.name = "Willow Wisp"
    self.descriptionLvlOne = "Appears once per level. Shoot it for 1 free upgrade reroll."
    self.descriptionLvlTwo = "Appears once per level. Shoot it for 2 free upgrade rerolls."
    self.descriptionLvlThree = "Appears once per level. Shoot it for 3 free upgrade rerolls."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/willowWisp/WillowWispIcon.png"
    self.modifiers = {7}
    self.cost = {1, 2, 3}
end

function WillowWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = WillowWispAbility()
    end
    existingButtonSprite.addition = self.lvl
end

function WillowWisp:onLevelStart()
    if existingButtonSprite then
        existingButtonSprite:scheduleLevelSpawn()
    end
end

class('WillowWispAbility').extends(GenericWispAbility)
function WillowWispAbility:init()
    WillowWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.addition = 1
    self.isFlying = false
    self:setVisible(false)
    self:moveTo(-100, -100)
    self:add()
end

function WillowWispAbility:update()
    WillowWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
    if self.isFlying and not self.touched then
        self:moveTowardTarget()
    end
end

function WillowWispAbility:spawn()
    local _, displayHeight = playdate.display.getSize()
    local offsetX, offsetY = gfx.getDrawOffset()
    self.touched = false
    self.currentAnimation = wispTableAnimation
    self.wanderMinY = WISP_MARGIN
    self.wanderMaxY = displayHeight - WISP_MARGIN
    local screenY = math.random(self.wanderMinY, self.wanderMaxY)
    self.dominantMovesRemaining = 0
    self.shortMovePending = false
    self:moveTo(
        math.random(WISP_MIN_X, WISP_MAX_X) - offsetX,
        screenY - offsetY
    )
    self:chooseTarget()
    self:setVisible(true)
    self.isFlying = true
end

function WillowWispAbility:scheduleLevelSpawn()
    if self.levelSpawnTimer then
        self.levelSpawnTimer:remove()
        self.levelSpawnTimer = nil
    end
    self.isFlying = false
    self:setVisible(false)
    self:moveTo(-100, -100)

    self.levelSpawnTimer = pd.timer.new(math.random(10, 20) * 1000, function()
        self.levelSpawnTimer = nil
        if not GAME_OBJECT.gameEnded and not GAME_OBJECT.lvlEnded then
            self:spawn()
        end
    end)
end

function WillowWispAbility:chooseTarget()
    self.targetX = math.random(WISP_MIN_X, WISP_MAX_X)
    local _, offsetY = gfx.getDrawOffset()
    local screenY = self.y + offsetY
    if self.dominantMovesRemaining == 0 and not self.shortMovePending then
        local middleY = (self.wanderMinY + self.wanderMaxY) / 2
        self.dominantDirection = screenY <= middleY and 1 or -1
        self.dominantMovesRemaining = math.random(2, 3)
    end

    local direction, minDistance, maxDistance
    if self.shortMovePending then
        direction = -self.dominantDirection
        minDistance, maxDistance = 5, 9
        self.shortMovePending = false
    else
        direction = self.dominantDirection
        minDistance, maxDistance = 20, 40
        self.dominantMovesRemaining = self.dominantMovesRemaining - 1
        if self.dominantMovesRemaining == 0 then
            self.shortMovePending = true
        end
    end

    local room
    if direction > 0 then
        room = self.wanderMaxY - screenY
    else
        room = screenY - self.wanderMinY
    end
    if room < minDistance then
        direction = -direction
        self.dominantDirection = direction
        room = direction > 0 and (self.wanderMaxY - screenY) or (screenY - self.wanderMinY)
        if room < minDistance then
            minDistance = math.max(1, math.floor(room))
        end
    end
    local distance = math.min(math.random(minDistance, maxDistance), math.floor(room))
    self.targetY = screenY + direction * distance
    self.moveSpeed = math.random(8, 14) / 10
end

function WillowWispAbility:moveTowardTarget()
    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    local dx, dy = self.targetX - screenX, self.targetY - screenY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= self.moveSpeed then
        self:moveBy(dx, dy)
        self:chooseTarget()
        return
    end
    self:moveBy(dx / distance * self.moveSpeed, dy / distance * self.moveSpeed)
end

function WillowWispAbility:hide()
    self.isFlying = false
    self:setVisible(false)
    self:moveTo(-100, -100)
end

function WillowWispAbility:onDestroyed()
    GAME_OBJECT.freeReroll = GAME_OBJECT.freeReroll + self.addition
    self:hide()
end
