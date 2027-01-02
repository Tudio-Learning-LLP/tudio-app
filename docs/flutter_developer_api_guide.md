# Tudio Flutter App — Complete API Reference & Integration Guide

**Staging Base URL:** `https://api-stg.tudiolearning.com`  
**Swagger OpenAPI Docs (Staging):** `https://api-stg.tudiolearning.com/docs`  
**Auth Scheme:** Bearer JWT (`Authorization: Bearer <accessToken>`)  
**Content-Type:** `application/json`

---

## Global Conventions

### Standard Headers
- **Public endpoints:** `Content-Type: application/json`
- **Authenticated student endpoints (`@StudentAuth()`):**
  ```http
  Authorization: Bearer <accessToken>
  Content-Type: application/json
  ```
- **Token Refresh:** When any authenticated request returns `401 Unauthorized`, call `POST /api/v1/auth/refresh` once with the stored `refreshToken`, persist the rotated `accessToken` + `refreshToken`, and retry the original request. If refresh fails (`401`), clear tokens and redirect to Login.

### Standard Error Response Envelope
All `4xx` / `5xx` errors return:
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Human-readable error message",
    "requestId": "req_01J...",
    "details": []
  }
}
```

### Common Enums
- `Gender`: `"MALE" | "FEMALE" | "OTHER" | "PREFER_NOT_TO_SAY"`
- `LanguageCode`: `"ML" | "EN"`
- `StudyMode`: `"NORMAL" | "REVISION"`
- `AccessTrack`: `"CHAPTERS" | "REVISION"`
- `BillingProvider`: `"FAKE_LOCAL" | "GOOGLE_PLAY" | "APPLE_APP_STORE"`
- `SupportTicketStatus`: `"OPEN" | "IN_PROGRESS" | "WAITING_ON_STUDENT" | "RESOLVED" | "CLOSED"`
- `SupportTicketPriority`: `"LOW" | "MEDIUM" | "HIGH" | "URGENT"`
- `SupportTicketCategory`: `"ACCOUNT_LOGIN" | "AUDIO_PLAYBACK" | "SUBSCRIPTION_BILLING" | "CONTENT_ISSUE" | "MOCK_TEST" | "APP_BUG" | "FEATURE_REQUEST" | "OTHER"`
- **Exact 9 GK Interest Strings (must match verbatim):**
  `["Sports", "Games", "Science", "Technology", "Nature", "Space", "History", "Animals", "Entertainment"]`

---

## 1. App Bootstrap & Reference Data (Public)

### 1.1 Get App Config & Feature Flags
- **Endpoint:** `GET /api/v1/app/config`
- **Auth:** Public
- **Parameters:** None
- **Response (`200 OK`):**
```json
{
  "environment": "staging",
  "releaseId": "2026.12.31",
  "timezone": "Asia/Kolkata",
  "minSupportedVersion": "1.0.0",
  "latestVersion": "1.0.0",
  "maintenanceMode": false,
  "forceUpdate": false,
  "policyVersion": "v1",
  "featureFlags": {
    "gkEnabled": true,
    "feedbackEnabled": true,
    "sharingEnabled": true,
    "billingEnabled": true,
    "fcmEnabled": false,
    "offlineProtectedIssuanceEnabled": false
  },
  "legal": {
    "privacyPolicyUrl": "https://admin-stg.tudiolearning.com/privacy",
    "termsUrl": "https://admin-stg.tudiolearning.com/terms",
    "supportUrl": "https://admin-stg.tudiolearning.com/support",
    "accountDeletionUrl": "https://admin-stg.tudiolearning.com/account-deletion",
    "supportEmail": "support@tudiolearning.com"
  }
}
```

### 1.2 List Active Syllabi & Launched Classes
- **Endpoint:** `GET /api/v1/reference/syllabi`
- **Auth:** Public
- **Parameters:** None
- **Response (`200 OK`):**
```json
[
  {
    "id": "uuid",
    "code": "KERALA_SCERT",
    "nameEn": "Kerala State Syllabus (SCERT)",
    "nameMl": "കേരള സ്റ്റേറ്റ് സിലബസ്",
    "classes": [
      {
        "id": "uuid",
        "code": "CLASS_10",
        "grade": 10,
        "nameEn": "Class 10 (SSLC)",
        "nameMl": "ക്ലാസ് 10",
        "isLaunched": true,
        "hasStreams": false
      }
    ]
  }
]
```

### 1.3 List Launched Classes
- **Endpoint:** `GET /api/v1/reference/classes`
- **Auth:** Public
- **Parameters:** None
- **Response (`200 OK`):**
```json
[
  {
    "id": "uuid",
    "syllabusId": "uuid",
    "code": "CLASS_10",
    "grade": 10,
    "nameEn": "Class 10 (SSLC)",
    "nameMl": "ക്ലാസ് 10",
    "isLaunched": true,
    "hasStreams": false
  }
]
```

### 1.4 List Active Districts
- **Endpoint:** `GET /api/v1/reference/districts`
- **Auth:** Public
- **Parameters:** None
- **Response (`200 OK`):**
```json
[
  { "id": "uuid", "code": "EKM", "nameEn": "Ernakulam", "nameMl": "എറണാകുളം" }
]
```

### 1.5 List Active Schools in a District
- **Endpoint:** `GET /api/v1/reference/districts/:id/schools`
- **Auth:** Public
- **Path Parameters:**
  - `id` (`string`, UUID, required) — District ID
- **Response (`200 OK`):**
```json
[
  { "id": "uuid", "code": "SCH001", "name": "Govt HSS Kochi", "districtId": "uuid" }
]
```

### 1.6 List Active Streams (for Class 11/12)
- **Endpoint:** `GET /api/v1/reference/streams`
- **Auth:** Public
- **Response (`200 OK`):**
```json
[
  { "id": "uuid", "code": "SCIENCE", "nameEn": "Science", "nameMl": "സയൻസ്" }
]
```

### 1.7 List Active Academic Years
- **Endpoint:** `GET /api/v1/reference/academic-years`
- **Auth:** Public
- **Response (`200 OK`):**
```json
[
  { "id": "uuid", "code": "2026-27", "startDate": "2026-06-01T00:00:00.000Z", "endDate": "2027-03-31T00:00:00.000Z" }
]
```

---

## 2. Student Authentication & Devices

### 2.1 Request Login OTP
- **Endpoint:** `POST /api/v1/auth/otp/request`
- **Auth:** Public
- **Request Body:**
```json
{
  "phone": "+919876543210",
  "purpose": "STUDENT_LOGIN",
  "deviceIdentifier": "android-device-unique-id"
}
```
  - `phone` (`string`, 8–20 chars, required) — E.164 format
  - `purpose` (`"STUDENT_LOGIN" | "GUARDIAN_CONSENT" | "ACCOUNT_DELETION"`, optional, default `"STUDENT_LOGIN"`)
  - `deviceIdentifier` (`string`, max 128 chars, optional)
- **Response (`200 OK`):**
```json
{
  "challengeId": "uuid",
  "expiresInSeconds": 300,
  "resendAfterSeconds": 60
}
```

### 2.2 Verify Login OTP
- **Endpoint:** `POST /api/v1/auth/otp/verify`
- **Auth:** Public
- **Request Body:**
```json
{
  "challengeId": "uuid",
  "phone": "+919876543210",
  "code": "123456",
  "deviceIdentifier": "android-device-unique-id",
  "deviceName": "Samsung Galaxy A54",
  "platform": "android",
  "appVersion": "1.0.0"
}
```
  - `challengeId` (`string`, required)
  - `phone` (`string`, 8–20 chars, required)
  - `code` (`string`, exact 6 digits, required)
  - `deviceIdentifier` (`string`, 4–128 chars, required)
  - `deviceName` (`string`, 1–128 chars, required)
  - `platform` (`"android" | "ios"`, 2–32 chars, required)
  - `appVersion` (`string`, max 32 chars, optional)
- **Response (`200 OK`):**
```json
{
  "accessToken": "eyJhbGciOi...",
  "refreshToken": "opaque-refresh-token-string",
  "expiresInSeconds": 900,
  "accountId": "uuid",
  "deviceSessionId": "uuid",
  "isNewUser": false,
  "onboardingCompleted": true
}
```

### 2.3 Refresh Access Token
- **Endpoint:** `POST /api/v1/auth/refresh`
- **Auth:** Public
- **Request Body:**
```json
{
  "refreshToken": "opaque-refresh-token-string"
}
```
- **Response (`200 OK`):**
```json
{
  "accessToken": "eyJhbGciOi...",
  "refreshToken": "new-rotated-refresh-token",
  "expiresInSeconds": 900
}
```

### 2.4 Logout Current Device
- **Endpoint:** `POST /api/v1/auth/logout`
- **Auth:** Bearer JWT
- **Request Body:** None
- **Response:** `204 No Content`

### 2.5 List Active Devices
- **Endpoint:** `GET /api/v1/me/devices`
- **Auth:** Bearer JWT
- **Response (`200 OK`):**
```json
{
  "currentDeviceSessionId": "uuid",
  "devices": [
    {
      "id": "uuid",
      "deviceIdentifier": "android-device-unique-id",
      "deviceName": "Samsung Galaxy A54",
      "platform": "android",
      "appVersion": "1.0.0",
      "lastSeenAt": "2026-12-31T10:00:00.000Z",
      "createdAt": "2026-12-01T08:00:00.000Z"
    }
  ]
}
```

### 2.6 Revoke a Device Session
- **Endpoint:** `DELETE /api/v1/me/devices/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`string`, UUID, required) — Device session ID
- **Response:** `204 No Content`

