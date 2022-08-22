import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'elevator'

local gfx = playdate.graphics
local pd = playdate

local canMoveOffset = false
local offsetIncrement = 3
local offsetX = 0
local offsetY
local moveCameraTrigger = pd.kButtonB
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
        local offsetX, offsetY  = gfx.getDrawOffset()
        backgroundImage:draw(offsetX, offsetY)
        bgsprite:add()
        return bgsprite
end

function manageOffset()
    if pd.buttonJustPressed(moveCameraTrigger) then
      if canMoveOffset == true then
        canMoveOffset = false
      else 
        canMoveOffset = true
        if offsetIncrement == -3 then
          offsetIncrement = 3
        else 
          offsetIncrement = -3
        end
      end
    end
    if canMoveOffset == true then
      canMoveOffset  = moveCamera(offsetX, offsetY)
    end
  end

  function moveCamera(offsetX, offsetY)
    offsetX, offsetY  = gfx.getDrawOffset()
    offsetX = offsetX + offsetIncrement
    print(", ", canMoveOffset, offsetX)

      if offsetX < -300 or offsetX > 0 then
        return false, offsetX, offsetY
      end
      gfx.setDrawOffset(offsetX,offsetY)
      gfx.sprite.redrawBackground()
      return true, offsetX, offsetY
  end