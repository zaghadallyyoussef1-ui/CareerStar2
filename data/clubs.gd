class_name Clubs

const LEAGUES = {
	"Premier League": ["Arsenal","Manchester City","Liverpool","Chelsea","Manchester United","Tottenham","Newcastle","Aston Villa","Brighton","West Ham","Brentford","Fulham","Crystal Palace","Everton","Wolves","Nottingham Forest","Bournemouth","Leicester City","Ipswich Town","Southampton"],
	"La Liga": ["Real Madrid","Barcelona","Atletico Madrid","Athletic Bilbao","Real Sociedad","Real Betis","Villarreal","Valencia","Sevilla","Girona","Osasuna","Celta Vigo","Mallorca","Getafe","Rayo Vallecano","Alaves","Espanyol","Leganes","Valladolid","Las Palmas"],
	"Ligue 1": ["PSG","Marseille","Monaco","Lille","Lyon","Nice","Lens","Rennes","Toulouse","Brest","Reims","Nantes","Auxerre","Angers","Le Havre","Saint-Etienne","Montpellier","Strasbourg"],
	"Serie A": ["Inter","AC Milan","Juventus","Napoli","Roma","Lazio","Atalanta","Fiorentina","Bologna","Torino","Udinese","Genoa","Como","Cagliari","Parma","Empoli","Lecce","Verona","Monza","Venezia"],
	"Egyptian Premier League": ["Al Ahly","Zamalek","Pyramids","Al Masry","Ceramica Cleopatra","ZED","ENPPI","Ismaily","Al Ittihad","Smouha","National Bank","Pharco","El Gouna","Talaea El Gaish","Haras El Hodoud","Petrojet","Ghazl El Mahalla","Modern Sport"]
}

const NATIONALITIES = ["Egypt","Morocco","Algeria","Tunisia","Saudi Arabia","France","Spain","England","Italy","Germany","Portugal","Brazil","Argentina","Nigeria","Senegal"]

static func rating_of(club: String) -> int:
	if club in ["Manchester City","Real Madrid","Barcelona","PSG","Inter","Liverpool","Arsenal"]:
		return 88
	if club in ["Al Ahly","Zamalek","Pyramids"]:
		return 72
	return 76
