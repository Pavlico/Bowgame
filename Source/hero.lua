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
    self.shootButton = nil
    self.quiverSizeUpgrade = 0
    self.quiverSize = 2
    self.quiverDefaultSize = 2
    self.quiverCurrent = 0
    self.inAbility = false
    self.talks = false
    self.quiverBirch = false
    self.quiverKind = nil
    self.defaultQuiverKind = nil
    self.bombRadius = 0
    self.curvedShotLevel = 0
    self.ricochetArrowLevel = 0
    self.coinValue = 1
    self.upgrades = {}
    
    Hero:resetAnimations()
    self:setZIndex(100)
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    self.position = GAME_OBJECT.ladder.position + 10
    local normalShotPressed = pd.buttonJustPressed(pd.kButtonA)
    local specialShotPressed = not normalShotPressed
        and pd.buttonJustPressed(pd.kButtonB)
        and (self.quiverCurrent > 0 or self.quiverBirch)
        and self.quiverKind ~= nil
    if self.canShoot == true and GAME_OBJECT.pause == false
        and self.load == false and self.charged == false and self.release == false
        and (normalShotPressed or specialShotPressed) then
        self:resetAnimations()
        self.load = true
        if self.arrowSprite ~= nil and self.arrowSprite.arrowFired == true and self.arrowSprite.arrowPower < 5 then
            self.arrowSprite:remove()
        end
        self.shootButton = normalShotPressed and pd.kButtonA or pd.kButtonB
        self.arrowSprite = Arrow(self.position)
        self.arrowSprite.fireButton = self.shootButton
        if specialShotPressed then
            self.arrowSprite.specialKind = self.quiverKind
            self.arrowSprite.birchUnlimitedSpecial = self.quiverBirch
            if self.quiverKind == "bomb" then
                self.arrowSprite.bombRadius = self.bombRadius
            elseif self.quiverKind == "coin" then
                self.arrowSprite.isGoldArrow = true
                self.arrowSprite.goldCoinValue = self.coinValue
            elseif self.quiverKind == "curved" then
                self.arrowSprite.curvedLevel = self.curvedShotLevel
            elseif self.quiverKind == "ricochet" then
                self.arrowSprite.ricochetLevel = self.ricochetArrowLevel
            end
        end
        self.arrowSprite:add()
    end
    if self.shootButton ~= nil and pd.buttonJustReleased(self.shootButton)
        and (self.load == true or self.charged == true) then
        if self.arrowSprite ~= nil then
            if self.arrowSprite.arrowFired == false then
                self.arrowSprite:remove()
                self.arrowSprite = nil
                self.shootButton = nil
                self.load = false
                self.charged = false
                self.release = false
                self:resetAnimations()
                return
            end
            do
                if self.load == false then
                    self.release = true
                end
                self.load = false
                self.charged = false
                self.shootButton = nil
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

-- Called when a special arrow is activated: the quiver is filled once, no refill timer.
-- `kind` is the special arrow type loaded ("bomb", "coin"); defaults to the owned default.
function Hero:fillQuiver(kind)
    self.quiverKind = kind or self.defaultQuiverKind
    self.quiverCurrent = self.quiverSize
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
    if self.arrowSprite ~= nil and self.arrowSprite.arrowFired == true and self.arrowSprite.specialKind ~= nil
        and self.arrowSprite.specialSpent ~= true then
        self.arrowSprite.specialSpent = true
        if not self.arrowSprite.birchUnlimitedSpecial and not self.quiverBirch and self.quiverCurrent > 0 then
            self.quiverCurrent = self.quiverCurrent - 1
        end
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