---

## 3. Student Profile, Onboarding & Consent

### 3.1 Get Current Student Profile
- **Endpoint:** `GET /api/v1/me`
- **Auth:** Bearer JWT
- **Response (`200 OK`):**
```json
{
  "id": "uuid",
  "phoneE164": "+919876543210",
  "status": "ACTIVE",
  "profile": {
    "fullName": "Ananya Nair",
    "districtId": "uuid",
    "schoolId": "uuid",
    "schoolNameFreeText": null,
    "classLevelId": "uuid",
    "dateOfBirth": "2011-05-14",
    "gender": "FEMALE",
    "preferredLanguage": "ML",
    "interests": ["Science", "Space", "Sports"],
    "onboardingCompleted": true,
    "classLevel": { "id": "uuid", "code": "CLASS_10", "grade": 10, "nameEn": "Class 10 (SSLC)", "nameMl": "ക്ലാസ് 10" }
  },
  "entitlements": []
}
```

### 3.2 Update / Complete Student Profile
- **Endpoint:** `PATCH /api/v1/me`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{
  "fullName": "Ananya Nair",
  "districtId": "uuid",
  "schoolId": "uuid",
  "schoolNameFreeText": "Optional custom school name",
  "classLevelId": "uuid",
  "dateOfBirth": "2011-05-14",
  "gender": "FEMALE",
  "preferredLanguage": "ML",
  "interests": ["Science", "Space", "Sports"]
}
```
  - `fullName` (`string`, 2–120 chars, required)
  - `classLevelId` (`UUID`, required)
  - `dateOfBirth` (`ISO date string YYYY-MM-DD`, required)
  - `gender` (`Gender`, required)
  - `districtId` (`UUID`, optional), `schoolId` (`UUID`, optional), `schoolNameFreeText` (`string`, max 200, optional)
  - `preferredLanguage` (`"ML" | "EN"`, optional)
  - `interests` (`string[]`, optional — use exact values from the 9 GK interests list)
- **Response (`200 OK`):** Updated student profile object (same shape as `GET /api/v1/me`).

### 3.3 Request Guardian Consent OTP (Optional)
- **Endpoint:** `POST /api/v1/me/consents/guardian-otp`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{ "guardianPhone": "+919876500000" }
```
- **Response (`201 Created`):** `{ "challengeId": "uuid", "expiresInSeconds": 300, "resendAfterSeconds": 60 }`

