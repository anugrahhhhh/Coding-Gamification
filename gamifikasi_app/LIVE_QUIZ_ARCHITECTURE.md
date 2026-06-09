# Live Quiz Feature Architecture

## Overview
Konsep **Cerdas Cermat/Live Quiz** adalah fitur real-time yang memungkinkan guru/admin menjalankan kuis langsung pada saat jam pelajaran dimulai. Siswa dapat mengikuti quiz secara individual atau berkelompok.

## 1. Data Models

### LiveQuizModel
- `id`: Unique identifier untuk quiz
- `title`: Judul quiz
- `description`: Deskripsi quiz
- `createdBy`: ID admin/guru pembuat
- `createdAt`: Waktu pembuatan
- `startTime`: Waktu mulai quiz
- `endTime`: Waktu selesai quiz
- `durationMinutes`: Durasi quiz dalam menit
- `questions`: List dari LiveQuizQuestion
- `isActive`: Status quiz sedang berjalan
- `isPublished`: Status quiz sudah dipublikasikan
- `quizType`: Tipe quiz (multiple_choice, essay, etc)
- `totalPoints`: Total poin yang bisa didapat
- `allowGroupParticipation`: Apakah quiz bisa diikuti grup
- `allowIndividualParticipation`: Apakah quiz bisa diikuti individual
- `classIds`: List kelas yang boleh mengikuti

### LiveQuizQuestion
- `id`: Unique identifier untuk soal
- `question`: Teks pertanyaan
- `questionType`: Tipe pertanyaan (multiple_choice)
- `options`: List pilihan jawaban
- `correctAnswer`: Jawaban yang benar
- `points`: Poin untuk soal ini
- `explanation`: Penjelasan jawaban (optional)

### LiveQuizResponse
- `id`: Unique identifier untuk response
- `quizId`: ID quiz yang diikuti
- `respondentId`: ID siswa/grup yang menjawab
- `respondentName`: Nama siswa/grup
- `respondentType`: 'individual' atau 'group'
- `groupId`: ID grup (jika group participation)
- `responses`: List dari QuestionResponse
- `totalScore`: Total skor yang didapat
- `accuracy`: Akurasi jawaban (0-1)
- `startTime`: Waktu mulai menjawab
- `endTime`: Waktu selesai menjawab
- `timeSpentSeconds`: Total waktu dalam detik
- `isCompleted`: Status jawaban sudah selesai

### QuestionResponse
- `questionId`: ID soal yang dijawab
- `selectedAnswer`: Jawaban yang dipilih
- `isCorrect`: Apakah jawaban benar
- `scoreObtained`: Skor yang didapat
- `timeSpentSeconds`: Waktu mengerjakan soal ini

## 2. Firestore Collections

```
live_quizzes/
  {quizId}
    - title, description, questions, etc

live_quiz_responses/
  {responseId}
    - quizId, respondentId, responses, totalScore, etc

live_quiz_participants/
  {participantId}
    - quizId, userId, groupId, status, joinedAt, etc
```

## 3. Service Layer (LiveQuizService)

### Methods
- `createLiveQuiz(quiz)` - Buat quiz baru
- `updateLiveQuiz(quiz)` - Update quiz
- `publishLiveQuiz(quizId)` - Publish quiz (siswa bisa join)
- `endLiveQuiz(quizId)` - Akhiri quiz (tidak bisa join lagi)
- `getLiveQuiz(quizId)` - Get detail quiz
- `getAllLiveQuizzes()` - Get semua quiz
- `getActiveLiveQuizzes()` - Get quiz yang sedang berjalan
- `submitResponse(response)` - Submit jawaban siswa
- `getQuizResponses(quizId)` - Get semua jawaban untuk quiz
- `getUserResponses(userId)` - Get jawaban user
- `deleteLiveQuiz(quizId)` - Hapus quiz

## 4. Provider (LiveQuizProvider)

