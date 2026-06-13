<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\ExamResult;
use App\Models\Ticket;
use App\Models\Question;
use App\Models\UserProgress;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class ExamController extends Controller
{
    /**
     * POST /api/exam/start
     * Imtihon boshlash (mock exam - 20 ta tasodifiy savol)
     */
    public function start(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'ticket_id' => 'nullable|exists:tickets,id',
            'exam_type' => 'required|in:practice,mock_exam,marathon',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        $lang = $request->header('Accept-Language', 'uz');
        $examType = $request->exam_type;

        if ($examType === 'mock_exam') {
            // Tasodifiy 20 ta savol
            $questions = Question::where('is_active', true)
                ->inRandomOrder()
                ->limit(20)
                ->get();
        } elseif ($examType === 'marathon') {
            // Barcha savollar (700+)
            $questions = Question::where('is_active', true)
                ->inRandomOrder()
                ->get();
        } else {
            // Practice - bilet bo'yicha
            $ticketId = $request->ticket_id;
            if (!$ticketId) {
                return response()->json(['success' => false, 'message' => 'ticket_id kerak'], 422);
            }
            $questions = Question::where('ticket_id', $ticketId)
                ->where('is_active', true)
                ->orderBy('order')
                ->get();
        }

        $formattedQuestions = $questions->map(function ($q) use ($lang) {
            $options = collect($q->options)->map(fn($opt, $idx) => [
                'index' => $idx,
                'text'  => $lang === 'ru' ? $opt['text_ru'] : $opt['text_uz'],
            ])->values();

            return [
                'id'       => $q->id,
                'question' => $lang === 'ru' ? $q->question_ru : $q->question_uz,
                'image'    => $q->image ? asset('storage/' . $q->image) : null,
                'options'  => $options,
                'topic'    => $q->topic,
            ];
        });

        // Imtihon sessiyasini yaratish (ExamResult - pending)
        $examResult = ExamResult::create([
            'user_id'         => Auth::id(),
            'ticket_id'       => $request->ticket_id,
            'exam_type'       => $examType,
            'total_questions' => $questions->count(),
            'started_at'      => now(),
        ]);

        return response()->json([
            'success' => true,
            'data'    => [
                'exam_session_id' => $examResult->id,
                'exam_type'       => $examType,
                'total_questions' => $questions->count(),
                'time_limit'      => $examType === 'mock_exam' ? 20 * 60 : null, // 20 daqiqa
                'questions'       => $formattedQuestions,
            ],
        ]);
    }

    /**
     * POST /api/exam/submit
     * Imtihon javoblarini yuborish va natija olish
     */
    public function submit(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'exam_session_id' => 'required|exists:exam_results,id',
            'answers'         => 'required|array',
            'answers.*.question_id' => 'required|exists:questions,id',
            'answers.*.selected_option' => 'required|integer|min:0|max:3',
            'time_spent'      => 'required|integer|min:0',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        $examResult = ExamResult::where('id', $request->exam_session_id)
            ->where('user_id', Auth::id())
            ->whereNull('finished_at')
            ->firstOrFail();

        $questions = Question::whereIn('id', collect($request->answers)->pluck('question_id'))
            ->get()
            ->keyBy('id');

        $processedAnswers = [];
        $correctCount = 0;
        $wrongCount = 0;

        foreach ($request->answers as $answer) {
            $question = $questions[$answer['question_id']] ?? null;
            if (!$question) continue;

            $isCorrect = $answer['selected_option'] == $question->correct_option;
            if ($isCorrect) $correctCount++;
            else $wrongCount++;

            $processedAnswers[] = [
                'question_id'     => $answer['question_id'],
                'selected_option' => $answer['selected_option'],
                'correct_option'  => $question->correct_option,
                'is_correct'      => $isCorrect,
            ];
        }

        $total = $examResult->total_questions;
        $skipped = $total - count($processedAnswers);
        $scorePercent = $total > 0 ? round(($correctCount / $total) * 100, 2) : 0;
        $passed = $scorePercent >= 85;

        $examResult->update([
            'correct_answers'  => $correctCount,
            'wrong_answers'    => $wrongCount,
            'skipped_answers'  => $skipped,
            'score_percent'    => $scorePercent,
            'time_spent'       => $request->time_spent,
            'passed'           => $passed,
            'answers'          => $processedAnswers,
            'finished_at'      => now(),
        ]);

        // Progress yangilash
        if ($examResult->ticket_id) {
            $this->updateProgress($examResult);
        }

        return response()->json([
            'success' => true,
            'data'    => [
                'exam_result_id'  => $examResult->id,
                'total_questions' => $total,
                'correct_answers' => $correctCount,
                'wrong_answers'   => $wrongCount,
                'skipped_answers' => $skipped,
                'score_percent'   => $scorePercent,
                'passed'          => $passed,
                'time_spent'      => $request->time_spent,
                'pass_threshold'  => 85,
            ],
        ]);
    }

    /**
     * GET /api/exam/results
     * Foydalanuvchi imtihon natijalari tarixi
     */
    public function results(Request $request)
    {
        $results = ExamResult::where('user_id', Auth::id())
            ->whereNotNull('finished_at')
            ->with('ticket')
            ->orderByDesc('created_at')
            ->paginate(20);

        return response()->json([
            'success' => true,
            'data'    => $results->items(),
            'meta'    => [
                'total'        => $results->total(),
                'current_page' => $results->currentPage(),
                'last_page'    => $results->lastPage(),
            ],
        ]);
    }

    /**
     * GET /api/exam/results/{id}
     */
    public function resultDetail($id)
    {
        $result = ExamResult::where('user_id', Auth::id())
            ->with(['ticket', 'ticket.questions'])
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'data'    => $result,
        ]);
    }

    /**
     * GET /api/exam/statistics
     */
    public function statistics()
    {
        $userId = Auth::id();

        $totalExams   = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->count();
        $passedExams  = ExamResult::where('user_id', $userId)->where('passed', true)->count();
        $failedExams  = $totalExams - $passedExams;
        $avgScore     = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->avg('score_percent');
        $bestScore    = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->max('score_percent');
        $totalTime    = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->sum('time_spent');

        return response()->json([
            'success' => true,
            'data'    => [
                'total_exams'   => $totalExams,
                'passed_exams'  => $passedExams,
                'failed_exams'  => $failedExams,
                'pass_rate'     => $totalExams > 0 ? round(($passedExams / $totalExams) * 100, 1) : 0,
                'avg_score'     => round($avgScore ?? 0, 1),
                'best_score'    => round($bestScore ?? 0, 1),
                'total_time'    => $totalTime, // seconds
            ],
        ]);
    }

    private function updateProgress(ExamResult $result): void
    {
        UserProgress::updateOrCreate(
            [
                'user_id'   => $result->user_id,
                'ticket_id' => $result->ticket_id,
            ],
            [
                'total_questions'     => $result->total_questions,
                'answered_questions'  => $result->total_questions - $result->skipped_answers,
                'correct_answers'     => $result->correct_answers,
                'completion_percent'  => $result->score_percent,
                'is_completed'        => $result->passed,
            ]
        );
    }
}
