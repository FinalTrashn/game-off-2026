extends CharacterBody3D

# speed
@export var walk_speed: float = 2.6
@export var sprint_speed: float = 6.5
@export var acceleration: float = 20
@export var friction: float = 35
@export var jump_velocity = 5.5
var current_speed: float = walk_speed

# @export var max_animation_speed: float = 15
# @export var min_animation_speed: float = 6

# air control and weight
@export var air_resistance: float = 1.5
@export var air_resistance_scale: float = 2.5
@export var max_jump_windup_time: float = 0.16
@export var min_jump_windup_time: float = 0.04
var jump_prep_timer: float = 0.0
var is_preparing_jump: bool = false

# stamina values
@export var max_stamina = 100
var current_stamina = max_stamina
@export var stamina_drain = 25
@export var stamina_regen = 20
var currently_penalty_recharging = false

# ui elements
@export var stamina_bar: TextureProgressBar
@export var blink_player: AnimationPlayer

# footsteps
@export var walk_step_frames: Array[int] = [2]
@export var sprint_step_frames: Array[int] = [0, 5,10,16]

@onready var layer_controller = %LayerController
@onready var footstep_sound = $Sounds/footsteps_gatsch

const STAMINA_FULL := Color(1.0, 1.0, 1.0, 1.0)
const STAMINA_LOW := Color(0.82, 0.303, 0.373, 1.0)
const STAMINA_PENALTY := Color.WHITE

var is_colliding_with_wall: bool = false
var last_collider: Node = null
signal colliding_with_wall(colliding: bool, last_collider: Node, new_collider: Node)

var idle_animations = ["idle_blink", "idle_stand", "idle_wind"]
var stand_loops_left: int = 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var teleportation_allowed = true
signal room_changed(String)

var insanity_disabled = true
signal insanity_changed(bool)

func _set_insanity(b:bool):
	print("playersanity DISABLED is now ",b)
	insanity_disabled = b

func _handle_room_change(room_name: String):
	print("i am in ", room_name)
	if room_name != "Cortyard":
		$"../Camera/RainDropFloorEffect".visible = false
	%RoomController.show_room(room_name)
	
	#footstep sounds
	match(room_name):
		"Cortyard":
			footstep_sound = $Sounds/footsteps_gatsch
			insanity_changed.emit(true)
		_:
			footstep_sound = $Sounds/footsteps
			#insanity_changed.emit(false) # moved to after tutorials

func _ready() -> void:
	if layer_controller:
		layer_controller.layer_changed.connect(_on_layer_changed)
		_on_layer_changed(layer_controller.currently_on_background_layer)
		
	_pick_random_idle()
	$Sprite.animation_finished.connect(_on_sprite_animation_finished)
	$Sprite.frame_changed.connect(_on_sprite_frame_changed)
	
	room_changed.connect(_handle_room_change)
	insanity_changed.connect(_set_insanity)

func _pick_random_idle() -> void:
	$Sprite.play(idle_animations.pick_random())

func _start_stand_loops():
	stand_loops_left = randi_range(3, 5)
	$Sprite.play("idle_stand")

func _on_sprite_frame_changed() -> void:
	if not is_on_floor():
		return
	
	var step_frames: Array[int]
	match $Sprite.animation:
		"walk": step_frames = walk_step_frames
		"sprint": step_frames = sprint_step_frames
		_: return
	
	if $Sprite.frame in step_frames:
		_play_footstep()

func _play_footstep() -> void:
	var base_pitch = 1.4 if current_speed == sprint_speed else 1.0
	footstep_sound.pitch_scale = base_pitch * randf_range(0.62, 1.38)
	footstep_sound.play()

func _on_sprite_animation_finished() -> void:
	var current_anim = $Sprite.animation
	
	if current_anim == "idle_blink" or current_anim == "idle_wind":
		_start_stand_loops()
		
	if current_anim == "idle_stand":
		stand_loops_left -= 1
		if stand_loops_left > 0:
			$Sprite.play("idle_stand")
		else:
			_pick_random_idle()
			
func handle_animation():
	var speed_ratio = clamp(abs(velocity.x) / current_speed, 0.0, 1.0)
	$Sprite.speed_scale = lerp(0.5, 1.5, speed_ratio)
	
	if (is_preparing_jump or not is_on_floor()):
		$Sprite.play("jump")
	elif abs(velocity.x) == 0:
		if not ($Sprite.animation in idle_animations and $Sprite.is_playing()):
			_start_stand_loops()
	elif is_on_floor() and current_speed == walk_speed:
		$Sprite.play("walk")
	elif is_on_floor() and current_speed == sprint_speed:
		$Sprite.play("sprint")


