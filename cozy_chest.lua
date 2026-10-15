--model

function new_inventory()
  local inventory = {}
   inventory.crops = {
    turnips = 0,
    carrots = 0,
   }
   inventory.tools = {
    {
      action  = "water", 
      checker = is_being_watered, 
      doer    = water_square,
      spr     = spr_watering_can,
    },
    {
      action  = "plant",
      checker = is_being_planted, 
      doer    = function(square) plant_square(square, "turnip") end,
      spr     = spr_t_seed_bag,
    },
    {
      action  = "plant",
      checker = is_being_planted,
      doer    = function(square) plant_square(square, "carrot") end,
      spr     = spr_c_seed_bag,
    },
    {
      action  = "harvest",
      checker = is_being_harvested,
      doer    = harvest_square,
      spr     = spr_sickle,
    },
  }
  inventory.selected = 1
  return inventory
end

function new_chest(x, y)
  local chest = {}
  chest.x = x
  chest.y = y
  chest.open = false
  chest.spr = spr_chest
  return chest
end

--update

function select_tool()
  if btnp(btn_z) then
    model.inventory.selected = (model.inventory.selected % #model.inventory.tools) + 1
  end
end

function use_tool()
  if btn(btn_x) then
    local tool = model.inventory.tools[model.inventory.selected]
    local tx
    if model.player.flip then
      tx = model.player.x + 14
    else
      tx = model.player.x - 8
    end
    local ty = model.player.y + 5
    field_interacter(tx, ty, tool.action, tool.checker, tool.doer)
  end
end




--draw

function draw_harvest_count()
  print("turnips: " .. model.inventory.crops.turnips, 80, 111, 0)
  print("carrots: " .. model.inventory.crops.carrots, 80, 118, 0)
end

function draw_chest()
  spr(model.chest.spr, model.chest.x, model.chest.y)
end