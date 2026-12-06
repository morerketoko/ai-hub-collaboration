# User Observation Addendum — OP13-REMOTE-20261206-01

Observation time: 2026-12-06 13:14 +08:00  
Source: user-provided screenshot in the private conversation; screenshot itself is not copied to this public collaboration repository.

## Visible facts

The desktop app Settings → Connections → “Control this computer” page shows:
- Section “Devices that can control this computer” with no visible device entries.
- “Allow connections” toggle is ON.
- The page offers an “Add” button with explanatory text to add a device for remote control.
- “Keep this computer awake” is OFF.

## Interpretation and limits

- There is currently no visibly listed paired mobile device in this host UI.
- The host-side “Allow connections” switch is enabled, so the visible host permission toggle is not the immediate blocker.
- An empty UI list does not prove that no stale association exists in every backend or local store; it proves only that this page displays no existing device entry.
- The “Add” button would initiate a new pairing flow. It was not clicked; no new QR was generated and no pairing was attempted.
- “Keep this computer awake” may matter after a connection is established if the host sleeps, but it does not explain the observed mobile pre-authentication error by itself.

## Updated diagnostic position

The previous report’s proposed observation has now been performed by the user. It returned “no visible existing device association”. The prior failed QR attempt did not establish a visible pairing entry.

Do not ask the user to repeat the QR attempt merely to reconfirm this result. The remaining exact rejection stage is still unknown. If the user later chooses to make one deliberate new pairing attempt after an independently justified change, capture only the exact error and keep request identifiers for private OpenAI Support use; never publish QR contents, cookies, tokens, account details, or request identifiers here.

Task lifecycle remains ACCEPTED / PARTIAL. This addendum supplements the accepted review; it does not claim that the root cause is fixed.
