extends Control
## ==+== Account Variable ==+== ##
var username_account: StringName

## ==+== Network ==+== ##
var tkpi_http_request: HTTPRequest
var ai_http_request: HTTPRequest
# Gunakan /webhook-test/ai-chat saat mode Execute, ganti ke /webhook/ai-chat jika sudah Publish
const N8N_WEBHOOK_URL: String = "https://ilhamrf.app.n8n.cloud/webhook-test/ai-chat"
const AUTH_SCENE_PATH: String = "res://Display/LogIn/log_in.tscn"

## ==+== Primary Variable ==+== ##
#maximum
var maximum_calories : float : 
	set(value):
		if maximum_calories != value:
			maximum_calories = value
			calories_progress_bar.max_value = maximum_calories * 2 #nanti kalo misal lebih dari 50% bakal dikatakan berlebihan
var maximum_protein : float :
	set(value):
		if maximum_protein != value:
			maximum_protein = value
			protein_progress_bar.max_value = maximum_protein * 2 #nanti kalo misal lebih dari 50% bakal dikatakan berlebihan
var maximum_carbo : float : 
	set(value):
		if maximum_carbo != value:
			maximum_carbo = value
			carbo_progress_bar.max_value = maximum_carbo * 2 #nanti kalo misal lebih dari 50% bakal dikatakan berlebihan
var maximum_fat : float:
	set(value):
		if maximum_fat != value:
			maximum_fat = value
			fat_progress_bar.max_value = maximum_fat * 2 #nanti kalo misal lebih dari 50% bakal dikatakan berlebihan
var maximum_water: float:
	set(value):
		if maximum_water != value:
			maximum_water = value
			water_progress_bar.max_value = maximum_water * 2 #nanti kalo misal lebih dari 50% bakal dikatakan berlebihan
#minimum
var calories : float:
	set(value):
		if calories != value and value < calories_progress_bar.max_value :
			calories = value
			calories_progress_bar.value = calories
var protein : float:
	set(value):
		if protein != value and value < protein_progress_bar.max_value:
			protein = value
			protein_progress_bar.value = protein
var carbo : float:
	set(value):
		if carbo != value and value < carbo_progress_bar.max_value:
			carbo = value
			carbo_progress_bar.value = carbo
var fat : float:
	set(value):
		if fat != value and value < fat_progress_bar.max_value:
			fat = value
			fat_progress_bar.value = fat
var water: float:
	set(value):
		if water != value and value < water_progress_bar.max_value:
			water = value
			water_progress_bar.value = water
#aditional
var meals: int
#every meal

## === Home === ##
# progress panel
@onready var calories_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Progress/VBoxContainer/HBoxContainer/Calories
@onready var protein_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Progress/VBoxContainer/HBoxContainer/Protein
@onready var carbo_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Progress/VBoxContainer/HBoxContainer2/Crabs
@onready var fat_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Progress/VBoxContainer/HBoxContainer2/Fat
@onready var water_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Progress/VBoxContainer/Water

# Hydration panel
@onready var drink_amout_spin_box: SpinBox = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration/VBoxContainer/ManualAdded/VBoxContainer/DrinkAmout

# LogFood
@onready var log_food_panel = preload("res://Component/FoodSuggestPanel/log_food_panel.tscn")
@onready var added_log: VBoxContainer = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/LogFood/VBoxContainer/AddedLog
@onready var empty_log_warning_label: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/LogFood/VBoxContainer/AddedLog/EmptyLog

# Nutrition history panel
@onready var calories_average_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/NutritionHistory/KcalAverage/VBoxContainer/Value
@onready var protein_average_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/NutritionHistory/ProteinAverage/VBoxContainer/Value
@onready var water_average_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/NutritionHistory2/AverageWater/VBoxContainer/Value
@onready var meals_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/NutritionHistory2/Meals/VBoxContainer/Value

