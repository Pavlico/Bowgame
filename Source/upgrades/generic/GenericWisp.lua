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

local destroyTable, result = gfx.imagetable.new("images/upgrades/generic/destroyWisp")
local destroyAnimation = gfx.animation.loop.new(1000, destroyTable)
destroyAnimation.shouldLoop = false

class('GenericWispAbility').extends(gfx.sprite)
function GenericWispAbility:init()
    GenericWispAbility.super.init(self)
    self.currentAnimation = nil
    self.destroyAnimation = destroyAnimation
    self.touched = false
    self.cd = nil
    self:setCollideRect(0,0,24,24)
    self:setGroups({COLLISION_GROUPS.wisp})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
end

function GenericWispAbility:update()
    GenericWispAbility.super.update(self)
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == ARROW_CLASS and self.touched == false then
            overlappingSprites[i]:remove()
            self.touched = true
            self.destroyAnimation.frame = 1
            self.currentAnimation = self.destroyAnimation
            pd.timer.new(destroyAnimation.endFrame * 100, function()
                self:onDestroyed()
            end)
            self:applyUpgrade()
        end
    end
end

function GenericWispAbility:applyUpgrade()
end

function GenericWispAbility:onDestroyed()
    self:remove()
end
