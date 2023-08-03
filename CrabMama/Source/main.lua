import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "Game/GameInitiator"
import "Game/Menu"
import "Game/Stage"

local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(60)

function pd.start()
  -- ShowGameMenu()
  Stage(7, 3, 10)
  
end

function pd.initGame()
    -- gfx.setBackgroundColor(gfx.kColorBlack)
    pd.start()
end

function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()
end
pd.initGame()