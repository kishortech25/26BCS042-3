# Privacy & Data Protection — Animal Shelter Manager

This repository contains an **offline-first student prototype** using **fictional demo data**.

## Rules for Contributors & Git
- **Never commit** passwords, API keys, signing keystores, `android/local.properties`, real personal records, or private animal photos to Git.
- Use fictional names, emails (`*.local`), and placeholder images for all demos and screenshots.

## Protected Record Categories
- **Medical records**: Only staff- or vet-supplied entries are recorded; corrections retain an edit history (`MedicalEditEntry`). No diagnoses or dosage recommendations are generated.
- **Donor records**: Email addresses are masked in internal lists (`PrivacyMasker`) and excluded from funder reports by default.
- **Adoption applicant records**: Contact details are masked in internal lists and excluded from public-facing adoption listing previews.

## User-Controlled Data Options
See `Source-Code/lib/screens/privacy_controls_screen.dart` for:
- **Export App Data** (private fields excluded by default)
- **Back Up** (local snapshot)
- **Delete Data** (requires explicit confirmation)

## Known Prototype Limitations
- Local persistence in this offline prototype is **not encrypted** yet. Before storing real shelter data, integrate platform secure storage (`flutter_secure_storage`) and/or encrypted SQLite.
- Role-based views in `RoleDemoScreen` are **simulated locally** for demonstration only. Real multi-user deployments must enforce permissions on the server with authenticated access and encrypted transport (HTTPS/TLS).
