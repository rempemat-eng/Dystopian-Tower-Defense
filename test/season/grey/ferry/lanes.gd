extends "res://src/rules/junction.gd"
## Both slips use a common distance to the hose. The powered landings
## are physically separate, including jam pressure and tow limits.
func compile_approaches(m,data:Dictionary)->void:
	m._compile(data.lower,m.lower,m.lower_distances)
	var shift:float=m.distances.back()-m.lower_distances.back()
	for i in m.lower_distances.size():m.lower_distances[i]+=shift
	m.lower_distances[-1]=m.distances.back()
	m.merge=m.distances.back()+20.
	for i in range(0,m.lower.size()-1,2):m.spans.append([m.lower[i],m.lower[i+2]])
