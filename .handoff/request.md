# Change Request: Async Meal Scanning (Polling Flow)

## Objective

The backend meal scan endpoint (`POST /meals/scan`) has been converted from **synchronous** (returns full result immediately) to **asynchronous** (returns a `scan_id`, client polls for result). The Flutter app must be updated to match this new contract.

**Before:** `POST /meals/scan` → blocks 5-10s → returns full `MealModel`
**After:** `POST /meals/scan` → returns `scan_id` in <100ms → client polls `GET /meals/scan/{scan_id}/status` until `completed` or `failed`

## Scope

### Files to Modify

| File | Change |
|------|--------|
| `lib/core/network/api_client.dart` | Update `scanMeal()` return type; add `getScanStatus()` method |
| `lib/features/scan/providers/scan_provider.dart` | Replace one-shot scan with submit → poll loop |
| `lib/features/scan/screens/camera_screen.dart` | Update UI to reflect async states (submitting, analyzing) |
| `lib/features/scan/screens/results_screen.dart` | Handle loading-from-poll vs already-loaded states |

### Files to Create

| File | Purpose |
|------|---------|
| `lib/shared/models/scan_status_model.dart` | Data classes for `ScanSubmitResponse` and `ScanStatusResponse` |

## Requirements

### 1. New Data Models (`scan_status_model.dart`)

Create two model classes matching the backend response:

```dart
// POST /meals/scan → 201 response
class ScanSubmitResponse {
  final String scanId;
  final String status;    // always "pending"
  final String pollUrl;
}

// GET /meals/scan/{scan_id}/status → 200 response
class ScanStatusResponse {
  final String scanId;
  final String status;    // "pending" | "processing" | "completed" | "failed"
  final String? mealId;
  final MealModel? result;   // populated when status == "completed"
  final Map<String, dynamic>? error;  // populated when status == "failed"
}
```

Both must have `fromJson` factory constructors that handle the Swaq API envelope (`data` field).

### 2. API Client Changes (`api_client.dart`)

**Modify `scanMeal()`:**
- Keep the same request format (multipart with `image` + `meal_type`)
- Change return type from `Map<String, dynamic>` to `ScanSubmitResponse`
- Expect **201** status code (not 200)

**Add `getScanStatus(String scanId)`:**
- `GET /meals/scan/{scanId}/status`
- Returns `ScanStatusResponse`
- Standard `_unwrap` envelope handling

### 3. Scan Provider Changes (`scan_provider.dart`)

**Update `ScanStatus` enum:**
```
idle → submitting → polling → success → error
```

**Update `ScanState`:**
- Add `scanId` field (String?)
- Keep existing `meal`, `error`, `imageFile`, `mealType` fields

**Rewrite `scan(File imageFile)` method:**
1. Set state to `submitting`
2. Call `_api.scanMeal(...)` → get `ScanSubmitResponse`
3. Store `scanId` in state
4. Set state to `polling`
5. Start polling loop:
   - Call `_api.getScanStatus(scanId)` every **1.5 seconds**
   - If `status == "completed"` → parse `result` into `MealModel`, set state to `success`
   - If `status == "failed"` → extract error message, set state to `error`
   - If `status == "pending"` or `"processing"` → continue polling
   - **Max 60 polls (90 seconds timeout)** → set error "Scan timed out"
   - If provider is disposed during polling → stop polling (check `mounted`)

### 4. Camera Screen Changes (`camera_screen.dart`)

**Update `_startScan()`:**
- Listen to `scanProvider` state changes reactively (already does via `ref.read`)
- After calling `scan()`, check final state for `success` or `error`

**Update loading overlay:**
- When `submitting` → show "Uploading photo..."
- When `polling` → show "Analyzing your meal..." with a subtle animation/progress
- Consider showing elapsed time or a pulsing indicator

### 5. Results Screen Changes (`results_screen.dart`)

- No structural changes needed — it already reads `MealModel` from `scanProvider`
- The `MealModel` will now come from `ScanStatusResponse.result` instead of directly from scan response
- Ensure `result` field in `ScanStatusResponse` maps correctly to existing `MealModel.fromJson()`

## Backend API Contract

### POST `/api/v1/meals/scan` → 201

**Request:** (unchanged)
```
Content-Type: multipart/form-data
image: <binary>
meal_type: "breakfast" | "lunch" | "dinner" | "snack"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "scan_id": "uuid",
    "status": "pending",
    "poll_url": "/api/v1/meals/scan/{scan_id}/status"
  }
}
```

### GET `/api/v1/meals/scan/{scan_id}/status` → 200

**Response (pending/processing):**
```json
{
  "success": true,
  "data": {
    "scan_id": "uuid",
    "status": "processing",
    "meal_id": null,
    "result": null,
    "error": null
  }
}
```

**Response (completed):**
```json
{
  "success": true,
  "data": {
    "scan_id": "uuid",
    "status": "completed",
    "meal_id": "uuid",
    "result": {
      "meal_id": "uuid",
      "meal_type": "lunch",
      "image_url": "https://...",
      "food_items": [...],
      "total_calories": 450.5,
      "total_protein_g": 25.0,
      "total_carbs_g": 45.0,
      "total_fat_g": 15.0,
      "total_fiber_g": 3.5,
      "vitamins_summary": [...],
      "minerals_summary": [...],
      "ai_provider": "gemini",
      "ai_model": "gemini-2.0-flash",
      "analyzed_at": "2026-03-06T12:30:00Z",
      "recommendations": [...]
    },
    "error": null
  }
}
```

**Response (failed):**
```json
{
  "success": true,
  "data": {
    "scan_id": "uuid",
    "status": "failed",
    "meal_id": null,
    "result": null,
    "error": {
      "code": "MEAL_SCAN_FAILED",
      "message": "Could not identify any food items in the image."
    }
  }
}
```

## Database Changes

None — frontend only.

## Test Requirements

- Unit test: `ScanSubmitResponse.fromJson()` parses correctly
- Unit test: `ScanStatusResponse.fromJson()` parses all 4 statuses (pending, processing, completed, failed)
- Unit test: `ScanStatusResponse.fromJson()` with `result` field correctly produces `MealModel`
- Widget test: Camera screen shows "Uploading..." during `submitting` state
- Widget test: Camera screen shows "Analyzing..." during `polling` state
- Widget test: Camera screen navigates to results on `success`
- Widget test: Camera screen shows error snackbar on `error`

## Constraints

- Must use existing Riverpod `StateNotifier` pattern (not switch to AsyncNotifier)
- Must use existing `ApiClient` with Dio — no new HTTP packages
- Polling interval: 1.5 seconds (not faster, to avoid rate limiting)
- Max poll duration: 90 seconds before timeout error
- Must cancel polling if user navigates away (dispose safety)
- Must handle token refresh during polling (Dio interceptor already handles this)
- Keep all existing model fields — `MealModel` and `MealFoodItem` are unchanged
- Follow existing code style: DM Sans font, SwaqColors palette, existing widget patterns

## Out of Scope

- Backend changes (already done)
- WebSocket/SSE real-time updates (polling is sufficient for MVP)
- Retry logic for failed scans (user can manually rescan)
- Offline queue / background upload
- Push notifications when scan completes
- Progress percentage from backend (not supported — only status strings)
