class_name MainGameLoop extends Node2D

var player: Player 
@onready var player_pref:PackedScene = preload("res://nodes/player.tscn")
var def_scene_path : String = "res://nodes/cafe.tscn"
var curr_room: SceneContext
@onready var cr_node = get_node("CurrentMap")
@onready var def_mus_path: String = "res://audio/music/coffeeshop.wav"
var save_path := "user://everything.tres"
const battle_scene_path := "res://nodes/battle_scene.tscn"
@onready var battle_parent : CanvasLayer = $battleParent
@onready var post_proces_parent:Node = $env
var saved_post_process_chain:Node
var battle_post_process_chain_path:String = "res://nodes/battle_pp_chain.tscn"

func _ready():
	var savefile : MainSave
	if ResourceLoader.exists("user://everything.tres"):
		savefile = ResourceLoader.load("user://everything.tres")
	else:
		savefile = MainSave.new()
	#print(MainSave.new())
	def_scene_path = savefile.scene_path
	def_mus_path = savefile.mus_path
	curr_room = load(def_scene_path).instantiate()
	if curr_room.save_name != "":
		if ResourceLoader.exists("user://" + curr_room.save_name + ".tres"):
			curr_room.local_save = ResourceLoader.load("user://" + curr_room.save_name + ".tres")
	cr_node.add_child(curr_room)
	change_post_process_chain(curr_room.get_node("env"))
	player=player_pref.instantiate()
	player.inventory = savefile.player_inventory
	curr_room.get_node("YSort").add_child(player)
	player.position = savefile.player_pos
	player.is_on_upper_layer = savefile.is_on_upper_layer
	player.camera.reset_smoothing()
	for i in curr_room.get_node("Exits").get_children():
		i.connect("player_entered",load_overworld_room)
	SoundManager.play_music(load(def_mus_path),1,"music")
	SoundManager.set_music_volume(.4)
	#initiate_battle_sequence(load("res://nodes/testenemy.tscn").instantiate())

func load_overworld_room(new_room:OWRoom):
	#player.camera.position_smoothing_enabled = false
	#print("DASDFASD")
	player.reparent(self)
	if curr_room.save_name != "":
		ResourceSaver.save(curr_room.local_save, "user://" + curr_room.save_name + ".tres")
	curr_room.queue_free()
	var cr_inst:SceneContext = load(new_room.instance_path).instantiate()
	if cr_inst.save_name != "":
		if ResourceLoader.exists("user://" + cr_inst.save_name + ".tres"):
			cr_inst.local_save = ResourceLoader.load("user://" + cr_inst.save_name + ".tres")
	cr_node.add_child(cr_inst)
	change_post_process_chain(cr_inst.get_node("env"))
	curr_room = cr_inst
	SoundManager.play_music(load(new_room.room_music),1,"music")
	SoundManager.set_music_volume(.4)
	await get_tree().process_frame
	player.reparent(curr_room.get_node("YSort"))
	for i in curr_room.get_node("Exits").get_children():
		i.connect("player_entered",load_overworld_room)
	player.position = new_room.player_spawn
	player.camera.global_position = player.global_position
	player.camera.reset_smoothing()
	#change_post_process_chain(curr_room.get_node("env"))
	#player.camera.position_smoothing_enabled = true
	
func initiate_battle_sequence(enemy: Echidna):
	SoundManager.stop_music()
	var bs_inst: BattleSequence = load(battle_scene_path).instantiate()
	bs_inst.enemy = enemy
	bs_inst.player_max_hp = player.max_hp
	bs_inst.player_hp = player.hp
	bs_inst.inventory = player.inventory.duplicate()
	bs_inst.inventory.append(load("res://items/test_item.tres") as Item)
	battle_parent.get_node("BattleShaker").add_child(bs_inst)
	player.camera.reset_smoothing()
	await get_tree().process_frame
	bs_inst.position = Vector2.ZERO
	enemy.spared.connect(battle_spared)
	enemy.died.connect(battle_killed)
	bs_inst.player_died.connect(game_over)
	cr_node.process_mode = Node.PROCESS_MODE_DISABLED
	saved_post_process_chain = post_proces_parent.get_child(0)
	var pp_inst = load(battle_post_process_chain_path).instantiate()
	add_child(pp_inst)
	change_post_process_chain(pp_inst)

func stop_battle_sequence():
	battle_parent.get_child(0).queue_free()
	cr_node.process_mode = Node.PROCESS_MODE_ALWAYS
	player.camera.reset_smoothing()
	change_post_process_chain(saved_post_process_chain)
	
func battle_spared():
	stop_battle_sequence()
	
func battle_killed():
	stop_battle_sequence()
	
func game_over():
	battle_parent.get_child(0).process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().change_scene_to_file("res://nodes/game_over.tscn")

func change_post_process_chain(chain_parent: Node):
	for i in post_proces_parent.get_children():
		post_proces_parent.remove_child(i)
		i.free()

	chain_parent.reparent(post_proces_parent)