### 3.4 Record Consent
- **Endpoint:** `POST /api/v1/me/consents`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{
  "displayedScope": "I agree to Tudio Terms of Service and Privacy Policy v1",
  "guardianName": "Rajesh Nair",
  "guardianPhone": "+919876500000",
  "relationshipType": "FATHER",
  "otpChallengeId": "uuid",
  "otpCode": "123456"
}
```
  - `displayedScope` (`string`, 5–500 chars, required); guardian fields optional.
- **Response (`201 Created`):** Created `ConsentRecord` object.

### 3.5 List Recorded Consents
- **Endpoint:** `GET /api/v1/me/consents`
- **Auth:** Bearer JWT
- **Response (`200 OK`):** Array of `ConsentRecord` objects (up to 20, newest first).

---

## 4. Catalog, Chapters, Revision & Search

### 4.1 Get Student Catalog (Subjects for Class)
- **Endpoint:** `GET /api/v1/catalog`
- **Auth:** Bearer JWT
- **Query Parameters:**
  - `classLevelId` (`UUID`, optional — defaults to the student's profile class)
- **Response (`200 OK`):**
```json
{
  "classLevelId": "uuid",
  "subjects": [
    {
      "id": "uuid",
      "code": "PHY10",
      "nameEn": "Physics",
      "nameMl": "ഭൗതികശാസ്ത്രം",
      "sortOrder": 1,
      "chapterCount": 8,
      "locked": false
    }
  ]
}
```

### 4.2 List Published Chapters in a Subject
- **Endpoint:** `GET /api/v1/subjects/:id/chapters`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — Subject ID
- **Query Parameters:**
  - `studyMode` (`"NORMAL" | "REVISION"`, optional)
- **Response (`200 OK`):**
```json
{
  "subject": { "id": "uuid", "code": "PHY10", "nameEn": "Physics", "nameMl": "ഭൗതികശാസ്ത്രം" },
  "chapters": [
    {
      "id": "uuid",
      "code": "CH01",
      "studyMode": "NORMAL",
      "sortOrder": 1,
      "localizations": [
        { "language": "EN", "title": "Effects of Electric Current" },
        { "language": "ML", "title": "വൈദ്യുതപ്രവാഹത്തിന്റെ ഫലങ്ങൾ" }
      ],
      "locked": false
    }
  ]
}
```

### 4.3 Get Chapter Detail (Voices, PDFs, Mock Tests)
- **Endpoint:** `GET /api/v1/chapters/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — Chapter ID
- **Response (`200 OK`):**
```json
{
  "id": "uuid",
  "code": "CH01",
  "studyMode": "NORMAL",
  "locked": false,
  "localizations": [
    { "language": "EN", "title": "Effects of Electric Current", "summary": "..." }
  ],
  "voices": [
    {
      "id": "uuid",
      "language": "ML",
      "voiceSlot": 1,
      "teacher": { "id": "uuid", "displayName": "Arun Sir", "bioEn": "...", "bioMl": "..." },
      "mediaAssetId": "uuid",
      "durationSeconds": 640
    }
  ],
  "materials": [
    { "id": "uuid", "title": "Chapter 1 Notes PDF", "language": "EN", "mediaType": "NOTES_PDF", "pageCount": 12 }
  ],
  "tests": [
    { "testVersionId": "uuid", "titleEn": "Chapter 1 Mock Test", "durationSeconds": 900, "questionCount": 15, "passPercentage": 60 }
  ]
}
```

### 4.4 Get Dynamic Chapter Content Items (Track-Aware)
- **Endpoint:** `GET /api/v1/chapters/:id/content`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — Chapter ID
- **Query Parameters:** `track` (`"CHAPTERS" | "REVISION"`, optional)
- **Response (`200 OK`):** Array of `ContentItem` objects with `kind` (`"AUDIO" | "MATERIAL" | "MOCK_TEST"`), `locked`, `audioVariants[]`, `materialVersions[]`, and `progress` (`completionPct`, `state`).

