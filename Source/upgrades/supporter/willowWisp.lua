import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active)
    self.id = "ww"
    self.upgradeType = "Support"
    self.lvl = nil
    self.active = active
    self.name = "Willow's Wisp"
    self.description = "Wisp will appear in random area, if hitted will stop moving of the enemies. Cd:30sec Active:4sec"
    self.image = "images/upgrades/rainofarrows"
end