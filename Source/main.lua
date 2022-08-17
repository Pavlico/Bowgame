import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import "arrow"
import "hero"
import "enemies/fly"
import "setup"
local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(30)
heroSprite = Hero()
ladder = Ladder()
monster = Fly(1,100)
monster2 = Fly(3,150)
monster3 = Fly(2,40)
setupGame()
function pd.leftButtonDown()
  local arrowSprite = Arrow(heroSprite.position)
  arrowSprite:add()
end

function pd.leftButtonUp()
  
end
function pd.update()
  gfx.sprite.update()
  local ladderCrank = pd.getCrankTicks(90)
  ladder.crank = ladderCrank
  heroSprite.crank = ladderCrank
  heroSprite.position = ladder.position + 5 -- prevents from offset when loading arrow on fast movement
  drawElevatorLine(ladder.position - 25)
end

 