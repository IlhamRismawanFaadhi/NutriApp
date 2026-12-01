extends PanelContainer

var texture_makanan_input_from_panel: TextureRect
var nama_makanan_label_from_panel: Label
var protein_gap_label_value_from_panel: Label
var carbo_left_label_value_from_panel: Label
var fat_gap_label_value_from_panel: Label
var calories_gap_label_value_from_panel: Label

@export var log_id: String = ""
@export var food_image_url: String
@export var type_food_value: StringName
@export var name_food_value: StringName
@export var composition_value: String
@export var protein: int
@export var carbo: int
@export var fat: int
@export var calories: int

var initial_texture: Texture2D = null

@onready var food_texture_node: TextureRect = $Container/FoodTexture
@onready var type_food_label: Label = $Container/Information/TypeFood
@onready var name_food_label: Label = $Container/Information/NameFood
@onready var composition_label: Label = $Container/Information/Composition

func _ready() -> void:
	if type_food_label != null:
		type_food_label.text = str(type_food_value)
	if name_food_label != null:
		name_food_label.text = str(name_food_value)
	if composition_label != null:
		composition_label.text = str(protein, "g protein - ", carbo, "g carb - \n", fat, "g fat - ", calories, " kcal")
	
	if initial_texture != null and food_texture_node != null:
		food_texture_node.texture = initial_texture
	else:
		var clean_url = food_image_url.strip_edges()
		if not clean_url.is_empty():
			_load_texture_from_url(clean_url)

func _load_texture_from_url(url: String) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		
		if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
			push_warning("Gagal load gambar makanan: " + url)
			return
			
		var image = Image.new()
		var err = image.load_jpg_from_buffer(body)
		if err != OK:
			err = image.load_png_from_buffer(body)
		if err != OK:
			err = image.load_webp_from_buffer(body)
			
		if err == OK and food_texture_node != null:
			food_texture_node.texture = ImageTexture.create_from_image(image)
	)
	
	var req_err = http.request(url)
	if req_err != OK:
		http.queue_free()
		push_warning("URL tidak valid: " + url)

func _on_clear_pressed() -> void:
	if not log_id.is_empty():
		Global.remove_logged_food_by_id(log_id)
	queue_free()
