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

local buttonShieldTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShield")
local buttonShieldAnimation = gfx.animation.loop.new(500, buttonShieldTable)
local buttonShieldActivateTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldActivate")
local buttonShieldActivateAnimation = gfx.animation.loop.new(50, buttonShieldActivateTable)
local buttonShieldShowTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldShow")
local buttonShieldShowAnimation = gfx.animation.loop.new(100, buttonShieldShowTable)
local buttonShieldHideTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldHide")
local buttonShieldHideAnimation = gfx.animation.loop.new(100, buttonShieldHideTable)
local shieldTable, result = gfx.imagetable.new("images/upgrades/aeonShield/shieldActive")
local shieldAnimation = gfx.animation.loop.new(75, shieldTable)
local shieldDmg, result = gfx.imagetable.new("images/upgrades/aeonShield/shieldDmg")
local shieldDmgAnimation = gfx.animation.loop.new(50, shieldDmg)

buttonShieldShowAnimation.shouldLoop = false
buttonShieldHideAnimation.shouldLoop = false
buttonShieldActivateAnimation.shouldLoop = false
shieldDmgAnimation.shouldLoop = false
local existingButtonSprite = nil

class('AeonShield').extends(Upgrade)
function AeonShield:init(active, lvl)
    self.id = "as"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Create barrier that blocks dmg for 3/5/8 sec. Activates on hitting button that shows down."
    self.active = active
    self.name = "Aeon Shield"
    self.descriptionLvlOne = "Create barrier that blocks dmg for 3 sec. Activates on hitting button that shows down."
    self.descriptionLvlTwo = "Create barrier that blocks dmg for 5 sec. Activates on hitting button that shows down."
    self.descriptionLvlThree = "Create barrier that blocks dmg for 8 sec. Activates on hitting button that shows down."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonShieldIcon.png"
    self.modifiers = {6,9,14}
    self.defaultCooldown = 30
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

function AeonShield:apply()
    if existingButtonSprite ~= nil then
        existingButtonSprite:remove()
    end
    existingButtonSprite = ButtonShield(self.modifiers[self.lvl], self.cooldown)
end

class('AeonShieldSprite').extends(gfx.sprite)
function AeonShieldSprite:init(modifier)
    AeonShieldSprite.super.init(self)
    self.currentAnimation = shieldAnimation
    self:setImage(self.currentAnimation:image())
    self:setCollideRect(100,50,50,380)
    self:moveTo(0,170)
    self:setGroups({COLLISION_GROUPS.aeon_shield})
    self:setCollidesWithGroups({COLLISION_GROUPS.projectiles})
    self.modifier = modifier
    function removeSelf()
        self:remove()
    end
    pd.timer.new(self.modifier * 1000, removeSelf)
    self:add()
end

function AeonShieldSprite:update()
    self:setImage(self.currentAnimation:image())
    AeonShieldSprite.super.update(self)
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == PROJECTILE_CLASS then
            local y = overlappingSprites[i].y
            overlappingSprites[i]:remove()
            AeonDmgSprite(y)
        end
    end
end

class('AeonDmgSprite').extends(gfx.sprite)
function AeonDmgSprite:init(y)
    AeonShieldSprite.super.init(self)
    self.currentAnimation = shieldDmgAnimation
    self.currentAnimation.frame = 1
    self.currentAnimation.pause = true
    self:setImage(self.currentAnimation:image())
    self:moveTo(50,y)
    function removeSelf()
        self:remove()
    end
    pd.timer.new(50*self.currentAnimation.endFrame, removeSelf)
    self:add()
end

function AeonDmgSprite:update()
    AeonDmgSprite.super.update(self)
    self:setImage(self.currentAnimation:image())
end

class('ButtonShield').extends(gfx.sprite)
function ButtonShield:init(modifier, cooldown)
    ButtonShield.super.init(self)
    self.standingAnimation = buttonShieldAnimation
    self.showAnimation = buttonShieldShowAnimation
    self.hideAnimation = buttonShieldHideAnimation
    self.activateAnimation = buttonShieldActivateAnimation
    self.currentAnimation = self.showAnimation
    self:resetAnimations()
    self.modifier = modifier
    self.activated = false
    self.cooldown = cooldown
    self:moveTo(80, 365)
    self:setGroups({COLLISION_GROUPS.buttons})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self:setCollideRect(15, 10, 10, 22)
    self:setImage(self.showAnimation:image())
    self:add()
    
end

function ButtonShield:resetAnimations()
    self.showAnimation.frame = self.showAnimation.startFrame
    self.hideAnimation.frame = self.hideAnimation.startFrame
end

function ButtonShield:update()
    ButtonShield.super.update(self)
    if self.currentAnimation == self.showAnimation and self.showAnimation.frame == self.showAnimation.endFrame then
        self.currentAnimation = self.standingAnimation
    end
    if self.currentAnimation == self.activateAnimation and self.activateAnimation.frame == self.activateAnimation.endFrame then
        self.hideAnimation.frame = self.hideAnimation.startFrame
        self.currentAnimation = self.hideAnimation
    end
    if self.currentAnimation == self.hideAnimation and self.hideAnimation.frame == self.hideAnimation.endFrame then
        self:remove()
    end
    self:setImage(self.currentAnimation:image())
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == ARROW_CLASS and self.activated == false then
            self.currentAnimation = self.activateAnimation
            self.activateAnimation.frame = self.activateAnimation.startFrame
            self.activated = true
            function startShield()
                AeonShieldSprite(self.modifier)
            end
            function showButton()
                ButtonShield(self.modifier, self.cooldown)
            end
            pd.timer.new(600, startShield)
            pd.timer.new(self.cooldown * 1000, showButton)
        end
    end
end

