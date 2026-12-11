extends Node

signal file_progress(progress: float)
#signal file_target(target: float)
signal file_count_changed
signal currency_changed
signal boost_changed
signal level_changed

var speed: float = 1.0

enum BoostType { CURRENCY, GUESSES }
var boosts := {
	BoostType.CURRENCY: {"count": 0, "base_cost": 4.0, "growth": 1.13},
	BoostType.GUESSES: {"count": 0, "base_cost": 10.0, "growth": 1.23},
}

const BASE_GUESSES: float = 1.0
var key_bits: int = 4
var progress: float = 0.0
var currency: float = 0.0
var files: int = 0
var files_per_level: int = 5
var level: int = 1
var chunk_bits: float = 2.0 ** (key_bits - 1)
const BASE_CHUNKS: float = 6.0
const CHUNK_GROWTH: float = 1.13
var target: float = calculate_file_chunks()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	progress += delta * calculate_guesses_per_sec() * speed
	if progress >= target:
		end_file()
	file_progress.emit(progress)

func buy_boost(type: BoostType) -> void:
	var boost_cost := calculate_boost_cost(type)
	if currency <= boost_cost:
		return
	currency = currency - boost_cost
	boosts[type].count += 1
	currency_changed.emit()
	boost_changed.emit()

func end_file() -> void:
	currency += calculate_reward()
	progress = 0.0
	files += 1
	
	if files >= (level * files_per_level):
		level += 1
		target = calculate_file_chunks()
		level_changed.emit()
	
	file_count_changed.emit()
	file_progress.emit(progress)
	currency_changed.emit()
	
func calculate_boost_cost(type: BoostType) -> float:
	var boost: Dictionary = boosts[type]
	return boost.base_cost * (boost.growth ** boost.count)

func calculate_file_chunks() -> float:
	return ceil(BASE_CHUNKS * CHUNK_GROWTH ** level) * chunk_bits

func calculate_guesses_per_sec() -> float:
	var boost: Dictionary = boosts[BoostType.GUESSES]
	return BASE_GUESSES * (boost.growth ** boost.count)

func calculate_reward() -> float:
	var boost: Dictionary = boosts[BoostType.CURRENCY]
	return key_bits * (boost.growth ** boost.count)
