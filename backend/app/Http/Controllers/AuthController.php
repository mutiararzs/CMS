<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    private const EMAIL_TERDAFTAR =
        'Email sudah terdaftar. Silakan gunakan email lain atau login menggunakan akun Anda.';

    private const AKUN_DIHAPUS =
        'Akun tidak ditemukan. Silakan daftar terlebih dahulu untuk melanjutkan.';

    public function register(Request $request)
    {
        // Samakan format email (tanpa spasi di tepi, huruf kecil)
        // sebelum divalidasi dan disimpan.
        if (is_string($request->input('email'))) {
            $request->merge([
                'email' => Str::lower(trim($request->input('email'))),
            ]);
        }

        $data = $request->validate([
            'name'       => 'required|string|max:255',
            'email'      => 'required|email|unique:users',
            'password'   => 'required|min:6',
            'birth_date' => 'required|date',
        ], [
            'email.unique' => self::EMAIL_TERDAFTAR,
        ]);

        try {
            $user = User::create([
                'name'       => $data['name'],
                'email'      => $data['email'],
                'password'   => Hash::make($data['password']),
                'birth_date' => $data['birth_date'],
            ]);
        } catch (UniqueConstraintViolationException $e) {
            // Pendaftaran ganda di waktu bersamaan: tetap balas sebagai error validasi.
            throw ValidationException::withMessages([
                'email' => [self::EMAIL_TERDAFTAR],
            ]);
        }

        return response()->json([
            'user'  => $user,
            'token' => $user->createToken('mobile')->plainTextToken,
        ], 201);
    }

    public function login(Request $request)
    {
        $data = $request->validate([
            'email'    => 'required|email',
            'password' => 'required',
        ]);

        $email = Str::lower(trim($data['email']));

        // Akun aktif selalu diperiksa lebih dulu. Cadangan LOWER() untuk akun
        // yang tersimpan dengan huruf besar.
        $user = User::where('email', $data['email'])->first()
            ?? User::whereRaw('LOWER(email) = ?', [$email])->first();

        if (!$user && DB::table('deleted_accounts')->where('email', $email)->exists()) {
            return response()->json([
                'code'    => 'ACCOUNT_DELETED',
                'message' => self::AKUN_DIHAPUS,
            ], 403);
        }

        if (!$user || !Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'Email atau password salah'], 401);
        }

        return response()->json([
            'user'  => $user,
            'token' => $user->createToken('mobile')->plainTextToken,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();
        return response()->json(['message' => 'Logout berhasil']);
    }
}