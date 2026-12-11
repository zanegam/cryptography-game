extends Control

#labels
@onready var progress_label: Label = %ProgressLabel
@onready var currency_label: Label = %CurrencyLabel
@onready var files_label: Label = %FilesLabel
@onready var time_label: Label = %TimeLabel
@onready var level_label: Label = %LevelLabel

var time: float = 0.0

#buttons
@onready var boost_buttons := {
	GameState.BoostType.CURRENCY: %CurrencyBoostButton,
	GameState.BoostType.GUESSES: %GuessesBoostButton,
}


enum ButtonSelected{ CURRENCY, GUESSES }
var buttons

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Set signal function connections
	GameState.currency_changed.connect(_refresh_currency)
	GameState.boost_changed.connect(_refresh_all_boosts)
	GameState.file_count_changed.connect(_refresh_file_count)
	GameState.level_changed.connect(_refresh_level)
	# Set button connection
	for type in boost_buttons:
		var button: Button = boost_buttons[type]
		button.pressed.connect((GameState.buy_boost.bind(type)))
		_refresh_boost(type, button)

	# Run signal functions
	_refresh_currency()
	_refresh_all_boosts()
	_refresh_file_count()
	_refresh_level()
	
# Called every delta
func _process(delta: float) -> void:
	progress_label.text = "Progress\n%.1f%%" % (GameState.progress / GameState.target * 100)
	time += delta
	time_label.text = "Time: %d" % time

func _refresh_currency() -> void:
	currency_label.text = format_money(GameState.currency)

func _refresh_boost(type: GameState.BoostType, button: Button) -> void:
	match type:
		GameState.BoostType.CURRENCY:
			button.text = "Currency Boosts: {boost}\nCost: {cost}".format({
				"boost": GameState.boosts[type].count, 
				"cost": format_money(GameState.calculate_boost_cost(type)),
			})
			return
		GameState.BoostType.GUESSES:
			button.text = "Guess Boosts: {boost}\nGPS: {guesses}\nCost: {cost}".format({
				"boost": GameState.boosts[type].count, 
				"guesses": GameState.calculate_guesses_per_sec(),
				"cost": format_money(GameState.calculate_boost_cost(type)),
			})
			return
	

func _refresh_all_boosts() -> void:
	for type in boost_buttons:
		var button: Button = boost_buttons[type]
		_refresh_boost(type, button)

	
func _refresh_file_count() -> void:
	files_label.text = "File Count: %d" % GameState.files

func format_money(money: float) -> String:
	return "$%.2f" % money
	
func _refresh_level() -> void:
	level_label.text = "Level: {level}\nTarget: {target}".format({
		"level" = GameState.level,
		"target" = GameState.target,
	})
