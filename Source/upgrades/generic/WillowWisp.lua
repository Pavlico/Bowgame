import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'upgrades/generic/GenericWisp'

local gfx = playdate.graphics
local pd = playdate

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/willowWisp/willowWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)


local existingButtonSprite = nil

class('WillowWisp').extends(Upgrade)
function WillowWisp:init(active, lvl)
    self.id = "ww"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Destroying Willow Wisp gives you 1 extra reroll. Spawns every 50 sec."
    self.active = active
    self.name = "Aeon Shield"
    self.descriptionLvlOne = "Destroying Willow Wisp gives you 1 extra reroll. Spawns every 50 sec."
    self.descriptionLvlTwo = "Destroying Willow Wisp gives you 2 extra rerolls. Spawns every 50 sec."
    self.descriptionLvlThree = "Destroying Willow Wisp gives you 3 extra rerolls. Spawns every 50 sec."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/willowWisp/WillowWispIcon.png"
    self.modifiers = {7}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function WillowWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = WillowWispAbility()
    end
    existingButtonSprite.cd = self.modifiers[self.lvl]
    existingButtonSprite.addition = self.lvl
end

class('WillowWispAbility').extends(GenericWispAbility)
function WillowWispAbility:init()
    WillowWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.cd = nil
    self.addition = nil
    self:add()
end

function WillowWispAbility:update()
    WillowWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
end

function WillowWispAbility:remove()
    WillowWispAbility.super.remove(self)
    GAME_OBJECT.freeReroll = GAME_OBJECT.freeReroll + self.addition
end