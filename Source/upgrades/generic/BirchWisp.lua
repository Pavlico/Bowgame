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

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/birchWisp/birchWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)


local existingButtonSprite = nil

class('BirchWisp').extends(Upgrade)
function BirchWisp:init(active, lvl)
    self.id = "bw"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Destroying Birch Wisp gives you unlimited arrows for 7 sec. Cd 60 sec"
    self.active = active
    self.name = "Birch Wisp"
    self.descriptionLvlOne = "Destroying Birch Wisp gives you unlimited arrows for 7 sec. Cd 60 sec"
    self.descriptionLvlTwo = "Destroying Birch Wisp gives you unlimited arrows for 7 sec. Cd 45 sec"
    self.descriptionLvlThree = "Destroying Birch Wisp gives you unlimited arrows for 7 sec. Cd 30 sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/birchWisp/BirchWispIcon.png"
    self.modifiers = {60,45,30}
    self.modifiersActive = {5,7,10}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function BirchWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = BirchWispAbility(self.cooldown)
    end
    existingButtonSprite.cd = self.modifiers[self.lvl]
end

class('BirchWispAbility').extends(GenericWispAbility)
function BirchWispAbility:init(cd)
    BirchWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.cd = cd
    self.active = 7
    self:add()
end

function BirchWispAbility:update()
    BirchWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
end

function BirchWispAbility:applyUpgrade()
    GAME_OBJECT.hero.quiverBirch = true
    GAME_OBJECT.hero.quiverCurrent = GAME_OBJECT.hero.quiverCurrent + 1
    local function stop()
        GAME_OBJECT.hero.quiverBirch = false
    end 
    pd.timer.new(self.active * 1000, stop)
end