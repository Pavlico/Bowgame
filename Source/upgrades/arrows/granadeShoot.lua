import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('GranadeShoot').extends(Upgrade)
function GranadeShoot:init(active, lvl)
    self.id = "gs"
    self.upgradeType = "Arrow"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Granade Shoot"
    self.descriptionLvlOne = "Every 10 shoots explodes dealing 1 dmg in area"
    self.descriptionLvlTwo = "Every 8 shoots explodes dealing 1 dmg in area"
    self.descriptionLvlThree = "Every 6 shoots explodes dealing 1 dmg in area"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end