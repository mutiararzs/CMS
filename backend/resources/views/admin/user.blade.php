@extends('admin.layout')
@section('title', $user->name)
@section('content')
<h1>{{ $user->name }}</h1>
<div class="box">
    Email: {{ $user->email }}<br>
    Telepon: {{ $user->phone ?: '-' }}<br>
    Sekolah: {{ $user->school ?: '-' }} {{ $user->level }} {{ $user->class_name }}<br>
    Kota: {{ $user->city ?: '-' }}
</div>

<p><a class="btn" href="{{ route('admin.users.edit', $user) }}">Ubah data</a></p>

<h2>Riwayat tes</h2>
@forelse ($results as $r)
<div class="box" style="margin-bottom:12px">
    {{ $r->created_at->format('d/m/Y H:i') }}, kode Holland <strong>{{ $r->result['holland_code'] }}</strong>
    @foreach ($r->result['domains'] as $d)
    <div class="bar"><span>{{ $d['name'] }}</span>
        <div><i @style(['width: '.$d['percent'].'%'])></i></div><span>{{ round($d['percent']) }}%</span>
    </div>
    @endforeach
    Minat teratas: {{ collect($r->result['basic_interests'])->take(3)->pluck('name')->join(', ') }}
</div>
@empty
<p class="note">Siswa ini belum mengerjakan tes.</p>
@endforelse

<form method="post" action="{{ route('admin.users.destroy', $user) }}" onsubmit="return confirm('Hapus akun ini beserta hasil tesnya?')">
    @csrf @method('DELETE')
    <button class="danger">Hapus siswa</button>
</form>
@endsection