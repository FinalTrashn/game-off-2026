extends Node

func get_item_sprite_from_name(iname: String) -> Texture2D:
	var item_sprite_address = "res://Common/Item/Sprites/Types/" + iname + ".png"
	if ResourceLoader.exists(item_sprite_address):
		return load(item_sprite_address)
	push_warning("Item sprite not found: " + item_sprite_address)
	return null

# Items here must not already be placed in Main.tscn under "Items":
# "Music Room Key" is a story item with a fixed placement (moved by library.gd).
var rando_items = [
	"Blue Book",
	"Red Book",
	"Green Book",
	"Knive"
]
