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
    self.xRotationAddition = 0.6
    self.yRotation = 31
    self.yRotationAddition = 0.1
    self.zeroXValue = 100
    self.zeroYValue = 30
    self.maxYRotation = 33
    self.channelingStarted = false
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
    local x , y = gfx.getDrawOffset()
    self:moveTo(self.xRotation, -y + self.yRotation)
end

function CrescentBeamsAbility:listenForActivation()
    if pd.buttonJustPressed(pd.kButtonDown) and self.channelingStarted == false and self.cd == true then
        GAME_OBJECT:stopNormalControls()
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
end