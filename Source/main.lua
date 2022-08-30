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
import "ingame"
local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(30)

setupGame()


function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()
  ManageSharedContent()
end
