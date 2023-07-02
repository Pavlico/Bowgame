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

class('SoulMask').extends(Upgrade)
function SoulMask:init(active, lvl)
    self.id = "sm"
    self.upgradeType = "generic"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Killing enemies gives you an additional soul(s) per lvl."
    self.active = active
    self.name = "Soul Mask"
    self.descriptionLvlOne = "Killing enemies gives you 1 additional soul."
    self.descriptionLvlTwo = "Killing enemies gives you 2 additional souls."
    self.descriptionLvlThree = "Killing enemies gives you 3 additional souls."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/soulMask/SoulMaskIcon.png"
    self.modifiers = {2, 3, 4}
    self.cost = {1, 2, 3}
end

function SoulMask:apply()
    GAME_OBJECT.soulAddition = self.modifiers[self.lvl]
end
