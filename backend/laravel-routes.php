<?php

/*
|--------------------------------------------------------------------------
| Route skeleton for the Master Key Academy candidate API
|--------------------------------------------------------------------------
|
| Drop-in starting point for routes/api.php. Paths and HTTP verbs here match
| exactly what the Flutter app calls (lib/src/services/api/api_contract.dart);
| do not rename them. Controller names are suggestions.
|
| The app's API_BASE_URL already ends in /api, so these routes must resolve at
| /api/v1/... — i.e. register this file with the default `api` prefix.
|
| Response shapes, required fields and the closed enum sets are specified in
| API_CONTRACT.md and openapi.yaml. Read those before implementing.
|
*/

use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {

    // ───────────────────────────── Public ─────────────────────────────

    Route::post('auth/login', [AuthController::class, 'login'])
        ->middleware('throttle:10,1');

    Route::get('app/version', [AppVersionController::class, 'show']);

    // ───────────── Authenticated, initial password still pending ─────────────
    // These must stay reachable while password_changed_at is null, otherwise
    // the candidate can never get out of the initial-password screen.

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('auth/initial-password', [AuthController::class, 'setInitialPassword']);
        Route::post('auth/logout', [AuthController::class, 'logout']);
    });

    // ─────────────────── Authenticated + password replaced ───────────────────
    // `password.changed` is the gate that returns
    //   403 { "error": { "code": "PASSWORD_CHANGE_REQUIRED" } }
    // `device.bound` binds X-Device-Id to the account (single-device rule).

    Route::middleware(['auth:sanctum', 'password.changed'])->group(function () {

        Route::get('me', [AuthController::class, 'me']);

        // Candidate
        Route::get('candidate/profile', [ProfileController::class, 'show']);
        Route::patch('candidate/profile', [ProfileController::class, 'update']);
        Route::delete('candidate/sessions/current', [SessionController::class, 'destroy']);
        Route::get('candidate/settings', [SettingsController::class, 'show']);
        Route::patch('candidate/settings', [SettingsController::class, 'update']);
        Route::delete('candidate/account', [AccountController::class, 'destroy']);

        // Verification — `document` is a multipart file part
        Route::get('candidate/verification', [VerificationController::class, 'show']);
        Route::post('candidate/verification/document', [VerificationController::class, 'store']);
        Route::put('candidate/verification/document', [VerificationController::class, 'replace']);

        // Entitlements — the access-control source of truth
        Route::get('candidate/entitlements', [EntitlementController::class, 'index']);

        // Catalog
        Route::get('levels', [LevelController::class, 'index']);
        Route::get('levels/{level}', [LevelController::class, 'show']);
        Route::get('courses', [CourseController::class, 'index']);
        Route::get('candidate/courses', [CourseController::class, 'mine']);
        Route::get('courses/{course}', [CourseController::class, 'show']);
        Route::get('courses/{course}/progress', [CourseProgressController::class, 'show']);
        Route::get('courses/{course}/lectures', [LectureController::class, 'index']);
        Route::get('courses/{course}/lectures/{lecture}', [LectureController::class, 'show']);

        // Playback — the security boundary: entitlement + device + level checks
        Route::post(
            'courses/{course}/lectures/{lecture}/playback-authorizations',
            [PlaybackController::class, 'store']
        );
        Route::get('courses/{course}/lectures/{lecture}/progress', [LectureProgressController::class, 'show']);
        Route::put('courses/{course}/lectures/{lecture}/progress', [LectureProgressController::class, 'update']);

        // Quiz — never expose the correct answer from the `quiz` endpoint
        Route::get('courses/{course}/lectures/{lecture}/quiz', [QuizController::class, 'index']);
        Route::get('courses/{course}/lectures/{lecture}/quiz/attempts', [QuizAttemptController::class, 'index']);
        Route::post('courses/{course}/lectures/{lecture}/quiz/attempts', [QuizAttemptController::class, 'store'])
            ->middleware('throttle:20,1');
        Route::get('courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}', [QuizAttemptController::class, 'show']);

        // Discussion — lecture-scoped questions
        Route::get('courses/{course}/lectures/{lecture}/questions', [LectureQuestionController::class, 'index']);
        Route::post('courses/{course}/lectures/{lecture}/questions', [LectureQuestionController::class, 'store'])
            ->middleware('throttle:30,1');
        Route::post('courses/{course}/lectures/{lecture}/questions/{post}/reports', [PostReportController::class, 'storeForLecture']);

        // Discussion — course-wide conversation
        Route::get('courses/{course}/conversation', [ConversationController::class, 'index']);
        Route::post('courses/{course}/conversation', [ConversationController::class, 'store'])
            ->middleware('throttle:30,1');
        Route::post('courses/{course}/conversation/{post}/reports', [PostReportController::class, 'storeForConversation']);

        // Announcements
        Route::get('courses/{course}/announcements', [CourseAnnouncementController::class, 'index']);
        Route::get('courses/{course}/announcements/{announcement}', [CourseAnnouncementController::class, 'show']);
        Route::get('candidate/announcements', [AnnouncementFeedController::class, 'index']);
        Route::get('candidate/announcements/{announcement}', [AnnouncementFeedController::class, 'show']);

        // Notifications
        Route::get('candidate/notifications', [NotificationController::class, 'index']);
        Route::get('candidate/notifications/{notification}', [NotificationController::class, 'show']);
        Route::patch('candidate/notifications/{notification}', [NotificationController::class, 'markRead']);
        Route::get('candidate/notification-preferences', [NotificationPreferenceController::class, 'show']);
        Route::put('candidate/notification-preferences', [NotificationPreferenceController::class, 'update']);
        Route::post('candidate/push-tokens', [PushTokenController::class, 'store']);

        // Device & support
        Route::get('candidate/device', [DeviceController::class, 'show']);
        Route::post('candidate/device-reset-requests', [DeviceResetRequestController::class, 'store']);
        Route::post('candidate/support-requests', [SupportRequestController::class, 'store']);
    });
});

/*
|--------------------------------------------------------------------------
| Implementation reminders
|--------------------------------------------------------------------------
|
| 1. Cast every id to a string in your API Resources:
|
|        'id' => (string) $this->id,
|
|    The Flutter DTOs reject numeric ids.
|
| 2. Paginate with ->paginate() so `meta.current_page`, `meta.last_page` and
|    `meta.total` are present. simplePaginate()/cursorPaginate() break the app.
|    An empty page must still report current_page: 1, last_page: 1, total: 0.
|
| 3. Use 403 — never 401 — for "authenticated but not entitled". A 401 clears
|    the client's token and signs the candidate out.
|
| 4. Errors:
|
|        return response()->json([
|            'message' => 'Change the initial password to continue.',
|            'error'   => ['code' => 'PASSWORD_CHANGE_REQUIRED'],
|        ], 403);
|
| 5. Echo the inbound X-Request-Id back as the x-request-id response header
|    (a global middleware is the easy way) so client logs line up with yours.
|
| 6. DELETE /v1/candidate/account carries a JSON body — read it with
|    $request->input('confirmation'), not from the query string.
|
| 7. Bind X-Device-Id to the account on first use and compare it on every
|    request; report the outcome through GET /v1/candidate/device. A reset is an
|    administrator action — the app deliberately offers no local reset.
|
*/
