import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
local gfx = playdate.graphics
local pd = playdate

local moonTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/moon")
local moonAnimation = gfx.animation.loop.new(100, moonTable)
local crescentTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/crescent")
local crescentAnimation = gfx.animation.loop.new(100, crescentTable)
local castTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/cast")
local castAnimation = gfx.animation.loop.new(100, castTable)
local channelTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/channel")
local channelAnimation = gfx.animation.loop.new(100, channelTable)
local starTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/star")
local starAnimation = gfx.animation.loop.new(100, starTable)
local checkTable, result = gfx.imagetable.new("images/upgrades/crescentBeams/check")
local checkAnimation = gfx.animation.loop.new(100, checkTable)

castAnimation.shouldLoop = false

class('CrescentBeams').extends(Upgrade)
function CrescentBeams:init(active, lvl)
    self.id = "eb"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Eclipse Beams"
    self.descriptionLvlOne = "Invoke 2 beams from sky, that deal 1 damage. Activates with UP button."
    self.descriptionLvlTwo = "Invoke 3 beams from sky, that deal 1 damage. Activates with UP button."
    self.descriptionLvlThree = "Invoke 4 beams from sky, that deal 1 damage. Activates with UP button."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/starFall"
    self.ability = nil
    self.modifiers = {2,3,5}
    self.defaultCooldown = 10 * 1000
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

function CrescentBeams:apply()
    if self.ability == nil then
        self.ability = CrescentBeamsAbility()
    end
    self.ability.cdTime = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

class("CrescentBeamsAbility").extends(gfx.sprite)
function CrescentBeamsAbility:init()
    CrescentBeamsAbility.super.init(self)
    self.currentAnimation = moonAnimation
    self.crescentAnimation = crescentAnimation
    self.crescentFrame = 13
    self.cdTime = cdTime
    self.cd = true
    self.maxXRotation = 350
    self.xRotation = 101
    self.xRotationAddition = 0.3
    self.yRotation = 31
    self.yRotationAddition = 0.1
    self.zeroXValue = 100
    self.zeroYValue = 30
    self.maxYRotation = 33
    self.channelingStarted = false
    self.castTimer = 1700
    self.moonCheckObject = nil
    self:setImage(self.currentAnimation:image())
    self:moveTo(300,90)
    self:add()
end


function CrescentBeamsAbility:update()
    CrescentBeamsAbility.super.update(self)
    if self.crescentAnimation.frame == self.crescentAnimation.endFrame then
        self.crescentAnimation.frame = 13
    end
    if self.channelingStarted == false then
        self:readyMovement()
    end
    if self.cd == true then
        self:listenForActivation()
    end
    self:setImage(self.currentAnimation:image())
end

function CrescentBeamsAbility:readyMovement()
    self.xRotation = self.xRotation + self.xRotationAddition
    self.yRotation = self.yRotation + self.yRotationAddition
    if self.xRotation > self.maxXRotation or self.xRotation < self.zeroXValue then
        self.xRotationAddition = -self.xRotationAddition
    end
    if self.yRotation > self.maxYRotation or self.yRotation < self.zeroYValue then
        self.yRotationAddition = -self.yRotationAddition
    end
    self:moveTo(self.xRotation, 10 + self.yRotation)
end
class("MoonCheck").extends(gfx.sprite)
function MoonCheck:init(y)
    local randomPosition = math.random(0,360)
    local positionRad = math.rad(randomPosition)
    local a = math.sin(positionRad) * 60
    local b = math.cos(positionRad) * 60
    self:moveTo(200 + a, -y + 130 - b)
    self:setZIndex(401)
    self:setImage(gfx.image.new("images/upgrades/crescentBeams/moonIndicator.png"))
    self:add()
end

function MoonCheck:update()
    MoonCheck.super.update(self)
    local image = self.currentAnimation:image()
    self:setImage(image)
end
function CrescentBeamsAbility:add(y)
    function checkSuccess()
        if self.moonCheckObject ~= nil then
        end
    end
    pd.timer.new(1500, checkSuccess)
    self.moonCheckObject = MoonCheck(y)

end

function CrescentBeamsAbility:listenForActivation()
    if pd.buttonJustPressed(pd.kButtonDown) and self.channelingStarted == false and self.cd == true then
        GAME_OBJECT:stopNormalControls()
        Star()
        local x , y = gfx.getDrawOffset()
        MoonCircle(y)
        MoonIndicator(y)
        -- function addChecks(y)
        --     self:add(y)
        -- end
        -- self.timerTests = playdate.timer.keyRepeatTimerWithDelay(1500,1500, addChecks, y)
        self:executeAbility()
        self.channelingStarted = true
        function activate()
            self.cd = true
            self.isReadyMovement = true
            self.channelingStarted = false
            self:setVisible(true)
        end
        pd.timer.new(self.cdTime, activate)
        self.cd = false
    end
end

function CrescentBeamsAbility:executeAbility()
    self.crescentAnimation.frame = self.crescentAnimation.startFrame
    self.currentAnimation = self.crescentAnimation
    castAnimation.frame = castAnimation.startFrame
    function changeHeroAnimation()
        GAME_OBJECT.hero.currentAnimation = channelAnimation
    end
    pd.timer.new(self.castTimer, changeHeroAnimation)
    GAME_OBJECT.hero.currentAnimation = castAnimation
end

class("Star").extends(gfx.sprite)
function Star:init()
    Star.super.init(self)
    self.currentAnimation = starAnimation
    local starAnimator = gfx.animator.new(1700, pd.geometry.lineSegment.new(GAME_OBJECT.hero.x + 20, GAME_OBJECT.hero.y + 50, GAME_OBJECT.hero.x +20, GAME_OBJECT.hero.y))
    self:setAnimator(starAnimator)
    self.fadedAlpha = 0.05
    self:add()
end

function Star:update()
    Star.super.update(self)
    local image = self.currentAnimation:image():fadedImage(self.fadedAlpha, 1)
    if self.fadedAlpha <= 1 then
        self.fadedAlpha = self.fadedAlpha + 0.05
    end
    self:setImage(image)
end

class("MoonIndicator").extends(gfx.sprite)
function MoonIndicator:init(y)
    MoonIndicator.super.init(self)
    self.currentAnimation = starAnimation
    self.yOffest = -y
    -- self:moveTo(200, -y + 130)
    self:setZIndex(402)
    self:setImage(gfx.image.new("images/upgrades/crescentBeams/moonIndicator.png"))
    self:add()
end

function MoonIndicator:update()
    MoonIndicator.super.update(self)
    local crankPosition = pd.getCrankPosition()
    local crankRad = math.rad(crankPosition)
    local a = math.sin(crankRad) * 60
    local b = math.cos(crankRad) * 60
    print(a,self.yOffest)
    self:moveTo(200 + a, self.yOffest + 130 - b)
end

class("MoonCircle").extends(gfx.sprite)
function MoonCircle:init(y)
    MoonCircle.super.init(self)
    self:setImage(gfx.image.new("images/upgrades/crescentBeams/moonCircle.png"))
    self:moveTo(200,-y + 130)
    self:setZIndex(400)
    self:add()
end

function MoonCircle:update()
    MoonCircle.super.update(self)
end
