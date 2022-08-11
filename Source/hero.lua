import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
local imageTable, result = gfx.imagetable.new("images/hero/bow")
local animator = gfx.animation.loop.new(50, imageTable)
-- Image table:
-- My image file is "robot-table-20-20.png", so loading the image table should be "robot"
-- imageTable, result = gfx.imagetable.new( "images/hero/bow" )
-- print( "IMAGE TABLE LOADED", imageTable )
-- if ( result == nil ) then   print( "IMAGE TABLE LOADED", imageTable )
-- else                        print( "ERROR:", result )
-- end

-- -- Animator:
-- animator = gfx.animation.loop.new( 100, imageTable )

class('Hero').extends(gfx.sprite)
function Hero:init()
    Hero.super.init(self)
    self.load = false
    self.power = false
    self.release = false
    self.canMove = true
    self.position = 120
    self.maxUp = 10
    self.maxDown = 210
    self.positionX = 19
    self:setImage(imageTable:getImage(1))
    self:moveTo(self.positionX, self.position)
    self:add()
end

function Hero:update()
    Hero.super.update(self)
    self:moveLadder()
end
function Hero:moveLadder()
    if self.canMove == true then
        local ladderCrank = pd.getCrankTicks(90)
        self.position = self.position + ladderCrank
        if self.position <= self.maxUp then
            self.position = self.maxUp
        end
        if self.position >= self.maxDown then
            self.position = self.maxDown
        end 
        self:moveTo(self.positionX, self.position)
    end
end

function Hero:prepareAndShoot()
    if self.load == true then
        self:loadArrow()
    end
    if self.power == true then
        self:powerUpArrow()
    end
    if self.release == true then
        self:releaseArrow()
    end
end

function Hero:loadArrow()
    self:setVisible(false)
    print("Load current frame = ", animator.frame, " - - - " ,self.load, " load ", self.power, " power ", self.release, " release ")
    animator:draw(self.positionX-30, self.position-22.5)
    if animator.frame == 7 then
        self.load = false
        self.power = true
    end
end

function Hero:powerUpArrow()
    print("Power current frame = ", animator.frame, " - - - " ,self.load, " load ", self.power, " power ", self.release, " release ")
    animator.shouldLoop = true
    if animator.frame == 12 then
        animator.frame = 9
    end
    animator:draw(self.positionX-30, self.position-22.5)
    if self.power == false then
        self.release = true
    end
end

function Hero:releaseArrow()
    print("Release current frame = ", animator.frame, " - - - " ,self.load, " load ", self.power, " power ", self.release, " release ")
    animator:draw(self.positionX-30, self.position-22.5)
    if animator.frame == 1 then
        self.load = false
        self.power = false
        self.release = false
        self:setVisible(true)
    end
end