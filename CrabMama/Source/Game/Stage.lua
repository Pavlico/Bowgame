import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'Shell'
import 'Logic'

local gfx = playdate.graphics
local pd = playdate
local GRID = {}
local PICK_START_X = 51
local PICK_START_Y = 54
PICK_MAP = {}
class('Stage').extends(gfx.sprite)
function Stage:init(shellCount, poolIteration, kidCount)
    Stage.super.init(self)
    -- local bgImage = gfx.image.new("images/background")
    -- self:setImage(bgImage)
    self:moveTo(200, 120)
    self:setZIndex(-1000)
    self.max = 64
    self.poolSize = shellCount
    self.pool = {}
    self.poolIteration = poolIteration
    self.i = nil
    self.j = nil
    self.pickX = PICK_START_X
    self.pickY = PICK_START_Y
    self.pickAddtion = 26
    self:fillPool()
    self:createGrid()
    Pick(51,54)
    self:add()
end

function Stage:update()
    Stage.super.update(self)
end

function Stage:createGrid()
    self.pickX = PICK_START_X
    for i = 1, 8 do
        self.i = i
        GRID[i] = {}
        for j = 1, 8 do
            self.j = j
            if #self.pool == 0 then
                self:fillPool()
            end
            local shellNumber = math.random(1, #self.pool)
            Shell(self.i, self.j, self.pool[shellNumber])
            PICK_MAP[self.pickX .. self.pickY] = {i, j}
            GRID[i][j] = shellNumber
            table.remove(self.pool, shellNumber)
            self.pickY = self.pickY + self.pickAddtion
        end
        self.pickY = PICK_START_Y
        self.pickX = self.pickX + self.pickAddtion
    end
    return GRID
end

function Stage:fillPool()
    for i = 1, self.poolSize do
        for j = 1, self.poolIteration do
            self.pool[#self.pool+1] = i
        end
    end
end