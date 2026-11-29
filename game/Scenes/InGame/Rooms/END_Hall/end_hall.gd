extends Node3D

@export var vignette_max_out: float = 2
@export var vignette_max_in: float = 0.501

@onready var sanity_controller = get_tree().current_scene.get_node("Controller/SanityController")
@onready var player = get_tree().current_scene.get_node("Player")

var ending_overlay: TextureRect
var gradient: GradientTexture2D

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout #after this should run later
	ending_overlay = player.get_node("CanvasLayer/Overlays/EndingFadeOut")
	gradient = ending_overlay.texture

var chase_began = false
var progress = 0 # between 0 and 1

func _on_chase_trigger_body_entered(body: Node3D) -> void:
	if body.name == "Player" and not chase_began:
		print("CHASE")
		player.stamina_drain *= 0.3
		player.current_stamina = player.max_stamina
		sanity_controller.sanity_drain = 3
		chase_began = true

func _process(delta: float) -> void:
	if chase_began:
		progress += delta * 0.1
		var eased = pow(progress, 3.0)
		gradient.fill_to.x = lerp(vignette_max_out, vignette_max_in, eased)
		gradient.fill_to.y = lerp(0.0, vignette_max_in, eased)
		ending_overlay.modulate.a = progress
		
		if progress >= 1:
			print("ROLL CREDITS")
			SceneLoader.go_to("res://Scenes/InGame/Credits/Credits.tscn")
