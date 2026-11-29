extends Node

func _ready() -> void:
	var seed: int = Time.get_unix_time_from_system()
	var spawners: Array = get_tree().get_nodes_in_group("ItemSpawnerRandom").duplicate()
	var items: Array = ItemSource.rando_items.duplicate()

	if items.size() > spawners.size():
		push_error("Not enough spawners: %d items but only %d spawners" % [items.size(), spawners.size()])
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	_shuffle(spawners, rng)
	_shuffle(items, rng)

	# Assign the most restricted items first so a flexible item cannot take the
	# only spawner that is allowed to hold a blocked item.
	items.sort_custom(func(a, b):
		return _eligible_spawner_count(a, spawners) < _eligible_spawner_count(b, spawners)
	)

	for item_name in items:
		var candidates: Array = []
		for spawner in spawners:
			if _allows_item(spawner, item_name):
				candidates.append(spawner)

		if candidates.is_empty():
			push_error("No available spawner can hold item: %s" % item_name)
			continue

		var chosen = candidates[rng.randi_range(0, candidates.size() - 1)]
		spawners.erase(chosen)
		chosen.spawn_item(item_name)

func _shuffle(array: Array, rng: RandomNumberGenerator) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = array[i]
		array[i] = array[j]
		array[j] = tmp

func _allows_item(spawner, item_name: String) -> bool:
	return spawner.has_method("allows_item") and spawner.allows_item(item_name)

func _eligible_spawner_count(item_name: String, available_spawners: Array) -> int:
	var count := 0
	for spawner in available_spawners:
		if _allows_item(spawner, item_name):
			count += 1
	return count
