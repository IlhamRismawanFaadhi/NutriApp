extends Control
### ===accessing node=== ###
# == primary == #
@onready var register: VBoxContainer = $Register
@onready var login: VBoxContainer = $LogIn
@onready var welcome: VBoxContainer = $Welcome
# == register == #
@onready var register_email_LineEdit: LineEdit = $Register/Email
@onready var register_password_LineEdit: LineEdit = $Register/Password
@onready var register_confirm_password_LineEdit: LineEdit = $Register/ConfirmPassword
@onready var register_signup_with_google_Button:Button = $Register/SignupWithGoogle
@onready var register_invalid_warning_label: Label = $Register/InvalidWarningLabel
@onready var register_signup_Button: Button = $Register/Signup
@onready var register_switch_login: Button = $Register/SwitchLogin
# == login == #
@onready var login_email_LineEdit: LineEdit = $LogIn/Email
@onready var login_password_LineEdit:LineEdit = $LogIn/Password
@onready var login_invalid_warning_label: Label = $LogIn/InvalidWarningLabel
@onready var login_login_with_google: Button = $LogIn/LoginWithGoogle
@onready var login_button: Button = $LogIn/LoginButton
@onready var login_switch_register:Button = $LogIn/SwitchRegister

const NEXT_SCENE_PATH: String = "res://Display/StartingAccount/starting_account.tscn"
const MAIN_MENU_SCENE_PATH: String = "res://Display/MainMenu/main_menu.tscn"

#### ===Function=== ####
func _ready() -> void:
	register_invalid_warning_label.visible = false
	login_invalid_warning_label.visible = false

	if Global.try_auto_login():
		get_tree().change_scene_to_file.call_deferred(MAIN_MENU_SCENE_PATH)
		return

	open_page_welcome()

func open_page_welcome() -> void:
	register.visible = false
	login.visible = false
	welcome.visible = true

func open_page_login() -> void:
	login_invalid_warning_label.visible = false
	register.visible = false
	login.visible = true
	welcome.visible = false

func open_page_register() -> void:
	register_invalid_warning_label.visible = false
	register.visible = true
	login.visible = false
	welcome.visible = false

# == Welcome == #
func _on_log_in_page_pressed() -> void:
	open_page_login()

func _on_sign_up_page_pressed() -> void:
	open_page_register()

# == Register == #
func validate_signup() -> bool:
	var email := register_email_LineEdit.text.strip_edges()
	var pw := register_password_LineEdit.text
	var confirm := register_confirm_password_LineEdit.text

	var error_msg := ""

	if email.is_empty():
		error_msg = "email must be filled"
	elif email.length() <= 3 or not email.contains("@") or not email.contains("."):
		error_msg = "invalid email"
	elif pw.is_empty() or pw.length() < 8:
		error_msg = "password must be at least 8 characters"
	elif pw != confirm:
		error_msg = "password must be match with confirm password"

	if not error_msg.is_empty():
		register_invalid_warning_label.text = error_msg
		register_invalid_warning_label.visible = true
		return false

	register_invalid_warning_label.visible = false
	return true

func procesed_signup() -> void:
	if validate_signup():
		var clean_email := register_email_LineEdit.text.strip_edges()
		var pw := register_password_LineEdit.text
		var reg_result: Dictionary = Global.register_local_account(clean_email, pw)

		if not bool(reg_result.get("ok", false)):
			register_invalid_warning_label.text = str(reg_result.get("error", "failed to register"))
			register_invalid_warning_label.visible = true
			return

		get_tree().change_scene_to_file(NEXT_SCENE_PATH)

func _on_signup_with_google_pressed() -> void:
	pass # Replace with function body.

func _on_signup_pressed() -> void:
	procesed_signup()

func _on_switch_login_pressed() -> void:
	open_page_login()

# == LogIn == #
func validate_login() -> bool:
	var email := login_email_LineEdit.text.strip_edges()
	var pw := login_password_LineEdit.text
	var error_msg := ""

	if email.is_empty():
		error_msg = "email must be filled"
	elif email.length() <= 3 or not email.contains("@") or not email.contains("."):
		error_msg = "invalid email"
	elif pw.is_empty():
		error_msg = "password must be filled"

	if not error_msg.is_empty():
		login_invalid_warning_label.text = error_msg
		login_invalid_warning_label.visible = true
		return false

	login_invalid_warning_label.visible = false
	return true

func procesed_login() -> void:
	if validate_login():
		var clean_email := login_email_LineEdit.text.strip_edges()
		var pw := login_password_LineEdit.text
		var login_result: Dictionary = Global.login_local_account(clean_email, pw)

		if not bool(login_result.get("ok", false)):
			login_invalid_warning_label.text = str(login_result.get("error", "login failed"))
			login_invalid_warning_label.visible = true
			return

		login_invalid_warning_label.visible = false
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)

func _on_login_with_google_pressed() -> void:
	pass # Replace with function body.

func _on_login_button_pressed() -> void:
	procesed_login()

func _on_switch_register_pressed() -> void:
	open_page_register()
