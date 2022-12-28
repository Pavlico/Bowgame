import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('CallDown').extends(Upgrade)
function CallDown:init(active, lvl)
    self.id = "cd"
    self.upgradeType = "Support"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Call Down"
    self.descriptionLvlOne = "Once each wave support from the air shows up, cut the rope with arrow to drop stone that will deal 1 damage"
    self.descriptionLvlTwo = "Once each wave support from the air shows up, cut the rope with arrow to drop stone that will deal 2 damage"
    self.descriptionLvlThree = "Once each wave support from the air shows up, cut the rope with arrow to drop stone that will deal 3 damage"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end