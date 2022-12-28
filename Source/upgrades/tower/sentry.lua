import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('Sentry').extends(Upgrade)
function Sentry:init(active, lvl)
    self.id = "s"
    self.upgradeType = "Tower"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Sentry"
    self.descriptionLvlOne = "Adds window to your tower with guard inside. Once every 11sec fires arrow in random direction"
    self.descriptionLvlTwo = "Adds window to your tower with guard inside. Once every 8sec fires arrow in random direction"
    self.descriptionLvlThree = "Adds window to your tower with guard inside. Once every 6sec fires arrow in random direction"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end