import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'
import "upgradeMenu"
import 'talks/talks.lua'
import 'CoreLibs/nineslice'

local gfx = playdate.graphics
local pd = playdate
local talkCloud = pd.ui.gridview.new(0, 20)
local linesOfText = {}
local textOffsetY = 0
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
local function mirrorNineSlice(baseNineSlice)
    local ix, iy, iw, ih = baseNineSlice.innerRect:unpack()
    local leftW = select(1, baseNineSlice.slices[1]:getSize())
    local centerW = select(1, baseNineSlice.slices[2]:getSize())
    local rightW = select(1, baseNineSlice.slices[3]:getSize())
    local sourceWidth = leftW + centerW + rightW
    local mirroredInnerX = sourceWidth - (ix + iw)

    local mirrored = {
        innerRect = playdate.geometry.rect.new(mirroredInnerX, iy, iw, ih),
        slices = {},
        cache = nil,
        cacheWidth = 0,
        cacheHeight = 0,
        minWidth = baseNineSlice.minWidth,
        minHeight = baseNineSlice.minHeight,
    }

    local mirrorIndex = {3, 2, 1, 6, 5, 4, 9, 8, 7}
    for i = 1, #mirrorIndex do
        local sourceSlice = baseNineSlice.slices[mirrorIndex[i]]
        local sliceW, sliceH = sourceSlice:getSize()
        local flippedSlice = gfx.image.new(sliceW, sliceH)
        gfx.pushContext(flippedSlice)
        sourceSlice:draw(0, 0, gfx.kImageFlippedX)
        gfx.popContext()
        mirrored.slices[i] = flippedSlice
    end

    setmetatable(mirrored, getmetatable(baseNineSlice))
    return mirrored
end

local function flipNineSliceY(baseNineSlice)
    local ix, iy, iw, ih = baseNineSlice.innerRect:unpack()
    local topH = select(2, baseNineSlice.slices[1]:getSize())
    local middleH = select(2, baseNineSlice.slices[4]:getSize())
    local bottomH = select(2, baseNineSlice.slices[7]:getSize())
    local sourceHeight = topH + middleH + bottomH
    local flippedInnerY = sourceHeight - (iy + ih)

    local flipped = {
        innerRect = playdate.geometry.rect.new(ix, flippedInnerY, iw, ih),
        slices = {},
        cache = nil,
        cacheWidth = 0,
        cacheHeight = 0,
        minWidth = baseNineSlice.minWidth,
        minHeight = baseNineSlice.minHeight,
    }

    local flipIndex = {7, 8, 9, 4, 5, 6, 1, 2, 3}
    for i = 1, #flipIndex do
        local sourceSlice = baseNineSlice.slices[flipIndex[i]]
        local sliceW, sliceH = sourceSlice:getSize()
        local flippedSlice = gfx.image.new(sliceW, sliceH)
        gfx.pushContext(flippedSlice)
        sourceSlice:draw(0, 0, gfx.kImageFlippedY)
        gfx.popContext()
        flipped.slices[i] = flippedSlice
    end

    setmetatable(flipped, getmetatable(baseNineSlice))
    return flipped
end

local talkCloudBackground = gfx.nineSlice.new("images/ui/cloud", 12, 6, 10, 6)
talkCloud.backgroundImage = talkCloudBackground
talkCloud:setNumberOfColumns(1)
talkCloud:setNumberOfRows(1)
talkCloud:setCellPadding(5,5,1,1)
talkCloud:setContentInset(12,8,6,8)
function talkCloud:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = textOffsetY
    gfx.setFont(smallfont)
    for _, line in ipairs(linesOfText) do
        gfx.drawText(line, x, y + yAdd)
        yAdd = yAdd + 9 
    end
end
local talkCloudReverse = pd.ui.gridview.new(0, 20)
talkCloudReverse.backgroundImage = mirrorNineSlice(talkCloudBackground)
talkCloudReverse:setNumberOfColumns(1)
talkCloudReverse:setNumberOfRows(1)
talkCloudReverse:setCellPadding(5,5,1,1)
talkCloudReverse:setContentInset(12,8,6,8)
function talkCloudReverse:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = textOffsetY
    gfx.setFont(smallfont)
    for _, line in ipairs(linesOfText) do
        gfx.drawText(line, x, y + yAdd)
        yAdd = yAdd + 9 
    end
