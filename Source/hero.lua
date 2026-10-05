import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'

local gfx = playdate.graphics
local pd = playdate
local standImageTable, result = gfx.imagetable.new("images/hero/heroStand")
local standAnimator = gfx.animation.loop.new(400, standImageTable)
local deathImageTable, result = gfx.imagetable.new("images/hero/heroDeath")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local loadImageTable, result = gfx.imagetable.new("images/hero/arrowLoad")
local loadAnimator = gfx.animation.loop.new(30, loadImageTable)
local chargeImageTable, result = gfx.imagetable.new("images/hero/arrowCharge")
local chargeAnimator = gfx.animation.loop.new(100, chargeImageTable)
local fireImageTable, result = gfx.imagetable.new("images/hero/arrowFire")
local fireAnimator = gfx.animation.loop.new(100, fireImageTable)
local indicatorImageTable, reuslt = gfx.imagetable.new("images/hero/indicator")
local indicatorAnimator = gfx.animation.loop.new(40, indicatorImageTable)
deathAnimation.shouldLoop = false
class('Hero').extends(gfx.sprite)
function Hero:init()
    Hero.super.init(self)
    self.load = false
    self.charged = false
    self.release = false
    self.canMove = true
    self.canShoot = true
    self.position = 245
    self.maxUp = 55
    self.maxDown = 365
    self.positionX = 30
    self.currentAnimation = standAnimator
    self.standAnimation = standAnimator
    self.deathAnimation = deathAnimation
    self.readyToShoot = true
    self.maxSpeedUpgrade = 0
    self.maxSpeed = 5
    self.availableArrows = 1
    self.arrowSprite = nil
    self.quiverSizeUpgrade = 0
    self.quiverSize = 2
    self.quiverDefaultSize = 2
    self.quiverCurrent = self.quiverSize
    self.quiverReplenishTimeUpgrade = 0
    self.quiverReplenishTime = 3000
    self.inAbility = false
    self.talks = false
    self.quiverBirch = false
    self.upgrades = {}
    
    Hero:resetAnimations()
    self:setZIndex(100)
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    self.position = GAME_OBJECT.ladder.position + 10
    if self.canShoot == true and pd.buttonJustPressed(pd.kButtonB) and GAME_OBJECT.pause == false then
        if self.quiverCurrent > 0 then
            self:resetAnimations()
            self.load = true
            if self.arrowSprite ~= nil and self.arrowSprite.arrowFired == true and self.arrowSprite.arrowPower < 5 then
                self.arrowSprite:remove()
            end
            self.arrowSprite = Arrow(self.position)
            if GAME_OBJECT.goldArrowPending and GAME_OBJECT.goldArrowPending > 0 then
                self.arrowSprite.isGoldArrow = true
                self.arrowSprite.goldCoinValue = GAME_OBJECT.goldArrowCoinValue or 1
                GAME_OBJECT.goldArrowPending = GAME_OBJECT.goldArrowPending - 1
                if GAME_OBJECT.goldArrowPending <= 0 then
                    GAME_OBJECT.goldArrowPending = nil
                end
            end
            self.arrowSprite:add()
        end  
    end
    if self.quiverCurrent == self.quiverSize and self.quiverTimer ~= nil then
        self.quiverTimer:remove()
        self.quiverTimer = nil
    elseif self.quiverTimer == nil then
        local function quiverRefill()
            local function add()
                if self.quiverSize > self.quiverCurrent then
                    self.quiverCurrent = self.quiverCurrent + 1
                end
            end
            self.quiverTimer = pd.timer.keyRepeatTimerWithDelay(self.quiverReplenishTime, self.quiverReplenishTime, add)
        end
        self.quiverTimer = pd.timer.new(self.quiverReplenishTime, quiverRefill)
    end
    if pd.buttonJustReleased(pd.kButtonB) and (self.load == true or self.charged == true) then
        if self.arrowSprite ~= nil then
            if self.arrowSprite.arrowFired == false then
                self.arrowSprite:remove()
                self.arrowSprite = nil
                self.load = false
                self.charged = false
                self.release = false
                self:resetAnimations()
                return
            end
            if self.quiverCurrent > 0 then
                if self.load == false then
                    self.release = true
                end
                self.load = false
                self.charged = false
            end
        end 
    end
    if self.arrowSprite ~= nil then
        self.arrowSprite.currentY = self.position
    end
    self:manageActions()
    if self.currentAnimation ~= nil then
        self:setImage(self.currentAnimation:image())
    end
    if self.inAbility == true and GAME_OBJECT.tower.hp > 0 then
        self.positionX = self.x
        self.position = self.y
    end
    self:moveTo(self.positionX, self.position)
