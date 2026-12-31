extends Node

@warning_ignore_start("unused_signal")
# game signals
signal on_battle_started
signal on_win 
signal on_loss

# ritual signals
signal troop_gained
signal ritual_consumed

# button signals
signal next_level_clicked
signal shop_clicked
signal troop_plus_clicked
signal troop_minus_clicked

# ui signals
signal resource_amount_updated
signal tab_clicked
signal ritual_recipe_clicked
