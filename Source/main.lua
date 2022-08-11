import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import "arrow"
import "hero"
local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(30)
heroSprite = Hero()

function pd.leftButtonDown()
  heroSprite.canMove = false
  arrowSprite = Arrow(heroSprite.position - 10)
  heroSprite.fire = true
  heroSprite.load = true
  arrowSprite:add()
  arrowSprite:setVisible(false)
  arrowSprite.arrowLoad = true
end

function pd.leftButtonUp()
  heroSprite.fire = false
  heroSprite.canMove = true
  heroSprite.load = false
  heroSprite.power = false
  heroSprite.release = true
  arrowSprite.arrowLoad = false
  arrowSprite.arrowFired = true
end
function pd.update()
  gfx.sprite.update()
  heroSprite:prepareAndShoot()
  if heroSprite.fire == true then
    heroSprite:prepareAndShoot()
  end
end