State Management untuk Live Quiz
- `liveQuizzes`: List semua quiz
- `activeLiveQuizzes`: List quiz yang aktif
- `selectedQuiz`: Quiz yang sedang dipilih
- `quizResponses`: Response untuk selected quiz
- `isLoading`: Loading state
- `error`: Error message

## 5. Admin Interface

### LiveQuizListScreen
- Display semua quiz yang ada
- Tombol untuk create quiz baru
- Status badge (Aktif/Selesai/Draft)
- Menu popup: Publish, Edit, Akhiri, Hapus

### LiveQuizCreateScreen
- Form untuk membuat quiz baru:
  - Title, Description
  - Tanggal & Waktu mulai/selesai
  - Durasi dalam menit
  - Tipe quiz
  - Total poin
  - Toggle: Allow Individual/Group participation
  - Select classes
- Question builder:
  - Add question dengan soal & pilihan
  - Set poin per soal
  - Edit/Delete question
  - Preview quiz

### LiveQuizDetailScreen
- Display detail quiz
- Show pertanyaan & jawaban
- Real-time results dengan scoring
- List responden dengan score mereka
- Export hasil (PDF/Excel)
- Edit/Delete options

## 6. Student Interface

### LiveQuizAvailableScreen
- Display quiz yang tersedia
- Join button untuk quiz
- Pilih: Individual atau Group
- Timer countdown sebelum quiz dimulai

### LiveQuizTakeScreen
- Display pertanyaan satu per satu (atau semua)
- Multiple choice options
- Timer untuk soal/keseluruhan quiz
- Progress bar
- Submit/Finish button
- Confirmation sebelum submit

### LiveQuizResultScreen
- Display score
- Accuracy percentage
- Comparison dengan class average
- List jawaban & penjelasan
- Button untuk download hasil (PDF)

## 7. Export Functionality

### PDF Export
- Title halaman
- Quiz metadata (tanggal, durasi)
- List pertanyaan dengan jawaban user
- Score & accuracy
- Class ranking

### Excel Export
- Columns: No, Nama, Score, Accuracy, Time Spent, Status
- Summary statistik di atas
- Conditional formatting warna berdasar score
- Pivot table untuk analisis

## 8. Real-time Features

### WebSocket/Realtime Updates
- Quiz status changes (publish, end)
- New responses masuk
- Leaderboard update real-time
- Student join/leave notifications

## 9. Scoring Algorithm

```
totalScore = sum(scoreObtained dari setiap soal)
accuracy = (benarCount / totalQuestion) * 100
```

## 10. Integration dengan Existing System

### Leaderboard
- Live quiz results masuk ke leaderboard
- Update totalPoints untuk user/group

### Points System
- Points dari live quiz ditambah ke user's totalPoints
- Category: "live_quiz"

### Group System
- Grup bisa participate sebagai unit
- Score ditambahkan ke group's totalPoints
- Member score juga tercatat individual

## 11. Security Considerations

### Permissions
- Admin/Teacher: Create, publish, end, view all responses
- Student: View available quiz, take quiz, view own results
- Teacher: View class quiz dan results

### Validation
- Prevent tampering dengan submitted responses
- Server-side validation jawaban
- Prevent duplicate submissions

### Data Encryption
- Questions tidak dilihat before start time
- Answers encrypted in transit
- Results only visible to authorized users

## 12. UI/UX Flow

### Admin Flow
1. Create Quiz → Add Questions → Set Timing → Publish
2. Monitor → View Responses Real-time → End Quiz
3. Generate Reports → Export PDF/Excel

### Student Flow
1. See Available Quiz → Click Join
2. Choose Individual/Group → Ready Screen
3. Take Quiz → Answer Questions → Submit
4. View Results → See Explanation
5. Share/Export Results

## Implementation Priority

1. ✅ Models & Service Layer
2. ✅ Provider
3. 📍 Admin List Screen (In Progress)
4. 🔜 Admin Create/Detail Screens
5. 🔜 Student Interface
6. 🔜 Export Functionality
7. 🔜 Scoring & Results
8. 🔜 Real-time Updates
