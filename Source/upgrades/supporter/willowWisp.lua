import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active, lvl)
    self.id = "ww"
    self.upgradeType = "Support"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = ""
    self.active = active
    self.name = "Willow's Wisp"
    self.descriptionLvlOne = "Once each wave, Wisp will appear in random area, if hitted will stop enemies from moving for 3 sec"
    self.descriptionLvlTwo = "Once each wave, Wisp will appear in random area, if hitted will stop enemies from moving for 5 sec"
    self.descriptionLvlThree = "Once each wave, Wisp will appear in random area, if hitted will stop enemies from moving for 7 sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end