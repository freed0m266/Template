# ASC config-as-code

The written record of everything App Store Connect holds for a release that the code depends on or has to agree
with: the privacy nutrition labels, export compliance, the age rating, content rights, and pricing. A diff in this
folder is the audit trail of a submission. The `app-store-prep` skill (Claude-side) derives the code-backed files
from the sources below and leaves the product calls as they are.

Nothing here reaches App Store Connect on its own: each answer is entered in App Store Connect from its file.

## Files

| File | App Store Connect section | Derived from |
| --- | --- | --- |
| `privacy-labels.yaml` | App Privacy | the privacy manifests (`Template/Resources/PrivacyInfo.xcprivacy` and every module's), `Tuist/Package.swift` |
| `encryption.yaml` | Export compliance | `ITSAppUsesNonExemptEncryption` in `Tuist/ProjectDescriptionHelpers/Targets/App.swift` |
| `age-rating.yaml` | App Information → Age Ratings | product judgement |
| `content-rights.yaml` | App Information → Content Rights | product judgement |
| `pricing.yaml` | Pricing and Availability | product judgement |

An app that sells something adds `iap.yaml` (Monetization → In-App Purchases and Subscriptions) and, for
subscriptions, `subscription-groups.yaml`, both derived from the product IDs in code.

The sibling `fastlane/metadata/` holds the listing: `<locale>/*.txt` (name, subtitle, description, keywords,
promotional text, What's New in `release_notes.txt`, the support, privacy and marketing URLs), `copyright.txt`, and
`review_information/` (the App Review contact and notes). Screenshots go in `fastlane/screenshots/<locale>/*.png`,
in file-name order. There is no `Fastfile`: no lane uploads anything.

## Placeholders

Every value nobody has decided yet reads `[TODO: …]`. Nothing checks for them before a release, so the first release
starts with:

```bash
grep -rn '\[TODO' fastlane/
```

The app's own links are placeholders too, at example.com: `SettingsLinks` in `Features/SettingsHub/` takes the same
privacy policy as `privacy_url.txt` and the app's support address.

The first version of an app has no What's New: empty `release_notes.txt` for it, but keep the file, because the
release fills only a file that exists.

## Who enters what

| What | How it reaches App Store Connect |
| --- | --- |
| Listing texts, URLs, What's New, App Review notes and contact, screenshots | `/release-asc <X.Y.Z>` (Claude-side) writes them from `fastlane/metadata/` and `fastlane/screenshots/` |
| Privacy labels | Entered in App Privacy from `privacy-labels.yaml`, with the URL from `fastlane/metadata/en-US/privacy_url.txt` |
| Export compliance | Not asked: the binary's `ITSAppUsesNonExemptEncryption = false` answers it for every build |
| Age rating, content rights, pricing and availability | Entered by hand from their YAML |
| Copyright | Entered by hand from `fastlane/metadata/copyright.txt` on the first version; later versions inherit it |

## Keeping it true

Update `privacy-labels.yaml` and the privacy manifest of the module concerned in the same change that adds an SDK,
an analytics signal or anything else that sends data off the device, or a call to a required-reason API. Change
`encryption.yaml` only together with `App.swift`.
