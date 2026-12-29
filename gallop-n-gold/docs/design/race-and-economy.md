# Race flow and economy

## Race day

1. Enter in the Racing office. The fee is paid at once; half returns if you withdraw before race day.
2. At 14:00 the clock stops. Ride, let the jockey ride, or take the instant result. All three use the same simulation.
3. Stalls, break, race, finish, result card with reasons.

`RaceSim` has no nodes and a fixed 60 Hz step. The same entries, seed and inputs give the same result. The view only draws it.

- Pushing drains stamina much faster than steady running. An empty tank cuts top speed.
- Running close behind another horse saves stamina. Outside lanes run further on bends.
- Burst power depends on the timing gauge. Cooldown depends on recovery.

## Tiers

| Race | Reputation | Fee | Purse | Rival rating |
|---|---|---|---|---|
| Village Dash | 0 | $0 | $320 | 20 to 31 |
| Local Stakes | 0 | $80 | $900 | 29 to 42 |
| Regional Cup | 60 | $250 | $2,600 | 42 to 55 |
| National Classic | 220 | $700 | $7,500 | 56 to 69 |
| Elite Invitational | 560 | $1,800 | $20,000 | 70 to 82 |
| The Gold Cup | 900 | $4,000 | $60,000 | 80 to 90 |

Courses: Willow Creek (turf, day), Red Mesa Downs (dirt, dusk), Highland Park (turf, day), Harbor Lights (dirt, night), Golden Meadow (turf, sunset).

## Economy

Start $5,000. Bills every 7 days: wages, $14 a day per two horses, $20 per stable, 5% loan interest. Every change goes through `Game.pay`, so the ledger always adds up; a test checks this.

Recovery path: the Village Dash is free, a loan covers up to $4,000, and the last working horse cannot be sold. Five simulated careful careers end year one with $7,300 to $7,700. Real players have not tested the pacing yet.
