extends CharacterBody3D

var active = false

@export var base_speed: float = 1.8
@export var speed_curve: Curve
@export var cycle_duration: float = 4.0

var _time: float = 0.0

func _process(delta: float) -> void:
	if active:
		_time += delta
		var t := fmod(_time, cycle_duration) / cycle_duration
		var multiplier := speed_curve.sample(t) if speed_curve else 1.0
		$"..".progress += base_speed * multiplier * delta
