class_name Genetics
## Simplified coat inheritance (real loci, two alleles each) kept separate from the fictional performance model.
## See docs/research/genetics.md.
const LOCI := ["E", "A", "Cr", "D", "G", "TO", "LP"]

static func random_genes(breed: String, r: RandomNumberGenerator) -> Dictionary:
	var f: Dictionary = Db.breeds[breed].genes; var g := {}
	for l in LOCI: g[l] = [int(r.randf() < f[l]), int(r.randf() < f[l])]
	# white markings are polygenic: modelled as two additive scores
	g["face"] = [r.randf(), r.randf()]; g["legs"] = [r.randf(), r.randf(), r.randf(), r.randf()]; g["seed"] = r.randi() % 1000
	return g

static func cross(a: Dictionary, b: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var g := {}
	for l in LOCI: g[l] = [a[l][r.randi() % 2], b[l][r.randi() % 2]]
	g["face"] = [a.face[r.randi() % 2], b.face[r.randi() % 2]]
	var legs := []
	for i in 4: legs.append(clampf((a.legs[i] if r.randf() < .5 else b.legs[i]) + r.randfn(0, .12), 0, 1))
	g["legs"] = legs; g["seed"] = r.randi() % 1000
	return g

static func n(g: Dictionary, l: String) -> int: return int(g[l][0]) + int(g[l][1])

## Always returns a coat that exists in coats.json.
static func coat(g: Dictionary, age_days: float) -> String:
	var base := "chestnut" if n(g, "E") == 0 else ("bay" if n(g, "A") > 0 else "black")
	var c := base
	if base == "bay" and int(g.seed) % 3 == 0: c = "dark_bay"
	if base == "chestnut" and int(g.seed) % 5 == 0: c = "liver"
	if n(g, "D") > 0: c = {"chestnut": "red_dun", "bay": "dun", "black": "grullo"}[base]
	if n(g, "Cr") == 1: c = {"chestnut": "palomino", "bay": "buckskin", "black": c}[base]
	elif n(g, "Cr") == 2: c = "cremello"
	if n(g, "G") > 0:   # greys are born coloured and lighten with age
		if age_days > 8 * Db.econ.year_days: return "white_gray"
		if age_days > 2 * Db.econ.year_days: return "gray"
	return c

static func look(g: Dictionary, age_days: float) -> Dictionary:
	var f: float = (g.face[0] + g.face[1]) * .5; var to := n(g, "TO") > 0; var lp := n(g, "LP"); var socks := []
	for i in 4:
		var s: float = g.legs[i]; var h := 0.0
		if s > .55: h = .28 + (s - .55) * 1.5
		if to: h = maxf(h, .75)
		socks.append(minf(h, 1.05))
	var co := coat(g, age_days)
	return {"coat": co, "blaze": clampf((f - .42) * 1.9, 0, 1), "snip": f > .6, "socks": socks, "tobiano": .55 if to else 0.0, "spots": lp,
		"dapple": 1.0 if co == "gray" else 0.0, "stripe": Db.coats[co].has("stripe"), "seed": g.seed}

static func rarity(g: Dictionary) -> float:
	var l := look(g, 3 * Db.econ.year_days)
	return Db.coats[l.coat].rarity * (1.2 if l.tobiano > 0 else 1.0) * (1.25 if l.spots > 0 else 1.0)

static func describe(g: Dictionary, age: float) -> String:
	var l := look(g, age); var s: String = Db.coats[l.coat].name
	if l.tobiano > 0: s += " Tobiano"
	if l.spots == 2: s += " Few-spot"
	elif l.spots == 1: s += " Leopard"
	return s