@onready var day1_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day1/ProgressBar
@onready var day2_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day2/ProgressBar
@onready var day3_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day3/ProgressBar
@onready var day4_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day4/ProgressBar
@onready var day5_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day5/ProgressBar
@onready var day6_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day6/ProgressBar
@onready var day7_progress_bar: ProgressBar = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/HBoxContainer/Day7/ProgressBar

@onready var days_near_calories_goal_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/AutoAdde3/DaysNearCaloriesGoal/VBoxContainer/Value
@onready var days_near_protein_goal_label_value: Label = $VBoxContainer/Display/Home/HBoxContainer/VBoxContainer/ScrollContainer/HBoxContainer/VBoxContainer/Hydration2/VBoxContainer/AutoAdde3/DaysNearProteinGoal/VBoxContainer/Value

## === Suggest === ##
# Food Selected
@onready var texture_makanan_input: TextureRect =$VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/LogMeal/HBoxContainer/TextureMakananInput
@onready var nama_makanan_label: Label = $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/LogMeal/HBoxContainer/VBoxContainer/NamaMakanan
# Progress
@onready var protein_gap_label_value: Label = $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/SpecMakanan/ProteinGap/ValueCount/ProValue
@onready var carbo_left_label_value: Label = $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/SpecMakanan/CarboLeft/ValueCount/ProValue
@onready var fat_gap_label_value: Label = $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/SpecMakanan/FatGap/ValueCount/ProValue
@onready var calories_gap_label_value: Label = $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/SpecMakanan/CaloriesGap/ValueCount/ProValue

# Food suggest panel
@onready var parent_food_suggest: VBoxContainer= $VBoxContainer/Display/Suggest/HBoxContainer/VBoxContainer/ScrollContainer/ParentFoodSuggest
@onready var preload_food_suggested_panel = preload("res://Component/FoodSuggestPanel/food_suggest_panel.tscn")

## === Scan === ##
# Photo
@onready var photo: TextureRect = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/CameraContainer/SubViewport/Photos
@onready var camera_container: SubViewportContainer = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/CameraContainer
# Food or drink
@onready var food_name_line_edit:LineEdit = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/ItemName/FoodName
@onready var eating_time_spin_box: SpinBox = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/TimeEaten/EatingTime
@onready var breakfast_button: Button = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/Type/HBoxContainer/Breakfast
@onready var launch_button: Button = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/Type/HBoxContainer/Launch
@onready var dinner_button: Button = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/Type/HBoxContainer2/Dinner
@onready var snack_button: Button = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/Type/HBoxContainer2/Snack
@onready var calorie_value_spin_box: SpinBox =$VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/InformasiGizi1/Calories/CaloriesValue
@onready var protein_value_spin_box: SpinBox = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/InformasiGizi1/Protein/ProteinValue
@onready var carbo_value_spin_box: SpinBox = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/InformasiGizi2/Carbo/CarboValue
@onready var fat_value_spin_box: SpinBox = $VBoxContainer/Display/Scan/HBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/FoodOrDrink/Title/VBoxContainer/InformasiGizi2/Fat/FatValue

## === Chat === ##
# Using log today
@onready var calorie_label_value: Label = $VBoxContainer/Display/AiChat/HBoxContainer/VBoxContainer/LogProgressToday/VBoxContainer/HBoxContainer/Kcal/VBoxContainer/Value
@onready var protein_label_value: Label = $VBoxContainer/Display/AiChat/HBoxContainer/VBoxContainer/LogProgressToday/VBoxContainer/HBoxContainer/Protein/VBoxContainer/Value
@onready var water_label_value: Label = $VBoxContainer/Display/AiChat/HBoxContainer/VBoxContainer/LogProgressToday/VBoxContainer/HBoxContainer/Water/VBoxContainer/Value

# Chat panel
@onready var chat_panel: VBoxContainer = $VBoxContainer/Display/AiChat/HBoxContainer/VBoxContainer/Chat/ScrollContainer/ChatPanel
@onready var preload_ai_chat = preload("res://Component/AIChat/ai_chat.tscn")
@onready var preload_human_chat = preload("res://Component/HumanChat/HumanChat.tscn")

