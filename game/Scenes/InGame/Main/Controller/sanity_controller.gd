extends Node

@export var starting_insanity: float = 0
@export var sanity_drain: float = 0.008
@export var sanity_drain_worsen_percentage: float = 1.20
@export var vignette_max_out: float = 1.5
@export var vignette_max_in: float = 0.95
var insanity_ratio: float

@onready var sanity_filter: TextureRect = %Player/CanvasLayer/Ui/SanityFilter
@onready var gradient: GradientTexture2D = sanity_filter.texture

signal insanity(float)


func _ready() -> void:
	insanity_ratio = starting_insanity
	sanity_filter.modulate.a = starting_insanity
	
	%Player/CanvasLayer/Ui/SanityFill.gui_input.connect(_on_sanity_fill_gui_input)
	#print(%Player/CanvasLayer/Ui/SanityFill.gui_input)


func reset_sanity():
	var tween = create_tween()
	tween.tween_property(self, "insanity_ratio", 0, 0.5)
	
	if $"../../Rooms/Entrance Room/TutorialPrompt2":
		$"../../Rooms/Entrance Room/TutorialPrompt2"._on_body_exited(%Player)
	
	sanity_drain *= sanity_drain_worsen_percentage
	if sanity_drain > 0.3:
		# TODO: disable shroom function
		pass

func _process(delta: float) -> void:
	if %Player.insanity_disabled:
		insanity_ratio = 0.0
		#print("SANITY IS DISABLED")
		return
	#print(insanity_ratio)
	
	insanity_ratio += sanity_drain * delta
	insanity_ratio = clampf(insanity_ratio, 0.0, 1.0)
	insanity.emit(insanity_ratio)
	
	gradient.fill_to.x = lerp(vignette_max_out, vignette_max_in, insanity_ratio)
	sanity_filter.modulate.a = insanity_ratio

func _on_sanity_fill_gui_input(event: InputEvent) -> void:
	if insanity_ratio > 0.3 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		print("SanityFill clicked")
		_refill_sanity()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("eat") and %Player/CanvasLayer/Ui/SanityFill.visible:
		_refill_sanity()

func _refill_sanity():
	print(%Player/CanvasLayer/Ui/SanityFill/AnimationPlayer.current_animation)
	if not %Player/CanvasLayer/Ui/SanityFill/AnimationPlayer.is_playing():
		%Player/CanvasLayer/Ui/SanityFill/AnimationPlayer.play("eat")
		$"640107Paulwidd8EatingSoundEffect".play()
		%Player/CanvasLayer/Ui/SanityFill/Control/GPUParticles2D.emitting = true
		reset_sanity()
	else:
		print("animation in eating playing")
