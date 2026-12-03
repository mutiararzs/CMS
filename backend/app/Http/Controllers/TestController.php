<?php

namespace App\Http\Controllers;

use App\Models\TestResult;
use App\Services\CabinNetScorer;
use Illuminate\Http\Request;

class TestController extends Controller
{
        public function questions()
    {
        $items = collect(config('cabinnet.items'))
            ->map(fn ($text, $i) => ['no' => $i + 1, 'text' => $text])
            ->values();

        return response()->json($items);
    }

    public function submit(Request $request, CabinNetScorer $scorer)
    {
        $data = $request->validate([
            'answers' => ['required', 'array', 'size:60', function ($attr, $value, $fail) {
                if (!array_is_list($value)) {
                    $fail('Format jawaban tidak valid.');
                }
            }],
            'answers.*' => 'required|integer|between:1,5',
        ]);

        $answers = array_map('intval', $data['answers']);

        $saved = TestResult::create([
            'user_id' => $request->user()->id,
            'answers' => $answers,
            'result'  => $scorer->score($answers),
        ]);

        return response()->json($this->format($saved), 201);
    }

    public function results(Request $request)
    {
        $rows = TestResult::where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get();

        return response()->json($rows->map(fn ($r) => $this->format($r)));
    }

    private function format(TestResult $r): array
    {
        return ['id' => $r->id, 'created_at' => $r->created_at->toIso8601String()] + $r->result;
    }
}