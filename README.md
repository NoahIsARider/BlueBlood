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

## Market Office × [MankiwEcoLab](https://github.com/NoahIsARider/MankiwEcoLab)

Click the **coins** on the desk to open a weekly public order. The washroom guild wants soap, the lift crew needs bait, the canteen serves tea and the inspection line buys breath tabs. Each order affects people outside the sale.

![A four-block soap order with a six-cent subsidy and a breakdown of social welfare](docs/gallery/market.webp)

Try changing the subsidy on the first order. Without it, three blocks sell for 0.30 each. With a 0.06 subsidy, the buyer pays 0.26 per block and you receive 0.32. Four blocks change hands. The extra laundry benefits six families, but you will have fewer samples for your rounds.

**Signing is final for the week.** The order takes one hour and the full quantity shown. Seller receipts count toward cash and quota. The station covers subsidies and keeps taxes. Check the ledger for receipts and reopen the coins to review a signed order. The final report totals welfare across completed orders only. Household care is tracked separately.

<details>
<summary>How the economics works · Chapter 10</summary>

The [externality model](https://github.com/NoahIsARider/MankiwEcoLab/blob/e36b9255677f1be0a488becd44f419a21248ce46/micro/externality.py) generates all twelve outcomes offline. In cents, for list price P and quantity Q, demand is P + 12 − 4Q and supply is P − 6 + 2Q. The station applies zero, half or all of the 12-cent spillover per unit. Soap and tea have external benefits. Bait and disposable tablet wrappers impose costs.

Total welfare adds buyer surplus, seller surplus, net station revenue and the effect on neighbours. Welfare lost measures the gap from the efficient quantity. The estimates describe a fictional public market. They do not price the five households’ personal stories.

To reproduce the data, check out MankiwEcoLab at the linked revision alongside BlueBlood. Run `python scripts/build_market.py ../MankiwEcoLab --check` from BlueBlood. Omit `--check` to regenerate the table. Playing requires neither Python nor a network connection.

</details>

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
godot --headless -- --markettest
godot --resolution 1920x1080 -- --shot --pitch
```

The tests use temporary data or suppress saving. Captures write `shot.png` to the project root without loading a player save. Swap `--pitch` for `--market`, `--samples`, `--radio`, `--map`, `--place`, `--bay`, `--beat=2`, `--care=2` or `--ledger`. Omit the last argument for the desk.