# Texting
@onready var text_writing: TextEdit = $VBoxContainer/Display/AiChat/HBoxContainer/VBoxContainer/Texting/VBoxContainer/TextWrite/TextWriting

## === Profile === ##
# Personal Information
@onready var name_user_label: Label = $VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/PersonalInformation/HBoxContainer/NameUser
# Nutrition Target
@onready var calories_target_spin_box: SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Manual Added/VBoxContainer/ManualAdded2/VBoxContainer/CaloriesTarget"
@onready var protein_target_spin_box: SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Manual Added/VBoxContainer/ManualAdded2/VBoxContainer2/ProteinTarget"
@onready var carbo_target_spin_box: SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Manual Added/VBoxContainer/ManualAdded/VBoxContainer/CarbsTarget"
@onready var fat_target_spin_box: SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Manual Added/VBoxContainer/ManualAdded/VBoxContainer2/FatTarget"
@onready var water_target_spin_box: SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Manual Added/VBoxContainer/ManualAdded3/VBoxContainer/WaterTarget"
# Calculate BMI
@onready var height_input_spin_box:SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Calculate BMI/VBoxContainer/HeightWeight/Height/HeightInput"
@onready var weight_input_spin_box:SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Calculate BMI/VBoxContainer/HeightWeight/Weight/WeightInput"
@onready var age_input_spin_box:SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Calculate BMI/VBoxContainer/Age/AgeInput"
@onready var workout_activity_per_week:SpinBox = $"VBoxContainer/Display/Profile/HBoxContainer/VBoxContainer/TabContainer/Calculate BMI/VBoxContainer/WorkoutActivity/WorkoutActivityPerWeek"

func _ready() -> void:
	tkpi_http_request = HTTPRequest.new()
	add_child(tkpi_http_request)
	tkpi_http_request.request_completed.connect(_on_tkpi_request_completed)

	ai_http_request = HTTPRequest.new()
	add_child(ai_http_request)
	ai_http_request.request_completed.connect(_on_ai_request_completed)

	# Dengarkan sinyal saat CameraContainer berhasil melakukan capture (_is_captured = true)
	if is_instance_valid(camera_container) and camera_container.has_signal("photo_captured"):
		camera_container.photo_captured.connect(_on_camera_photo_captured)

	username_account = Global.account_name_user
	name_user_label.text = Global.account_name_user
	
	set_maximum_target()
	chage_display_by_index(0)
	food_or_drink_reset()
	adding_suggest_food(5)
	_restore_saved_logged_foods()
	are_added_log_is_empty()
	set_bmi()
	update_nutrition_history()

func chage_display_by_index(index: int) -> void:
	if index <= %Display.get_child_count():
		for i in range(%Display.get_child_count()):
			if i == index:
				%Display.get_child(i).visible = true
				%Menu.get_child(i).disabled = true
			else:
				%Display.get_child(i).visible = false
				%Menu.get_child(i).disabled = false

## === page Home function === ##
func _on_home_pressed() -> void:
	chage_display_by_index(0)
	update_nutrition_history()

func _on_reset_hydration_pressed() -> void:
	water = water_progress_bar.min_value
	drink_amout_spin_box.value = 0
	record_today_nutrition(0, 0)

func _on_auto_add_hydration_250_pressed() -> void:
	water += 250
	record_today_nutrition(0, 0)

func _on_auto_ad_hydrationd_500_pressed() -> void:
	water += 500
	record_today_nutrition(0, 0)

func _on_add_drink_amount_pressed() -> void:
	water += drink_amout_spin_box.value
	record_today_nutrition(0, 0)

func are_added_log_is_empty() -> void:
	if not is_instance_valid(added_log) or not is_instance_valid(empty_log_warning_label):
		return
		
	var jumlah_item: int = 0
	for child in added_log.get_children():
		if child != empty_log_warning_label and not child.is_queued_for_deletion():
			jumlah_item += 1
			
	empty_log_warning_label.visible = (jumlah_item == 0)

