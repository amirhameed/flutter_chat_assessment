# Flutter Chat Assessment

Lightweight chat app built for the **Flutter Assessment** brief: OTP login, paginated messages, send text/images, and live incoming messages — using **MVVM** on top of **Clean Architecture**.

## Architecture

```
lib/
├── core/           # constants, errors, theme, utilities, services
├── domain/         # entities, repository contracts, use cases
├── data/           # mock data sources + repository implementations
├── presentation/   # screens, view models (MVVM), widgets
└── injection/      # service locator / composition root
```

| Layer | Responsibility |
|-------|----------------|
| **Domain** | Business rules, entities, use cases |
| **Data** | Mock OTP + chat API, repository impls |
| **Presentation** | `LoginViewModel`, `ChatViewModel`, UI |

## Run

```bash
cd flutter_chat_assessment
flutter pub get
flutter run
```

## Test login (mock OTP)

| Phone | OTP |
|-------|-----|
| +1 555 000 1001 | `123456` |
| +1 555 000 1002 | `654321` |
| +1 555 000 1003 | `111111` |

Flow: enter phone → **Send OTP** → enter OTP → **Continue**.

## Features checklist

- [x] Phone + OTP validation
- [x] Hardcoded test numbers / OTP
- [x] Chat list: incoming/outgoing, timestamp, sender name & avatar
- [x] Optional image attachments (network seed + local file)
- [x] Pagination when scrolling up (scroll position preserved)
- [x] Simulated incoming messages (~18s interval)
- [x] Composer: text, attach (gallery/camera), send
- [x] Local image preview before send
- [x] Camera / gallery permissions

## Notes

- Chat data is **in-memory mock** data (75 seed messages + pagination).
- Image URLs use `picsum.photos` / `pravatar.cc` (network required for remote images).
