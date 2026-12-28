extends Node

var current_language := "ar"

const TEXTS = {
	"start_game": {"ar": "ابدأ اللعبة", "en": "Start Game"},
	"settings": {"ar": "الإعدادات", "en": "Settings"},
	"exit": {"ar": "المغادرة", "en": "Exit"},
	"language": {"ar": "اللغة", "en": "Language"},
	"camera": {"ar": "الكاميرا", "en": "Camera"},
	"wide_camera": {"ar": "كاميرا واسعة", "en": "Wide Camera"},
	"pro_camera": {"ar": "كاميرا برو", "en": "Pro Camera"},
	"graphics": {"ar": "الجرافيك", "en": "Graphics"},
	"back": {"ar": "رجوع", "en": "Back"},
	"player_name": {"ar": "اسم اللاعب", "en": "Player Name"},
	"nationality": {"ar": "الجنسية", "en": "Nationality"},
	"position": {"ar": "المركز", "en": "Position"},
	"continue": {"ar": "متابعة", "en": "Continue"},
	"offers": {"ar": "العروض", "en": "Offers"},
	"train": {"ar": "تمرين", "en": "Train"},
	"rest": {"ar": "راحة", "en": "Rest"},
	"play_match": {"ar": "العب الماتش", "en": "Play Match"}
}

func set_language(lang: String) -> void:
	current_language = lang
	get_tree().root.layout_direction = Control.LAYOUT_DIRECTION_RTL if lang == "ar" else Control.LAYOUT_DIRECTION_LTR

func t(key: String) -> String:
	if TEXTS.has(key):
		return TEXTS[key][current_language]
	return key
