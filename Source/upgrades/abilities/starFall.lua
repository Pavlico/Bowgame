import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('EclipseBeams').extends(Upgrade)
function EclipseBeams:init(active, lvl)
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
end