func _on_added_log_child_entered_tree(_node: Node) -> void:
	are_added_log_is_empty.call_deferred()

func _on_added_log_child_exiting_tree(_node: Node) -> void:
	are_added_log_is_empty.call_deferred()

func _instantiate_log_food_card(entry: Dictionary, tex: Texture2D = null) -> void:
	if not is_instance_valid(added_log) or log_food_panel == null:
		return
		
	var card := log_food_panel.instantiate()
	card.log_id = str(entry.get("id", ""))
	card.food_image_url = str(entry.get("food_image_url", ""))
	card.type_food_value = StringName(str(entry.get("type_food_value", "Suggested")))
	card.name_food_value = StringName(str(entry.get("name_food_value", "")))
	card.protein = int(entry.get("protein", 0))
	card.carbo = int(entry.get("carbo", 0))
	card.fat = int(entry.get("fat", 0))
	card.calories = int(entry.get("calories", 0))
	card.composition_value = "%dg protein - %dg carb - %dg fat - %d kcal" % [card.protein, card.carbo, card.fat, card.calories]
	card.initial_texture = tex
	
	added_log.add_child(card)
	are_added_log_is_empty()

func _restore_saved_logged_foods() -> void:
	if not is_instance_valid(added_log):
		return
		
	for child in added_log.get_children():
		if child != empty_log_warning_label:
			child.queue_free()
			
	for entry in Global.logged_foods:
		if typeof(entry) == TYPE_DICTIONARY:
			_instantiate_log_food_card(entry)
			
	are_added_log_is_empty.call_deferred()

## === Nutrition History Panel === ##
func record_today_nutrition(day_index: int = 0, added_meals: int = 0) -> void:
	Global.ensure_history_size(7)
	var idx: int = clampi(day_index, 0, 6)
	Global.history_calories[idx] = calories
	Global.history_protein[idx] = protein
	Global.history_carbo[idx] = carbo
	Global.history_fat[idx] = fat
	Global.history_water[idx] = water
	if added_meals > 0:
		Global.history_meals[idx] += added_meals
	Global.save_current_account_progress()
	update_nutrition_history()

func update_nutrition_history() -> void:
	Global.ensure_history_size(7)

	var day_bars: Array[ProgressBar] = [
		day1_progress_bar,
		day2_progress_bar,
		day3_progress_bar,
		day4_progress_bar,
		day5_progress_bar,
		day6_progress_bar,
		day7_progress_bar
	]

	var total_cal: float = 0.0
	var total_pro: float = 0.0
	var total_water: float = 0.0
	var total_meals: int = 0
	var near_cal_days: int = 0
	var near_pro_days: int = 0

	for i in range(7):
		var d_cal: float = Global.history_calories[i]
		var d_pro: float = Global.history_protein[i]
		var d_water: float = Global.history_water[i]
		var d_meals: int = Global.history_meals[i]

		total_cal += d_cal
		total_pro += d_pro
		total_water += d_water
		total_meals += d_meals

		var target_cal_day: float = Global.maximum_calories[i] if Global.maximum_calories[i] > 0.0 else maximum_calories
		var target_pro_day: float = Global.maximum_protein[i] if Global.maximum_protein[i] > 0.0 else maximum_protein

		var bar: ProgressBar = day_bars[i]
		if is_instance_valid(bar):
			if target_cal_day > 0.0:
				bar.max_value = target_cal_day
				bar.value = clampf(d_cal, 0.0, target_cal_day)
			else:
				bar.max_value = maxf(d_cal, 100.0)
				bar.value = d_cal

		if target_cal_day > 0.0 and d_cal >= target_cal_day * 0.8 and d_cal <= target_cal_day * 1.1:
			near_cal_days += 1
		if target_pro_day > 0.0 and d_pro >= target_pro_day * 0.8 and d_pro <= target_pro_day * 1.1:
			near_pro_days += 1

	var avg_cal: float = total_cal / 7.0
	var avg_pro: float = total_pro / 7.0
	var avg_water: float = total_water / 7.0

	calories_average_label_value.text = "%.0f kcal" % avg_cal
	protein_average_label_value.text = "%.1f g" % avg_pro
	water_average_label_value.text = "%.0f ml" % avg_water
	meals_label_value.text = str(total_meals)
	days_near_calories_goal_label_value.text = "%d / 7" % near_cal_days
	days_near_protein_goal_label_value.text = "%d / 7" % near_pro_days

