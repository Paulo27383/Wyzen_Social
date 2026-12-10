extends Node
class_name AmmoCatalog

# Todas as 20 munições ficam disponíveis desde o nível 1.
const AMMO: Array[Dictionary] = [
	{"id":"normal","name":"Normal","damage":20},
	{"id":"fast","name":"Rápida","damage":16},
	{"id":"heavy","name":"Pesada","damage":35},
	{"id":"piercing","name":"Perfurante","damage":28},
	{"id":"explosive","name":"Explosiva","damage":42},
	{"id":"incendiary","name":"Incendiária","damage":24},
	{"id":"ice","name":"Congelante","damage":18},
	{"id":"electric","name":"Elétrica","damage":26},
	{"id":"ricochet","name":"Ricochete","damage":22},
	{"id":"triple","name":"Tripla","damage":15},
	{"id":"plasma","name":"Plasma","damage":38},
	{"id":"toxic","name":"Tóxica","damage":20},
	{"id":"shrapnel","name":"Fragmentação","damage":32},
	{"id":"laser","name":"Laser","damage":30},
	{"id":"magnetic","name":"Magnética","damage":25},
	{"id":"homing","name":"Perseguidora","damage":27},
	{"id":"storm","name":"Tempestade","damage":34},
	{"id":"nuclear","name":"Nuclear fictícia","damage":50},
	{"id":"antimatter","name":"Antimatéria fictícia","damage":55},
	{"id":"supreme","name":"Suprema","damage":60}
]

func unlocked_for_level(current_level: int = 1) -> Array[Dictionary]:
	return AMMO.duplicate(true)

func ammo_for_level(current_level: int = 1) -> Dictionary:
	return AMMO[0].duplicate(true)

func get_ammo_by_id(ammo_id: String) -> Dictionary:
	for ammo in AMMO:
		if str(ammo.id) == ammo_id:
			return ammo.duplicate(true)
	return AMMO[0].duplicate(true)
