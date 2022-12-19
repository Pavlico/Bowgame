import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('Vanguard').extends(Upgrade)
function Vanguard:init(active)
    self.id = "vg"
    self.upgradeType = "Tower"
    self.lvl = nil
    self.active = active
    self.name = "Vanguard"
    self.description = "Your ladder gets a shield that can block 5 dmg each round"
    self.image = "images/upgrades/rainofarrows"
end