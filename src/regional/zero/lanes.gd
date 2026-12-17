extends "res://src/rules/junction.gd"
## Three gates reach one hose. Every approach measures distance to the same
## finish, so a tow and a stopped cab keep the same station through the fan.
func compile_approaches(m,d:Dictionary)->void:
	super.compile_approaches(m,d)
	m._compile(d.camp,m.third,m.third_distances)
	var offset:float=m.merge-m.third_distances.back()
	for i in m.third_distances.size():m.third_distances[i]+=offset
	m.third_distances[-1]=m.merge
	for i in range(0,m.third.size()-1,2):m.spans.append([m.third[i],m.third[i+2]])
	for i in range(m.distances.bsearch(m.merge)+1,m.road.size()):
		m.third.append(m.road[i])
		m.third_distances.append(m.distances[i])
