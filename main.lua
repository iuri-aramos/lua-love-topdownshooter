--0| 10  20  30
----------------------------------------> X - WIDTH 960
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

-- Y - HEIGHT - 540

WIDTH = 0
HEIGHT = 0

SPRITES = {}

ZOMBIES = {}

BULLETS = {}

PLAYER = {
  SPEED = 190,
  ROTATION = 0.01
}

function love.resize(w, h)
  WIDTH, HEIGHT = w, h
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end

  if key == "space" then
    table.insert(ZOMBIES, SpawnZombie())
  end
end

function love.mousepressed(x, y, button)
  if button == 1 then
    table.insert(BULLETS, ShotBullet(PLAYER))
  end
end

function love.load()
  WIDTH, HEIGHT = love.graphics.getDimensions()

  SPRITES.background = love.graphics.newImage("/assets/images/background.png")

  SPRITES.player = love.graphics.newImage("/assets//images/player.png")

  SPRITES.zombie = love.graphics.newImage("/assets/images/zombie.png")

  SPRITES.bullet = love.graphics.newImage("/assets/images/bullet.png")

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

  -- zombie following player
  for _, zombie in ipairs(ZOMBIES) do
    zombie.x = zombie.x + math.cos(ZombiePlayerAngle(PLAYER.x, PLAYER.y, zombie.x, zombie.y)) * zombie.speed * dt
    zombie.y = zombie.y + math.sin(ZombiePlayerAngle(PLAYER.x, PLAYER.y, zombie.x, zombie.y)) * zombie.speed * dt
  end

  -- zombie following player
  for index, bullet in ipairs(BULLETS) do
    bullet.x = bullet.x + math.cos(bullet.direction) * bullet.speed * dt
    bullet.y = bullet.y + math.sin(bullet.direction) * bullet.speed * dt

    CheckCollisionLimitWindow(index, bullet)
  end

  --check bullet colission with zombie
  for i, zombie in ipairs(ZOMBIES) do
    for j, bullet in ipairs(BULLETS) do
      if DistanceBetween(zombie.x, zombie.y, bullet.x, bullet.y) < 20 then
        ZOMBIES[i].dead = true
        BULLETS[j].destroyed = true
      end
    end
  end

  --destroy elements based on the status
  for i = #ZOMBIES, 1, -1 do
    if ZOMBIES[i].dead == true then
      table.remove(ZOMBIES, i)
    end
  end

  for i = #BULLETS, 1, -1 do
    if BULLETS[i].destroyed == true then
      table.remove(BULLETS, i)
    end
  end
end

function love.draw()
  -- Resize window
  local sx = WIDTH / SPRITES.background:getWidth()
  local sy = HEIGHT / SPRITES.background:getHeight()

  -- draw background
  love.graphics.draw(SPRITES.background, 0, 0, 0, sx, sy)

  -- draw player
  love.graphics.draw(SPRITES.player, PLAYER.x, PLAYER.y, PLAYER.ROTATION, nil, nil, SPRITES.player:getWidth() / 2,
    SPRITES.player:getHeight() / 2)

  -- draw zombie
  for index, zombie in pairs(ZOMBIES) do
    love.graphics.draw(SPRITES.zombie, zombie.x, zombie.y, ZombiePlayerAngle(PLAYER.x, PLAYER.y, zombie.x, zombie.y), nil,
      nil, SPRITES.zombie:getWidth() / 2, SPRITES.zombie:getHeight() / 2)

    -- colission between the zombie and the player
    if DistanceBetween(zombie.x, zombie.y, PLAYER.x, PLAYER.y) < 30 then
      ZOMBIES = {}
    end
  end

  -- draw bullet
  for _, bullet in pairs(BULLETS) do
    love.graphics.draw(SPRITES.bullet, bullet.x, bullet.y, bullet.direction, 0.5, nil, SPRITES.bullet:getWidth() / 2,
      SPRITES.bullet:getHeight() / 2)
  end
end

function PlayerMouseAngle(playerX, playerY)
  local mx, my = love.mouse.getPosition()
  local dx = mx - playerX
  local dy = my - playerY
  return math.atan2(dy, dx)
end

function ZombiePlayerAngle(playerX, playerY, enemyX, enemyY)
  local dx = enemyX - playerX
  local dy = enemyY - playerY
  return math.atan2(dy, dx) + math.pi
end

function SpawnZombie()
  local zombie = {}

  zombie.x = 0
  zombie.y = 0
  zombie.speed = 140
  zombie.dead = false

  local side = math.random(1, 4)

  -- left
  if side == 1 then
    zombie.x = -30
    zombie.y = math.random(0, HEIGHT)
  -- top
  elseif side == 2 then
    zombie.x = math.random(0, WIDTH)
    zombie.y = -30
  -- right
  elseif side == 3 then
    zombie.x = WIDTH + 30
    zombie.y = math.random(0, HEIGHT)
    -- bottom
  elseif side == 4 then
    zombie.x = math.random(0, WIDTH)
    zombie.y = math.random(HEIGHT, HEIGHT + 30)
  end
  print("Side: " .. side)
  print("Zombie spawnou: " .. zombie.x .. " - " .. zombie.y)
  return zombie
end

function DistanceBetween(x1, y1, x2, y2)
  return math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
end

function ShotBullet(player)
  local bullet = {}

  bullet.x = player.x
  bullet.y = player.y
  bullet.direction = PlayerMouseAngle(player.x, player.y)
  bullet.speed = 500
  bullet.destroyed = false

  return bullet
end

function CheckCollisionLimitWindow(index, bullet)
  if bullet.x < 0 or bullet.x > WIDTH then
    table.remove(BULLETS, index)
  end
  if bullet.y < 0 or bullet.y > HEIGHT then
    table.remove(BULLETS, index)
  end
end
