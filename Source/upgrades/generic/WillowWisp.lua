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

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/willowWisp/willowWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)


local existingButtonSprite = nil

class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active, lvl)
    self.id = "ww"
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
    self.image = "images/upgrades/generic/willowWisp/WillowWispIcon.png"
    self.modifiers = {7}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function WillowWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = WillowWispAbility(self.modifiers[self.lvl], self.cooldown)
    end
    
end

class('WillowWispAbility').extends(GenericWispAbility)
function WillowWispAbility:init()
    WillowWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self:add()
end

function WillowWispAbility:update()
    WillowWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
end