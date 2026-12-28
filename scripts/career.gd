extends Node

var player_name := ""
var nationality := "Egypt"
var position := "ST"
var age := 16
var rating := 58
var club := "Al Ahly"
var league := "Egyptian Premier League"
var goals := 0
var assists := 0
var matches := 0
var money := 0
var fame := 0
var camera_mode := "wide"
var graphics := "high"
var season := 1

var pace := 65
var shooting := 60
var passing := 58
var dribbling := 64
var balance := 62
var strength := 58
var tackling := 55
var stamina_stat := 60

func add_match_result(g: int, a: int) -> void:
	matches += 1
	goals += g
	assists += a
	rating = clamp(rating + g + a, 40, 99)
	fame += g * 10 + a * 6
	money += 500 + g * 1000 + a * 600

func train(stat: String) -> void:
	match stat:
		"pace": pace = min(pace + 1, 99)
		"shooting": shooting = min(shooting + 1, 99)
		"passing": passing = min(passing + 1, 99)
		"balance": balance = min(balance + 1, 99)
		"strength": strength = min(strength + 1, 99)
		"tackling": tackling = min(tackling + 1, 99)
	rating = int((pace + shooting + passing + dribbling + balance + strength) / 6)

func get_offers() -> Array:
	var offers := []
	for league_name in Clubs.LEAGUES:
		for c in Clubs.LEAGUES[league_name]:
			var r = Clubs.rating_of(c)
			if rating >= r - 12 and c != club:
				offers.append({"club": c, "league": league_name, "salary": r * 1000})
	offers.shuffle()
	return offers.slice(0, 3)

func accept_offer(offer: Dictionary) -> void:
	club = offer["club"]
	league = offer["league"]
	money += offer["salary"]

func national_team_callup() -> String:
	if rating < 75:
		return ""
	match nationality:
		"Egypt", "Morocco", "Algeria", "Tunisia", "Nigeria", "Senegal":
			return "AFCON"
		"France", "Spain", "England", "Italy", "Germany", "Portugal":
			return "EURO"
		"Brazil", "Argentina", "Uruguay":
			return "Copa America"
		_:
			return "World Cup Qualifiers"
