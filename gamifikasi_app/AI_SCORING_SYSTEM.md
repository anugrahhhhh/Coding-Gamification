# AI-Powered Intelligent Scoring System

Sistem gamifikasi aplikasi sekarang dilengkapi dengan AI-powered intelligent scoring yang menganalisis jawaban siswa secara otomatis dan memberikan poin berdasarkan akurasi jawaban.

## 🎯 Fitur Utama

### 1. **Intelligent Answer Analysis (AIAnalysisService)**
Sistem AI menganalisis jawaban siswa menggunakan 4 metode:

- **Exact Match**: Pencocokan jawaban yang sempurna (case-insensitive)
- **Keyword Match**: Pencocokkan kata kunci penting dalam jawaban
- **Similarity Analysis**: Analisis kesamaan teks menggunakan Levenshtein Distance
- **Structural Match**: Pencocokkan struktur/format jawaban

Setiap metode berkontribusi 25% terhadap nilai AI Score akhir (0-1).

### 2. **Threshold-Based Scoring System**

Sistem poin yang adil berdasarkan tingkat akurasi:

```
Akurasi > 80%        → Poin Penuh (100% dari max points)
Akurasi 10% - 80%    → Poin Sebagian (Proporsional dengan akurasi)
Akurasi < 10%        → 0 Poin (Tidak ada poin)
```

**Contoh:**
- Soal bernilai 100 poin
  - Akurasi 95% → 100 poin diberikan ✓
  - Akurasi 75% → 75 poin diberikan
  - Akurasi 45% → 45 poin diberikan
  - Akurasi 8% → 0 poin

### 3. **Detailed Feedback dengan Emoji Indicator**

Setiap submission mendapatkan feedback terperinci:

| Akurasi | Level | Feedback |
|---------|-------|----------|
| ≥ 95% | Sempurna | 🌟 Jawaban sangat akurat. Poin penuh diberikan! |
| 80-95% | Baik | 👍 Hampir sempurna. Poin penuh diberikan! |
| 70-80% | Cukup Baik | 📊 Ada beberapa bagian yang perlu diperbaiki. Poin sebagian diberikan. |
| 50-70% | Cukup | 📝 Perbaiki beberapa konsep. Poin sebagian diberikan. |
| 10-50% | Kurang | ⚠️ Perbaiki pemahaman dasar. Poin minimal diberikan. |
| < 10% | Kurang Memuaskan | ❌ Tidak memenuhi standar minimum. Coba ulang. |

### 4. **Activity Types Supported**

#### Tantangan (Challenges)
- AI menganalisis jawaban essay/open-ended
- Setiap submission dicatat dalam activity history
- Poin diakumulasi ke total user points

#### Kompetisi (Competitions)
- Mendukung submission dengan AI analysis
- Scoring menggunakan sistem yang sama
- Untuk kompetisi berbasis soal

#### Cerdas Cermat (Live Quizzes)
- Multiple choice: Scoring biner (benar/salah)
- Essay questions: AI analysis untuk essay questions
- Tracking akurasi dan performa real-time

## 📊 Architecture

### Services

#### `AIAnalysisService`
- `analyzeAnswer()` - Analisis jawaban menggunakan AI
- `calculatePoints()` - Kalkulasi poin berdasarkan threshold
- `generateFeedback()` - Generate feedback dengan emoji indicator

#### `ScoringService`
- Unified scoring untuk semua activity types
- Integrated dengan AuthService untuk update points
- Support untuk challenges, competitions, dan live quizzes

#### `ActivityHistoryService`
- Recording semua aktivitas siswa
- Point breakdown by category
- User activity stats dan leaderboard

#### `SubmissionService`
- Handle submission dari challenges
- Terintegrasi dengan AI analysis
- Auto-record activity history

### Models

#### `ActivityHistoryModel`
- Track setiap submission dengan:
  - AI Score
  - Points Earned
  - Feedback
  - Timestamp
  - Metadata (challengeId, activityType, dll)

#### `UserActivityStats`
- Aggregate data dari activity history
- Calculate total points by category
- Calculate average accuracy

## 💾 Database Schema

### Collections