## === page Suggested function === ##
func _parse_numeric_label(text_val: String) -> float:
	var cleaned := ""
	var has_dot := false
	for ch in text_val:
		if ch.is_valid_int():
			cleaned += ch
		elif ch == "." and not has_dot:
			cleaned += ch
			has_dot = true
		elif ch == "-" and cleaned.is_empty():
			cleaned += ch
	return float(cleaned) if not cleaned.is_empty() and cleaned != "-" else 0.0

func _on_log_this_meal_pressed() -> void:
	var selected_name: String = nama_makanan_label.text.strip_edges()
	if selected_name.is_empty() or selected_name == "_" or selected_name == "NamaMakanan":
		return
		
	var f_pro: float = _parse_numeric_label(protein_gap_label_value.text)
	var f_carb: float = _parse_numeric_label(carbo_left_label_value.text)
	var f_fat: float = _parse_numeric_label(fat_gap_label_value.text)
	var f_cal: float = _parse_numeric_label(calories_gap_label_value.text)
	
	# Cari URL gambar jika makanan berasal dari daftar panel suggest
	var img_url: String = ""
	if is_instance_valid(parent_food_suggest):
		for child in parent_food_suggest.get_children():
			if "name_food_value" in child and str(child.name_food_value).strip_edges() == selected_name:
				if "food_image_url" in child:
					img_url = str(child.food_image_url)
				break
				
	var unique_id: String = "%d_%d" % [Time.get_ticks_usec(), randi()]
	var entry: Dictionary = {
		"id": unique_id,
		"food_image_url": img_url,
		"type_food_value": "Suggested",
		"name_food_value": selected_name,
		"protein": int(round(f_pro)),
		"carbo": int(round(f_carb)),
		"fat": int(round(f_fat)),
		"calories": int(round(f_cal))
	}
	
	# Tambahkan ke UI AddedLog dan simpan ke file akun via Global
	_instantiate_log_food_card(entry, texture_makanan_input.texture)
	Global.add_logged_food(entry)
	
	# Tambahkan ke progres gizi hari ini
	calories += f_cal
	protein += f_pro
	carbo += f_carb
	fat += f_fat
	meals += 1
	record_today_nutrition(0, 1)

func _on_suggested_pressed() -> void:
	chage_display_by_index(1)
	adding_suggest_food(5)

func adding_suggest_food(how_much: int) -> void:
	if how_much <= 0:
		return
		
	var rem_cal: float = max(0.0, maximum_calories - calories)
	var rem_carbo: float = max(0.0, maximum_carbo - carbo)
	var rem_fat: float = max(0.0, maximum_fat - fat)
	
	var base_url: String = "https://ilhamrismawan.alwaysdata.net/foods"
	var query_params: PackedStringArray = [
		"limit=" + str(how_much),
		"sort=proteins",
		"order=desc"
	]
	
	if maximum_calories > 0:
		query_params.append("max_calories=" + str(int(rem_cal)))
	if maximum_carbo > 0:
		query_params.append("max_carbohydrate=" + str(int(rem_carbo)))
	if maximum_fat > 0:
		query_params.append("max_fat=" + str(int(rem_fat)))
		
	var full_url: String = base_url + "?" + "&".join(query_params)
	
	tkpi_http_request.cancel_request()
	var err := tkpi_http_request.request(full_url)
	if err != OK:
		print("Gagal memulai HTTPRequest TKPI: ", err)

