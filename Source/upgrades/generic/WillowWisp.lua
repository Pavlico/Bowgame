import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'upgrades/generic/GenericWisp'

local gfx = playdate.graphics
local pd = playdate

local willowWispSprite = nil

class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active, lvl)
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

function WillowWisp:apply()
    if willowWispSprite == nil then
        willowWispSprite = WillowWispAbility(self.modifiers[self.lvl], self.cooldown)
    end
end

class('WillowWispAbility').extends(GenericWispAbility)
function WillowWispAbility:init()
    WillowWispAbility.super.init(self)
    local willowWispTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldHide")
    local willowWispAnimation = gfx.animation.loop.new(100, willowWispTable) 
    self.currentAnimation = willowWispAnimation
    self.topY = 200
    self.botY = 350
    self:add()
end

function WillowWispAbility:update()
    WillowWispAbility.super.update(self)
end