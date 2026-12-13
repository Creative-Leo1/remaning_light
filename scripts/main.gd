extends Node2D
@onready var animation_player: AnimationPlayer = $Animations_canva/AnimationPlayer
@export var test:PackedScene
@onready var player := %Player
@onready var hit_the_light: Sprite2D = $HitTheLight

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_player.play("show")
	$Player.connect("died", get_out)
	$Player.connect("go_to_menu", go_to_menu)
	player.connect("win", win)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player.finished:
		hit_the_light.visible = true

func get_out():
	ResourceLoader.load_threaded_request("res://scenes/main_menu.tscn")
	animation_player.play_backwards("show")
	await get_tree().create_timer(2).timeout
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func go_to_menu():
	ResourceLoader.load_threaded_request("res://scenes/main_menu.tscn")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
func win():
	animation_player.play("kill")