func _on_tkpi_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		print("Error API TKPI. Code: ", response_code)
		return
		
	var json_text: String = body.get_string_from_utf8()
	var parsed = JSON.parse_string(json_text)
	
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("data"):
		print("Format JSON TKPI tidak sesuai")
		return
		
	for child in parent_food_suggest.get_children():
		child.queue_free()
		
	var foods: Array = parsed["data"]
	for item in foods:
		var card := preload_food_suggested_panel.instantiate()
		
		var f_name: String = str(item.get("name", "Unknown Food"))
		var f_cal: float = float(item.get("calories", 0))
		var f_pro: float = float(item.get("proteins", 0))
		var f_carb: float = float(item.get("carbohydrate", 0))
		var f_fat: float = float(item.get("fat", 0))
		
		var f_img: String = ""
		if item.get("image") != null:
			f_img = str(item.get("image"))
			
		card.food_image_url = f_img
		card.name_food_value = f_name
		card.composition_value = "%.1fg protein - %.1fg carb - %.1fg fat" % [f_pro, f_carb, f_fat]
		card.protein = f_pro
		card.carbo = f_carb
		card.fat = f_fat
		card.calories_value = f_cal
		
		card.texture_makanan_input_from_panel = texture_makanan_input
		card.nama_makanan_label_from_panel = nama_makanan_label
		card.protein_gap_label_value_from_panel = protein_gap_label_value
		card.carbo_left_label_value_from_panel = carbo_left_label_value
		card.fat_gap_label_value_from_panel = fat_gap_label_value
		card.calories_gap_label_value_from_panel = calories_gap_label_value
		
		parent_food_suggest.add_child(card)

## === page Scan function === ##
func _on_scan_pressed() -> void:
	chage_display_by_index(2)

# Otomatis terpanggil begitu _is_captured = true di CameraContainer
func _on_camera_photo_captured(base64_img: String) -> void:
	if base64_img.is_empty():
		_apply_scan_result_to_food_panel("makanan tidak dapat teridentifikasi", 0, 0, 0, 0)
		return
		
	food_name_line_edit.text = "Menganalisis gambar..."
	
	var payload: Dictionary = {
		"type": "image",
		"username": Global.account_name_user,
		"image_base64": base64_img
	}
	
	var headers: PackedStringArray = ["Content-Type: application/json"]
	var json_body: String = JSON.stringify(payload)
	
	ai_http_request.cancel_request()
	var err := ai_http_request.request(N8N_WEBHOOK_URL, headers, HTTPClient.METHOD_POST, json_body)
	if err != OK:
		_apply_scan_result_to_food_panel("makanan tidak dapat teridentifikasi", 0, 0, 0, 0)

func _apply_scan_result_to_food_panel(f_name: String, f_cal: float, f_pro: float, f_carb: float, f_fat: float) -> void:
	var current_time: Dictionary = Time.get_time_dict_from_system()
	var current_hour: int = int(current_time.get("hour", 0)) # Format 0 - 23 (24 jam)
	
	food_name_line_edit.text = f_name
	eating_time_spin_box.value = current_hour
	calorie_value_spin_box.value = f_cal
	protein_value_spin_box.value = f_pro
	carbo_value_spin_box.value = f_carb
	fat_value_spin_box.value = f_fat

func food_or_drink_reset()->void:
	food_name_line_edit.text = str("_")
	eating_time_spin_box.value = 0
	calorie_value_spin_box.value = 0
	protein_value_spin_box.value = 0
	carbo_value_spin_box.value = 0
	fat_value_spin_box.value = 0
	
func food_or_drink_assign() ->void:
	calories += calorie_value_spin_box.value
	protein += protein_value_spin_box.value
	carbo += carbo_value_spin_box.value
	fat += fat_value_spin_box.value
	meals += 1
	record_today_nutrition(0, 1)

