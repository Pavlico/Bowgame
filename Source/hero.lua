import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'

local gfx = playdate.graphics
local pd = playdate
local standImageTable, result = gfx.imagetable.new("images/hero/heroStand")
local standAnimator = gfx.animation.loop.new(400, standImageTable)
print(result)
local loadImageTable, result = gfx.imagetable.new("images/hero/arrowLoad")
local loadAnimator = gfx.animation.loop.new(75, loadImageTable)
print(result)
local chargeImageTable, result = gfx.imagetable.new("images/hero/arrowCharge")
local chargeAnimator = gfx.animation.loop.new(100, chargeImageTable)
print(result)
local fireImageTable, result = gfx.imagetable.new("images/hero/arrowFire")
local fireAnimator = gfx.animation.loop.new(100, fireImageTable)
print(result)

class('Hero').extends(gfx.sprite)
function Hero:init()
    Hero.super.init(self)
    self.load = false
    self.charge = false
    self.release = false
    self.canMove = true
    self.position = 120
    self.maxUp = 10
    self.maxDown = 190
    self.positionX = 19
    Hero:resetAnimations()
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    self:moveHero()
end
function Hero:moveHero()
    if self.canMove == true then
        local ladderCrank = pd.getCrankTicks(90)
        self.position = self.position + ladderCrank
        if self.position <= self.maxUp then
            self.position = self.maxUp
        end
        if self.position >= self.maxDown then
            self.position = self.maxDown
        end
    end
end

function Hero:manageActions()
    if self.load == false and self.charge == false and self.release == false then
        standAnimator:draw(self.positionX, self.position)
    end
    if self.load == true then
        self:loadArrow()
    end
    if self.charge == true then
        self:powerUpArrow()
    end
    if self.release == true then
        self:releaseArrow()
    end
end

function Hero:loadArrow()
    if loadAnimator.paused == true then
        loadAnimator.paused = false
        loadAnimator.frame = loadAnimator.startFrame
    end
    loadAnimator:draw(self.positionX, self.position)
    if loadAnimator.frame == 8 then
        self.load = false
        self.charge = true
    end
end

function Hero:powerUpArrow()
    chargeAnimator:draw(self.positionX, self.position)
end

function Hero:releaseArrow()
    if fireAnimator.paused == true then
        fireAnimator.paused = false
    end
    fireAnimator:draw(self.positionX, self.position)
    if fireAnimator.frame == 3 then
        self.load = false
        self.charge = false
        self.release = false
    end
end

function Hero:resetAnimations()
    loadAnimator.frame = loadAnimator.startFrame
    loadAnimator.paused = true
    fireAnimator.frame = fireAnimator.startFrame
    fireAnimator.paused = true
end