end

function Hero:upgradeSpeed()
    self.maxSpeed =  self.maxSpeed * self.maxSpeedUpgrade
end

function Hero:upgradeQuiver()
    self.quiverSize = self.quiverDefaultSize + self.quiverSizeUpgrade
end

function Hero:upgradeTimer()
    self.quiverReplenishTime = self.quiverReplenishTime - self.quiverReplenishTimeUpgrade * self.quiverReplenishTime
    Hero:updateQuiverRefillTimer()
end

function Hero:manageActions()
    if GAME_OBJECT.tower.hp <= 0 then
        return
    end
    if self.charged == true then
        self:powerUpArrow()
    end
    if self.load == true then
        self:loadArrow()
    end
    
    if self.release == true then
        self:releaseArrow()
    end
    if self.load == false and self.charged == false and self.release == false and self.inAbility == false then
        self.currentAnimation = standAnimator
    end
    
end

function updateQuiverRefillTimer()
    if self.quiverTimer ~= nil then
        self.quiverTimer:remove()
    end
    local function quiverRefill()
        if self.getQuiver > self.quiverCurrent then
            self.quiverCurrent = self.quiverReplenishTime + 1
        end
    end
    local newTimeRefill = self.quiverReplenishTime
    self.quiverTimer = playdate.timer.keyRepeatTimerWithDelay(self.quiverReplenishTime , self.quiverReplenishTime, quiverRefill)
end

function Hero:loadArrow()
    self.currentAnimation = loadAnimator
    if loadAnimator.paused == true then
        loadAnimator.paused = false
        loadAnimator.frame = loadAnimator.startFrame
    end
    loadAnimator:draw(self.positionX, self.position)
    if loadAnimator.frame == 8 then
        self.load = false
        self.charged = true
    end
end

function Hero:powerUpArrow()
    self.currentAnimation = chargeAnimator
    self.currentAnimation:draw(self.positionX, self.position)
end

function Hero:releaseArrow()
    if self.arrowSprite ~= nil and self.arrowSprite.arrowFired == false then
        self.arrowSprite:remove()
        self.arrowSprite = nil
        self.load = false
        self.charged = false
        self.release = false
        self:resetAnimations()
        return
    end
    if self.quiverBirch == false and self.arrowSprite ~= nil and self.arrowSprite.arrowFired == true and self.quiverCurrent > 0 then
        self.quiverCurrent = self.quiverCurrent - 1
    end
    self.load = false
    self.charged = false
    self.release = false
    fireAnimator:draw(self.positionX, self.position)
end

function Hero:resetAnimations()
    loadAnimator.frame = loadAnimator.startFrame
    loadAnimator.paused = true
    fireAnimator.frame = fireAnimator.startFrame
    fireAnimator.paused = true
end

function Hero:applyUpgrades()
    for upgrade = 1, #(self.upgrades) do
        self.upgrades[upgrade]:apply(self)
    end
end

class('HeroIndicator').extends(gfx.sprite)
function HeroIndicator:init(hero)
    HeroIndicator.super.init(self)
    self.currentAnimation = indicatorAnimator
    self.hero = hero
    self:setVisible(false)
    self:add()
end

function HeroIndicator:update()
    local offsetX, _  = gfx.getDrawOffset()
    if offsetX <= -50.0 then
        self:setVisible(true)
        self:moveTo(math.abs(offsetX)+24, self.hero.position)
        self:setImage(self.currentAnimation:image())
    end
    if offsetX >= -50.0 then
        self:setVisible(false)
    end
end