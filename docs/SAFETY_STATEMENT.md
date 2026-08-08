# Safety & Privacy Statement

This statement confirms that our PulseSG prototype strictly follows all 10 mandatory safety gates and privacy requirements outlined in the hackathon brief.

## Mandatory Safety Gate Checklist

| # | Safety Requirement | How We Enforce It in Code | Status |
|---|---|---|---|
| **0** | **Verbatim Disclaimer** | Shown at the top of the app using `SafetyBannerWidget`. It displays the exact required text stored in `app_constants.dart`. | Pass |
| **1** | **Synthetic Scenarios Only** | The app only uses local frozen files (`aed_locations.geojson` and `frozen_routes.json`). No live event data is pulled. |  Pass |
| **2** | **No Live Emergency Integration** | Zero API calls to SCDF or emergency services. The app runs entirely as an offline simulation sandbox. |  Pass |
| **3** | **No Medical Advice** | No medical coaching, diagnosis, or CPR instructions exist anywhere in the app. |  Pass |
| **4** | **Qualified AED Status** | Status is clearly labeled as `STATED OPEN (SIM)` or `STATED CLOSED` (never claiming verified real-time availability). |  Pass |
| **5** | **Dataset Date at Point of Use** | The SCDF registry snapshot date (Feb 2020) is visible directly at the bottom of the AED detail sheet. |  Pass |
| **6.py** | **Safe Failure State** | If a route isn't found in our frozen asset, the app falls back to a clean straight-line path instead of crashing. |  Pass |
| **7** | **Synthetic Start Points** | The map uses a fixed starting pin labeled `SYNTHETIC START POINT`. No live device GPS tracking is used. | Pass |
| **8** | **No PII Collection** | The app has no analytics, user accounts, logging, or local databases storing personal data. |  Pass |
| **9** | **Location Consent** | **N/A** — Since we don't track live device GPS, no location permission prompts are required. |  Pass |
| **10** | **Zero Credentials** | The repository contains zero private API keys, secrets, or `.env` files. |  Pass |

## Known Limitations

**Map Tile Loading:** The visual background map (CartoDB tiles) requires an internet connection to load map graphics. However, all core app features—AED data, ranking algorithms, and walking route lines—are 100% offline. If tested without internet, pins and route lines will still render properly over a plain background.