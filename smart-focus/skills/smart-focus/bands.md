# Threshold bands

Bands are in Copilot's token terms, the same numbers the context indicator shows. The band depends on the model's **context size** in Copilot. The mode never changes the band, only how you act on it.

| Context size | Band (lower–upper) | Exception |
|---|---|---|
| 100K | 40,000–60,000 | |
| 200K | 80,000–120,000 | |
| 272K | 80,000–150,000 | GPT models: 100,000–150,000 |
| ~1M | 100,000–150,000 | Haiku 5.5, GPT‑6 Luna, MAI Code 2 Flash: 64,000–120,000 |

- **~1M** means any size of about 1M, such as 922K, 983K or 1.05M. Treat 900K and above as ~1M.
- **Unlisted size:** use the nearest listed size **below** it. For example, 128K uses the 100K band and 400K uses the 272K band. A size below 100K has no listed size below it: use the 100K band and say so.
- **Overrides:** if the config's `bands` sets a band for a context size, it replaces the row above.

Derived values, used in [running.md](running.md):

- **W** (band width) = upper − lower.
- **M** (midpoint) = lower + W/2.
- **Small sub-task:** one whose expected report adds at most **W/3** tokens. For example, about 13,300 on 200K and about 6,700 on 100K.
- **T** (very-strict trigger) = config `very-strict-trigger` (default 90%) × lower.