end

local talkCloudUp = pd.ui.gridview.new(0, 20)
talkCloudUp.backgroundImage = flipNineSliceY(talkCloudBackground)
talkCloudUp:setNumberOfColumns(1)
talkCloudUp:setNumberOfRows(1)
talkCloudUp:setCellPadding(5,5,1,1)
talkCloudUp:setContentInset(12,8,6,8)
function talkCloudUp:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = textOffsetY
    gfx.setFont(smallfont)
    for _, line in ipairs(linesOfText) do
        gfx.drawText(line, x, y + yAdd)
        yAdd = yAdd + 9
    end
end

local talkCloudReverseUp = pd.ui.gridview.new(0, 20)
talkCloudReverseUp.backgroundImage = flipNineSliceY(talkCloudReverse.backgroundImage)
talkCloudReverseUp:setNumberOfColumns(1)
talkCloudReverseUp:setNumberOfRows(1)
talkCloudReverseUp:setCellPadding(5,5,1,1)
talkCloudReverseUp:setContentInset(12,8,6,8)
function talkCloudReverseUp:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = textOffsetY
    gfx.setFont(smallfont)
    for _, line in ipairs(linesOfText) do
        gfx.drawText(line, x, y + yAdd)
        yAdd = yAdd + 9
    end
end

class('TalkCloud').extends(gfx.sprite)
function TalkCloud:init(type,speach,x,y,options)
    TalkCloud.super.init(self)
    options = options or {}
    self.fixedWidthText = options.fixedWidthText
    self.textOffsetY = options.textOffsetY or 0
    self.parts = {}
    self.longestLineValue = 0
    self.longestLine = ""
    self.tableWidth = 0
    local speechText = tostring(speach or "")
    -- Accept common line-break tag variants like <br>, <BR>, <br/>, <br />.
    local normalizedSpeechText = speechText:gsub("<%s*[bB][rR]%s*/?%s*>", "<br>")
    local _, brCount = normalizedSpeechText:gsub("<br>", "")
    self.linesOfText = self:splitByBreak(normalizedSpeechText)
    if self.fixedWidthText ~= nil then
        gfx.setFont(smallfont)
        self.tableWidth = smallfont:getTextWidth(tostring(self.fixedWidthText))
    end
    self.lines = #self.linesOfText
    self.maxY = math.max(28, self.lines * 12 + 12)
    self.maxX = math.max(80, (self.tableWidth or 0) + 42)
    self:setSize(self.maxX, self.maxY)
    self:setCenter(0.0, 0.0)
    self:setZIndex(1000)
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.covers = {}
    self.coverStart = {}
    self.once = true
    self.activeCover = 1
    self.type = type
    self.pointerDirection = options.pointerDirection or options.pointer or "right"
    if self.pointerDirection ~= "left" then
        self.pointerDirection = "right"
    end
    self.pointerVertical = options.pointerVertical or "down"
    if self.pointerVertical ~= "up" then
        self.pointerVertical = "down"
    end
    self.fallbackHeroY = nil
    if type == 'hero' then
        local heroRef = GAME_OBJECT and GAME_OBJECT.hero or nil
        if heroRef ~= nil then
            self.x = heroRef.x + 10
            self.y = heroRef.y - 12 - self.maxY
        else
            local baseX = x or 150
            local baseY = y or 162
            self.x = baseX + 10
            self.y = baseY - 12 - self.maxY
            self.fallbackHeroY = baseY
        end
    elseif type == 'support' then
        self.x = 30
        self.y = 330
    else 
        self.x = x
        self.y = y
    end
    
    self:moveTo(self.x, self.y)
    self:add()
    local function destroy()
        self:remove()
    end
    -- Base lifetime + reveal time + extra delay requested by design.
    local lifeTimeMs = self.lines * 1000 + 1000 + 1000 + (brCount * 1000)
    pd.timer.new(lifeTimeMs, destroy)
end

