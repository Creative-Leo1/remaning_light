extends CharacterBody2D

var Jump_velocity = -500
var speed = 600
var jumps_left = 2
var direction 
var finished
@onready var camera_2d: Camera2D = $Camera2D
@onready var point_light_2d: PointLight2D = $PointLight2D
@onready var shield: StaticBody2D = $Shield
@onready var shield_collision: CollisionShape2D = $Shield/shield_collision
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_left_wall: RayCast2D = $RayLeftWall
@onready var ray_right_wall: RayCast2D = $RayRightWall
@onready var dash_anim_limit: Timer = $dash_anim_limit
@onready var spear_pivot: Marker2D = $Spear_pivot
@onready var spear_collision: CollisionShape2D = $Spear_pivot/hitboxSpear/SpearCollision
@onready var hurt_box: Area2D = $HurtBox
@onready var timer_die: Timer = $Timer_die
@onready var hitbox_spear: Area2D = $Spear_pivot/hitboxSpear
@onready var sprite_spear: Sprite2D = $Spear_pivot/SpriteSpear
@onready var texture_rect: TextureRect = $CanvasLayer/TextureRect
const _30_SECONDS_LEFT = preload("uid://dfs6k6uvue1ov")
const TIME_UP = preload("uid://cghmgmeit8chn")


var killed_how_many = 0
var ja_comecou_o_timer = false
const TOTAL_TO_KILL = 5
signal died
signal go_to_menu
signal win
var dashing = false

func _ready():
	pass



func _physics_process(delta: float) -> void:

	if timer_die.time_left == 0.0 and ja_comecou_o_timer:
		died.emit()
		texture_rect.texture = TIME_UP
		await get_tree().create_timer(1).timeout
		texture_rect.texture = null
		
		
	for area in hurt_box.get_overlapping_areas():
		
		if area.is_in_group("boss_hitbox") and !finished:
			died.emit()
		if area.is_in_group("boss_trigger") and killed_how_many >= TOTAL_TO_KILL:
			%Boss_anim.play("boss_trigger")
			area.queue_free()
		if area.is_in_group("timer_start"):
			timer_die.start(60)
			ja_comecou_o_timer = true
			area.queue_free()
		
	if velocity == Vector2(0, 0) or (is_on_ceiling() or is_on_wall() or is_on_floor()):
		animated_sprite_2d.play("idle")
		animated_sprite_2d.global_rotation = 0
		animated_sprite_2d.flip_v = false
	elif dashing or Input.is_action_pressed("shield"):
		animated_sprite_2d.play("dash")
	elif (!is_on_floor() and !is_on_ceiling() and !is_on_wall()) and !dashing:
			animated_sprite_2d.play("flying")
			animated_sprite_2d.rotation = deg_to_rad(0)
			animated_sprite_2d.flip_v = false
	if animated_sprite_2d.animation == "dash":
		animated_sprite_2d.flip_v = get_local_mouse_position().x < 0
		
		
	if dashing:
		spear_pivot.look_at(get_global_mouse_position())
		spear_collision.disabled = false
		point_light_2d.energy += 0.1
		animated_sprite_2d.scale = Vector2(0.25, 0.25)
		sprite_spear.visible = true
	elif !dashing and Input.is_action_pressed("dash"):
		pass
	else:
		sprite_spear.visible = false
		spear_collision.disabled = true
		point_light_2d.energy -= 0.1
		animated_sprite_2d.scale -= Vector2(0.01, 0.01)
		
	animated_sprite_2d.scale = clamp(animated_sprite_2d.scale, Vector2(0.2, 0.2), Vector2(0.25, 0.25))
	direction = global_position.direction_to(get_global_mouse_position()).normalized()
	
	if !is_on_floor():
		velocity += get_gravity() * delta
	if is_on_floor():
		jumps_left = 2
		velocity.x = move_toward(velocity.x, 0, 100)
		dashing = false
		
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = Jump_velocity
		jumps_left -= 1
	
	if Input.is_action_pressed("dash"):
		Engine.time_scale = 0.4
		point_light_2d.energy += 0.02
		spear_collision.disabled = true

	elif Input.is_action_just_released("dash"):
		dashing = true
		dash_anim_limit.start(0.8)
		if shield.visible:
			velocity = direction * speed * 1.5
		else:
			velocity = direction * speed * 2 
		Engine.time_scale = 1
		point_light_2d.energy = 0
		
	if is_on_ceiling() and !Input.is_action_pressed("dash"):
		velocity.y = 0
		velocity.x = move_toward(velocity.x, 0, 50)
		dashing = false
		animated_sprite_2d.play("idle")
		animated_sprite_2d.global_rotation = deg_to_rad(180)
		jumps_left = 2
		
	if is_on_wall() and velocity.y > 0:
		velocity.y -= 15
		dashing = false
		animated_sprite_2d.play("idle")
		jumps_left = 2
		
	if is_on_ceiling() or is_on_wall():
		jumps_left = 2
		dashing = false
		
	if ray_left_wall.is_colliding() and is_on_wall():
		animated_sprite_2d.flip_v = false
		animated_sprite_2d.rotation = deg_to_rad(75.5)
	elif ray_right_wall.is_colliding() and is_on_wall():
		animated_sprite_2d.rotation = deg_to_rad(-106.5)
		animated_sprite_2d.flip_v = false
	
	if Input.is_action_pressed("shield"):
		shield.look_at(get_global_mouse_position())
		shield.visible = true
		shield_collision.disabled = false
		dashing = true
	else:
		shield.visible = false
		shield_collision.disabled = true
		
		
	point_light_2d.energy = clamp(point_light_2d.energy, 0, 0.5)
	if animated_sprite_2d.animation == "dash":
		animated_sprite_2d.look_at(get_global_mouse_position())
		
	if dash_anim_limit.is_stopped():
		dashing = false
	
	for area in hurt_box.get_overlapping_areas():
		if area.is_in_group("enemy_hurtbox"):
			if dashing:
				pass
			else:
				died.emit()
	for area in hitbox_spear.get_overlapping_areas():
		if area.is_in_group("enemy_hurtbox"):
			killed_how_many += 1
		if area.is_in_group("boss_light") and area.is_in_group("final_kill_group"):
			win.emit()
			await get_tree().create_timer(2).timeout
			go_to_menu.emit()
		if area.is_in_group("final_kill_group") and $"../Boss".active:
			finished = true
	if timer_die.time_left == 30.0:
		texture_rect.texture = _30_SECONDS_LEFT
		await get_tree().create_timer(1).timeout
		texture_rect.texture = null
	move_and_slide()
		
		
		
	
