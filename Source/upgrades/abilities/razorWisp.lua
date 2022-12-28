import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('RazorWisp').extends(Upgrade)
function RazorWisp:init(active, lvl)
    self.id = "rw"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Razor Wisp"
    self.descriptionLvlOne = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 2 moves. To use press DOWN. Cooldown: 20sec"
    self.descriptionLvlTwo = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 3 moves. To use press DOWN. Cooldown: 20sec"
    self.descriptionLvlThree = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 4 moves To use press DOWN. Cooldown: 20sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end