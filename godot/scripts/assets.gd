class_name Assets
extends RefCounted

# Reads assets/manifest.json so every game role maps to one planned asset folder.
const MANIFEST := "res://assets/manifest.json"

static func entries() -> Array:
	var f := FileAccess.open(MANIFEST, FileAccess.READ)
	if f == null:
		return []
	var data = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		return data.get("assets", [])
	return []

static func dir_for_role(role: String) -> String:
	for e in entries():
		if String(e.get("role", "")).contains(role):
			return "res://" + String(e.get("target_dir", ""))
	return ""
