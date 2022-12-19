import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('AeonShield').extends(Upgrade)
function AeonShield:init(active)
    self.id = "as"
    self.upgradeType = "Tower"
    self.lvl = nil
    self.active = active
    self.name = "Aeon Shield"
    self.description = "Once during night creates barrier that is not penetrable by projectiles. Activate with A button. Active:4sec "
    self.image = "images/upgrades/rainofarrows"
end