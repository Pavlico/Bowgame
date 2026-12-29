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

-- Aeon Gold Arrow: when AEON SHIELD activates, the quiver is filled with COIN arrows.
-- A COIN arrow deals normal damage; only when it KILLS an enemy does it award 1/2/3 coins
-- (the kill handling lives in each enemy's manageDamage via isGoldArrow/goldCoinValue).
-- While flying, the coin arrow flashes (inverted image), see Arrow:manageGoldBlink().
class('AeonGoldArrow').extends(Upgrade)
function AeonGoldArrow:init(active, lvl)
    self.id = "ag"
    self.upgradeType = "shield"
    self.lvl = lvl
    self.lvlShop = lvl
    self.active = active
    self.name = "Golden Touch"
    self.longDescription = "When activating AEON SHIELD, add COIN arrows to quiver, get gold for each kill"
    self.descriptionLvlOne = "Activating shield, fills quiver with COIN arrows, get 1 coin on kill"
    self.descriptionLvlTwo = "Activating shield, fills quiver with COIN arrows, get 2 coins on kill"
    self.descriptionLvlThree = "Activating shield, fills quiver with COIN arrows, get 3 coins on kill"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonCoinArrow/aeonCoinArrow.png"
    self.modifiers = {1, 2, 3}
    self.cost = {3, 4, 5}
end

function AeonGoldArrow:apply()
    local shield = GAME_OBJECT.upgrades.activeList['as']
    if shield and shield.aeonButton then
        shield.aeonButton.goldArrowCount = self.modifiers[self.lvl]
    end
end
