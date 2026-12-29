import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'elevator'
import 'game'

local gfx = playdate.graphics
local pd = playdate

local canMoveOffset = false
local offsetIncrement = 3
local offsetX, offsetY  = gfx.getDrawOffset()
local moveCameraTrigger = pd.kButtonA
local shade = gfx.image.new("images/ui/blanket.png"):fadedImage(0.5, playdate.graphics.image.kDitherTypeBayer8x8)
local blanket = gfx.image.new("images/ui/blanket.png")

class("screen").extends()
function screen.manageOffset()
    if pd.buttonJustPressed(moveCameraTrigger) and GAME_OBJECT.pause == false then
      if canMoveOffset == true then
        canMoveOffset = false
      else 
        canMoveOffset = true
        if offsetIncrement == -3 then
          offsetIncrement = 3
        else 
          offsetIncrement = -3
        end
      end
    end
    if canMoveOffset == true then
      canMoveOffset  = screen.moveCamera(offsetX, offsetY)
    end
  end

function screen.moveCamera(offsetX, offsetY)
    offsetX, offsetY  = gfx.getDrawOffset()
    offsetX = offsetX + offsetIncrement
    if offsetX < -300 or offsetX > 0 then
      return false, offsetX, offsetY
    end
    gfx.setDrawOffset(offsetX,offsetY)
    return true, offsetX, offsetY
end

function screen.refreshScreen(speed, call)
  -- Camera offset can persist across scene swaps; always normalize before building
  -- a fresh screen so menu/restart starts from a stable origin.
  gfx.setDrawOffset(0, 0)
  Blanket(speed, call)
end

class("Blanket").extends(gfx.sprite)
function Blanket:init(speed, call)
  Blanket.super.init(self)
  self.updated = false
  self.call = call
  self.speed = speed
  self:setZIndex(20000)
  self:moveTo(800, 0)
  self:setImage(blanket)
  self:add()
end

function Blanket:update()
  Blanket.super.update(self)
  if self.updated == false then
    self.updated = true
    gfx.setDrawOffset(0, 0)
    local list = gfx.sprite.getAllSprites()
    for i,v in pairs(list) do 
      if v.className ~= "Blanket" then
        v:remove()
      end
    end
    gfx.clear()
    self:removeTimers()
    local function start()
        self:remove()
    end
    self.call()

    pd.timer.new(1000, start)
  end
end

function Blanket:removeTimers()
  local timerArray = pd.timer.allTimers()
  for _, elm in ipairs(timerArray) do
    elm:remove()
  end
end

class("BlurBlack").extends(gfx.sprite)
function BlurBlack:init()
    BlurBlack.super.init(self)
    self.updated = false
  self:setCenter(0, 0)
  self:setIgnoresDrawOffset(true)
  self:setZIndex(30000)
  self:moveTo(0, 0)
    self:setImage(blanket)
    -- local list = gfx.sprite.getAllSprites()
    -- for i,v in pairs(list) do 
    --   if v.className ~= "BlurBlack" then
    --     v:remove()
    --   end
    -- end
    self:add()
end

class("Shade").extends(gfx.sprite)
function Shade:init()
  Shade.super.init(self)
  self.fadedAlpha = 0.5
  self.updated = false
  self:setZIndex(0)
  self:setImage(shade)
  self:moveTo(0, 0)
  self:add()
end
