extends Node
class_name WyzenWeaponController

signal ammo_changed(index: int, ammo_name: String)
signal projectile_fired(projectile: Dictionary)

# Todas as munições estão disponíveis desde o nível 1.
const AMMO: Array[Dictionary] = [
 {"id":"normal","name":"Normal","damage":25,"speed":900.0,"radius":5.0,"pierce":0,"splash":0.0,"effect":"standard"},
 {"id":"fast","name":"Rápida","damage":17,"speed":1450.0,"radius":4.0,"pierce":0,"splash":0.0,"effect":"fast"},
 {"id":"heavy","name":"Pesada","damage":48,"speed":620.0,"radius":10.0,"pierce":0,"splash":0.0,"effect":"heavy"},
 {"id":"piercing","name":"Perfurante","damage":34,"speed":1050.0,"radius":5.0,"pierce":3,"splash":0.0,"effect":"pierce"},
 {"id":"explosive","name":"Explosiva","damage":42,"speed":760.0,"radius":9.0,"pierce":0,"splash":105.0,"effect":"explosion"},
 {"id":"incendiary","name":"Incendiária","damage":27,"speed":850.0,"radius":7.0,"pierce":0,"splash":0.0,"effect":"burn"},
 {"id":"ice","name":"Congelante","damage":20,"speed":850.0,"radius":8.0,"pierce":0,"splash":0.0,"effect":"slow"},
 {"id":"electric","name":"Elétrica","damage":29,"speed":980.0,"radius":7.0,"pierce":0,"splash":80.0,"effect":"chain"},
 {"id":"ricochet","name":"Ricochete","damage":24,"speed":920.0,"radius":6.0,"pierce":1,"splash":0.0,"effect":"bounce"},
 {"id":"triple","name":"Tripla","damage":16,"speed":900.0,"radius":5.0,"pierce":0,"splash":0.0,"effect":"spread"},
 {"id":"plasma","name":"Plasma","damage":44,"speed":790.0,"radius":10.0,"pierce":1,"splash":0.0,"effect":"plasma"},
 {"id":"toxic","name":"Tóxica","damage":23,"speed":800.0,"radius":8.0,"pierce":0,"splash":0.0,"effect":"poison"},
 {"id":"shrapnel","name":"Fragmentação","damage":31,"speed":820.0,"radius":8.0,"pierce":0,"splash":70.0,"effect":"fragment"},
 {"id":"laser","name":"Laser","damage":37,"speed":1900.0,"radius":4.0,"pierce":5,"splash":0.0,"effect":"beam"},
 {"id":"magnetic","name":"Magnética","damage":28,"speed":760.0,"radius":8.0,"pierce":0,"splash":0.0,"effect":"pull"},
 {"id":"homing","name":"Perseguidora","damage":32,"speed":700.0,"radius":7.0,"pierce":0,"splash":0.0,"effect":"homing"},
 {"id":"storm","name":"Tempestade","damage":35,"speed":900.0,"radius":8.0,"pierce":1,"splash":55.0,"effect":"storm"},
 {"id":"nuclear","name":"Nuclear fictícia","damage":58,"speed":570.0,"radius":13.0,"pierce":0,"splash":155.0,"effect":"large_blast"},
 {"id":"antimatter","name":"Antimatéria fictícia","damage":66,"speed":650.0,"radius":12.0,"pierce":4,"splash":95.0,"effect":"disrupt"},
 {"id":"supreme","name":"Suprema","damage":80,"speed":1150.0,"radius":14.0,"pierce":8,"splash":130.0,"effect":"ultimate"}
]

var selected_index := 0

func get_selected_ammo() -> Dictionary:
 return AMMO[selected_index].duplicate(true)

func select_ammo(index: int) -> void:
 selected_index = posmod(index, AMMO.size())
 ammo_changed.emit(selected_index, str(AMMO[selected_index].name))

func next_ammo() -> void:
 select_ammo(selected_index + 1)

func previous_ammo() -> void:
 select_ammo(selected_index - 1)

func fire(origin: Vector2, direction: Vector2) -> Array[Dictionary]:
 var profile: Dictionary = get_selected_ammo()
 var shots: Array[Dictionary] = []
 var offsets: Array[float] = [0.0]\n if selected_index == 9:\n  offsets = [-0.10, 0.0, 0.10]
 for angle_offset in offsets:
  var shot_direction := direction.normalized().rotated(angle_offset)
  var projectile := {
   "ammo_id": profile.id,
   "position": origin,
   "velocity": shot_direction * float(profile.speed),
   "damage": int(profile.damage),
   "radius": float(profile.radius),
   "pierce_left": int(profile.pierce),
   "splash_radius": float(profile.splash),
   "effect": str(profile.effect),
   "lifetime": 2.5
  }
  shots.append(projectile)
  projectile_fired.emit(projectile)
 return shots

func get_ammo_count() -> int:
 return AMMO.size()

func all_ammo_unlocked(_level: int = 1) -> Array[Dictionary]:
 return AMMO.duplicate(true)
