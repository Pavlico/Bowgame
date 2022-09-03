import "env"
import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "enemies/fly"
import "enemies/buzzin"
import "setup"
import "background"

local gfx = playdate.graphics
local pd = playdate
heroSprite = Hero()
heroIndicator = HeroIndicator()
ladder = Ladder()
ground = Ground()
tower = Tower()

monster = Fly(2,330, "arc", 2, 2, 6)
monster2 = Fly(3,368, "arc", 2, 2, 3)
-- monster = Buzzin(2,200, _, 1,2,4)
-- monster = Buzzin(1,250, _, 1,2,4)
monster = Buzzin(3,120, _, 1,2,4)
monster = Buzzin(3,360, _, 1,2,4)
monster2 = Fly(3,269, "line", 2, 2, 6)
local arrowSprite 
function pd.leftButtonDown()
  arrowSprite = Arrow(heroSprite.position)
  arrowSprite:add()
end

function pd.leftButtonUp()
  arrowSprite.currentY = heroSprite.position
end


function ManageSharedContent()
    local ladderCrank = pd.getCrankTicks(90)
    ladder.crank = ladderCrank
    heroSprite.crank = ladderCrank
    heroSprite.position = ladder.position + 5 -- prevents from offset when loading arrow on fast movement
    heroIndicator.position = heroSprite.position
    drawElevatorLine(ladder.position - 25)
    manageOffset()
end
