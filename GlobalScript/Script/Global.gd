extends Node

const ACCOUNT_SAVE_PATH: String = "user://accounts_data.json"
const SESSION_SAVE_PATH: String = "user://session.json"

# account
var email: String
var password: String
var account_name_user: StringName
var account_initials_user: StringName
var account_height_user: float
var account_weight_user: float
var account_age_user: int
var account_sex_user: String
var account_workout_per_week: int:
	set(value):
		if value != account_workout_per_week and value <= 7:
			account_workout_per_week = value

var current_date

# food activity per day
var maximum_calories: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var maximum_protein: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var maximum_carbo: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var maximum_fat: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var maximum_water: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

# actual history per day (index 0..6 untuk Day 1..Day 7)
var history_calories: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var history_protein: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var history_carbo: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var history_fat: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var history_water: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var history_meals: Array[int] = [0, 0, 0, 0, 0, 0, 0]

# Daftar log makanan yang tampil di Home -> AddedLog (persisten per akun)
var logged_foods: Array[Dictionary] = []

func ensure_history_size(size: int = 7) -> void:
	_resize_float_array(maximum_calories, size)
	_resize_float_array(maximum_protein, size)
	_resize_float_array(maximum_carbo, size)
	_resize_float_array(maximum_fat, size)
	_resize_float_array(maximum_water, size)
	_resize_float_array(history_calories, size)
	_resize_float_array(history_protein, size)
	_resize_float_array(history_carbo, size)
	_resize_float_array(history_fat, size)
	_resize_float_array(history_water, size)
	while history_meals.size() < size:
		history_meals.append(0)

func _resize_float_array(arr: Array[float], size: int) -> void:
	while arr.size() < size:
		arr.append(0.0)

func add_logged_food(entry: Dictionary) -> void:
	logged_foods.append(entry)
	save_current_account_progress()

func remove_logged_food_by_id(log_id: String) -> void:
	if log_id.is_empty():
		return
	for i in range(logged_foods.size() - 1, -1, -1):
		if str(logged_foods[i].get("id", "")) == log_id:
			logged_foods.remove_at(i)
			break
	save_current_account_progress()

func _load_all_accounts() -> Dictionary:
	if not FileAccess.file_exists(ACCOUNT_SAVE_PATH):
		return {}
	var file := FileAccess.open(ACCOUNT_SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}

func _save_all_accounts(accounts: Dictionary) -> bool:
	var file := FileAccess.open(ACCOUNT_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(accounts, "\t"))
	return true

func _save_active_session(active_email: String) -> void:
	var file := FileAccess.open(SESSION_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"active_email": active_email.strip_edges().to_lower()}))

func _clear_active_session() -> void:
	if FileAccess.file_exists(SESSION_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_SAVE_PATH))

func _get_active_session_email() -> String:
	if not FileAccess.file_exists(SESSION_SAVE_PATH):
		return ""
	var file := FileAccess.open(SESSION_SAVE_PATH, FileAccess.READ)
	if file == null:
		return ""
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		return str(parsed.get("active_email", "")).strip_edges().to_lower()
	return ""

func _apply_account_dict_to_global(acc: Dictionary, fallback_email: String) -> void:
	email = str(acc.get("email", fallback_email))
	password = str(acc.get("password_hash", ""))
	account_name_user = StringName(str(acc.get("account_name_user", "")))
	account_initials_user = StringName(str(acc.get("account_initials_user", "")))
	account_height_user = float(acc.get("account_height_user", 0.0))
	account_weight_user = float(acc.get("account_weight_user", 0.0))
	account_age_user = int(acc.get("account_age_user", 0))
	account_sex_user = str(acc.get("account_sex_user", ""))
	account_workout_per_week = int(acc.get("account_workout_per_week", 0))

	maximum_calories.assign(acc.get("maximum_calories", []))
	maximum_protein.assign(acc.get("maximum_protein", []))
	maximum_carbo.assign(acc.get("maximum_carbo", []))
	maximum_fat.assign(acc.get("maximum_fat", []))
	maximum_water.assign(acc.get("maximum_water", []))

	history_calories.assign(acc.get("history_calories", []))
	history_protein.assign(acc.get("history_protein", []))
	history_carbo.assign(acc.get("history_carbo", []))
	history_fat.assign(acc.get("history_fat", []))
	history_water.assign(acc.get("history_water", []))
	history_meals.assign(acc.get("history_meals", []))
	ensure_history_size(7)

	logged_foods.clear()
	var saved_logs = acc.get("logged_foods", [])
	if typeof(saved_logs) == TYPE_ARRAY:
		for item in saved_logs:
			if typeof(item) == TYPE_DICTIONARY:
				logged_foods.append(item)

