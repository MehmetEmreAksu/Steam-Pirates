extends "res://scripts/ortho/geometry.gd"

const STONE := "514053"
const COPPER := "b66339"
const PINE := "145759"

func build(index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 916 + index
	var radius := 3.25 if index != 1 else 2.6
	drum(Vector3(0,-1.8,0),.62,radius,3.3,STONE,11)
	drum(Vector3(0,-.32,0),radius*.95,radius,.56,"976344",11)
	drum(Vector3.ZERO,radius,radius,.17,["679455","b69356","545264"][index],11)
	for i in 13:
		var angle := TAU*i/13
		var edge := Vector3(cos(angle),0,sin(angle)) * (radius-.48)
		var depth := rng.randf_range(1.2,3.6)
		drum(edge-Vector3.UP*depth*.52,.12,.62,depth,["664858","73564f","394355"][i%3],5)
		if i%3 != 0 and index != 2:
			drum(edge+Vector3.UP*.55,.35,.0,rng.randf_range(.8,1.65),PINE,6)
	for i in 6:
		var a := TAU*i/6
		var center := Vector3(cos(a)*1.56,.45,sin(a)*1.4)
		box(center,Vector3(.95,.8,.86), "eac687" if index!=2 else "804536")
		drum(center+Vector3.UP*.69,.81,.24,.65, COPPER if index!=2 else STONE,4).rotation.y = PI/4
		for dx in [-.23,.23]:
			box(center+Vector3(dx,.05,.44),Vector3(.17,.3,.04),"ffb83e" if index==2 else PINE)
	for side in [-1, 1]:
		for i in 8:
			var x: float = (radius - .45 + .17 * i) * side
			box(Vector3(x,.16,0),Vector3(.155,.12,.9),"b37748" if i%2 else "975539")
			if i in [3, 7]:
				for edge in [-.45, .45]:
					drum(Vector3(x,.15,edge),.055,.055,.56,STONE,6)
					drum(Vector3(x,.44,edge),.075,.075,.075,"dda348",6)
	if index == 2:
		for i in 3:
			var base := Vector3(i*.72-.72,0,-.3)
			var h := 3.0+i*.5
			drum(base+Vector3.UP*h/2,.4,.21,h,"3e394a")
			drum(base+Vector3.UP*h,.3,.3,.2,COPPER)
			for level in [.52,.76,.92]:
				drum(base+Vector3.UP*h*level,.34,.34,.14,COPPER)
	else:
		drum(Vector3(0,1.4,0),.74,.59,2.8,"fbe1a5",8)
		drum(Vector3(0,2.65,0),.81,.81,.18,COPPER)
		drum(Vector3(0,3.02,0),.55,.55,.6,"ffba44")
		drum(Vector3(0,3.78,0),.89,0,1.04,PINE)
		box(Vector3(0,4.32,0),Vector3(.06,.88,.06),STONE)
		box(Vector3(.35,4.61,0),Vector3(.7,.33,.08),"c64625")
