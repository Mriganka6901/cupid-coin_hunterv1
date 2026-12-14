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

local function hitsWall(box)
  for _, wall in ipairs(walls) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w
    and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false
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

function love.load()
  love.window.setMode(WIDTH, HEIGHT)
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/sprite.png")
end

function love.update(dt)
  local dx, dy = 0, 0

  if love.keyboard.isDown("left") then dx = -player.speed * dt end
  if love.keyboard.isDown("right") then dx = player.speed * dt end
  if love.keyboard.isDown("up") then dy = -player.speed * dt end
  if love.keyboard.isDown("down") then dy = player.speed * dt end

  player.x = player.x + dx
  if hitsWall(player) then
    player.x = player.x - dx
  end

  player.y = player.y + dy
  if hitsWall(player) then
    player.y = player.y - dy
  end
end

function love.draw()
  love.graphics.clear(0.55, 0.5, 0.7)

  love.graphics.setColor(0.25, 0.2, 0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end

  love.graphics.setColor(1, 1, 1)
  drawSprite(images.player, player)
end
