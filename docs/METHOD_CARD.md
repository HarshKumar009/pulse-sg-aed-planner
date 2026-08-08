# Method Card: PulseSG

## 1. Architecture Summary
We built PulseSG using Clean Architecture with BLoC for state management and GetIt (`get_it`) for dependency injection.
* **Presentation Layer (`lib/presentation/`):** Manages map states, selected AEDs, and simulated date & time via BLoC (`aed_bloc.dart`). The default simulation time is fixed to Saturday, Jan 6, 2024 at 10:00 AM (`AppConstants.syntheticDemoDateTime`) so demos are consistent and reproducible. The app never uses the real device clock (`DateTime.now()`) for rankings.
* **Domain Layer (`lib/domain/`):** Contains the core business logic (`RankAEDsUseCase.dart`), which filters and ranks AEDs based on the selected day of the week, time, and operating hours.
* **Data & Service Layer (`lib/data/` & `lib/services/`):** Handles local asset loading (`aed_locations.geojson` and `frozen_routes.json`) and serves pre-computed OSRM route lines.

## 2. Cost Function & Ranking Algorithm
For Smart AI Mode, our ranking engine uses the following formula to score and sort AED candidates:

* **Base Walking Time:** Calculated from straight-line Euclidean distance assuming an average pedestrian speed of ~80 meters/minute.
* **Floor Penalty:** Ground floor = 0 mins, Basements = +1.5 mins, Upper floors = +2.0 mins (accounting for stairs/lifts).
* **State Penalty:** If an AED is closed at the simulated time, we add a massive `999.0` minute penalty to push it to the very bottom of the list.

## 3. Confidence Handling & Abstention Logic
Our NLP parser reads the `OPERATING_HOURS` text and checks both the day of the week and time of day against the simulated schedule. It uses `simTime.weekday` (Mon=1 ... Sun=7) derived from our synthetic date.

**How parsing works:**
1. If it's a 24-hour location (`00:00-23:59` or `24 Hours`), confidence is `1.0` (Open).
2. It splits the string by semicolons (`;`). If a day keyword is found, it looks for the segment matching the simulated day (`simTime.weekday`) and checks the time range. If no segment matches the simulated day, confidence drops to `0.45` (Abstain).
3. If no days are mentioned, it falls back to parsing the first `HH:MM-HH:MM` time range.
4. Unparseable or messy text gets a confidence of `0.4` (Abstain).

If confidence is below `0.6`, the AED is **completely excluded** from the top smart recommendations rather than guessed.

## 4. Human-Approval Points
Because this is a planning and simulation tool, human review happens when planners inspect abstained or excluded AEDs. If an AED drops out of the smart mode ranking due to ambiguous operating hours, planners can manually flag it for field verification.

## 5. Known Limitations
What the parser can and cannot do:
* It successfully handles normal `HH:MM-HH:MM` ranges, day-qualified multi-segment rules (e.g., `Mon-Fri ...; Sat ...; Sun Closed`), and 24-hour formats.
* Complex multi-clause schedules (like different hours for specific non-consecutive days) aren't fully supported yet and will safely trigger abstention.
* Ranking distances are based on straight-line Euclidean math, while OSRM is used only for visual route drawing on the map.