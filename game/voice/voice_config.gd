extends RefCounted
## Reads the [voice] and [audio] sections of npc_config.cfg, with the same lookup order as
## scripts/llm_client.gd: next to the exported executable, then user://, then res://.


static func load_cfg() -> ConfigFile:
	var candidates: Array[String] = []
	if not OS.has_feature("editor") and OS.get_name() != "Web":
		candidates.append(OS.get_executable_path().get_base_dir().path_join("npc_config.cfg"))
	candidates.append("user://npc_config.cfg")
	candidates.append("res://npc_config.cfg")
	for p in candidates:
		var cf := ConfigFile.new()
		if cf.load(p) == OK:
			cf.set_meta("path", p)
			return cf
	var empty := ConfigFile.new()
	empty.set_meta("path", "")
	return empty


## Command-line overrides for testing: `-- --voice_timeout=40 --voice_enabled=0 --music_enabled=0`
static func user_arg(key: String, fallback: Variant) -> Variant:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		if kv[0] == key:
			var v: String = kv[1] if kv.size() > 1 else "1"
			match typeof(fallback):
				TYPE_BOOL:
					return v in ["1", "true", "yes", "on"]
				TYPE_FLOAT:
					return float(v)
				TYPE_INT:
					return int(v)
				_:
					return v
	return fallback


## Find or create an audio bus that sends to Master.
static func ensure_bus(bus_name: String) -> int:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		return idx
	AudioServer.add_bus()
	idx = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")
	return idx