func _on_breakfast_pressed() -> void:
	breakfast_button.disabled = true
	launch_button.disabled = false
	dinner_button.disabled = false
	snack_button.disabled = false

func _on_launch_pressed() -> void:
	breakfast_button.disabled = false
	launch_button.disabled = true
	dinner_button.disabled = false
	snack_button.disabled = false

func _on_dinner_pressed() -> void:
	breakfast_button.disabled = false
	launch_button.disabled = false
	dinner_button.disabled = true
	snack_button.disabled = false

func _on_snack_pressed() -> void:
	breakfast_button.disabled = false
	launch_button.disabled = false
	dinner_button.disabled = false
	snack_button.disabled = true

func _on_add_to_today_pressed() -> void:
	food_or_drink_assign()
	food_or_drink_reset()

## === page Chat function === ##
func _on_ai_chat_pressed() -> void:
	chage_display_by_index(3)

func add_human_text(text: String) -> void:
	if text.strip_edges().is_empty():
		return
		
	var human_chat_instanciate := preload_human_chat.instantiate()
	human_chat_instanciate.sends_text = text
	chat_panel.add_child(human_chat_instanciate)
	
	send_chat_to_n8n(text)

func add_ai_text(text: String) -> void:
	var ai_chat_instanciate := preload_ai_chat.instantiate()
	ai_chat_instanciate.sends_text = text
	chat_panel.add_child(ai_chat_instanciate)

func send_chat_to_n8n(user_message: String) -> void:
	var payload: Dictionary = {
		"type": "text",
		"username": Global.account_name_user,
		"message": user_message,
		"calories": calories,
		"maximum_calories": maximum_calories,
		"protein": protein,
		"maximum_protein": maximum_protein,
		"carbo": carbo,
		"maximum_carbo": maximum_carbo,
		"fat": fat,
		"maximum_fat": maximum_fat,
		"water": water,
		"maximum_water": maximum_water
	}
	
	var headers: PackedStringArray = ["Content-Type: application/json"]
	var json_body: String = JSON.stringify(payload)
	
	ai_http_request.cancel_request()
	var err := ai_http_request.request(N8N_WEBHOOK_URL, headers, HTTPClient.METHOD_POST, json_body)
	if err != OK:
		add_ai_text("Gagal menghubungi server AI.")

func _on_ai_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		if %Display.get_child(2).visible:
			_apply_scan_result_to_food_panel("makanan tidak dapat teridentifikasi", 0, 0, 0, 0)
		else:
			add_ai_text("Terjadi kesalahan koneksi (Code: " + str(response_code) + ")")
		return
		
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
		
	if parsed.get("type") == "image":
		_apply_scan_result_to_food_panel(
			str(parsed.get("name", "makanan tidak dapat teridentifikasi")),
			float(parsed.get("calories", 0)),
			float(parsed.get("protein", 0)),
			float(parsed.get("carbo", 0)),
			float(parsed.get("fat", 0))
		)
	elif parsed.has("reply"):
		add_ai_text(str(parsed["reply"]))
	else:
		add_ai_text("Format balasan dari AI tidak dikenali.")

func _on_suggest_button_1_pressed() -> void:
	add_human_text("Explain my day")

func _on_suggest_button_2_pressed() -> void:
	add_human_text("Suggest the dinner")

func _on_suggest_button_3_pressed() -> void:
	add_human_text("What im low on?")

func _on_send_text_pressed() -> void:
	add_human_text(text_writing.text)
	text_writing.text = ""

## === page login function === ##
func _on_profile_pressed() -> void:
	chage_display_by_index(4)

func _on_reset_goals_pressed() -> void:
	calories_target_spin_box.value = calories_target_spin_box.min_value
	carbo_target_spin_box.value = carbo_target_spin_box.min_value
	fat_target_spin_box.value = fat_target_spin_box.min_value
	protein_target_spin_box.value = protein_target_spin_box.min_value
	water_target_spin_box.value = water_target_spin_box.min_value
	set_maximum_target()
	Global.save_current_account_progress()
	update_nutrition_history()

