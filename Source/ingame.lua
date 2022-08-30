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
local gfx = playdate.graphics
local pd = playdate
heroSprite = Hero()
heroIndicator = HeroIndicator()
ladder = Ladder()
COLLISION_GROUPS = {
    arrow = 1,
    enemies = 2,
    tower = 3,
    ground = 4,
    ladder = 5,
    aeon_barrier = 6,
    warlock_barrier = 7,
    enemies_inv = 8,
    trap = 9,
    projectiles = 10
}
monster = Fly(4,340, "line", 2, 2, 3)
monster2 = Fly(3,368, "arc", 2, 2, 1)
monster3 = Fly(4,311, "chaotic", 1, 2, 6)

monster = Buzzin(4,360, _, 1,2,4)
monster2 = Fly(3,269, "arc", 2, 2, 3)
monster3 = Fly(3,190, "chaotic", 1, 2, 3)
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
