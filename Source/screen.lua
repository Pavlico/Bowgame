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
local moveCameraTrigger = pd.kButtonB

class("screen").extends()
function screen.manageOffset()
  print(GAME_OBJECT.pause)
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
    gfx.sprite.redrawBackground()
    return true, offsetX, offsetY
end

function screen.refreshScreen(speed, call)
  Blanket(speed, call)
end

class("Blanket").extends(gfx.sprite)
function Blanket:init(speed, call)
  Blanket.super.init(self)
  self.updated = false
  self.call = call
  self.speed = speed
  self:setZIndex(2000)
  self:moveTo(800, 0)
  self.blanket = BlurBlack(speed)
  self:add()
end

function Blanket:update()
  Blanket.super.update(self)
  if self.blanket.fadedAlpha >= 1 and self.updated == false then
    self.updated = true
    local list = gfx.sprite.getAllSprites()
    for i,v in pairs(list) do 
      if v.className ~= "Blanket" then
        v:remove()
      end
    end
    gfx.clear()
    self:removeTimers()
    gfx.setDrawOffset(0,0)
    BlurFromBlack(2)
    self.blanket:remove()
    self.call()
  end
  if self.blanket.fadedAlpha <= 0 and self.updated then
    self:remove()
  end
end

function Blanket:removeTimers()
  local timerArray = pd.timer.allTimers()
  for _, elm in ipairs(timerArray) do
    elm:remove()
  end
end

class("BlurBlack").extends(gfx.sprite)
function BlurBlack:init(speed, call)
    BlurBlack.super.init(self)
    local image = gfx.image.new("images/ui/blanket.png")
    self.updated = false
    self.call = call
    self.speed = speed * 0.01
    self.img = image
    self:setZIndex(2000)
    self:moveTo(0, 0)
    self.fadedAlpha = 0
    self:add()
end
function BlurBlack:update()
    BlurBlack.super.update(self)
    local image = self.img:fadedImage(self.fadedAlpha, playdate.graphics.image.kDitherTypeBayer8x8)
    self:setImage(image)
    self.fadedAlpha = self.fadedAlpha + self.speed
    if self.fadedAlpha >= 1 then
      if self.call ~= nil then
        self.call()
      end
      local list = gfx.sprite.getAllSprites()
        for i,v in pairs(list) do 
          if v.className ~= "Blanket" or v.className ~= "BlurBlack" then
            v:remove()
          end
        end
        gfx.clear()
    end
end

class("BlurFromBlack").extends(gfx.sprite)
function BlurFromBlack:init(speed, call)
  BlurFromBlack.super.init(self)
    local image = gfx.image.new("images/ui/blanket.png")
    self.updated = false
    self.call = call
    self.speed = speed * 0.01
    self.img = image
    self:setZIndex(2000)
    self:setImage(image)
    self:moveTo(0, 0)
    self.fadedAlpha = 1
    self:add()
end
function BlurFromBlack:update()
  BlurFromBlack.super.update(self)
    local image = self.img:fadedImage(self.fadedAlpha, playdate.graphics.image.kDitherTypeBayer8x8)
    self:setImage(image)
    self.fadedAlpha = self.fadedAlpha - self.speed
    if self.fadedAlpha <= 0 then
      if self.call ~= nil then
        self.call()
      end
      self:remove()
    end
end

class("Shade").extends(gfx.sprite)
function Shade:init()
  Shade.super.init(self)
  self.fadedAlpha = 0.5
  local image = gfx.image.new("images/ui/blanket.png")
  image = image:fadedImage(self.fadedAlpha, playdate.graphics.image.kDitherTypeBayer8x8)
  self.updated = false
  self:setZIndex(0)
  self:setImage(image)
  self:moveTo(0, 0)
  self:add()
end
