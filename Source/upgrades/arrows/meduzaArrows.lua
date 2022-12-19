import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('MeduzaArrows').extends(Upgrade)
function MeduzaArrows:init(active)
    self.id = "ma"
    self.upgradeType = "Arrow"
    self.lvl = nil
    self.active = active
    self.name = "Meduza's Arrows"
    self.description = "If hit kills the creep, turns it into stone that falls down, dealing 1 dmg to monsters it falls into"
    self.image = "images/upgrades/rainofarrows"
end