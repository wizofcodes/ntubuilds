# Module 08: Deployment & DevOps

> **Evergreen rating:** ★★★★☆ — CI/CD principles are forever; specific tools and platform requirements shift annually.

---

## Why This Module Matters

The gap between "it works on my machine" and "it's in the app store" is where most side projects die. Having a reliable, automated deployment pipeline means you ship features in minutes, not days. The principles of CI/CD, environment management, and monitoring transfer to any platform.

---

## Core Concepts to Teach

### 1. Build Profiles & Environments

**Three environments, three purposes:**

| Environment     | Purpose                       | Debug | API Target    | App Name            |
| --------------- | ----------------------------- | ----- | ------------- | ------------------- |
| **Development** | Local testing, fast iteration | Yes   | Local/staging | ShelfLife (Dev)     |
| **Preview**     | Internal testing, QA          | No    | Staging       | ShelfLife (Preview) |
| **Production**  | End users                     | No    | Production    | ShelfLife           |

**ShelfLife EAS config:**

```json
{
  "build": {
    "development": {
      "developmentClient": true,
      "distribution": "internal"
    },
    "preview": {
      "distribution": "internal"
    },
    "production": {}
  }
}
```

**Environment variables pattern:**

```
.env.development  → EXPO_PUBLIC_APP_ENV=development
.env.preview      → EXPO_PUBLIC_APP_ENV=preview
.env.production   → EXPO_PUBLIC_APP_ENV=production
```

### 2. Mobile CI/CD Pipeline

```
Push to main → Run Tests → Build (EAS) → Deploy
     │              │           │            │
     │         ✅ 131 pass     │        📱 OTA update
     │         ❌ fail → stop  │        🏪 Store submit
     │                         │
     │                   Android APK/AAB
     │                   iOS IPA
     └── PR → Tests + Preview build → Internal testers
```

**GitHub Actions workflow:**

```yaml
name: CI/CD
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: npm test -- --coverage

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: expo/expo-github-action@v8
        with:
          eas-version: latest
          token: ${{ secrets.EXPO_TOKEN }}
      - run: eas build --platform all --profile preview --non-interactive
```

### 3. App Store Requirements

**Google Play Store:**

- [ ] App signing key (let Google manage it via Play App Signing)
- [ ] Privacy policy URL
- [ ] Feature graphic (1024x500)
- [ ] Screenshots (phone + tablet)
- [ ] App description (short + full)
- [ ] Content rating questionnaire
- [ ] Data safety form
- [ ] Target API level (latest required)

**Apple App Store:**

- [ ] Apple Developer account ($99/year)
- [ ] App Store Connect setup
- [ ] Provisioning profiles + certificates (EAS handles this)
- [ ] Screenshots (all device sizes)
- [ ] App description
- [ ] Privacy policy URL
- [ ] App Review guidelines compliance

### 4. Over-The-Air Updates

**Expo Updates (OTA):** Push JavaScript changes without store review.

```
Code change → eas update --branch production → Users get update on next launch
```

**What OTA CAN update:**

- JavaScript/TypeScript code
- Assets (images, fonts)
- Styles and layouts

**What OTA CANNOT update (requires new build):**

- Native modules (new npm packages with native code)
- App permissions changes
- Native configuration (app.json plugins)

**Strategy:**

- Bug fixes → OTA (instant)
- New features (JS only) → OTA
- Native changes → New store build

### 5. Database Migrations

**Supabase migrations approach:**

```sql
-- Migration: 001_initial_schema.sql
-- Applied via Supabase dashboard or CLI

CREATE TABLE streams (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id),
  text VARCHAR(33) NOT NULL,
  sentiment VARCHAR(20),
  category VARCHAR(20),
  -- ...
  created_at TIMESTAMPTZ DEFAULT now()
);

-- RLS policies
ALTER TABLE streams ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can only see their own streams"
  ON streams FOR SELECT
  USING (auth.uid() = user_id);
```

**WatermelonDB schema versioning:**

```typescript
// When schema changes, increment version and add migration
const schema = appSchema({
  version: 2, // was 1
  tables: [
    /* ... */
  ],
});

const migrations = schemaMigrations({
  migrations: [
    {
      toVersion: 2,
      steps: [
        addColumns({
          table: "streams",
          columns: [
            /*...*/
          ],
        }),
      ],
    },
  ],
});
```

### 6. Monitoring & Error Tracking

**Sentry for React Native:**

```typescript
import * as Sentry from "@sentry/react-native";

Sentry.init({
  dsn: "YOUR_SENTRY_DSN",
  environment: process.env.EXPO_PUBLIC_APP_ENV,
  tracesSampleRate: 0.2, // 20% of transactions
});

// Wrap root component
export default Sentry.wrap(App);
```

**What to monitor:**
| Metric | Tool | Alert Threshold |
|--------|------|-----------------|
| Crash rate | Sentry | > 1% |
| API errors | Sentry breadcrumbs | > 5% error rate |
| Sync failures | Custom logging | > 10% failure |
| App load time | Sentry Performance | > 3 seconds |
| Memory usage | React Native Performance | > 200MB |

### 7. Security Checklist

- [ ] API keys in environment variables, NOT in code
- [ ] Supabase RLS policies on ALL tables
- [ ] HTTPS for all API calls
- [ ] Input validation in domain layer (Value Objects)
- [ ] Authentication tokens stored securely (SecureStore)
- [ ] No sensitive data in logs
- [ ] Rotate API keys if exposed
- [ ] Certificate pinning for production (optional, high-security)

---

## Lesson Structure (Video Script Outline)

### Episode 1: "From Code to App Store" (20 min)

```
0:00 - Hook: "Your app is done. Now what?"
1:00 - The deployment landscape (EAS, Fastlane, manual)
3:00 - EAS Build setup (live demo)
6:00 - Build profiles: dev, preview, production
9:00 - First build on device (live)
13:00 - App store requirements checklist
16:00 - OTA updates — deploy JS without store review
18:00 - CTA
```

### Episode 2: "CI/CD for Mobile" (18 min)

```
Set up GitHub Actions from scratch.
Run tests on every PR.
Auto-build on merge to main.
Show the full pipeline: push → test → build → deploy.
```

### Episode 3: "Environment Management" (15 min)

```
.env files for different environments.
EAS build profiles per environment.
Supabase project per environment (dev/staging/prod).
Feature flags for gradual rollout.
```

---

## Key Diagrams to Create

1. **CI/CD pipeline** — Push → Test → Build → Deploy (flow chart)
2. **Environment setup** — Dev/Preview/Production comparison table
3. **OTA vs Store update** — Decision tree for which deployment path
4. **Migration strategy** — Schema versioning for local + remote DBs

---

## Recommended Reading

- Expo EAS documentation (build + submit + update)
- _Continuous Delivery_ by Jez Humble & David Farley
- Apple Human Interface Guidelines
- Google Play Store listing best practices
