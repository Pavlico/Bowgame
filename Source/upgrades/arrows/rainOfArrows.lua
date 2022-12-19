import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('RainOfArrows').extends(Upgrade)
function RainOfArrows:init(active)
    self.id = "roa"
    self.upgradeType = "Arrow"
    self.lvl = nil
    self.active = active
    self.name = "Rain of Arrows"
    self.description = "Shots multiple arrows into the sky that falls in area based on power (doesn't use modifiers)"
    self.image = "images/upgrades/rainofarrows"
end