### 4.5 Get Subject-Wide Revision Pack
- **Endpoint:** `GET /api/v1/subjects/:id/revision`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — Subject ID
- **Response (`200 OK`):**
```json
{
  "subject": {
    "id": "uuid",
    "code": "PHY10",
    "nameEn": "Physics",
    "nameMl": "ഭൗതികശാസ്ത്രം",
    "classLevelId": "uuid"
  },
  "locked": false,
  "voices": [
    {
      "id": "uuid",
      "language": "ML",
      "voiceSlot": 1,
      "studyMode": "REVISION",
      "teacher": { "id": "uuid", "displayName": "Arun Sir", "bioEn": "...", "bioMl": "..." },
      "mediaAsset": {
        "id": "uuid",
        "title": "Physics Full Revision",
        "versions": [{ "id": "uuid", "durationSeconds": 1820, "mimeType": "audio/mpeg" }]
      }
    }
  ],
  "materials": [
    {
      "id": "uuid",
      "title": "Physics Revision Formula Sheet",
      "mediaType": "NOTES_PDF",
      "versions": [{ "id": "uuid", "pageCount": 8, "mimeType": "application/pdf" }]
    }
  ],
  "tests": [
    {
      "id": "uuid",
      "titleEn": "Physics Grand Revision Test",
      "testType": "SUBJECT_REVISION",
      "versions": [
        {
          "id": "uuid",
          "versionNumber": 1,
          "durationSeconds": 1800,
          "questionCount": 25,
          "shuffleQuestions": true,
          "maxAttempts": 3,
          "passPercentage": 60,
          "_count": { "questions": 40 }
        }
      ]
    }
  ]
}
```

### 4.6 Get Overall Revision Progress Overview
- **Endpoint:** `GET /api/v1/revision/overview`
- **Auth:** Bearer JWT
- **Query Parameters:** `classLevelId` (`UUID`, optional)
- **Response (`200 OK`):**
```json
{
  "overallRevisionPercent": 42,
  "subjects": [
    { "id": "uuid", "code": "PHY10", "nameEn": "Physics", "nameMl": "ഭൗതികശാസ്ത്രം", "revisionItemsCount": 12, "percent": 50 }
  ]
}
```

### 4.7 Global Search
- **Endpoint:** `GET /api/v1/search`
- **Auth:** Bearer JWT
- **Query Parameters:**
  - `q` (`string`, required, min 2 chars)
  - `limit` (`integer`, optional, 1–30, default 15)
- **Response (`200 OK`):**
```json
{
  "query": "electric",
  "subjects": [{ "id": "uuid", "code": "PHY10", "nameEn": "Physics", "nameMl": "...", "classLevelId": "uuid" }],
  "chapters": [{ "id": "uuid", "code": "CH01", "studyMode": "NORMAL", "localizations": [{ "language": "EN", "title": "Effects of Electric Current" }] }],
  "contentItems": [{ "id": "uuid", "chapterId": "uuid", "kind": "AUDIO", "titleEn": "...", "titleMl": "...", "tracks": [{ "track": "CHAPTERS" }] }],
  "gkItems": [{ "id": "uuid", "category": "Science", "titleEn": "...", "titleMl": "...", "publishedDate": "2026-12-31" }]
}
```

---

## 5. Audio Playback Sessions & Watermarked PDF Notes

### 5.1 Start Audio Playback Session
- **Endpoint:** `POST /api/v1/media/:id/playback-sessions`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `mediaAssetId`
- **Request Body:** None
- **Response (`201 Created`):**
```json
{
  "playbackSessionId": "uuid",
  "mediaVersionId": "uuid",
  "streamUrl": "https://media.tudiolearning.com/published/audio/...",
  "mediaToken": "eyJhbGciOi...",
  "tokenExpiresInSeconds": 120,
  "leaseExpiresAt": "2026-12-31T10:15:00.000Z"
}
```
  > Pass `Authorization: Bearer <mediaToken>` when streaming `streamUrl` in `just_audio` / `audio_service`.

### 5.2 Get Playback Session Status
- **Endpoint:** `GET /api/v1/playback-sessions/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `playbackSessionId`
- **Response (`200 OK`):** Session state (`id`, `mediaAssetId`, `mediaVersionId`, `lastPositionSec`, `leaseExpiresAt`, `closedAt`).

### 5.3 Playback Heartbeat (Call every 30s while playing)
- **Endpoint:** `POST /api/v1/playback-sessions/:id/heartbeat`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `playbackSessionId`
- **Request Body:**
```json
{ "positionSec": 185 }
```
  - `positionSec` (`integer >= 0`, required)
- **Response (`200 OK`):**
```json
{ "playbackSessionId": "uuid", "lastPositionSec": 185, "leaseExpiresAt": "2026-12-31T10:20:00.000Z" }
```

### 5.4 Renew Short-Lived Media Token
- **Endpoint:** `POST /api/v1/playback-sessions/:id/token`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `playbackSessionId`
- **Request Body:** None
- **Response (`200 OK`):**
```json
{ "mediaToken": "eyJhbGciOi...", "tokenExpiresInSeconds": 120, "leaseExpiresAt": "2026-12-31T10:20:00.000Z" }
```

### 5.5 Close Playback Session (On Stop / Leave Player)
- **Endpoint:** `DELETE /api/v1/playback-sessions/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `playbackSessionId`
- **Response:** `204 No Content`

### 5.6 Request / Poll Personalized Watermarked PDF Notes
- **Endpoints:** `POST /api/v1/media/:id/notes` (initiate) & `GET /api/v1/media/:id/notes` (poll status)
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `mediaAssetId` (type `NOTES_PDF`)
- **Response (`200 OK` / `201 Created`):**
```json
{
  "derivativeId": "uuid",
  "status": "READY",
  "downloadUrl": "https://media.tudiolearning.com/derivatives/...",
  "mediaToken": "eyJhbGciOi...",
  "expiresInSeconds": 120
}
```
  > If `status` is `"PENDING"` or `"PROCESSING"`, poll `GET /api/v1/media/:id/notes` every 2 seconds until `"READY"` or `"FAILED"`.

---

## 6. Learning Progress & Student Dashboard

