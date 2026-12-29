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

-- Aeon Replenish (upgrades.txt): restores all arrows in the quiver on shield activation.
-- Icons/descriptions intentionally skipped for now, see upgrades.txt.
class('AeonReplenish').extends(Upgrade)
function AeonReplenish:init(active, lvl)
    self.id = "ar"
    self.upgradeType = "shield"
    self.lvl = lvl
    self.lvlShop = lvl
    self.active = active
    self.name = "Replenish"
    self.longDescription = "When activating AEON SHIELD, on the first activation heals 5/10/15 hp and refills the quiver to full every time."
    self.descriptionLvlOne = "Activating shield, heals 5 hp on first activation and refills the quiver to full."
    self.descriptionLvlTwo = "Activating shield, heals 10 hp on first activation and refills the quiver to full."
    self.descriptionLvlThree = "Activating shield, heals 15 hp on first activation and refills the quiver to full."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonReplenish/aeonReplinishIcon.png"
    self.cost = {3, 4, 5}
end

function AeonReplenish:apply()
    local shield = GAME_OBJECT.upgrades.activeList['as']
    if shield and shield.aeonButton then
        shield.aeonButton.replenishArrows = true
    end
end
