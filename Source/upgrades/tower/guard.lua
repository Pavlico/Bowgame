import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('Guard').extends(Upgrade)
function Guard:init(active)
    self.id = "g"
    self.upgradeType = "Tower"
    self.lvl = nil
    self.active = active
    self.name = "Guard"
    self.description = "Adds window to your tower with guard inside. Once every 10 sec fires arrow in random direction"
    self.image = "images/upgrades/rainofarrows"
end