func register_local_account(input_email: String, input_password: String) -> Dictionary:
	var clean_email := input_email.strip_edges().to_lower()
	var accounts := _load_all_accounts()
	if accounts.has(clean_email):
		return {"ok": false, "error": "email already registered"}

	email = clean_email
	password = input_password.sha256_text()
	if account_name_user == StringName(""):
		account_name_user = StringName(clean_email.get_slice("@", 0))
	logged_foods.clear()

	accounts[clean_email] = {
		"email": email,
		"password_hash": password,
		"account_name_user": String(account_name_user),
		"account_initials_user": String(account_initials_user),
		"account_height_user": account_height_user,
		"account_weight_user": account_weight_user,
		"account_age_user": account_age_user,
		"account_sex_user": account_sex_user,
		"account_workout_per_week": account_workout_per_week,
		"maximum_calories": maximum_calories,
		"maximum_protein": maximum_protein,
		"maximum_carbo": maximum_carbo,
		"maximum_fat": maximum_fat,
		"maximum_water": maximum_water,
		"history_calories": history_calories,
		"history_protein": history_protein,
		"history_carbo": history_carbo,
		"history_fat": history_fat,
		"history_water": history_water,
		"history_meals": history_meals,
		"logged_foods": logged_foods
	}

	if not _save_all_accounts(accounts):
		return {"ok": false, "error": "failed to save account locally"}

	_save_active_session(clean_email)
	return {"ok": true}

func login_local_account(input_email: String, input_password: String) -> Dictionary:
	var clean_email := input_email.strip_edges().to_lower()
	var accounts := _load_all_accounts()
	if not accounts.has(clean_email):
		return {"ok": false, "error": "account not found"}

	var acc: Dictionary = accounts[clean_email]
	if str(acc.get("password_hash", "")) != input_password.sha256_text():
		return {"ok": false, "error": "wrong password"}

	_apply_account_dict_to_global(acc, clean_email)
	_save_active_session(clean_email)
	return {"ok": true}

func try_auto_login() -> bool:
	var active_email := _get_active_session_email()
	if active_email.is_empty():
		return false

	var accounts := _load_all_accounts()
	if not accounts.has(active_email):
		_clear_active_session()
		return false

	_apply_account_dict_to_global(accounts[active_email], active_email)
	return true

func save_current_account_progress() -> void:
	var clean_email := email.strip_edges().to_lower()
	if clean_email.is_empty():
		return

	var accounts := _load_all_accounts()
	if not accounts.has(clean_email):
		return

	var acc: Dictionary = accounts[clean_email]
	acc["account_name_user"] = String(account_name_user)
	acc["account_initials_user"] = String(account_initials_user)
	acc["account_height_user"] = account_height_user
	acc["account_weight_user"] = account_weight_user
	acc["account_age_user"] = account_age_user
	acc["account_sex_user"] = account_sex_user
	acc["account_workout_per_week"] = account_workout_per_week
	acc["maximum_calories"] = maximum_calories
	acc["maximum_protein"] = maximum_protein
	acc["maximum_carbo"] = maximum_carbo
	acc["maximum_fat"] = maximum_fat
	acc["maximum_water"] = maximum_water
	acc["history_calories"] = history_calories
	acc["history_protein"] = history_protein
	acc["history_carbo"] = history_carbo
	acc["history_fat"] = history_fat
	acc["history_water"] = history_water
	acc["history_meals"] = history_meals
	acc["logged_foods"] = logged_foods
	accounts[clean_email] = acc
	_save_all_accounts(accounts)

func logout_local_account() -> void:
	save_current_account_progress()
	_clear_active_session()
	email = ""
	password = ""
	account_name_user = StringName("")
	account_initials_user = StringName("")
	logged_foods.clear()
