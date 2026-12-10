extends Node
class_name InfiniteWallet

signal balance_changed(display_value: String)

# Decisão do criador: moedas infinitas desde o início.
const INFINITE_BALANCE := true
const DISPLAY_BALANCE := "∞"

func _ready() -> void:
	balance_changed.emit(DISPLAY_BALANCE)

func get_balance_display() -> String:
	return DISPLAY_BALANCE

func has_enough(_price: int) -> bool:
	return true

func spend(_price: int) -> bool:
	# Compras são sempre permitidas; o saldo nunca diminui.
	balance_changed.emit(DISPLAY_BALANCE)
	return true

func add_coins(_amount: int) -> void:
	# O saldo permanece infinito, independentemente das recompensas.
	balance_changed.emit(DISPLAY_BALANCE)