func set_maximum_target() ->void:
	maximum_calories = calories_target_spin_box.value
	maximum_carbo = carbo_target_spin_box.value
	maximum_fat = fat_target_spin_box.value
	maximum_protein = protein_target_spin_box.value
	maximum_water = water_target_spin_box.value * 1000
	
	Global.ensure_history_size(7)
	for i in range(7):
		Global.maximum_calories[i] = maximum_calories
		Global.maximum_protein[i] = maximum_protein
		Global.maximum_carbo[i] = maximum_carbo
		Global.maximum_fat[i] = maximum_fat
		Global.maximum_water[i] = maximum_water

func set_bmi()->void:
	height_input_spin_box.value = Global.account_height_user
	weight_input_spin_box.value = Global.account_weight_user
	age_input_spin_box.value = Global.account_age_user
	workout_activity_per_week.value = Global.account_workout_per_week

func apply_bmi() -> void:
	Global.account_height_user = height_input_spin_box.value
	Global.account_weight_user = weight_input_spin_box.value
	Global.account_age_user = age_input_spin_box.value
	Global.account_workout_per_week = workout_activity_per_week.value
	set_bmi()
	
	var height_cm: float = Global.account_height_user
	var weight_kg: float = Global.account_weight_user
	var age: float = Global.account_age_user
	var workouts: float = Global.account_workout_per_week
	
	if height_cm <= 0.0 or weight_kg <= 0.0:
		return
	
	var height_m: float = height_cm / 100.0
	var bmi: float = weight_kg / (height_m * height_m)
	
	var bmr: float = (10.0 * weight_kg) + (6.25 * height_cm) - (5.0 * age)
	if Global.account_sex_user.to_lower() == "male":
		bmr += 5.0
	else:
		bmr -= 161.0
	
	var activity_multiplier: float = 1.2
	if workouts >= 6:
		activity_multiplier = 1.725
	elif workouts >= 3:
		activity_multiplier = 1.55
	elif workouts >= 1:
		activity_multiplier = 1.375
	
	var tdee: float = bmr * activity_multiplier
	
	var target_calories: float = tdee
	if bmi < 18.5:
		target_calories += 400.0
	elif bmi >= 25.0:
		target_calories -= 500.0
	elif bmi >= 23.0:
		target_calories -= 300.0
	
	target_calories = max(target_calories, 1200.0)
	
	var ideal_weight: float = 22.0 * (height_m * height_m)
	var ref_weight: float = min(weight_kg, ideal_weight) if bmi >= 25.0 else weight_kg
	
	var target_protein: float = ref_weight * 1.4
	var target_fat: float = (target_calories * 0.25) / 9.0
	
	var remaining_calories: float = target_calories - (target_protein * 4.0) - (target_fat * 9.0)
	var target_carbo: float = max(remaining_calories / 4.0, 50.0)
	
	var ml_per_kg: float = 30.0 if age >= 55.0 else 35.0
	var target_water_liters: float = (weight_kg * ml_per_kg) / 1000.0
	if workouts >= 3:
		target_water_liters += 0.5
	
	calories_target_spin_box.value = round(target_calories)
	protein_target_spin_box.value = round(target_protein)
	fat_target_spin_box.value = round(target_fat)
	carbo_target_spin_box.value = round(target_carbo)
	water_target_spin_box.value = snapped(target_water_liters, 0.1)
	
	set_maximum_target()
	Global.save_current_account_progress()
	update_nutrition_history()

func _on_set_target_pressed() -> void:
	set_maximum_target()
	Global.save_current_account_progress()
	update_nutrition_history()

func _on_log_out_pressed() -> void:
	Global.logout_local_account()
	get_tree().change_scene_to_file(AUTH_SCENE_PATH)

func _on_calculate_bmi_button_pressed() -> void:
	apply_bmi()
