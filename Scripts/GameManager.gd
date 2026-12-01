extends Node2D

signal attempt_harvest(current_id: int)
signal was_harvested(current_id: int)
signal left_crop_range()
signal update_crop_amount(current_crop_amount: int)
signal update_bread_amount(current_bread_amount: int)
signal in_furnace_range()
signal out_furnace_range()
signal in_npc_range()
signal out_npc_range()
signal in_entrance_range()
signal out_entrance_range()

## This file is set to auto load meaning it is available in every scene
# used as the central game manager