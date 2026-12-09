extends Node2D

var is_day_starting = true
var day_count = 1
var dialogue_showing = false
var fed_npcs: Array[int] = []
var coming_from_dungeon = false
var child_fell = false
var first_left_dungeon = false

var bread_amount = 0
var wheat_amount = 0

signal attempt_harvest(current_id: int)
signal was_harvested(current_id: int)
signal left_crop_range()
signal update_crop_amount(current_crop_amount: int)
signal update_bread_amount(current_bread_amount: int)
signal in_furnace_range()
signal out_furnace_range()
signal in_npc_range(npc_id: int)
signal out_npc_range(npc_id: int)
signal in_entrance_range()
signal out_entrance_range()
signal interacted_with_npc(npc_id: int)
signal finished_dialogue()
signal bread_given_to_npc(npc_id: int)
signal player_missing_bread()
signal in_bed_range()
signal out_bed_range()
signal in_leave_range()
signal player_making_leave_choice()
signal advance_dialogue()
signal in_child_range()
signal out_child_range()
signal interacted_with_child()
signal remove_blockers()
signal child_falls()
signal in_dad_range()
signal out_dad_range()
signal interacted_with_dad()
signal in_sign_range()
signal out_sign_range()
signal interacted_with_sign()
signal spawn_key_indicator()

## This file is set to auto load meaning it is available in every scene
# used as the central game manager