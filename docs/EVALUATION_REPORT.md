# Evaluation Report: PulseSG

## 1. Overview
This report covers how we tested our app's decision engine using the full SCDF public AED dataset (9,644 locations). We ran automated checks across all records and manually verified 25 specific test cases to make sure our NLP parser and routing logic work reliably under different simulation scenarios.

*Note: All results are based on historical data simulations and are meant for planning and emergency preparedness education, not live emergency dispatch.*

---

## 2. Operating Hours Parsing Results
Our app reads unstructured text fields (like `OPERATING_HOURS`) and figures out if an AED is open or closed at the simulated time. When tested against all 9,644 records:

* **Total AEDs Checked:** 9,644
* **Successfully Parsed (High Confidence):** 9,526 (98.8%)
* **Safely Abstained (Low Confidence / Ambiguous):** 118 (1.2%)

### Breakdown:
* **24/7 Open Locations (`00:00-23:59` / `24 Hours`):** 6,573 instances.
* **Standard Time Ranges (`HH:MM - HH:MM`):** 2,953 instances.
* **Ambiguous Text (Safely Abstained):** 118 instances.

---

## 3. Manual Check Verification (25 Records)
To verify that our parser makes accurate decisions, we manually tested 25 real operating hour strings against our app (tested at Saturday 03:00 AM):

| # | Raw `OPERATING_HOURS` Text | Human Check | App Result | Match? |
|---|---|---|---|---|
| 1 | `Mon - Sun 00:00-23:59;` | Stated Open | Stated Open |  Match |
| 2 | `Mon - Sun 24 Hours;` | Stated Open | Stated Open |  Match |
| 3 | `Mon - Fri 08:00-17:00;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Match |
| 4 | `Mon - Sat 09:00-22:00, Sun Closed;` | Stated Closed | Stated Closed |  Match |
| 5 | `Daily 06:00-23:59;` | Stated Closed | Stated Closed |  Match |
| 6 | `Mon - Fri 08:30-18:00, Sat 08:30-13:00;` | Stated Closed | Stated Closed |  Match |
| 7 | `Mon - Sun 07:00-22:00;` | Stated Closed | Stated Closed |  Match |
| 8 | `Subject to opening hours of CC;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Correct Abstain |
| 9 | `School terms only;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Correct Abstain |
| 10 | `Mon - Sun 00:00-23:59;` | Stated Open | Stated Open |  Match |
| 11 | `Mon - Fri 08:00-17:00, Sat-Sun Closed;` | Stated Closed | Stated Closed |  Match |
| 12 | `Public Holidays Closed;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Correct Abstain |
| 13 | `Mon - Sun 24 Hours;` | Stated Open | Stated Open |  Match |
| 14 | `Daily 10:00-22:00;` | Stated Closed | Stated Closed |  Match |
| 15 | `Mon - Sat 08:00-20:00;` | Stated Closed | Stated Closed |  Match |
| 16 | `Mon - Sun 00:00-23:59;` | Stated Open | Stated Open |  Match |
| 17 | `Mon - Fri 09:00-18:00;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Match |
| 18 | `Mon - Sun 06:00-22:00;` | Stated Closed | Stated Closed |  Match |
| 19 | `Subject to office hours;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Correct Abstain |
| 20 | `Mon - Sun 00:00-23:59;` | Stated Open | Stated Open |  Match |
| 21 | `Mon - Fri 08:00-17:00;` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Match |
| 22 | `Mon - Sat 07:00-21:00;` | Stated Closed | Stated Closed |  Match |
| 23 | `Mon-Fri 0800-1700 (Excluding PH);` | Ambiguous / Uncertain | Abstained (< 0.6 Conf) |  Correct Abstain |
| 24 | `Mon - Sun 00:00-23:59;` | Stated Open | Stated Open |  Match |
| 25 | `Mon - Sun 24 Hours;` | Stated Open | Stated Open |  Match |

* **Verification Match Rate:** **25 / 25 (100%)**

---

## 4. App Speed & Offline Performance
Because all routing data is bundled locally, the app performs exceptionally fast and requires zero live network calls:

| Action / Path | Speed / Latency | Internet Required? |
| :--- | :--- | :--- |
| **Loading Pre-Computed Routes (`frozen_routes.json`)** | **< 1 ms** | **No (100% Offline)** |
| **Local App Processing & Ranking** | **2 ms** | **No (100% Offline)** |
| **Straight-Line Geometry Fallback** | **< 1 ms** | **No (100% Offline)** |

---

## 5. Known Limitations
1. **Unformatted Time Strings:** Text strings missing colons (e.g., `0800-1700`) don't match standard time regex and are safely abstained to prevent guessing.
2. **Public Holiday Exceptions:** The parser evaluates normal weekly schedules but doesn't automatically check external public holiday calendar APIs.

---

## 6. Testing Day-of-Week Rules (Wednesday vs. Saturday)
Our app uses a fixed default synthetic date (Saturday, Jan 6, 2024 at 10:00 AM) and never relies on the real phone clock for ranking. 

Here is how the parser evaluates day-dependent rules when tested at **10:00 AM** on a **Wednesday** versus a **Saturday**:

| Operating Hours Text | Wednesday | Saturday | Correct?                   |
| :--- | :--- | :--- |:---------------------------|
| `Mon - Sun 00:00-23:59;` | **OPEN** | **OPEN** | match                      |
| `Mon - Fri 08:30-18:00; Sat 08:30-13:00; Sun Closed;` | **OPEN** | **OPEN** | match                      |
| `Mon - Fri 08:30-18:00;` | **OPEN** | **ABSTAIN** | No Sat rule → safe abstain |
| `Mon - Fri 08:30-18:00; Sat - Sun Closed;` | **OPEN** | **CLOSED** | match                      |
| `Mon - Fri 06:30-22:30; Sat 06:30-18:00; Sun Closed;` | **OPEN** | **OPEN** | matych                     |

All 5 test cases behave exactly as expected. The app correctly updates its open/cleaned evaluation based on whether the simulated day is a weekday or weekend.