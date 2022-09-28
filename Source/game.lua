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
import "screen"
import "scenerio"
import "elevator"

local gfx = playdate.graphics
local pd = playdate

---
---
-- monster = Fly(2,330, "arc", 2, 2, 6)
-- monster2 = Fly(3,368, "arc", 2, 2, 3)
-- -- monster = Buzzin(2,200, _, 1,2,4)
-- -- monster = Buzzin(1,250, _, 1,2,4)
-- monster = Buzzin(3,120, _, 1,2,4)
-- monster = Buzzin(3,360, _, 1,2,4)
-- monster2 = Fly(3,269, "line", 2, 2, 6)

class('Game').extends()
function Game:init()
  self.state = "Menu"
  self.heroSprite = Hero()
  self.heroIndicator = HeroIndicator()
  self.ladder = Ladder()
  self.ground = Ground()
  self.tower = Tower()
  self.rotor = Rotor()
  self.line = Line()
end

function Game:update()
  if pd.buttonJustPressed(pd.kButtonLeft) then
    self:resetAnimations()
    self.load = true
end
end

function Game:ManageGame()
  if self.state == STATE_GAME or true then
    self.heroSprite = Hero()
    self.heroIndicator = HeroIndicator()
    self.ladder = Ladder()
    self.ground = Ground()
    self.tower = Tower()
    self.rotor = Rotor()
  end
  if self.state == STATE_UPGRADE_MENU then
    ---SHOW MENU
  end
  if self.state == STATE_MENU then
    ---SHOW MENU
  end
  if self.state == STATE_END then
    ---SHOW MENU
  end
  
end

function Game:manageSharedContent()
    local ladderCrank = pd.getCrankTicks(90)
    self.ladder.crank = ladderCrank
    self.heroSprite.crank = ladderCrank
    self.heroSprite.position = self.ladder.position + 10 -- prevents from offset when loading arrow on fast movement
    self.heroIndicator.position = self.heroSprite.position
    self.line.positionY = self.ladder.position - 45
    -- self.line:drawElevatorLine(self.ladder.position - 25)
    
    screen.manageOffset()
end
