class_name DetachmentState
extends RefCounted
## Pure zero-dependency helper for per-player multi-detachment membership.
## Preserves single-detachment backward compatibility across state.detachments,
## state.combat_doctrines.detachments, faction containers, and state.detachments_all.


static func normalize_ids(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		var raw_list: Array = raw
		for item: Variant in raw_list:
			var det_id: String = str(item).strip_edges()
			if not det_id.is_empty() and det_id != "none" and det_id not in out:
				out.append(det_id)
	elif raw is String:
		var single: String = str(raw).strip_edges()
		if not single.is_empty() and single != "none":
			out.append(single)
	return out


static func _append_unique_ids(target: Array[String], raw: Variant) -> void:
	for det_id: String in normalize_ids(raw):
		if det_id not in target:
			target.append(det_id)


static func register_owner_detachments(state: Dictionary, owner: int, detachment_ids: Array[String]) -> void:
	if owner not in [1, 2]:
		return
	var cleaned: Array[String] = normalize_ids(detachment_ids)
	if cleaned.is_empty():
		return
	var all_value: Variant = state.get("detachments_all", null)
	if not all_value is Dictionary:
		all_value = {}
		state["detachments_all"] = all_value
	var all_by_owner: Dictionary = all_value
	var merged: Array[String] = []
	_append_unique_ids(merged, all_by_owner.get(owner, all_by_owner.get(str(owner), null)))
	_append_unique_ids(merged, cleaned)
	all_by_owner[owner] = merged


static func owner_detachments(state: Dictionary, owner: int, primary_fallback: Variant = null) -> Array[String]:
	if owner not in [1, 2]:
		return []
	var result: Array[String] = []
	_append_unique_ids(result, primary_fallback)
	var all_value: Variant = state.get("detachments_all", null)
	if all_value is Dictionary:
		var all_dict: Dictionary = all_value
		_append_unique_ids(result, all_dict.get(owner, all_dict.get(str(owner), null)))
	var top_value: Variant = state.get("detachments", null)
	if top_value is Dictionary:
		var top_dict: Dictionary = top_value
		_append_unique_ids(result, top_dict.get(owner, top_dict.get(str(owner), null)))
	return result


static func has_detachment(state: Dictionary, owner: int, detachment_id: String, primary_fallback: Variant = null) -> bool:
	var wanted: String = detachment_id.strip_edges()
	if wanted.is_empty() or owner not in [1, 2]:
		return false
	return wanted in owner_detachments(state, owner, primary_fallback)
