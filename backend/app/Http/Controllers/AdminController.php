<?php

namespace App\Http\Controllers;

use App\Models\TestResult;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AdminController extends Controller
{
    public function login(Request $request)
    {
        $data = $request->validate(['email' => 'required|email', 'password' => 'required']);

        if (!Auth::guard('admin')->attempt($data)) {
            return back()->withErrors(['email' => 'Email atau kata sandi salah.'])->onlyInput('email');
        }

        $request->session()->regenerate();

        return redirect()->route('admin.dashboard');
    }

    public function logout(Request $request)
    {
        Auth::guard('admin')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }

    public function dashboard()
    {
        $students = User::where('is_admin', false);

        // Sebaran tipe dominan, dihitung dari tes terakhir tiap siswa
        $latest = TestResult::whereIn('id', TestResult::selectRaw('MAX(id)')->groupBy('user_id'))->get();
        $top = $latest->countBy(fn($r) => $r->result['domains'][0]['code']);

        return view('admin.dashboard', [
            'totalUsers' => (clone $students)->count(),
            'totalTests' => TestResult::count(),
            'testedUsers' => $latest->count(),
            'weekTests' => TestResult::where('created_at', '>=', now()->subDays(7))->count(),
            'domains' => config('cabinnet.domains'),
            'top' => $top,
            'newUsers' => $students->latest()->take(5)->get(),
        ]);
    }

    public function users(Request $request)
    {
        return view('admin.users', [
            'users' => $this->filtered($request)->paginate(15)->withQueryString(),
        ]);
    }

    public function create()
    {
        return view('admin.form', ['user' => new User]);
    }

    public function store(Request $request)
    {
        $user = User::create($this->validated($request, new User));

        return redirect()->route('admin.users.show', $user)->with('status', 'Siswa ditambahkan.');
    }

    public function edit(User $user)
    {
        abort_if($user->is_admin, 404);

        return view('admin.form', ['user' => $user]);
    }

    public function update(Request $request, User $user)
    {
        abort_if($user->is_admin, 403);

        $data = $this->validated($request, $user);

        // Kata sandi kosong berarti tidak diganti
        if (empty($data['password'])) {
            unset($data['password']);
        } else {
            $user->tokens()->delete(); // sesi aplikasi lama harus login ulang
        }

        $user->update($data);

        return redirect()->route('admin.users.show', $user)->with('status', 'Data siswa disimpan.');
    }

    public function show(User $user)
    {
        abort_if($user->is_admin, 404);

        return view('admin.user', [
            'user' => $user,
            'results' => TestResult::where('user_id', $user->id)->latest('id')->get(),
        ]);
    }

    public function destroy(User $user)
    {
        abort_if($user->is_admin, 403);

        // Satu transaksi: pencatatan dan penghapusan berhasil bersama atau batal bersama.
        DB::transaction(function () use ($user) {
            // Hanya email yang dicatat, untuk mengenali akun ini saat mencoba login.
            DB::table('deleted_accounts')->updateOrInsert(
                ['email' => Str::lower(trim($user->email))],
                ['deleted_at' => now()]
            );

            $user->tokens()->delete();
            $user->delete(); // hasil tes ikut terhapus (cascade)
        });

        return redirect()->route('admin.users')->with('status', 'Pengguna dihapus.');
    }

    public function export(Request $request)
    {
        $query = $this->filtered($request);

        return response()->streamDownload(function () use ($query) {
            $out = fopen('php://output', 'w');
            fputcsv($out, ['Nama', 'Email', 'Sekolah', 'Jenjang', 'Kelas', 'Kota', 'Kode Holland']);

            foreach ($query->lazy() as $u) {
                $code = TestResult::where('user_id', $u->id)->latest('id')->first()?->result['holland_code'];
                // Awalan ' mencegah isian siswa dibaca sebagai rumus oleh Excel
                fputcsv($out, array_map(
                    fn($v) => preg_match('/^[=+\-@\t\r]/', (string) $v) ? "'" . $v : $v,
                    [$u->name, $u->email, $u->school, $u->level, $u->class_name, $u->city, $code]
                ));
            }
        }, 'siswa.csv', ['Content-Type' => 'text/csv']);
    }

    private function validated(Request $request, User $user): array
    {
        return $request->validate([
            'name'       => 'required|string|max:255',
            'email'      => ['required', 'email', 'max:255', Rule::unique('users')->ignore($user->id)],
            'password'   => [$user->exists ? 'nullable' : 'required', 'min:6'],
            'birth_date' => [$user->exists ? 'nullable' : 'required', 'date'],
            'phone'      => 'nullable|string|max:20',
            'school'     => 'nullable|string|max:255',
            'level'      => 'nullable|in:SMA,SMK,MA',
            'class_name' => 'nullable|string|max:20',
            'city'       => 'nullable|string|max:255',
        ]);
    }

    private function filtered(Request $request)
    {
        $q = trim((string) $request->query('q'));

        return User::where('is_admin', false)
            ->when($q !== '', fn($query) => $query->where(fn($w) => $w
                ->where('name', 'like', "%{$q}%")
                ->orWhere('email', 'like', "%{$q}%")
                ->orWhere('school', 'like', "%{$q}%")))
            ->orderByDesc('id');
    }
}