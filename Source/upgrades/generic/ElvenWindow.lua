import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'

local gfx = playdate.graphics
local pd = playdate

local windowTable, result = gfx.imagetable.new("images/upgrades/generic/elvenWindow/windowOpen")
local windowAnimation = gfx.animation.loop.new(500, windowTable)


class('ElvenWindow').extends(Upgrade)
function ElvenWindow:init(active, lvl)
    self.id = "aw"
    self.upgradeType = "generic"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Adds window to your tower. When passed by fills your quiver. With lvls lowers the cooldown."
    self.active = active
    self.name = "Elven Window"
    self.descriptionLvlOne = "Adds window to your tower. When passed by fills your quiver. Cd 60 sec."
    self.descriptionLvlTwo = "Adds window to your tower. When passed by fills your quiver. Cd 45 sec."
    self.descriptionLvlThree = "Adds window to your tower. When passed by fills your quiver. Cd 30 sec."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/elvenWindow/ElvenWindowIcon.png"
    self.modifiers = {60, 45, 30}
    self.cost = {1, 2, 3}
end

function ElvenWindow:apply()
    ElvenWindowAbillity(self.modifiers[self.lvl])
end

class('ElvenWindowAbillity').extends(gfx.sprite)
function ElvenWindowAbillity:init(cd)
    ElvenWindowAbillity.super.init(self)
    self.cd = cd
    self.currentAnimation = windowAnimation
    self.active = true
    self:moveTo(10,55)
    self.closedImg = gfx.image.new("images/upgrades/generic/elvenWindow/windowClosed.png")
    self:add()
end

function ElvenWindowAbillity:update()
    ElvenWindowAbillity.super.update(self)
    if self.active then
        if GAME_OBJECT.hero.y > 50 and GAME_OBJECT.hero.y < 60  then
            self.active = false
            GAME_OBJECT.hero.quiverCurrent = GAME_OBJECT.hero.quiverSize
            function activate()
                self.active = true
            end
            pd.timer.new(self.cd * 1000, activate)
        end
        self:setImage(self.currentAnimation:image())
        return
    end
    self:setImage(self.closedImg)
end