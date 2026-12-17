extends "res://src/rules/junction.gd"
## Both routes count metres to their own clinic door. No shared asphalt:
## a waiting van at the south door must never brake the market queue.
func compile_approaches(m,data:Dictionary)->void:
	m._compile(data.lower,m.lower,m.lower_distances)
	var shift:float=m.distances.back()-m.lower_distances.back()
	for i in m.lower_distances.size():m.lower_distances[i]+=shift
	m.lower_distances[-1]=m.distances.back()
	m.merge=m.distances.back()+20.
	for i in range(0,m.lower.size()-1,2):m.spans.append([m.lower[i],m.lower[i+2]])
