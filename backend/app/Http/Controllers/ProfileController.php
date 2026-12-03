<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function update(Request $request)
    {
        $data = $request->validate([
            'name'       => 'required|string|max:255',
            'birth_date' => 'nullable|date',
            'phone'      => 'nullable|string|max:20',
            'school'     => 'nullable|string|max:255',
            'level'      => 'nullable|in:SMA,SMK,MA',
            'class_name' => 'nullable|string|max:20',
            'city'       => 'nullable|string|max:255',
        ]);

        $user = $request->user();
        $user->update($data);

        return response()->json($user);
    }
}
