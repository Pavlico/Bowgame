import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import "arrow"
import "hero"
import "enemies/fly"
import "setup"
local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(30)
heroSprite = Hero()
ladder = Ladder()
monster = Fly(4,100, "line", 2)
monster2 = Fly(4,150, "arc", 2)
monster3 = Fly(4,40, "chaotic", 1)

monster = Fly(4,34, "line", 2)
monster2 = Fly(4,69, "arc", 2)
monster3 = Fly(4,90, "chaotic", 1)
setupGame()
local arrowSprite 
function pd.leftButtonDown()
  arrowSprite = Arrow(heroSprite.position)
  arrowSprite:add()
end

function pd.leftButtonUp()
  arrowSprite.currentY = heroSprite.position
end

function pd.rightButtonDown()

end

function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  local ladderCrank = pd.getCrankTicks(90)
  ladder.crank = ladderCrank
  heroSprite.crank = ladderCrank
  heroSprite.position = ladder.position + 5 -- prevents from offset when loading arrow on fast movement
  drawElevatorLine(ladder.position - 25)
  pd.frameTimer.updateTimers()
  manageOffset()
end
