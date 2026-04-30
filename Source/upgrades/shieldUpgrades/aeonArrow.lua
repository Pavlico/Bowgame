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


buttonShieldShowAnimation.shouldLoop = false
buttonShieldHideAnimation.shouldLoop = false
buttonShieldActivateAnimation.shouldLoop = false

local existingButtonSprite = nil

class('AeonArrow').extends(Upgrade)
function AeonArrow:init(active, lvl)
    self.id = "aa"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "When activating AEON SHIELD, fire up energy balls that on touch with arrow changes it to penetrating projectile"
    self.active = active
    self.name = "Aeon Arrow"
    self.descriptionLvlOne = "Activating shield fires up 1 energy ball. On hit changes arrow into penetrating projectile."
    self.descriptionLvlTwo = "Activating shield fires up 2 energy balls. On hit changes arrow into penetrating projectile."
    self.descriptionLvlThree = "Activating shield fires up 3 energy balls. On hit changes arrow into penetrating projectile."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonArrow/aeonArrowIcon.png"
    self.modifiers = {1,2,3}
    self.cost = {2, 3, 4}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

function AeonArrow:apply()
    GAME_OBJECT.upgrades.activeList['as'].aeonButton.aeonArrow = self.modifiers[self.lvl]
end