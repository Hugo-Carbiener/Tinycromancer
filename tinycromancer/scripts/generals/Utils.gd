extends Node

# altère l'impact de la différence 'y' sur la distance entre 2 points
func weighted_distance(a : Vector2, b : Vector2, k : float = 1.0) -> float:
	var dx := b.x - a.x
	var dy := (b.y - a.y) * k
	return sqrt(dx * dx + dy * dy)