### 6.1 Batch Sync Listening & Reading Progress Events
- **Endpoint:** `POST /api/v1/progress/events`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{
  "events": [
    {
      "clientEventId": "uuid-generated-on-device",
      "chapterId": "uuid",
      "mediaAssetId": "uuid",
      "mediaVersionId": "uuid",
      "eventType": "AUDIO_INTERVAL",
      "startSec": 0,
      "endSec": 120,
      "positionSec": 120,
      "recordedAt": "2026-12-31T10:05:00.000Z"
    }
  ]
}
```
  - `events`: 1–50 items per batch.
  - `eventType`: `"AUDIO_INTERVAL" | "AUDIO_POSITION" | "PDF_PAGE"`
  - For `PDF_PAGE`, pass `pageNumber` (`>= 1`) and `totalPages` (`>= 1`).
  - `clientEventId` (`UUID`) guarantees idempotent offline sync deduplication.
- **Response (`202 Accepted`):**
```json
{ "accepted": 1, "duplicates": 0 }
```

### 6.2 Upsert Conceptual Content-Item Progress
- **Endpoint:** `PUT /api/v1/progress/items/:contentItemId`
- **Auth:** Bearer JWT
- **Path Parameters:** `contentItemId` (`UUID`, required)
- **Request Body:**
```json
{
  "completionPct": 100,
  "state": "COMPLETED"
}
```
  - `completionPct` (`integer`, 0–100, required)
  - `state` (`"IN_PROGRESS" | "COMPLETED"`, optional)
- **Response (`200 OK`):**
```json
{
  "id": "uuid",
  "accountId": "uuid",
  "contentItemId": "uuid",
  "completionPct": 100,
  "state": "COMPLETED",
  "lastAccessedAt": "2026-12-31T10:05:00.000Z",
  "completedAt": "2026-12-31T10:05:00.000Z"
}
```

### 6.3 Get Student Dashboard & Progress Summary
- **Endpoints:** `GET /api/v1/me/dashboard` (alias: `GET /api/v1/me/progress`)
- **Auth:** Bearer JWT
- **Response (`200 OK`):**
```json
{
  "totalChaptersStarted": 5,
  "totalChaptersCompleted": 2,
  "averageAudioCompletionPct": 68,
  "totalListeningSeconds": 5400,
  "recentActivity": [],
  "chapterProgress": []
}
```

---

## 7. Mock & Revision Tests (Assessments)

### 7.1 Start a Test Attempt
- **Endpoint:** `POST /api/v1/tests/:id/attempts`
- **Auth:** Bearer JWT
- **Headers:** `Idempotency-Key: <uuid>` (optional but recommended to prevent double-starts on retry)
- **Path Parameters:** `id` (`UUID`, required) — `testVersionId`
- **Request Body:** None
- **Response (`201 Created`):**
```json
{
  "attemptId": "uuid",
  "testVersionId": "uuid",
  "attemptNumber": 1,
  "status": "IN_PROGRESS",
  "startedAt": "2026-12-31T10:00:00.000Z",
  "expiresAt": "2026-12-31T10:15:00.000Z",
  "questions": [
    {
      "questionVersionId": "uuid",
      "sortOrder": 1,
      "stemEn": "What is the SI unit of electric current?",
      "stemMl": "വൈദ്യുതപ്രവാഹത്തിന്റെ SI യൂണിറ്റ് ഏതാണ്?",
      "choices": [
        { "id": "uuid", "label": "A", "textEn": "Ampere", "textMl": "ആമ്പിയർ" }
      ]
    }
  ]
}
```
  > Questions are already randomly shuffled per attempt if `shuffleQuestions` is enabled on the test.

### 7.2 Get Active Attempt State (Resume on App Restart)
- **Endpoint:** `GET /api/v1/attempts/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `attemptId`
- **Response (`200 OK`):** Same structure as `startAttempt`, plus `savedAnswers[]` (`{ questionVersionId, selectedChoiceId, clientSequence }`).

### 7.3 Autosave an Answer
- **Endpoint:** `PUT /api/v1/attempts/:id/answers`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `attemptId`
- **Request Body:**
```json
{
  "questionVersionId": "uuid",
  "selectedChoiceId": "uuid",
  "clientSequence": 1
}
```
  - `selectedChoiceId`: `UUID` or `null` (to clear selection)
  - `clientSequence`: monotonically increasing integer (`>= 0`) to prevent stale out-of-order overwrites.
- **Response (`200 OK`):** `{ "saved": true, "questionVersionId": "uuid", "selectedChoiceId": "uuid", "clientSequence": 1 }`

### 7.4 Submit & Grade Attempt
- **Endpoint:** `POST /api/v1/attempts/:id/submit`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `attemptId`
- **Request Body:** None
- **Response (`200 OK`):**
```json
{
  "attemptId": "uuid",
  "status": "SUBMITTED",
  "rawScore": 12,
  "maxScore": 15,
  "percentage": 80,
  "passed": true,
  "submittedAt": "2026-12-31T10:12:00.000Z"
}
```

### 7.5 Get Detailed Attempt Result & Explanations
- **Endpoint:** `GET /api/v1/attempts/:id/result`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `attemptId`
- **Response (`200 OK`):** Score summary + per-question breakdown (`questionVersionId`, `selectedChoiceId`, `correctChoiceId`, `isCorrect`, `explanationEn`, `explanationMl`).

### 7.6 List My Past Attempts
- **Endpoint:** `GET /api/v1/me/attempts`
- **Auth:** Bearer JWT
- **Response (`200 OK`):**
```json
[
  {
    "id": "uuid",
    "testVersionId": "uuid",
    "attemptNumber": 1,
    "status": "SUBMITTED",
    "startedAt": "2026-12-31T10:00:00.000Z",
    "submittedAt": "2026-12-31T10:12:00.000Z",
    "result": { "rawScore": 12, "maxScore": 15, "percentage": 80, "passed": true }
  }
]
```

