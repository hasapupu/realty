class_name TutorialEnemy extends Echidna

func _ready() -> void:
	p_act_dict["check"] = check

func check():
	bs.write("It has awakened. The eternal struggle continues.")
	bs.reset_panel()
