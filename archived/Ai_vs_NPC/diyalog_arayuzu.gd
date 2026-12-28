extends CanvasLayer

@onready var yazi = $DiyalogPaneli / DiyalogYazisi

func mesaj_goster(metin: String):
	if metin.begins_with("MBOSS"):
		yazi.add_theme_color_override("font_color", Color.RED)
	else:
		yazi.add_theme_color_override("font_color", Color.WHITE)

	yazi.text = metin
	show()

func gizle():
	hide()
