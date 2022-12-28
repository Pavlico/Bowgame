import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('ElvenQuiver').extends(Upgrade)
function ElvenQuiver:init(active, lvl)
    self.id = "bos"
    self.upgradeType = "hero"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Elven Quiver"
    self.descriptionLvlOne = "Your quiver can now hold 4 arrows"
    self.descriptionLvlTwo = "Your quiver can now hold 5 more arrows"
    self.descriptionLvlThree = "Your quiver can now hold 6 more arrows"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end