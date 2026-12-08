extends RefCounted
## Shared CC BY game-icons loader for dataslate UI. Presentation only.

const ICON_DIR := "res://assets/ui/icons/dataslate/"

const FILES := {
	"armies": "armies.svg",
	"miniatures": "miniatures.svg",
	"training_tools": "training_tools.svg",
	"results": "results.svg",
	"guide": "guide.svg",
	"exit": "exit.svg",
	"saved_matches": "saved_matches.svg",
	"saved_matches_on_gold": "saved_matches_on_gold.svg",
	"new_match": "new_match.svg",
	"army_builder": "army_builder.svg",
	"settings": "settings.svg",
	"start_training": "start_training.svg",
	"start_training_on_gold": "start_training_on_gold.svg",
	"menu": "menu.svg",
	"actions": "actions.svg",
	"tools": "tools.svg",
	"history": "history.svg",
	"close": "close.svg",
	"save": "save.svg",
	"load": "load.svg",
	"reload": "reload.svg",
	"copy": "copy.svg",
	"rematch": "rematch.svg",
	"handoff": "handoff.svg",
	"mission": "mission.svg",
	"datasheet": "datasheet.svg",
	"focus": "focus.svg",
	"camera": "camera.svg",
	"confirm": "confirm.svg",
	"decline": "decline.svg",
	"folder": "folder.svg",
	"diagnostics": "diagnostics.svg",
	"connection": "connection.svg",
	"previous": "previous.svg",
	"next": "next.svg",
	"dice": "dice.svg",
	"host": "host.svg",
	"join": "join.svg",
	"play": "play.svg",
	"lab": "lab.svg",
}

static func texture(key: String) -> Texture2D:
	var file_name := str(FILES.get(key, ""))
	if file_name.is_empty():
		return null
	var path := ICON_DIR + file_name
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

static func apply(button: BaseButton, key: String) -> void:
	if button == null:
		return
	var icon := texture(key)
	if icon == null:
		return
	button.icon = icon
	if button is Button:
		var plain := button as Button
		plain.expand_icon = false
		plain.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	elif button is MenuButton:
		var menu := button as MenuButton
		menu.expand_icon = false
		menu.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT

static func checkbox_texture(checked: bool, disabled: bool = false) -> ImageTexture:
	var size := 18
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var border := Color("#273549") if disabled else (Color("#E8C547") if checked else Color("#6E7E96"))
	var fill := Color("#0A0F17")
	if checked:
		fill = Color("#574A22") if disabled else Color("#D4AF37")
	for y in range(size):
		for x in range(size):
			var on_border := x <= 1 or y <= 1 or x >= size - 2 or y >= size - 2
			if x == 0 and y == 0 or x == size - 1 and y == 0 or x == 0 and y == size - 1 or x == size - 1 and y == size - 1:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				img.set_pixel(x, y, border if on_border else fill)
	if checked:
		var tick := Color("#151E2C") if disabled else Color("#0A0E14")
		var pts := [
			Vector2i(4, 9), Vector2i(5, 10), Vector2i(6, 11), Vector2i(7, 12),
			Vector2i(8, 11), Vector2i(9, 10), Vector2i(10, 9), Vector2i(11, 8),
			Vector2i(12, 7), Vector2i(13, 6)
		]
		for p: Vector2i in pts:
			for dy: int in [-1, 0, 1]:
				var py: int = p.y + dy
				if py >= 2 and py < size - 2:
					img.set_pixel(p.x, py, tick)
	return ImageTexture.create_from_image(img)
