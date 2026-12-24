class_name Surum
extends RefCounted
## Mahalle, kale ve NPC zekâsı yalnızca bilgisayar sürümünde var. Telefon sürümü bunları hiç kurmaz.


static func pc() -> bool:
	return not (OS.has_feature("mobile") or OS.has_feature("web") or OS.get_cmdline_user_args().has("--dokunmatik"))
