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
  heroSprite:resetAnimations()
  heroSprite.canMove = false
  heroSprite.load = true
  arrowSprite = Arrow(heroSprite.position - 10)
  
end

function pd.leftButtonUp()
  heroSprite.canMove = true
  heroSprite.load = false
  heroSprite.charge = false
  heroSprite.release = true
  arrowSprite.arrowLoad = false
  arrowSprite.arrowFired = true
end
function pd.update()
  gfx.sprite.update()
  heroSprite:manageActions()
end
