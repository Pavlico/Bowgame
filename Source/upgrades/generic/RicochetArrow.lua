import 'upgrades/upgrades'

class('RicochetArrow').extends(Upgrade)
function RicochetArrow:init(active, lvl)
    self.id = "ra"
    self.upgradeType = "generic"
    self.lvl = lvl or 1
    self.lvlShop = self.lvl
    self.maxLvl = 3
    self.longDescription = "Special quiver arrows can be aimed with the crank after hitting an enemy, then ricochet between enemies."
    self.active = active
    self.name = "Ricochet Arrow"
    self.descriptionLvlOne = "Ricochet arrows: aim for 2 seconds after hitting an enemy; ricochets once."
    self.descriptionLvlTwo = "The follow-up arrow ricochets twice."
    self.descriptionLvlThree = "The follow-up arrow ricochets three times."
    self.description = self.descriptionLvlOne
    self.image = "images/hero/arrow"
    self.cost = {1, 2, 3}
end

function RicochetArrow:apply()
    local hero = GAME_OBJECT.hero
    hero.defaultQuiverKind = "ricochet"
    hero.ricochetArrowLevel = self.lvl
    hero:fillQuiver("ricochet")
end
