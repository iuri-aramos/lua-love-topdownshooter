--0| 10  20  30
----------------------------------------> X - WIDTH
--|
--| 10
--|
--| 20
--|
--| 30
--|
--|
--|
--\/

-- Y - HEIGHT

SPRITES = {}
WIDTH = 0
HEIGHT = 0

PLAYER = {
  SPEED = 180,
  ROTATION = 0.01
}
function love.resize(w, h)
  WIDTH, HEIGHT = w, h
end

function love.load()
  WIDTH, HEIGHT = love.graphics.getDimensions()

  SPRITES.background = love.graphics.newImage("/assets/images/background.png")

  SPRITES.player = love.graphics.newImage("/assets//images/player.png")

  PLAYER.x = WIDTH / 2
  PLAYER.y = HEIGHT / 2
end

function love.update(dt)
  local directionX, directionY = 0, 0

  if love.keyboard.isDown("d") then directionX = directionX + 1 end
  if love.keyboard.isDown("a") then directionX = directionX - 1 end
  if love.keyboard.isDown("s") then directionY = directionY + 1 end
  if love.keyboard.isDown("w") then directionY = directionY - 1 end

  -- normaliza diagonal
  local len = math.sqrt(directionX * directionX + directionY * directionY)
  if len > 0 then
    PLAYER.x = PLAYER.x + (directionX / len) * PLAYER.SPEED * dt
    PLAYER.y = PLAYER.y + (directionY / len) * PLAYER.SPEED * dt
  end

  -- update player angle
  PLAYER.ROTATION = PlayerMouseAngle(PLAYER.x, PLAYER.y)
end

function love.draw()
  -- Resize window
  local sx = WIDTH / SPRITES.background:getWidth()
  local sy = HEIGHT / SPRITES.background:getHeight()

  -- draw background
  love.graphics.draw(SPRITES.background, 0, 0, 0, sx, sy)

  -- draw player
  love.graphics.draw(SPRITES.player, PLAYER.x, PLAYER.y, PLAYER.ROTATION, nil, nil, SPRITES.player:getWidth()/2, SPRITES.player:getHeight() /2)
end

function PlayerMouseAngle(playerX, playerY)
  local mx, my = love.mouse.getPosition()
  local dx = mx - playerX
  local dy = my - playerY
  return math.atan2(dy, dx)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
