class_name UIRouter
extends RefCounted
## Lightweight UI navigation stack and overlay/safe-area coordinator.
## Presentation only; stores screen route history and deterministic focus return targets.

signal route_changed(route_id: String, previous_id: String)

const ROUTE_HOME := "home"
const ROUTE_PLAY := "play"
const ROUTE_LOBBY := "lobby"
const ROUTE_MATCH := "match"
const ROUTE_ARMIES := "armies"
const ROUTE_EDITOR := "editor"
const ROUTE_LIBRARY := "library"
const ROUTE_SETTINGS := "settings"

var history: Array[String] = [ROUTE_HOME]
var active_drawer: String = ""
var drawer_focus_return: Control = null
var active_modal: String = ""
var modal_focus_return: Control = null


func current_route() -> String:
	return history[-1] if not history.is_empty() else ROUTE_HOME


func push_route(route_id: String) -> void:
	var prev := current_route()
	if prev == route_id:
		return
	history.append(route_id)
	route_changed.emit(route_id, prev)


func replace_route(route_id: String) -> void:
	var prev := current_route()
	if history.is_empty():
		history.append(route_id)
	else:
		history[-1] = route_id
	if prev != route_id:
		route_changed.emit(route_id, prev)


func pop_route(fallback: String = ROUTE_HOME) -> String:
	var prev := current_route()
	if history.size() > 1:
		history.pop_back()
	else:
		history = [fallback]
	var next := current_route()
	if prev != next:
		route_changed.emit(next, prev)
	return next


func set_drawer(drawer_id: String, opener: Control = null) -> void:
	if active_drawer.is_empty() and opener != null:
		drawer_focus_return = opener
	active_drawer = drawer_id


func clear_drawer(restore_focus: bool = true) -> void:
	active_drawer = ""
	if restore_focus and drawer_focus_return != null and is_instance_valid(drawer_focus_return) and drawer_focus_return.is_visible_in_tree():
		drawer_focus_return.grab_focus()
	drawer_focus_return = null


func set_modal(modal_id: String, opener: Control = null) -> void:
	if active_modal.is_empty() and opener != null:
		modal_focus_return = opener
	active_modal = modal_id


func clear_modal(restore_focus: bool = true) -> void:
	active_modal = ""
	if restore_focus and modal_focus_return != null and is_instance_valid(modal_focus_return) and modal_focus_return.is_visible_in_tree():
		modal_focus_return.grab_focus()
	modal_focus_return = null


static func safe_viewport_rect(viewport: Viewport, margin: float = 12.0) -> Rect2:
	if viewport == null:
		return Rect2(margin, margin, 1280.0 - margin * 2.0, 800.0 - margin * 2.0)
	var vp_size := viewport.get_visible_rect().size
	var left := margin
	var top := margin
	var right := margin
	var bottom := margin
	var safe := DisplayServer.get_display_safe_area()
	var win_size := DisplayServer.window_get_size()
	if safe.size.x > 0 and safe.size.y > 0 and win_size.x > 0 and win_size.y > 0:
		var sx := vp_size.x / float(win_size.x)
		var sy := vp_size.y / float(win_size.y)
		left = maxf(left, float(safe.position.x) * sx + margin * 0.5)
		top = maxf(top, float(safe.position.y) * sy + margin * 0.5)
		right = maxf(right, float(win_size.x - safe.end.x) * sx + margin * 0.5)
		bottom = maxf(bottom, float(win_size.y - safe.end.y) * sy + margin * 0.5)
	return Rect2(Vector2(left, top), Vector2(maxf(320.0, vp_size.x - left - right), maxf(240.0, vp_size.y - top - bottom)))
