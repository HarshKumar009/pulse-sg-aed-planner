# Data & Reproducibility Manifest

## Dataset Source
* **Publisher:** SCDF (Singapore Civil Defence Force) via data.gov.sg
* **Source URL:** https://beta.data.gov.sg/collections/137/view
* **Dataset Date:** February 2020 (Historical frozen snapshot used for simulation)
* **License:** Singapore Open Data Licence

## Core Dataset File
* **File Location:** `assets/data/aed_locations.geojson`
* **SHA-256 Checksum:** `e2ef793ffd0fd2dbe99ffdcfb21b38154c81fd0685d1f0fcc5b75a6d57205c02`
* **Note:** This GeoJSON file is bundled inside the app assets at build time. The app does not fetch or update data from the internet at runtime.

## Fields Used in Code
We use the following fields from the GeoJSON `properties` object:
1. `POSTAL_CODE`: Displayed for building address identification.
2. `BUILDING_NAME`: Main title shown on the map and bottom sheet.
3. `ROAD_NAME`: Road name displayed under the building title.
4. `AED_LOCATION_FLOOR_LEVEL`: Parsed to apply floor retrieval penalties (+0 mins for Ground, +1.5 mins for Basements, +2.0 mins for Upper Floors).
5. `OPERATING_HOURS`: Parsed to determine whether the AED is open or closed at the simulated time.
6. `AED_LOCATION_DESCRIPTION`: Exact text showing where the device is located inside the building.
7. `LATITUDE` & `LONGITUDE`: Coordinates used for Haversine distance math and map pins.

## Offline Routing Assets
* **File Location:** `assets/data/frozen_routes.json`
* **Details:** Contains pre-calculated OSRM walking route coordinates for our synthetic demo start and end points.
* **How it was made:** Generated before building the app using an OSRM script.
* **Offline Routing Guarantee:** Routing logic is handled locally by reading coordinates from this JSON file. The `OSRMRoutingService.dart` file makes no live network calls for routing. If a route isn't found in the JSON file, the app falls back to a direct line between points.

## How to Build and Run
1. Open the project folder in your terminal.
2. Run `flutter clean`
3. Run `flutter pub get`
4. Run `flutter run` on your emulator or connected phone.

No API keys or `.env` files are needed. All data is stored locally inside `assets/data/`.

## Known Limitations
* **Map Tiles:** The visual background map (CartoDB tiles) requires an internet connection to load map imagery. However, all core app features—AED data, ranking logic, and walking route overlays—are 100% offline. If tested without internet, pins and route lines will still render properly over a plain background.