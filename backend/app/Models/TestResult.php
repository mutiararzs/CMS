<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TestResult extends Model
{
    protected $fillable = ['user_id', 'answers', 'result'];

    protected function casts(): array
    {
        return [
            'answers' => 'array',
            'result'  => 'array',
        ];
    }
}
