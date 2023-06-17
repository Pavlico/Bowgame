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
    self.longDescription = "Create barrier that blocks dmg for 7 sec. Activate with button under the tower. Cd 40 sec"
    self.active = active
    self.name = "Aeon Shield"
    self.descriptionLvlOne = "Create barrier that blocks dmg for 3 sec. Activates on hitting button that shows down."
    self.descriptionLvlTwo = "Create barrier that blocks dmg for 5 sec. Activates on hitting button that shows down."
    self.descriptionLvlThree = "Create barrier that blocks dmg for 8 sec. Activates on hitting button that shows down."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonShieldIcon.png"
    self.modifiers = {7}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

function AeonArrow:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = ButtonShield(self.modifiers[self.lvl], self.cooldown)
    end
    
end