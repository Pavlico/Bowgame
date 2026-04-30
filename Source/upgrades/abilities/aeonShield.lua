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
local aeonBallTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonBall")
local aeonBallAnimation = gfx.animation.loop.new(50, aeonBallTable)
local aeonProjectileTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonArrow")
local aeonProjectileAnimation = gfx.animation.loop.new(50, aeonProjectileTable)
local shield = gfx.image.new("images/upgrades/aeonShield/active")
local fadedShield = shield:fadedImage(0.4, playdate.graphics.image.kDitherTypeBayer8x8)
local shieldDmg, result = gfx.imagetable.new("images/upgrades/aeonShield/barrier")
local size = shieldDmg:getLength()
for i=1,size do 
    local img = shieldDmg:getImage(i)
    shieldDmg:setImage(i, img:fadedImage(0.3, playdate.graphics.image.kDitherTypeBayer8x8))
end


buttonShieldShowAnimation.shouldLoop = false
buttonShieldHideAnimation.shouldLoop = false
buttonShieldActivateAnimation.shouldLoop = false

local existingButtonSprite = nil

class('AeonShield').extends(Upgrade)
function AeonShield:init()
    self.id = "as"
    self.upgradeType = "abilites"
    self.longDescription = "Create barrier that blocks dmg for 7 sec. Activate with button under the tower. Cd 40 sec"
    self.name = "Aeon Shield"
    self.description = "Create barrier that blocks dmg for 3 sec. Activates on hitting button that shows down."
    self.image = "images/upgrades/aeonShield/aeonShieldIcon.png"
    self.modifiers = 7 -- time in s
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.active = false
    self.aeonButton = nil
end

function AeonShield:apply()
    self.aeonButton = ButtonShield(self.modifiers, self.cooldown)
end

function AeonShield:disable()
    self.aeonButton:disable()
end

function AeonShield:enable()
    self.aeonButton:enable()
end

class('AeonShieldSprite').extends(gfx.sprite)
function AeonShieldSprite:init(modifier)
    AeonShieldSprite.super.init(self)
    self:setCollideRect(0,0,60,380)
    self:moveTo(0,0)
    self:setGroups({COLLISION_GROUPS.aeon_shield})
    self:setCollidesWithGroups({COLLISION_GROUPS.projectiles, COLLISION_GROUPS.destroyable_projectiles})
    self.modifier = modifier
    self.activeSprite = AeonActiveSprite()
    function removeSelf()
        self.activeSprite:remove()
        self:remove()
    end
    pd.timer.new(self.modifier * 1000, removeSelf)
    self:add()
end

function AeonShieldSprite:update()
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

class('AeonActiveSprite').extends(gfx.sprite)
function AeonActiveSprite:init()
    AeonActiveSprite.super.init(self)
    self:setImage(fadedShield)
    self:moveTo(25,30)
    self:add()
end

function AeonActiveSprite:update()
    AeonActiveSprite.super.update(self)
    if self.y > 380 then
        self:moveTo(25, 30)
    end
    self:moveBy(0,6)
end

class('AeonDmgSprite').extends(gfx.sprite)
function AeonDmgSprite:init(y)
    AeonDmgSprite.super.init(self)
    local shieldDmgAnimation = gfx.animation.loop.new(30, shieldDmg)
    shieldDmgAnimation.shouldLoop = false
    self.currentAnimation = shieldDmgAnimation
    self.currentAnimation.frame = 1
    self.currentAnimation.pause = true
    self:setImage(self.currentAnimation:image())
    self:moveTo(50,y)
    function removeSelf()
        self:remove()
    end
    pd.timer.new(30*self.currentAnimation.endFrame, removeSelf)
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
    self.aeonArrow = 0
    self.btimer = nil
    self:add()
    
end

function ButtonShield:resetAnimations()
    self.showAnimation.frame = self.showAnimation.startFrame
    self.hideAnimation.frame = self.hideAnimation.startFrame
end

function ButtonShield:enable()
    self:setCollideRect(15, 10, 10, 22)
    self.currentAnimation = self.showAnimation
    self.showAnimation.frame = self.showAnimation.startFrame
end
function ButtonShield:disable()
    self:clearCollideRect()
    self.currentAnimation = self.hideAnimation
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
        self:clearCollideRect()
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
                if self.aeonArrow > 0 then
                    self:aeonArrows(self.aeonArrow)
                end
            end
            function showButton()
                self:setCollideRect(15, 10, 10, 22)
            end
            pd.timer.new(600, startShield)
            pd.timer.new(self.cooldown * 1000, showButton)
        end
    end
end

function ButtonShield:aeonArrows(count)
    local function spawnBall()
        EnergyBall()
    end
    self.btimer = pd.timer.keyRepeatTimerWithDelay(4000, 4000, spawnBall)
    local function remove()
        self.btimer:remove()
    end
    pd.timer.new(4000 * count, remove)
end

class('EnergyBall').extends(gfx.sprite)
function EnergyBall:init()
    EnergyBall.super.init(self)
    local function remove()
        self:remove()
    end
    pd.timer.new(6000, remove)
    self:setImage(aeonBallAnimation:image())
    self:moveTo(120, 400)
    self:setCollideRect(3,-3,14,18)
    self:setGroups({COLLISION_GROUPS.wisp})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self.touched = false
    self:add()
end

function EnergyBall:update()
    EnergyBall.super.update(self)
    self:moveBy(0,-3.5)
    self:setImage(aeonBallAnimation:image())
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == ARROW_CLASS and self.touched == false then
            self.touched = true
            self:remove()
            local function spawnAeon(y)
                AeonProjectile(self.x, y)
            end
            AeonFireUp(self.x, overlappingSprites[i].y)
            pd.timer.new(500, spawnAeon, overlappingSprites[i].y)
            overlappingSprites[i]:remove()
            
            
        end
    end
end

class('AeonProjectile').extends(gfx.sprite)
function AeonProjectile:init(x,y)
    AeonProjectile.super.init(self)
    self:setCollideRect(20,0,15,20)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    self:moveTo(x,y +2)
    self:setImage(aeonProjectileAnimation:image())
    local function remove()
        self:remove()
    end
    pd.timer.new(2000, remove)
    self:add()
end
function AeonProjectile:update()
    AeonProjectile.super.update(self)
    self:moveBy(11, 0)
    self:setImage(aeonProjectileAnimation:image())
end

function AeonProjectile:removeOnHit()
end

class('AeonFireUp').extends(gfx.sprite)
function AeonFireUp:init(x,y)
    AeonFireUp.super.init(self)
    local aeonFireTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonFireUp")
    self.aeonFireTableAnimation = gfx.animation.loop.new(100, aeonFireTable)
    self:moveTo(x,y)
    self:setImage(self.aeonFireTableAnimation:image())
    local function remove()
        self:remove()
    end
    pd.timer.new(500, remove)
    self:add()
end
function AeonFireUp:update()
    AeonFireUp.super.update(self)
    self:setImage(self.aeonFireTableAnimation:image())
end