extends RefCounted
## A moving box. x is the center, y is the feet.

const Terrain := preload("res://sim/terrain.gd")
const GRAVITY := 820.0
const DEEP := 14.0  # water over this depth holds the legs
const FLOAT := 34.0 # and this carries the whole body
const WADE := 0.72
const TREAD := 9.0   # so high a step of a stair is no wall: he walks up and down

var x := 0.0
var y := 0.0
var vx := 0.0
var vy := 0.0
var w := 14.0
var h := 40.0
var grounded := false
var blocked := false
var drop := 0
var weight := 1.0
var wet := 0.0  # how deep the feet are in water
var swim := 0.0 # 1 when deep water does not hold this body
var wade := 1.0 # how much of its speed is left there. Only the way changes, never the timing
var sunk := false    # no ground needed: it swims
var sink := 26.0     # how fast it goes down there, or up
var ride = null      # the lift, slab or pane under its feet
var peak := INF      # the highest place since the feet left the ground
var tumble := 0.0      # how deep the fall was that ended now
var firm := Vector2.INF # where it stood last on stone
var gust := 0.0      # the wind
var stair := 0.0     # how far the picture is still behind the feet, on a stair
var careful := false # does not walk over an edge

func rect() -> Rect2:
	return Rect2(x - w * 0.5, y - h, w, h)

func soak(level: Dictionary) -> float:
	for b: Dictionary in level.get("basins", []):
		if x > b.x and x < b.x + b.w and y <= b.get("bottom", 99999.0) + 1.0 and y > b.get("roof", b.y) :
			return maxf(0.0, y - b.y)
	return 0.0

func move(level: Dictionary, dt: float) -> void:
	blocked = false
	wet = soak(level)
	sunk = wet > FLOAT and level.has("wings")
	wade = lerpf(WADE, 1.0, swim) if wet > DEEP and not sunk else 1.0
	var near: Dictionary = Terrain.near(level, x)
	if ride != null:
		if ride.solid:
			x += ride.dx
			y += ride.dy
		ride = null
	var go := vx * wade + gust
	if careful and grounded and absf(go) > 1.0 and not Terrain.floor_below(level, x + signf(go) * (w * 0.5 + 6.0), y):
		vx = 0.0
		go = 0.0
	x += go * dt
	var walks: bool = grounded and vy >= 0.0 and level.get("stairs", false)
	stair = move_toward(stair * 0.8, 0.0, 0.2)
	for s: Rect2 in near.solids:
		if _hits(s):
			if y - s.position.y < 1.0: # a lift has let him down a hair too deep: that is a floor, no wall
				y = s.position.y
				continue
			if walks and y - s.position.y <= TREAD:
				stair += y - s.position.y
				y = s.position.y
				continue
			x = s.position.x - w * 0.5 if go > 0.0 else s.end.x + w * 0.5
			vx = 0.0
			blocked = true
	var before := y
	if sunk:
		vy = move_toward(vy, sink, 15.0)
	else:
		vy = minf(vy + GRAVITY * weight * dt, 480.0)
	y += vy * dt
	var stood := grounded
	grounded = false
	if walks and vy >= 0.0: # and down again, without a hop
		for s: Rect2 in near.solids:
			if x + w * 0.5 > s.position.x and x - w * 0.5 < s.end.x and s.position.y > before + 0.5 and s.position.y <= before + TREAD:
				var top := s.position.y
				if not near.solids.any(func(q): return q.position.y < top and q.end.y > top - 4.0 and x + w * 0.5 > q.position.x and x - w * 0.5 < q.end.x):
					stair += before - top
					y = top + 0.1
					break
	for s: Rect2 in near.solids:
		if _hits(s):
			if vy >= 0.0:
				y = s.position.y
				grounded = true
			else:
				y = s.end.y + h
			vy = 0.0
	if drop > 0:
		drop -= 1
	elif vy >= 0.0:
		for s: Rect2 in near.planks:
			if x + w * 0.5 > s.position.x and x - w * 0.5 < s.end.x and before <= s.position.y + (2.5 if stood else 0.01) and y >= s.position.y: # the next board of a rope bridge may be a little higher
				y = s.position.y
				vy = 0.0
				grounded = true
		for m: Dictionary in level.get("movers", []):
			if m.solid and x + w * 0.5 > m.x and x - w * 0.5 < m.x + m.w and before <= maxf(m.y, m.y - m.dy) + 0.6 and y >= m.y - 0.6:
				y = m.y
				vy = 0.0
				grounded = true
				ride = m
	tumble = 0.0
	if grounded:
		tumble = y - peak if not stood else 0.0
		peak = y
		if ride == null:
			firm = Vector2(x, y)
	elif sunk or weight == 0.0:
		peak = y
	else:
		peak = minf(peak, y)

## Is there something to stand on at this x, at the height of the feet?
func ground_at(level: Dictionary, at: float) -> bool:
	for s: Rect2 in level.solids + level.planks:
		if at > s.position.x and at < s.end.x and absf(s.position.y - y) < 3.0:
			return true
	return false

func _hits(s: Rect2) -> bool:
	return x + w * 0.5 > s.position.x and x - w * 0.5 < s.end.x and y > s.position.y and y - h < s.end.y
