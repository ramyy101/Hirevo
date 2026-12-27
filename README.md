[![Integration tests](https://github.com/ramyy101/Hirevo/actions/workflows/database.yml/badge.svg)](https://github.com/ramyy101/Hirevo/actions/workflows/database.yml)

# Hirevo

Hirevo is a mobile app for finding jobs and managing applications.

A recruitment app for Android built with Flutter, Firebase Authentication and an ASP.NET Core 8 API backed by SQL Server. Candidates search and save jobs, attach a PDF and track applications. Employers can publish listings and update decisions from the briefcase icon.

## Preview

Onboarding and login, followed by a sample job feed.

<img src="docs/media/05-Home.png" width="170" alt="Home"> <img src="docs/media/01-Welcome.png" width="170" alt="Welcome"> <img src="docs/media/02-Intro.png" width="170" alt="Intro"> <img src="docs/media/03-Intro.png" width="170" alt="Intro"> <img src="docs/media/04-Login.png" width="170" alt="Login">

[Watch the demo](docs/media/Hirevo.mp4)

## Local setup

1. Enable email/password authentication in Firebase. Register Android package `com.example.job_finder_app` and put its google-services.json in android/app. Keep that file local.
2. In backend/HirevoApi set environment variables FirebaseProject (the same Firebase project ID), ConnectionStrings__DefaultConnection (a new SQL Server database) and ASPNETCORE_ENVIRONMENT=Development.
3. Install .NET 8 and dotnet-ef 8. Run `dotnet ef database update` followed by `dotnet run --no-launch-profile --urls http://localhost:5047`.
4. From the repository root run `flutter pub get`, then `flutter run` on the Android emulator. For a device use `flutter run --dart-define=API_URL=https://YOUR_HOST`. Use HTTPS outside local debug builds.
5. For an employer, set the boolean custom claim company=true through a trusted Firebase Admin environment and sign in again. Other accounts are candidates.

## Checks

Run `flutter test` and `dotnet build backend/HirevoApi`. Test with two accounts and a synthetic PDF. Sign in as an employer and create a listing. As a candidate, save it, apply and check Pending. Update the decision from the employer account, then reopen Applications as the candidate.

Use a fresh database. Historical rows without owner IDs need manual attribution. Uploaded files are stored under PrivateCV outside the static web root. A production deployment needs upload malware scanning, orphan cleanup, secrets management and a retention policy. Android is the primary target.

Run `dotnet run --project backend/Checks` to exercise the application controllers with an isolated SQLite database and synthetic identities. It checks ownership, access to attachments, status changes, invalid uploads and deletion. This check does not contact Firebase or SQL Server.

## CV upload policy

The API accepts PDF files up to 10 MiB. It checks the PDF structure and first page, rejects encryption and embedded attachments, and stores accepted bytes outside the web root under a random ID. Downloads require ownership and disable caching.

For malware screening set HIREVO_CLAMSCAN to the absolute path of a trusted local ClamAV clamscan executable with current signatures. With that setting, a positive scan rejects the file and an unavailable scanner returns HTTP 503. Without it, only document validation runs. The integration tests use synthetic files and simulate an unavailable scanner.
