# Problem Definition

## Intended Users and Supported Decisions
Who is this tool for? It’s designed for **community planners, facility managers, and emergency preparedness educators** in Singapore.

What decision does it support? It helps them analyze and simulate public AED accessibility at different times of the day. This allows planners to spot coverage gaps caused by building operating hours, locked doors, or indoor floor access limits.

## What the Prototype Does NOT Do
Important boundary: This app is strictly a planning and simulation tool. **It is NOT for real-world emergencies.**

Specifically, this prototype does not:
* Provide live incident reporting, emergency dispatch, or responder alerts.
* Connect to SCDF, 995, myResponder, or the live national AED registry.
* Provide medical diagnosis, health advice, or CPR coaching.
* Present simulated routes or operating status as live, verified real-time availability.

Also, keep in mind that our dataset is a historical snapshot—it does not show live device health, such as whether an AED currently has a dead battery, expired pads, or was temporarily moved for maintenance.

## Success Criteria
Our prototype is successful because it achieves the following:
1. **Accurate Simulation:** Accurately calculates travel times using distance, floor retrieval penalties, and operating hours.
2. **Smart Abstention:** Safely abstains and hides AEDs from top recommendations when operating hours are messy or ambiguous (achieving high parse confidence or filtering them out).
3. **100% Offline Reliability:** Runs entirely offline using bundled assets, ensuring zero network failures during live demo judging.
4. **Strict Safety Standards:** Upholds safety requirements by showing clear disclaimers and data source info across the app.