<?php

namespace App\Services;

use Google\Client as GoogleClient;
use GuzzleHttp\Client as GuzzleClient;

class FirebaseService
{
    protected $projectId;
    protected $credentialsPath;

    public function __construct()
    {
        $this->projectId = env('FIREBASE_PROJECT_ID');
        $this->credentialsPath = base_path(env('FIREBASE_CREDENTIALS', 'storage/app/firebase-service-account.json'));
    }

    /**
     * إرسال إشعار إلى توكن واحد مع دعم badge count
     *
     * @param string $token
     * @param string $title
     * @param string $body
     * @param array $data
     *        يمكن أن يحتوي على مفتاح 'badge' لتحديد رقم العداد
     */
    public function sendNotification(string $token, string $title, string $body, array $data = [])
    {
        $client = new GuzzleClient();
        $accessToken = $this->getAccessToken();

        // تحويل كل قيمة في data إلى نصوص
        $dataString = [];
        foreach ($data as $key => $value) {
            $dataString[$key] = (string) $value;
        }

        // افتراضيًا badge = 1 إذا لم يتم تمريره
        $badge = isset($data['badge']) ? (int) $data['badge'] : 1;

        $payload = [
            'message' => [
                'token' => $token,
                'notification' => [
                    'title' => $title,
                    'body'  => $body,
                ],
                'data' => $dataString,
                'apns' => [
                    'payload' => [
                        'aps' => [
                            'badge' => $badge,
                            'sound' => 'default',
                        ],
                    ],
                ],
                'android' => [
                    'notification' => [
                        'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                        'sound' => 'default',
                        'channel_id' => 'default_channel',
                    ],
                ],
            ],
        ];

        $response = $client->post(
            "https://fcm.googleapis.com/v1/projects/{$this->projectId}/messages:send",
            [
                'headers' => [
                    'Authorization' => 'Bearer ' . $accessToken,
                    'Content-Type'  => 'application/json',
                ],
                'json' => $payload,
            ]
        );

        return json_decode($response->getBody(), true);
    }

    /**
     * إرسال إشعار لعدة توكنات
     */
    public function sendNotificationToMultiple(array $tokens, string $title, string $body, array $data = [])
    {
        foreach ($tokens as $token) {
            try {
                $this->sendNotification($token, $title, $body, $data);
            } catch (\Exception $e) {
                \Log::error('FCM error for token ' . $token . ': ' . $e->getMessage());
            }
        }
    }

    /**
     * جلب Access Token من Google
     */
    private function getAccessToken()
    {
        $client = new GoogleClient();
        $client->setAuthConfig($this->credentialsPath);
        $client->addScope('https://www.googleapis.com/auth/firebase.messaging');
        $client->refreshTokenWithAssertion();
        return $client->getAccessToken()['access_token'];
    }
}
