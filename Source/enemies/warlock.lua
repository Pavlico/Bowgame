import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'

local gfx = playdate.graphics
local pd = playdate
ARROW_CLASS = "Arrow"
local moveImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockwalk")
local moveAnimation = gfx.animation.loop.new(100, moveImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockdeath")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local standImageTable, result = gfx.imagetable.new("images/enemies/warlock/warlockstand")
local standAnimation = gfx.animation.loop.new(150, standImageTable)
deathAnimation.shouldLoop = false
class('Warlock').extends(DefaultEnemy)
function Warlock:init(speed, y, pattern, health, attackSpeed, attackReload)
    y = 351
    pattern = "line"
    Warlock.super.init(self, speed, y, health, attackSpeed, attackReload)
    self.deathAnimation = deathAnimation
    self.moveAnimation = moveAnimation
    self.standAnimation = standAnimation
    self.currentAnimation = self.moveAnimation
    self:setCollideRect(20, 42, 22, 25)
    self.movingPattern = pattern
    self:add()
end
function Warlock:update()
    Warlock.super.update(self)
    if self.stopped == true and self.dead == false then
        self.currentAnimation = self.standAnimation
    end
end

class('Shield').extends(gfx.sprite)
function Shield:init(x)
end