#### `activityHistory`
```json
{
  "id": "uuid",
  "userId": "user_id",
  "activityType": "challenge_submission",
  "activityName": "Pengumpulan Tantangan",
  "category": "Tantangan",
  "aiScore": 0.85,
  "pointsEarned": 85,
  "submittedAt": "2025-12-08T15:33:44Z",
  "feedback": "Baik! 👍 Jawaban Anda hampir sempurna (85%). Poin penuh diberikan!",
  "metadata": {
    "challengeId": "challenge_id",
    "submissionId": "submission_id"
  }
}
```

#### `submissions` (Updated)
Sudah menggunakan AI score dan points dengan threshold baru

#### `users`
- `totalPoints` field di-update dengan FieldValue.increment()
- Accumulates points dari semua activity types

## 🎓 Scoring Examples

### Challenge: "Jelaskan Konsep OOP"
Max Points: 100

**Student A:**
- Answer: "Konsep yang mengelompokkan data dan method dalam satu unit..."
- AI Analysis: Excellent match dengan expected answer
- AI Score: 0.92 (92%)
- Points Awarded: **100 poin** ✓ (>80%)
- Feedback: "Baik! 👍 Jawaban Anda hampir sempurna (92%). Poin penuh diberikan!"

**Student B:**
- Answer: "OOP adalah konsep pemrograman..."
- AI Analysis: Partial match, beberapa keyword terlewat
- AI Score: 0.65 (65%)
- Points Awarded: **65 poin** (10-80% range)
- Feedback: "Cukup. 📝 Jawaban Anda 65% akurat. Ada beberapa bagian yang perlu diperbaiki. Poin sebagian diberikan."

**Student C:**
- Answer: "Saya tidak tahu"
- AI Analysis: No meaningful match
- AI Score: 0.05 (5%)
- Points Awarded: **0 poin** (<10%)
- Feedback: "Kurang Memuaskan. ❌ Jawaban Anda (5%) tidak memenuhi standar minimum (10%). Coba ulang dengan pemahaman lebih mendalam."

## 📈 Point Accumulation

Semua points dari berbagai aktivitas otomatis terakumulasi:

```
Total User Points = ∑ (Challenge Points + Competition Points + Quiz Points)
```

### Activity History Tracking

Setiap aktivitas dicatat dengan detail:
- Akurasi jawaban
- Poin yang diperoleh
- Feedback dari AI
- Timestamp
- Category breakdown

### User Dashboard Stats

Siswa bisa melihat:
- Total points earned
- Average accuracy
- Points breakdown by category (Tantangan, Kompetisi, Cerdas Cermat)
- Activity history dengan detail

## 🔧 Usage Examples

### Challenge Submission

Otomatis menggunakan AI analysis:

```dart
final submissionProvider = context.read<SubmissionProvider>();
final success = await submissionProvider.submitChallenge(
  challengeId: challenge.id,
  userId: user.uid,
  answer: userAnswer,
  expectedAnswer: challenge.expectedAnswer,
  maxPoints: challenge.pointsValue,
);
// AI automatically analyzes dan memberikan poin + feedback
```

### Activity History Retrieval

```dart
final activityService = ActivityHistoryService();
final stats = await activityService.getUserActivityStats(userId);

// Get points breakdown
final pointsByCategory = stats.pointsByCategory;
// {'Tantangan': 450, 'Kompetisi': 200, 'Cerdas Cermat': 150}

// Get average accuracy
final avgAccuracy = stats.getAverageAccuracyPercentage(); // 78%
```

## 🎯 Scoring Thresholds Configuration

Semua threshold dapat dikonfigurasi di `AIAnalysisService.calculatePoints()`:

```dart
if (percentage > 80) {
  return maxPoints; // Full points
} else if (percentage >= 10) {
  return ((aiScore * maxPoints) / 1.0).round(); // Proportional
} else {
  return 0; // No points
}
```

## 📋 Audit Trail

Semua scoring decisions tercatat dengan:
- AI Score calculation details
- Feedback yang diberikan
- Points earned
- Timestamp
- User information

Memastikan transparency dan accountability dalam system.

## 🚀 Future Enhancements

Potential improvements:
1. Machine Learning untuk improve answer analysis
2. Custom rubric per challenge type
3. Peer review dengan AI assistance
4. Real-time accuracy prediction
5. Personalized learning recommendations based on weakness areas
6. Group submission dengan scoring aggregation

---

**Last Updated:** December 8, 2025
**Version:** 1.0