---

## 8. Personalized Daily GK

### 8.1 List Daily GK Feed
- **Endpoint:** `GET /api/v1/gk`
- **Auth:** Bearer JWT
- **Query Parameters:**
  - `category` (`string`, optional — e.g. `"Science"`)
  - `date` (`YYYY-MM-DD`, optional — filter for a specific day)
  - `personalized` (`"true" | "false"`, optional, default `"true"` — filters by the student's `profile.interests` and `publishedDate <= today`)
  - `limit` (`integer`, optional)
  - `cursor` (`string`, optional — pagination cursor)
- **Response (`200 OK`):**
```json
{
  "items": [
    {
      "id": "uuid",
      "category": "Space",
      "titleEn": "ISRO Gaganyaan Update",
      "titleMl": "ഐ.എസ്.ആർ.ഒ ഗഗൻയാൻ അപ്‌ഡേറ്റ്",
      "bodyEn": "...",
      "bodyMl": "...",
      "publishedDate": "2026-12-31",
      "publishedAt": "2026-12-31T00:00:00.000Z"
    }
  ],
  "nextCursor": null
}
```

### 8.2 Get Single GK Article
- **Endpoint:** `GET /api/v1/gk/:id`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required)
- **Response (`200 OK`):** Single GK item object.

---

## 9. Plans, Campaigns, Entitlements & Billing

### 9.1 Get Plan Catalog (Free Campaign vs. Paid Mode)
- **Endpoint:** `GET /api/v1/plans/catalog`
- **Auth:** Public
- **Query Parameters:**
  - `classLevelId` (`UUID`, optional)
  - `at` (`ISO-8601 datetime`, optional — defaults to server current time)
- **Response (`200 OK` — Free Campaign Active):**
```json
{
  "mode": "FREE_ACCESS",
  "evaluatedAt": "2026-12-31T10:00:00.000Z",
  "amountMinor": 0,
  "currency": "INR",
  "campaignCode": "CLASS10_FREE_2026",
  "accessUntil": "2027-04-01T00:00:00.000Z",
  "requiresPayment": false,
  "checkoutAvailable": false,
  "plans": []
}
```
- **Response (`200 OK` — Paid Mode):**
```json
{
  "mode": "PAID",
  "evaluatedAt": "2026-12-31T10:00:00.000Z",
  "currency": "INR",
  "requiresPayment": true,
  "checkoutAvailable": true,
  "plans": [
    {
      "priceId": "uuid",
      "planId": "uuid",
      "sku": "CLASS10_COMBO",
      "nameEn": "Class 10 Full Access",
      "nameMl": "ക്ലാസ് 10 സമ്പൂർണ്ണ പാക്കേജ്",
      "kind": "COMBO",
      "scopeType": "SINGLE_CLASS",
      "listAmountMinor": 199900,
      "saleAmountMinor": 99900,
      "currency": "INR",
      "effectiveFrom": "2026-04-01T00:00:00.000Z",
      "effectiveTo": null,
      "validityMode": "ACADEMIC_CYCLE",
      "durationValue": 1,
      "grants": [
        { "classLevelId": "uuid", "classCode": "CLASS_10", "grade": 10, "track": "CHAPTERS" },
        { "classLevelId": "uuid", "classCode": "CLASS_10", "grade": 10, "track": "REVISION" }
      ]
    }
  ]
}
```
  > All prices are in **minor units (paise)**: `99900` = ₹999.00.

### 9.2 Get My Active Entitlements
- **Endpoint:** `GET /api/v1/me/entitlements`
- **Auth:** Bearer JWT
- **Response (`200 OK`):** Active entitlements list (`type`, `status`, `classLevelId`, `expiresAt`, granted tracks).

### 9.3 Get My Subscriptions
- **Endpoint:** `GET /api/v1/billing/subscription`
- **Auth:** Bearer JWT
- **Response (`200 OK`):** Array of `Subscription` objects with nested `plan`.