func _on_layer_changed(on_background: bool):
	$Sprite.render_priority = $Sprite.global_position.z*10


func get_input_direction() -> Vector3:
	var direction = Vector3()
	
	if Input.is_action_pressed("move_left"):
		direction.x -= 1
	if Input.is_action_pressed("move_right"):
		direction.x += 1
	
	return direction


func handle_sprinting(delta):
	# stop from using stamina if no stamina left
	if current_stamina <= 0 and not currently_penalty_recharging:
		currently_penalty_recharging = true
		stamina_bar.tint_progress = STAMINA_PENALTY
		blink_player.play("Blink")

	# handle sprinting if not on penalty
	if Input.is_action_pressed("sprint") and not currently_penalty_recharging and abs(velocity.x) > 0:
		# set max speed
		current_speed = sprint_speed
		
		# drain stamina if not already 0
		if current_stamina > 0 and is_on_floor():
			current_stamina -= stamina_drain * delta
	
	# handle walking or standing
	else:
		# apply walking speed
		current_speed = walk_speed
		
		# regenerate stamina if not already on 100
		if current_stamina < max_stamina and is_on_floor():
			current_stamina += stamina_regen * delta
		# stamina is fully recovered, remove penalty
		elif currently_penalty_recharging and is_on_floor():
			currently_penalty_recharging = false
			blink_player.stop()
	
	# visualize on ui progress bar
	if stamina_bar:
		stamina_bar.value = current_stamina
		if not currently_penalty_recharging:
			stamina_bar.tint_progress = STAMINA_LOW.lerp(STAMINA_FULL, clampf(current_stamina / float(max_stamina), 0.0, 1.0))

func _process(delta: float) -> void:
	# print(current_stamina)
	handle_sprinting(delta)
	
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# jump windup, prepare for jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and not currently_penalty_recharging and not is_preparing_jump:
		is_preparing_jump = true
		
		if abs(velocity.x) < 0.1:
			# if player stands still, they should jump almost instantly
			jump_prep_timer = 0.01
		else:
			# dynamically calculate the prep time based on current speed
			var speed_ratio = clamp(abs(velocity.x) / sprint_speed, 0.0, 1.0)
			jump_prep_timer = lerp(max_jump_windup_time, min_jump_windup_time, speed_ratio)
	
	# while preparing for jump
	if is_preparing_jump:
		velocity.x = move_toward(velocity.x, velocity.x * 0.8, friction * 0.5 * delta)
		
		jump_prep_timer -= delta
		# if preparation finished - jump
		if jump_prep_timer <= 0:
			velocity.y = jump_velocity
			current_stamina -= 30
			is_preparing_jump = false
	
	var direction = get_input_direction()
	if is_on_floor():
		if direction != Vector3.ZERO:
			$Sprite.flip_h = velocity.x < 0
			velocity.x = move_toward(velocity.x, direction.x * current_speed, acceleration * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, friction * delta)
	# resistance in air
	else:
		# ratio - scale air resistance with speed
		var speed_ratio = abs(velocity.x) / sprint_speed
		var dynamic_resistance = air_resistance + (speed_ratio * speed_ratio * air_resistance_scale)		
		velocity.x = move_toward(velocity.x, 0, dynamic_resistance * delta)
	
	# play animation
	handle_animation()
	
	# fix out of bounce
	if global_position.y <= 0.5:
		global_position.y = 1.5
	
	move_and_slide()
	
	if stamina_bar:
		if current_stamina >= max_stamina:
			$CanvasLayer/Staminabar.modulate = lerp($CanvasLayer/Staminabar.modulate, Color.TRANSPARENT, 0.05)
		else:
			$CanvasLayer/Staminabar.modulate = lerp($CanvasLayer/Staminabar.modulate, Color.WHITE, 0.05)


func set_prim_item(nam:String):
	%InventoryManager.hold_item_prim(nam)

func get_prim_item()->String:
	return %InventoryManager.primary_item

func del_prim_item():
	%InventoryManager.del_prim_item()

func _physics_process(delta: float) -> void:
	# check collision with wall
	var currently_colliding = $WallCollider.is_colliding()
	
	var new_collider = null
	if currently_colliding:
		new_collider = $WallCollider.get_collider(0)
	
	if (is_colliding_with_wall != currently_colliding) or (new_collider != last_collider):
		emit_signal("colliding_with_wall", currently_colliding, last_collider, new_collider)
		is_colliding_with_wall = currently_colliding
		last_collider = new_collider
