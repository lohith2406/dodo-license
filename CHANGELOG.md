# Changelog

## 0.1.2

- The wrong-product and Keychain messages name the app ("That key isn't for Helix.", "Allow
  Helix when asked"), from its bundle's display name.

## 0.1.1

- Shorter error messages: what happened and one thing to do, nothing more. "In use on another
  Mac" is now "in use on too many Macs", which is right for any activation limit.

## 0.1.0

First version.

- `License`: activate, deactivate, daily rechecks, offline use, revocation callback.
- `DodoProvider` for Dodo Payments' public license endpoints, test and live.
- `MockProvider` for building license screens without a key.
- `Trial`: an optional free trial that survives reinstalls and clock changes.
- `LicenseKey.clean(_:)` for keys pasted from emails.
- Accepts keys for several products (`productIDs:`).
- A 403 HTML page from Dodo's edge (a firewall block) is an error, not "key inactive" or
  "already deactivated".
- A Keychain that can't be read is no longer treated as "no license".
- A recheck that turns the license off also gives back the activation, so a key that Dodo
  turns on again (a subscription off hold, a re-enabled key) can be entered again.
