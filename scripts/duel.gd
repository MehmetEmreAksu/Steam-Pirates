extends RefCounted

var hull := 60
var enemy := 100
var turn := 1

func incoming() -> int:
	return 35 if turn % 2 == 0 else 10

func finished() -> bool:
	return hull == 0 or enemy == 0

func play(guard: bool) -> String:
	if finished():
		return ""
	var damage := 20
	if guard:
		damage = 10 if incoming() == 35 else 0
		if damage == 0:
			hull = maxi(0, hull - 7)
			turn += 1
			return "Hafif atışı kısmen engelledin. 7 hasar aldın."
	enemy = maxi(0, enemy - damage)
	var taken := 0 if guard or enemy == 0 else incoming()
	hull = maxi(0, hull - taken)
	turn += 1
	if guard:
		return "Atışı engelledin. Karşı ateşle 10 hasar verdin."
	return "20 hasar verdin. Gemin %d hasar aldı." % taken
