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

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/oakWisp/oakWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)


local existingButtonSprite = nil

class('OakWisp').extends(Upgrade)
function OakWisp:init(active, lvl)
    self.id = "ow"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Create barrier that blocks dmg for 7 sec. Activate with button under the tower. Cd 40 sec"
    self.active = active
    self.name = "Aeon Shield"
    self.descriptionLvlOne = "Create barrier that blocks dmg for 3 sec. Activates on hitting button that shows down."
    self.descriptionLvlTwo = "Create barrier that blocks dmg for 5 sec. Activates on hitting button that shows down."
    self.descriptionLvlThree = "Create barrier that blocks dmg for 8 sec. Activates on hitting button that shows down."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/oakWisp/OakWispIcon.png"
    self.modifiers = {7}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function OakWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = OakWispAbility(self.modifiers[self.lvl], self.cooldown)
    end
    
end

class('OakWispAbility').extends(GenericWispAbility)
function OakWispAbility:init()
    OakWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.lineThickness = 6
    self:setBounds(0,0,400,385)
    self:add()
end

function OakWispAbility:update()
    OakWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
end

function OakWispAbility:applyUpgrade()
    self.startDraw = true
    self:fire()
    BulletLine(self.x, self.y - 150, self.x, self.y + 150, 6, 0.3)
end

function OakWispAbility:fire()
    local lineSegment = pd.geometry.lineSegment.new(self.x, self.y - 150, self.x, self.y + 150)
    local overlappingInfo = gfx.sprite.querySpriteInfoAlongLine(lineSegment)
    if overlappingInfo ~= {} then
        for i = 1, #overlappingInfo do
            if (overlappingInfo[i].sprite:getTag() == ENEMY_TAG or overlappingInfo[i].sprite:getTag() == ENEMY_BODY_DMG_TAG) and self.bang == false then
                overlappingInfo[i].health = overlappingInfo[i].health - 1
            end
        end
    end
end

