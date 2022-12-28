import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('BookOfSpells').extends(Upgrade)
function BookOfSpells:init(active, lvl)
    self.id = "bos"
    self.upgradeType = "hero"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Book Of Spells"
    self.descriptionLvlOne = "Reduces cooldown of all abilities by 5%"
    self.descriptionLvlTwo = "Reduces cooldown of all abilities by 10%"
    self.descriptionLvlThree = "Reduces cooldown of all abilities by 20%"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end