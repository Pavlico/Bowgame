import 'upgrades/upgrades'

class('CurvedShot').extends(Upgrade)
function CurvedShot:init(active, lvl)
    self.id = "cs"
    self.upgradeType = "generic"
    self.lvl = lvl or 1
    self.lvlShop = self.lvl
    self.maxLvl = 2
    self.longDescription = "Special arrows can be steered with the crank."
    self.active = active
    self.name = "Curved Shot"
    self.descriptionLvlOne = "Crank to curve special arrows up or down."
    self.descriptionLvlTwo = "Curved arrows pass through enemies and can hit several."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/curvedShot/CurvedShotIcon.png"
    self.cost = {1, 2}
end

function CurvedShot:apply()
    local hero = GAME_OBJECT.hero
    hero.defaultQuiverKind = "curved"
    hero.curvedShotLevel = self.lvl
    hero:fillQuiver("curved")
end
