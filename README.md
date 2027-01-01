# Blue Blood

**Four weeks on a freight ring. Five doors. One case of remedies.**

![Mara Venn at berth 12, under the yellow light of the corridor](docs/gallery/door.webp)

Mara has money for rent. Her child has a cough. You have six bottles of balm and four hours before the end of your shift. What do you write in the book?

*Blue Blood* is a playable narrative trading game in development for Godot 4.7. It takes the travelling salesman, the credit and the small dignities of Alice Munro’s *Walker Brothers Cowboy* into orbit.

## Morning rounds

![The painted desk with a route chart, sample case, radio, coins, ledger and coffee](docs/gallery/desk.webp)

Start with the **radio** to knock on a particular door, or unfold the **map** to explore the ring. The four brass marks count down your working hours. The green line tracks the money collected against this week’s quota. Your pocket starts with six credits. None of that counts toward the quota.

| The route | Voices on the radio |
| --- | --- |
| ![Five destinations on the freight ring](docs/gallery/map.webp) | ![Resident portraits, berths and outstanding balances](docs/gallery/radio.webp) |

## What’s in the case?

![Eight illustrated goods with their uses, prices and remaining stock](docs/gallery/samples.webp)

Listen before you offer anything. A sale that answers a need builds trust when the household can pay. If they cannot, the full price goes on their slate. You can ask for the balance on a later call. A bad guess costs trust and an hour.

| At the door | At the trade bay |
| --- | --- |
| ![Choosing between a sale and a gift](docs/gallery/pitch.webp) | ![The depot clerk offers two units at a time against the company account](docs/gallery/bay.webp) |

Choose a gift to leave a particular item without charging. The depot supplies pairs on credit, up to one and a half times the weekly quota. Sales attempts, gifts, collection attempts, deliveries and successful restocks each take one hour. Walking and listening are free.

## The second cup

![Rok stands in a blanket beside a candlelit room and an upturned cup](docs/gallery/beat.webp)

Each household has a scene on a return visit. Ask Rok about the cup and he may tell you about his brother on a later round. Promise the Pratts a discount and their prices drop by five cents apiece.

Every week there is a new note at **the Junction**. The porter wants tea for two. Later, someone needs help with laundry, a fitter’s swollen hand and a quiet delivery to a sickroom. Each note can be filled once that week. Come back to see what changed.

| A warmer Junction | What the company sees |
| --- | --- |
| ![The night porter’s request beside a replanted bench, shown with the care preview](docs/gallery/hub.webp) | ![The handwritten ledger with weekly request, balances and calls](docs/gallery/ledger.webp) |

A household remembers distinct needs met, a gift and a notice filled. Better care improves nightly earnings. At an average of 1.5, plants and a blanket appear at the Junction. The radio reports how each household is doing. At the end of week four you see how you left the ring.

## Play

1. Open `project.godot` in Godot 4.7, let the artwork import and press **F5**.
2. Click the desk objects or the marked destinations. **Esc** returns to the desk. The mug ends the day early.
3. Collect 6, 8, 10 and 12 credits across successive seven-day weeks. Unpaid promises count only when collected.

The route autosaves to `user://blueblood_save.json`. The ledger asks for confirmation before starting over. Older saves load with defaults for any household history they did not record.

## Art and interface

The desk, map and book remain painted objects. Separate portraits stand over empty corridor paintings. The sample atlas in [art/ui/goods.png](art/ui/goods.png) supplies the same eight illustrations to the case, door and depot. [Print Shop](scripts/print_shop.gd) shares the ink, brass and paper treatments. The gallery uses 1920 × 1080 in-engine captures. The Junction image uses the late-care preview.

Three interface references informed the design. [Citizen Sleeper](https://howtomakeanrpg.com/r/a/case-study-citizen-sleeper.html) keeps a limited daily action budget visible. [Strange Horticulture](https://www.pcgamer.com/strange-horticulture-review/) rewards looking between an illustrated book and a map. [Papers, Please](https://play.google.com/store/apps/details?id=com.llc3909.papersplease) makes the tools of a job the means of making decisions. In Blue Blood you can read the clock while choosing a bottle, compare it with the picture in the case and open the ledger to see who still owes you.

## Checks and captures

Run from the repository after import. Replace `godot` with the path to your executable if needed.

```sh
godot --headless --import
godot --headless -- --clicktest
godot --headless -- --playtest
godot --headless -- --flowtest
godot --headless -- --savetest
godot --headless -- --routetest
godot --resolution 1920x1080 -- --shot --pitch
```

The tests use temporary data or suppress saving. Captures write `shot.png` to the project root without loading a player save. Swap `--pitch` for `--samples`, `--radio`, `--map`, `--place`, `--bay`, `--beat=2`, `--care=2` or `--ledger`. Omit the last argument for the desk.
