extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var play: Button = $play
@onready var exit: Button = $exit
@onready var play_particles: GPUParticles2D = $Play_Particles
@onready var exit_particles: GPUParticles2D = $Exit_particles
@onready var play_light: PointLight2D = $Play_light
@onready var exit_light: PointLight2D = $Exit_light


var next_scene_path : String = "res://scenes/main.tscn"
var load_scene = false


func _on_play_pressed() -> void:
	play_light.energy = 0
	animation_player.play("loading_screen_appear")
	ResourceLoader.load_threaded_request(next_scene_path)
	await get_tree().create_timer(5).timeout
	get_tree().change_scene_to_packed(preload("res://scenes/main.tscn"))


func _on_play_mouse_entered() -> void:
	play_particles.emitting = true
	if !animation_player.is_playing():
		play_light.energy = 0.5


func _on_play_mouse_exited() -> void:
	play_particles.emitting = false
	play_light.energy = 0


func _on_exit_mouse_entered() -> void:
	exit_particles.emitting = true
	if !animation_player.is_playing():
		exit_light.energy = 0.5

func _on_exit_mouse_exited() -> void:
	exit_particles.emitting = false
	exit_light.energy = 0


func _on_exit_pressed() -> void:
	exit_light.energy = 0
	animation_player.play("exit")
	await get_tree().create_timer(3).timeout
	get_tree().quit()
