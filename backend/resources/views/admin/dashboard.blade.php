@extends('admin.layout')
@section('title', 'Dashboard')
@section('content')
<h1>Dashboard</h1>
<div class="stats">
    <div class="box"><b>{{ $totalUsers }}</b>Siswa terdaftar</div>
    <div class="box"><b>{{ $testedUsers }}</b>Siswa sudah tes</div>
    <div class="box"><b>{{ $totalTests }}</b>Total tes</div>
    <div class="box"><b>{{ $weekTests }}</b>Tes 7 hari terakhir</div>
</div>

<h2>Tipe minat dominan (tes terakhir tiap siswa)</h2>
<div class="box">
    @foreach ($domains as $code => $name)
    <div class="bar">
        <span>{{ $name }}</span>
        <div><i @style(['width: '.($testedUsers ? ($top[$code] ?? 0) / $testedUsers * 100 : 0).' %'])></i></div>
        <span>{{ $top[$code] ?? 0 }}</span>
    </div>
    @endforeach
</div>

<h2>Pendaftar terbaru</h2>
<div class="scroll">
    <table>
        <tr>
            <th>Nama</th>
            <th>Sekolah</th>
            <th>Daftar</th>
        </tr>
        @forelse ($newUsers as $u)
        <tr>
            <td><a href="{{ route('admin.users.show', $u) }}">{{ $u->name }}</a></td>
            <td>{{ $u->school ?: '-' }}</td>
            <td>{{ $u->created_at->format('d/m/Y') }}</td>
        </tr>
        @empty
        <tr>
            <td colspan="3" class="note">Belum ada siswa yang mendaftar.</td>
        </tr>
        @endforelse
    </table>
</div>
@endsection