### 9.4 Verify or Restore Store Purchase
- **Endpoints:** `POST /api/v1/billing/purchases/verify` & `POST /api/v1/billing/purchases/restore`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{
  "provider": "GOOGLE_PLAY",
  "receiptToken": "store-purchase-token-string",
  "storeProductId": "tudio_class10_combo"
}
```
- **Response (`201 Created`):** Verified subscription + activated entitlement summary.

### 9.5 Enroll in Class / Change Stream
- **Enroll:** `POST /api/v1/me/enrollments` — Body: `{ "classLevelId": "uuid", "streamId": "uuid" }` (`streamId` optional) → `201 Created` (`Enrollment` object).
- **Change Stream:** `PATCH /api/v1/me/enrollments/:id/stream` — Path: `id` (enrollment UUID), Body: `{ "streamId": "uuid" }` → `200 OK` (updated `Enrollment`).

---

## 10. Offline Download Grants

### 10.1 Issue Offline Download Grant
- **Endpoint:** `POST /api/v1/media/:id/offline-grants`
- **Auth:** Bearer JWT
- **Path Parameters:** `id` (`UUID`, required) — `mediaAssetId`
- **Request Body:** None
- **Response (`201 Created`):**
```json
{
  "grantId": "uuid",
  "mediaVersionId": "uuid",
  "checksumSha256": "hex-sha256",
  "manifestHash": "hex-sha256",
  "protectionMode": "METADATA_ONLY",
  "expiresAt": "2027-01-30T10:00:00.000Z",
  "downloadUrl": "https://media.tudiolearning.com/published/...",
  "downloadToken": "eyJhbGciOi...",
  "downloadTokenExpiresInSeconds": 120
}
```

### 10.2 Get / Renew / Revoke Offline Grant
- `GET /api/v1/offline-grants/:id` → `200 OK` (`OfflineGrant` record)
- `POST /api/v1/offline-grants/:id/renew` → `200 OK` (extended `expiresAt`)
- `DELETE /api/v1/offline-grants/:id` → `204 No Content`

---

## 11. Push Notifications & In-App Inbox

### 11.1 Register / Remove FCM Device Token
- **Register:** `POST /api/v1/me/push-devices` — Body: `{ "fcmToken": "fcm-token-16-to-512-chars", "platform": "android" }` → `201 Created` (`{ id, platform, isActive, updatedAt }`).
- **Remove:** `DELETE /api/v1/me/push-devices/:id` → `204 No Content`.

### 11.2 Get & Update Notification Preferences
- **Get:** `GET /api/v1/me/notification-preferences` → `200 OK`
- **Update:** `PATCH /api/v1/me/notification-preferences`
  - **Request Body (all optional):**
  ```json
  {
    "studyReminders": true,
    "testAlerts": true,
    "announcements": true,
    "quietHoursStart": "22:00",
    "quietHoursEnd": "07:00"
  }
  ```
  - **Response (`200 OK`):** Updated `NotificationPreference` record.

### 11.3 List & Mark In-App Notifications Read
- **List:** `GET /api/v1/me/notifications?limit=50` (limit 1–100) → `200 OK`:
```json
[
  { "id": "uuid", "logicalDeliveryId": "uuid", "campaignKey": "DAILY_REMINDER", "status": "DELIVERED", "expiresAt": null, "createdAt": "2026-12-31T08:00:00.000Z" }
]
```
- **Mark One Read:** `PATCH /api/v1/me/notifications/:id/read` → `200 OK`: `{ "id": "uuid", "status": "READ" }`
- **Mark All Read:** `POST /api/v1/me/notifications/read-all` → `200 OK`: `{ "updatedCount": 4 }`

---

## 12. Account Deletion & Crash Telemetry

### 12.1 Authenticated Account Deletion
- **Request Deletion:** `POST /api/v1/me/deletion-requests` — Body: `{ "reason": "Optional reason (max 500 chars)" }` → `202 Accepted` (`{ id, status: "SCHEDULED", requestedAt, deadlineAt }`).
- **List Requests:** `GET /api/v1/me/deletion-requests` → `200 OK` (array of deletion requests).
- **Cancel Request:** `DELETE /api/v1/me/deletion-requests/:id` → `200 OK` (cancelled request).

### 12.2 Public Web/Pre-Login Account Deletion
- `POST /api/v1/account-deletion/request` — Body: `{ "phone": "+919876543210" }` → `200 OK` (`{ challengeId, expiresInSeconds, resendAfterSeconds }`)
- `POST /api/v1/account-deletion/verify` — Body: `{ "challengeId": "uuid", "phone": "+919876543210", "code": "123456", "reason": "optional" }` → `202 Accepted` (`{ deletionRequestId, status, proofToken, deadlineAt }`)
- `GET /api/v1/account-deletion/status` — Header: `X-Deletion-Proof-Token: <proofToken>` → `200 OK` (`{ id, status, requestedAt, deadlineAt, completedAt }`)

### 12.3 Crash & Error Telemetry Reporting
- **Endpoint:** `POST /api/v1/telemetry/crashes`
- **Auth:** Public (works both before and after login; include `accountId` when logged in)
- **Request Body:**
```json
{
  "accountId": "uuid-or-omit-if-logged-out",
  "platform": "android",
  "appVersion": "1.0.0",
  "osVersion": "Android 14",
  "deviceModel": "Samsung SM-A546E",
  "screen": "/chapter/audio-player",
  "errorType": "PlayerException",
  "errorMessage": "Source error: 403 Forbidden",
  "stackTrace": "#0 AudioPlayer.setUrl (package:just_audio/...)",
  "fatal": true
}
```
  - Required: `platform` (2–30 chars), `appVersion` (1–40 chars), `errorMessage` (1–2000 chars).
  - Optional: `accountId`, `osVersion` (max 60), `deviceModel` (max 120), `screen` (max 120), `errorType` (max 120), `stackTrace` (max 10000), `fatal` (`boolean`, default `true`).
- **Response (`202 Accepted`):**
```json
{
  "accepted": true,
  "crashId": "uuid",
  "createdAt": "2026-12-31T10:00:00.000Z"
}
```

---

## 13. Help & Support Tickets (`/profile/support`)

All endpoints require `Authorization: Bearer <accessToken>`.

### 13.1 Raise a Support Ticket
- **Endpoint:** `POST /api/v1/support/tickets`
- **Auth:** Bearer JWT
- **Request Body:**
```json
{
  "category": "AUDIO_PLAYBACK",
  "priority": "MEDIUM",
  "subject": "Audio stops after 2 minutes in Physics Ch 1",
  "description": "Whenever I lock my phone screen, the audio pauses and does not resume.",
  "appVersion": "1.0.0",
  "deviceInfo": "Samsung Galaxy A54 · Android 14"
}
```
  - `subject` (`string`, 3–160 chars, required)
  - `description` (`string`, 5–4000 chars, required)
  - `category` (`SupportTicketCategory`, optional, default `"OTHER"`)
  - `priority` (`SupportTicketPriority`, optional, default `"MEDIUM"`)
  - `appVersion` (`string`, max 64, optional), `deviceInfo` (`string`, max 200, optional)
- **Response (`201 Created`):**
```json
{
  "id": "uuid",
  "ticketNumber": "TUD-8K3F2A1B",
  "accountId": "uuid",
  "assignedStaffId": null,
  "category": "AUDIO_PLAYBACK",
  "priority": "MEDIUM",
  "status": "OPEN",
  "subject": "Audio stops after 2 minutes in Physics Ch 1",
  "description": "Whenever I lock my phone screen, the audio pauses and does not resume.",
  "appVersion": "1.0.0",
  "deviceInfo": "Samsung Galaxy A54 · Android 14",
  "resolutionNote": null,
  "resolvedAt": null,
  "closedAt": null,
  "createdAt": "2026-12-31T10:00:00.000Z",
  "updatedAt": "2026-12-31T10:00:00.000Z"
}
```

### 13.2 List My Support Tickets
- **Endpoint:** `GET /api/v1/support/tickets`
- **Auth:** Bearer JWT
- **Query Parameters:**
  - `status` (`SupportTicketStatus`, optional — e.g. `?status=OPEN`)
- **Response (`200 OK`):**
```json
{
  "items": [
    {
      "id": "uuid",
      "ticketNumber": "TUD-8K3F2A1B",
      "category": "AUDIO_PLAYBACK",
      "priority": "MEDIUM",
      "status": "IN_PROGRESS",
      "subject": "Audio stops after 2 minutes in Physics Ch 1",
      "description": "Whenever I lock my phone screen...",
      "resolutionNote": null,
      "messageCount": 2,
      "resolvedAt": null,
      "closedAt": null,
      "createdAt": "2026-12-31T10:00:00.000Z",
      "updatedAt": "2026-12-31T10:15:00.000Z"
    }
  ]
}
```

### 13.3 Get Support Ticket Detail & Conversation Thread
- **Endpoint:** `GET /api/v1/support/tickets/:ticketId`
- **Auth:** Bearer JWT
- **Path Parameters:** `ticketId` (`UUID`, required)
- **Response (`200 OK`):**
```json
{
  "id": "uuid",
  "ticketNumber": "TUD-8K3F2A1B",
  "category": "AUDIO_PLAYBACK",
  "priority": "MEDIUM",
  "status": "WAITING_ON_STUDENT",
  "subject": "Audio stops after 2 minutes in Physics Ch 1",
  "description": "Whenever I lock my phone screen...",
  "resolutionNote": null,
  "createdAt": "2026-12-31T10:00:00.000Z",
  "updatedAt": "2026-12-31T10:15:00.000Z",
  "messages": [
    {
      "id": "uuid",
      "ticketId": "uuid",
      "senderType": "STAFF",
      "senderId": "uuid",
      "senderName": "Tudio Support",
      "body": "Please disable battery optimization for Tudio in Android Settings and let us know if that resolves it.",
      "isInternalNote": false,
      "createdAt": "2026-12-31T10:15:00.000Z"
    }
  ]
}
```
  > Internal staff notes (`isInternalNote: true`) are filtered out automatically on the server.

### 13.4 Reply to a Support Ticket
- **Endpoint:** `POST /api/v1/support/tickets/:ticketId/messages`
- **Auth:** Bearer JWT
- **Path Parameters:** `ticketId` (`UUID`, required)
- **Request Body:**
```json
{
  "body": "I disabled battery optimization and it works smoothly now, thank you!"
}
```
  - `body` (`string`, 1–4000 chars, required)
  - Note: Replying to a `WAITING_ON_STUDENT` or `RESOLVED` ticket automatically reopens it to `OPEN`. Replying to a `CLOSED` ticket returns `409 Conflict` (`TICKET_CLOSED`).
- **Response (`201 Created`):** Created `SupportTicketMessage` object.

### 13.5 Close My Support Ticket
- **Endpoint:** `POST /api/v1/support/tickets/:ticketId/close`
- **Auth:** Bearer JWT
- **Path Parameters:** `ticketId` (`UUID`, required)
- **Request Body:** None
- **Response (`200 OK`):** Updated `SupportTicket` object with `status: "CLOSED"` and `closedAt` timestamp.

---

## 14. Flutter `tudio-app` Integration Checklist
Replace the existing local `draft_*_repository.dart` implementations with live `DioClient` calls targeting `https://api-stg.tudiolearning.com`:
1. `AuthRepository` → Section 2 (`otp/request`, `otp/verify`, `refresh`, `logout`, `me/devices`)
2. `ProfileRepository` → Section 1 & 3 (`reference/*`, `GET/PATCH /api/v1/me`)
3. `CatalogRepository` & `RevisionRepository` → Section 4 (`catalog`, `subjects/:id/chapters`, `chapters/:id`, `subjects/:id/revision`, `search`)
4. `AudioPlayerService` & `NotesRepository` → Section 5 (`playback-sessions`, `heartbeat`, `token`, `media/:id/notes`)
5. `ProgressSyncService` → Section 6 (`progress/events`, `progress/items/:id`, `me/dashboard`)
6. `AssessmentRepository` → Section 7 (`tests/:id/attempts`, `answers`, `submit`, `result`)
7. `DailyGkRepository` → Section 8 (`GET /api/v1/gk`)
8. `BillingRepository` → Section 9 (`plans/catalog`, `me/entitlements`, `billing/purchases/verify`)
9. `CrashReporter` (`FlutterError.onError` + `PlatformDispatcher.instance.onError`) → Section 12.3 (`POST /api/v1/telemetry/crashes`)
10. `HelpSupportScreen` (`/profile/support`) → Section 13 (`POST/GET /api/v1/support/tickets`, replies, close)
