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
local loadImageTable, result = gfx.imagetable.new("images/hero/arrowLoad")
local loadAnimator = gfx.animation.loop.new(75, loadImageTable)
local chargeImageTable, result = gfx.imagetable.new("images/hero/arrowCharge")
local chargeAnimator = gfx.animation.loop.new(100, chargeImageTable)
local fireImageTable, result = gfx.imagetable.new("images/hero/arrowFire")
local fireAnimator = gfx.animation.loop.new(100, fireImageTable)
local indicatorImageTable, reuslt = gfx.imagetable.new("images/hero/indicator")
local indicatorAnimator = gfx.animation.loop.new(40, indicatorImageTable)

class('Hero').extends(gfx.sprite)
function Hero:init()
    Hero.super.init(self)
    self.load = false
    self.charge = false
    self.release = false
    self.canMove = true
    self.canShoot = true
    self.position = 245
    self.maxUp = 55
    self.maxDown = 365
    self.positionX = 30
    self.currentAnimation = standAnimator
    self.standAnimation = standAnimator
    self.readyToShoot = true
    self.maxSpeedUpgrade = 0
    self.maxSpeed = 5
    self.crank = 0
    self.availableArrows = 1
    self.arrowSprite = nil
    self.quiverSizeUpgrade = 0
    self.quiverSize = 6
    self.quiverCurrent = self.quiverSize
    self.quiverReplenishTimeUpgrade = 0
    self.quiverReplenishTime = 3000
    self.inAbility = false
    local function quiverRefill()
        if self.quiverSize > self.quiverCurrent then
            self.quiverCurrent = self.quiverCurrent + 1
        end
    end
    self.upgrades = {}
    self.quiverTimer = playdate.timer.keyRepeatTimerWithDelay(self.quiverReplenishTime, self.quiverReplenishTime, quiverRefill)
    Hero:resetAnimations()
    self:setZIndex(100)
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    if self.canShoot == true and pd.buttonJustPressed(pd.kButtonLeft) then
        if self.quiverCurrent > 0 then
            self:resetAnimations()
            self.load = true
            self.arrowSprite = Arrow(self.position)
            self.arrowSprite:add()
        end
        
    end
    if pd.buttonJustReleased(pd.kButtonLeft) then
        if self.arrowSprite ~= nil and self.quiverCurrent > 0 and self.load == true or self.charge == true  then
            if self.load == false then
                self.release = true
            end
            self.load = false
            self.charge = false
            -- self.arrowSprite.currentY = self.position
        end
        
    end
    if self.arrowSprite ~= nil then
        self.arrowSprite.currentY = self.position
    end
    self:manageActions()
    if self.canMove == true then
        self:moveHero()
    end
    if self.currentAnimation ~= nil then
        self:setImage(self.currentAnimation:image())
    end
    if self.inAbility == true then
        self.positionX = self.x
        self.position = self.y
    end
    self:moveTo(self.positionX, self.position)
end

function Hero:upgradeSpeed()
    self.maxSpeed =  self.maxSpeed * self.maxSpeedUpgrade
end

function Hero:upgradeQuiver()
    self.quiverSize = self.quiverSize + self.quiverSizeUpgrade
end

function Hero:upgradeTimer()
    self.quiverReplenishTime = self.quiverReplenishTime - self.quiverReplenishTimeUpgrade * self.quiverReplenishTime
    Hero:updateQuiverRefillTimer()
end

function Hero:moveHero()
    local ladderCrank = self.crank
    if math.abs(ladderCrank) > self.maxSpeed then
        if math.abs(ladderCrank) ~= ladderCrank then
            ladderCrank =  - self.maxSpeed
        else
            ladderCrank = self.maxSpeed
        end
    end
    self.position = self.position + ladderCrank
    if self.position <= self.maxUp then
        self.position = self.maxUp
    end
    if self.position >= self.maxDown then
        self.position = self.maxDown
    end
end

function Hero:manageActions()
    if self.load == false and self.charge == false and self.release == false and self.inAbility == false then
        self.currentAnimation = standAnimator
    end
    if self.load == true then
        self:loadArrow()
    end
    if self.charge == true then
        self:powerUpArrow()
    end
    if self.release == true then
        self:releaseArrow()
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
        self.charge = true
    end
end

function Hero:powerUpArrow()
    self.currentAnimation = chargeAnimator
    chargeAnimator:draw(self.positionX, self.position)
end

function Hero:releaseArrow()
    self.currentAnimation = fireAnimator
    if fireAnimator.paused == true then
        fireAnimator.paused = false
    end
    fireAnimator:draw(self.positionX, self.position)
    if fireAnimator.frame == 3 then
        self.currentAnimation = standAnimator
        self.quiverCurrent = self.quiverCurrent - 1
        self.load = false
        self.charge = false
        self.release = false
    end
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
    -- self.hero:moveHero()
    if offsetX <= -50.0 then
        self:setVisible(true)
        self:moveTo(math.abs(offsetX)+24, self.hero.position)
        self:setImage(self.currentAnimation:image())
    end
    if offsetX >= -50.0 then
        self:setVisible(false)
    end
end