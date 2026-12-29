# Equine locomotion: research and timing sheet

Written for whoever animates or reviews horse movement here. RH is right hind, LF left fore, and so on. Phase runs 0 to 1 over one stride.

## Facts, with sources

- Walk is a four-beat gait with no airborne phase, about 1.4 to 1.8 m/s, stride 1.57 to 1.93 m, each foot down roughly 60% of the stride. ([PMC9197309](https://pmc.ncbi.nlm.nih.gov/articles/PMC9197309), [PMC6826507](https://pmc.ncbi.nlm.nih.gov/articles/PMC6826507))
- Stance share falls with speed: trot about 0.35 to 0.45, canter about 0.30, gallop about 0.20. ([J Exp Biol 209:4389](https://cob.silverchair.com/jeb/article-pdf/209/21/4389/1541743/4389.pdf), [IntechOpen 83285](https://intechopen.com/chapters/83285))
- Gallop footfall: trailing hind, leading hind, trailing fore, leading fore, then one suspension with the legs gathered. It is not the "flying" stretched pose. ([IntechOpen 83285](https://intechopen.com/chapters/83285))
- A crouched jockey moves with little vertical travel while the horse oscillates underneath. ([Physics Today on Pfau et al. 2009](https://physicstoday.aip.org/news/the-racehorses-debt-to-its-jockey), [EurekAlert](https://eurekalert.org/news-releases/586751))

## Timing sheet (generated from `tools/art/horse.py`)

| Gait | Frames | Stride | Stance share | Touchdown phase |
|---|---|---|---|---|
| walk | 16 | 1.75 m | 0.62 | LH 0.00, LF 0.25, RH 0.50, RF 0.75 |
| trot | 12 | 2.6 m | 0.41 | LH 0.00, RF 0.00, RH 0.50, LF 0.50 |
| canter_l | 12 | 3.4 m | 0.34 | RH 0.00, LH 0.23, RF 0.25, LF 0.47 |
| canter_r | 12 | 3.4 m | 0.34 | LH 0.00, RH 0.23, LF 0.25, RF 0.47 |
| gallop_l | 16 | 6.0 m | 0.215 | RH 0.00, LH 0.12, RF 0.36, LF 0.50 |
| gallop_r | 16 | 6.0 m | 0.215 | LH 0.00, RH 0.12, LF 0.36, RF 0.50 |

Contact sheets: [walk](../art/contact_walk.png), [trot](../art/contact_trot.png), [canter](../art/contact_canter_l.png), [gallop](../art/contact_gallop_l.png).

## Decisions and assumptions

- Frames advance with distance covered, not time, so hooves do not slide at any speed.
- Swing paths for the gallop were re-keyed after the first version was rejected. A 12-pose study supplied by the project owner guided the poses only.
- Leads: left on straights, right on bends. The game does not alternate leads by turn direction, because the camera only shows one side.
- Stride lengths are chosen inside or near published ranges and then tuned by eye.

## Unresolved

- A verified stride length and suspension time for a Thoroughbred at racing speed. The 6.0 m used here is an assumption.
- Review by an equine specialist. See [the checklist](../qa/animation-review.md).
