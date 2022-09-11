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
import "game"
import "menu"

local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(40)

local game = nil

function pd.start()
  game = Game()
  initBg()
end

local function menuOn()
  menu = MenuGrid()
end
menuOn()
function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()
  if game ~= nil then
    game:manageSharedContent()
  end
end
