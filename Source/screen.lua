import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'elevator'

local gfx = playdate.graphics
local pd = playdate

local canMoveOffset = false
local offsetIncrement = 3
local offsetX = 0
local offsetY
local moveCameraTrigger = pd.kButtonB

class("screen").extends()
function screen.manageOffset()
    if pd.buttonJustPressed(moveCameraTrigger) then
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
    gfx.sprite.redrawBackground()
    return true, offsetX, offsetY
end

function screen.refreshScreen(speed, call)
  Blanket(speed, call)
end

class("Blanket").extends(gfx.sprite)
function Blanket:init(speed, call)
  Blanket.super.init(self)
  local image = gfx.image.new("images/ui/blanket.png")
  self.updated = false
  self.call = call
  self.speed = speed
  self:setImage(image)
  self:setZIndex(500)
  self:moveTo(800, 0)
  self:add()
end

function Blanket:update()
  Blanket.super.update(self)
  print(self.x, self.y)
  self:moveBy(-self.speed,0)
  if self.x < 0 and self.updated == false then
    self.updated = true
    local list = gfx.sprite.getAllSprites()
    for i,v in pairs(list) do 
      if v.className == "Blanket" then
        list[i] = nil
      end
    end
    gfx.clear()
    gfx.sprite.removeSprites(list)
    self.call()
  end
  if self.x < - 800 then
    self:remove()
  end
end