function TalkCloud:update()
    TalkCloud.super.update(self)
    if self.type == 'hero' then
        local heroRef = GAME_OBJECT and GAME_OBJECT.hero or nil
        if heroRef ~= nil then
            self:moveTo(self.x, heroRef.y - 12 - self.maxY)
        elseif self.fallbackHeroY ~= nil then
            self:moveTo(self.x, self.fallbackHeroY - 12 - self.maxY)
        end
    end

    -- The bubble content (background + revealed text) only changes while the
    -- typewriter-style reveal is still running. Reallocating a gfx.image and
    -- redrawing the nineslice/text into it every single frame for the whole
    -- 2-6s a bubble stays on screen caused visible stutter, even though the
    -- averaged FPS counter stayed close to target. Reuse one image and stop
    -- touching it once the reveal has finished.
    if self.once == true or self.activeCover <= self.lines then
        if self.gridviewImage == nil then
            self.gridviewImage = gfx.image.new(self.maxX, self.maxY)
        end
        -- Gridview callback reads this shared table, so bind it to this cloud
        -- before drawing to avoid cross-talk when multiple clouds overlap.
        linesOfText = self.linesOfText or { "" }
        textOffsetY = self.textOffsetY
        gfx.pushContext(self.gridviewImage)
        local cloudLayout = talkCloud
        if self.pointerDirection == "left" and self.pointerVertical == "up" then
            cloudLayout = talkCloudReverseUp
        elseif self.pointerDirection == "left" then
            cloudLayout = talkCloudReverse
        elseif self.pointerVertical == "up" then
            cloudLayout = talkCloudUp
        end
        cloudLayout:drawInRect(0, 0, self.maxX, self.maxY)
        if self.once == true then
            self.once = false
            self:initCovers()
        end
        self:coverText()
        gfx.popContext()
        self:setImage(self.gridviewImage)
    end
end

function TalkCloud:initCovers()
    for i = 1, self.lines do
        table.insert(self.covers, 0)
    end
end

function TalkCloud:coverText()
    for i, val in ipairs(self.covers) do
        local partWidth = self.parts[i] or 0
        gfx.setColor(gfx.kColorWhite)
        if i == self.activeCover then
            if val > partWidth then
                self.activeCover = self.activeCover + 1
            end
            if partWidth >= val then
                self.covers[i] = val + 4
                gfx.fillRect(val + 12, i * 9 - 2 + self.textOffsetY, partWidth + 12 - val, 9)
            end
        elseif i < self.activeCover then
        else
            gfx.fillRect(val + 12, i * 9 - 2 + self.textOffsetY, partWidth + 12 - val, 9)
        end
    end
end

function TalkCloud:splitByBreak(sentence)
    local resultArray = {}
    self.parts = {}
    self.tableWidth = 0
    self.longestLineValue = 0
    self.longestLine = ""

    local text = tostring(sentence or "")
    local currentLine = ""
    local i = 1
    while i <= #text do
        local token = text:sub(i, i + 3)
        if token == "<br>" then
            currentLine = currentLine:gsub("^%s*(.-)%s*$", "%1")
            if currentLine ~= "" then
                table.insert(resultArray, currentLine)
                gfx.setFont(smallfont)
                local partWidth = smallfont:getTextWidth(currentLine)
                self.tableWidth = math.max(self.tableWidth, partWidth)
                if #currentLine > self.longestLineValue then
                    self.longestLineValue = #currentLine
                    self.longestLine = currentLine
                end
                table.insert(self.parts, partWidth)
            end
            currentLine = ""
            i = i + 4
        else
            currentLine = currentLine .. text:sub(i, i)
            i = i + 1
        end
    end

    currentLine = currentLine:gsub("^%s*(.-)%s*$", "%1")
    if currentLine ~= "" then
        table.insert(resultArray, currentLine)
        gfx.setFont(smallfont)
        local partWidth = smallfont:getTextWidth(currentLine)
        self.tableWidth = math.max(self.tableWidth, partWidth)
        if #currentLine > self.longestLineValue then
            self.longestLineValue = #currentLine
            self.longestLine = currentLine
        end
        table.insert(self.parts, partWidth)
    end

    if #resultArray == 0 then
        resultArray = { "" }
    end

    gfx.setFont(smallfont)
    return resultArray
end

function AddCloud(characterType, speachType)
    local speach = GetRandomString(speachType)
    return TalkCloud(characterType,speach)
end
