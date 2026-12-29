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
    self.longDescription = "Adds window to your tower. When near it, press LEFT to fill your quiver. With lvls lowers the cooldown."
    self.active = active
    self.name = "Elven Window"
    self.descriptionLvlOne = "Adds window to your tower. Near it press LEFT to fill your quiver. Cd 60 sec."
    self.descriptionLvlTwo = "Adds window to your tower. Near it press LEFT to fill your quiver. Cd 45 sec."
    self.descriptionLvlThree = "Adds window to your tower. Near it press LEFT to fill your quiver. Cd 30 sec."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/elvenWindow/ElvenWindowIcon.png"
    self.modifiers = {60, 45, 30}
    self.cost = {1, 2, 3}
end

function ElvenWindow:apply()
    ElvenWindowAbillity(self.modifiers[self.lvl])
end

class('ElvenWindowAbillity').extends(gfx.sprite)
local ACTIVATION_RANGE = 20

-- No left-button art exists in images/ui, so the prompt icon is drawn in code.
local function makeLeftButtonIcon()
    local img = gfx.image.new(16, 16)
    gfx.pushContext(img)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRoundRect(0, 0, 16, 16, 3)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawRoundRect(0, 0, 16, 16, 3)
    gfx.fillTriangle(4, 8, 11, 3, 11, 13)
    gfx.popContext()
    return img
end

function ElvenWindowAbillity:init(cd)
    ElvenWindowAbillity.super.init(self)
    self.cd = cd
    self.currentAnimation = windowAnimation
    self.active = true
    self:moveTo(10,55)
    self.closedImg = gfx.image.new("images/upgrades/generic/elvenWindow/windowClosed.png")
    self:add()
    self.prompt = gfx.sprite.new(makeLeftButtonIcon())
    self.prompt:moveTo(32, 55)
    self.prompt:setZIndex(200)
    self.prompt:add()
    self.prompt:setVisible(false)
end

function ElvenWindowAbillity:update()
    ElvenWindowAbillity.super.update(self)
    local hero = GAME_OBJECT.hero
    local open = self.active and hero.quiverCurrent >= 1
    local near = open and math.abs(hero.y - self.y) <= ACTIVATION_RANGE
    self.prompt:setVisible(near and not GAME_OBJECT.pause)
    if near and not GAME_OBJECT.pause and pd.buttonJustPressed(pd.kButtonLeft) then
        self.active = false
        self.prompt:setVisible(false)
        hero:fillQuiver(hero.quiverKind)
        pd.timer.new(self.cd * 1000, function()
            self.active = true
        end)
    end
    if self.active and hero.quiverCurrent >= 1 then
        self:setImage(self.currentAnimation:image())
        return
    end
    self:setImage(self.closedImg)
end