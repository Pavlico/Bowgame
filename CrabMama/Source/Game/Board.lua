import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'


class('Board').extends(gfx.sprite)
function Board:init()
    Board.super.init(self)
end

function Board:update()
    Board.super.update(self)
end
