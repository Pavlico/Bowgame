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
    self.position = 245
    self.maxUp = 55
    self.maxDown = 365
    self.positionX = 30
    self.currentAnimation = standAnimator
    self.readyToShoot = true
    self.maxSpeed = 5 
    self.heroMoveSpeed = 90
    self.crank = 0
    self.availableArrows = 1
    self.arrowSprite = nil
    self.quirellSize = 3
    self.quirellCurrent = self.quirellSize
    self.quirellReplenishTime = 3000
    local function quirellRefill()
        print("added ", self.quirellCurrent)
        if self.quirellSize > self.quirellCurrent then
            self.quirellCurrent = self.quirellCurrent + 1
        end
    end
    self.quirellTimer = playdate.timer.keyRepeatTimerWithDelay(self.quirellReplenishTime, self.quirellReplenishTime, quirellRefill)
    Hero:resetAnimations()
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    if pd.buttonJustPressed(pd.kButtonLeft) then
        if self.quirellCurrent > 0 then
            self:resetAnimations()
            self.load = true
            self.arrowSprite = Arrow(self.position)
            self.arrowSprite:add()
        end
        
    end
    if pd.buttonJustReleased(pd.kButtonLeft) then
        print(self.load, self.charge, self.release)
        if self.arrowSprite~=nil and self.quirellCurrent > 0 and self.load == true or self.charge == true  then
            self.load = false
            self.charge = false
            self.release = true
            self.arrowSprite.currentY = self.position
        end
        
    end
    self:manageActions()
    self:moveHero()
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.positionX, self.position)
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
    if self.load == false and self.charge == false and self.release == false then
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

function UpdateQuirellRefillTimer(multiplayer)
    if self.quirellTimer ~= nil then
        self.quirellTimer:remove()
    end
    local function quirellRefill()
        if self.quirellSize > self.quirellCurrent then
            self.quirellCurrent = self.quirellReplenishTime + 1
        end
    end
    local newTimeRefill = self.quirellReplenishTime - self.quirellReplenishTime * multiplayer
    self.quirellTimer = playdate.timer.keyRepeatTimerWithDelay(self.quirellReplenishTime , self.quirellReplenishTime, quirellRefill)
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
        self.quirellCurrent = self.quirellCurrent - 1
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
    self.hero:moveHero()
    if offsetX <= -50.0 then
        self:setVisible(true)
        self:moveTo(math.abs(offsetX)+24, self.hero.position)
        self:setImage(self.currentAnimation:image())
    end
    if offsetX >= -50.0 then
        self:setVisible(false)
    end
end