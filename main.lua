local WIDTH, HEIGHT = 800, 600
local player = {x = 384, y = 284, w = 32, h = 32, speed = 200}
local images = {}

local walls = {
  -- border section
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},

  -- walls section
  {x = 120, y = 120, w = 200, h = 40},
  {x = 480, y = 120, w = 200, h = 40},
  {x = 120, y = 440, w = 200, h = 40},
  {x = 480, y = 440, w = 200, h = 40},
  {x = 200, y = 240, w = 40, h = 120},
  {x = 560, y = 240, w = 40, h = 120},
}

local coins = {
  {x = 80, y = 80, w = 16, h = 16, collected = false},
  {x = 700, y = 80, w = 16, h = 16, collected = false},
  {x = 80, y = 500, w = 16, h = 16, collected = false},
  {x = 700, y = 500, w = 16, h = 16, collected = false},
}
local score = 0

-- Win state and Shift-dash twist variables
local won = false
local dashCd, dashDur, dashSpd = 1.0, 0.14, 420
local dashCool, dashT = 0, 0

local function hitsWall(box)
  for _, wall in ipairs(walls) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w
    and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false
end

local function overlaps(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w
     and a.y < b.y + b.h and b.y < a.y + a.h
end

local function drawSprite(img, box)
  love.graphics.draw(
    img,
    box.x,
    box.y,
    0,
    box.w / img:getWidth(),
    box.h / img:getHeight()
  )
end

local LIMIT, best, over, msg, isNew = 20, 0, false, "", false
local t, cool = LIMIT, 0
local sndNear, sndHit

local function tone(hz, dur, vol)
  local sr, n = 44100, math.max(1, math.floor(44100 * dur))
  local d = love.sound.newSoundData(n, sr, 16, 1)
  for i = 0, n - 1 do
    local s = math.sin(2 * math.pi * hz * i / sr) >= 0 and 1 or -1
    d:setSample(i, s * vol * (1 - i / n))
  end
  return love.audio.newSource(d, "static")
end

local function nearWall()
  for _, w in ipairs(walls) do
    local dx = math.max(w.x - (player.x + player.w), 0, player.x - (w.x + w.w))
    local dy = math.max(w.y - (player.y + player.h), 0, player.y - (w.y + w.h))
    if dx * dx + dy * dy < 26 * 26 then
      return true
    end
  end
  return false
end

-- Only updates best time when the player wins (collects all coins)
local function winGame()
  if over or won then return end
  over, won, isNew = true, true, false
  msg = "YOU WIN!"
  local ran = LIMIT - t
  if best == 0 or ran < best then
    best, isNew = ran, true
    love.filesystem.write("best.txt", string.format("%.2f", best))
  end
end

local function endGame(reason)
  if over then return end
  over, won, isNew = true, false, false
  msg = reason
  sndHit:stop()
  sndHit:play()
end

local function reset()
  player.x, player.y = 384, 284
  t, over, won, msg, isNew, cool = LIMIT, false, false, "", false, 0
  dashCool, dashT = 0, 0
  score = 0
  for _, coin in ipairs(coins) do
    coin.collected = false
  end
end

function love.load()
  love.window.setMode(WIDTH, HEIGHT)
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/sprite.png")
  sndNear, sndHit = tone(660, 0.06, 0.14), tone(150, 0.28, 0.28)
  if love.filesystem.getInfo("best.txt") then
    best = tonumber(love.filesystem.read("best.txt")) or 0
  end
  reset()
end

function love.update(dt)
  if over then
    if love.keyboard.isDown("r") then
      reset()
    end
    return
  end

  t, cool = math.max(0, t - dt), math.max(0, cool - dt)
  dashCool, dashT = math.max(0, dashCool - dt), math.max(0, dashT - dt)

  if love.keyboard.isDown("lshift") and dashCool <= 0 and dashT <= 0 then
    dashT, dashCool = dashDur, dashCd
  end

  local spd = dashT > 0 and dashSpd or player.speed
  local px, py = player.x, player.y

  local dx, dy = 0, 0
  if love.keyboard.isDown("left") then dx = -spd * dt end
  if love.keyboard.isDown("right") then dx = spd * dt end
  if love.keyboard.isDown("up") then dy = -spd * dt end
  if love.keyboard.isDown("down") then dy = spd * dt end

  player.x = player.x + dx
  if hitsWall(player) then
    player.x = px
    endGame("SPIKE HIT!")
    return
  end

  player.y = player.y + dy
  if hitsWall(player) then
    player.y = py
    endGame("SPIKE HIT!")
    return
  end

  for _, coin in ipairs(coins) do
    if not coin.collected and overlaps(player, coin) then
      coin.collected = true
      score = score + 1
      if score >= #coins then
        winGame()
        return
      end
    end
  end

  if cool <= 0 and nearWall() then
    sndNear:stop()
    sndNear:play()
    cool = 0.22
  end

  if t <= 0 then
    endGame("TIME UP!")
  end
end

function love.draw()
  love.graphics.clear(0.55, 0.5, 0.7)

  love.graphics.setColor(0.25, 0.2, 0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end

  love.graphics.setColor(0.95, 0.25, 0.35)
  for _, w in ipairs(walls) do
    love.graphics.rectangle("line", w.x + 2, w.y + 2, w.w - 4, w.h - 4)
  end

  love.graphics.setColor(1, 0.85, 0.2)
  for _, coin in ipairs(coins) do
    if not coin.collected then
      love.graphics.rectangle("fill", coin.x, coin.y, coin.w, coin.h)
    end
  end

  love.graphics.setColor(1, 1, 1)
  drawSprite(images.player, player)

  love.graphics.setColor(0, 0, 0)
  love.graphics.print("COLLECT THE YELLOW SQUARES WITHIN 20 SEC. BUT DONT TOUCH ANY OBSTACLE!!", 210, 12)
  love.graphics.print(string.format("Time: %.1fs | Best: %.2fs", t, best), 48, 8)
  love.graphics.print("Coins: " .. score .. " / " .. #coins, 48, 30)

  if over then
    local bestLabel = best > 0 and string.format("%.2fs", best) or "--"
    local status = won and ("YOU WIN! (" .. string.format("%.2fs", LIMIT - t) .. ")") or msg
    local endText = status .. " | Best: " .. bestLabel .. (isNew and " - NEW RECORD!" or "") .. " [ R to retry]"
    love.graphics.printf(endText, 55, 220, (WIDTH - 110) / 4, "center", 0, 4, 4)
  end
end
