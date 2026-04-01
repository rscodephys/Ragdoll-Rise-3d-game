extends Node

# --- Economy ---
var coins: int = 0
var dark_energy: int = 0

# --- Inventory (Fusion System) ---
# Format: { "item_id": count }
var inventory: Dictionary = {
	"helmet_common": 0,
	"helmet_rare": 0,
	"chest_common": 0,
	"chest_rare": 0,
	"boots_common": 0,
	"boots_rare": 0
}

# --- Signals ---
signal inventory_updated
signal fusion_completed(rare_id: String)
signal coins_changed(new_amount: int)
signal dark_energy_changed(new_amount: int)

func add_coins(amount: int):
	coins += amount
	emit_signal("coins_changed", coins)

func add_dark_energy(amount: int):
	dark_energy += amount
	emit_signal("dark_energy_changed", dark_energy)

func spend_dark_energy(amount: int) -> bool:
	if dark_energy >= amount:
		dark_energy -= amount
		emit_signal("dark_energy_changed", dark_energy)
		return true
	return false

func add_loot(item_id: String):
	if item_id in inventory:
		inventory[item_id] += 1
	else:
		inventory[item_id] = 1
	emit_signal("inventory_updated")
	check_for_fusion(item_id)

func check_for_fusion(item_id: String):
	# Fusion Logic: 3 Common -> 1 Rare
	if "common" in item_id and inventory[item_id] >= 3:
		inventory[item_id] -= 3
		var rare_id = item_id.replace("common", "rare")
		if rare_id in inventory:
			inventory[rare_id] += 1
		else:
			inventory[rare_id] = 1
		print("FUSION SUCCESS! Crafted: " + rare_id)
		emit_signal("fusion_completed", rare_id)
		emit_signal("inventory_updated")

func get_item_count(item_id: String) -> int:
	return inventory.get(item_id, 0)

func save_data() -> Dictionary:
	return {
		"coins": coins,
		"dark_energy": dark_energy,
		"inventory": inventory
	}

func load_data(data: Dictionary):
	coins = data.get("coins", 0)
	dark_energy = data.get("dark_energy", 0)
	inventory = data.get("inventory", inventory)
