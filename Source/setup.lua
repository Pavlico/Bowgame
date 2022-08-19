import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'elevator'

local gfx = playdate.graphics
local pd = playdate

local offsetX = 0

function setupGame()
    Rotor()
    -- Ladder()
    -- Hero()
    gfx.sprite.setBackgroundDrawingCallback(
        function( x, y, width, height )
            backgroundImage:draw( 0, 0 )
        end
    )

end


function playdate.graphics.sprite.setBackgroundDrawingCallback(drawCallback)
        local bgsprite = gfx.sprite.new()
        bgsprite:setSize(playdate.display.getSize())
        backgroundImage = gfx.image.new("images/background/background")
        bgsprite:setCenter(0, 0)
        bgsprite:setImage(backgroundImage)
        bgsprite:moveTo(0, 0)
        bgsprite:setZIndex(-32768)
        local offsetX, _  = gfx.getDrawOffset()
        backgroundImage:draw( offsetX, 0 )
        bgsprite:add()
        return bgsprite
end

function moveCamera()
    if pd.buttonIsPressed(pd.kButtonRight) then
      ladder.canMove = false
      heroSprite.canMove = false
      local ladderCrank = pd.getCrankTicks(180)
      offsetX = offsetX - ladderCrank
      if offsetX < -300 then
        offsetX = -300
      end
      if offsetX > 0 then
        offsetX = 0
      end
      gfx.setDrawOffset(offsetX,0)
      gfx.sprite.redrawBackground()
    end
    if pd.buttonJustReleased(pd.kButtonRight) then
      ladder.canMove = true
      heroSprite.canMove = true
    end
  end