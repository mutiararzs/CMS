@extends('admin.layout')
@section('title', $user->exists ? 'Ubah siswa' : 'Tambah siswa')
@section('content')
<h1>{{ $user->exists ? 'Ubah data siswa' : 'Tambah siswa' }}</h1>
<form method="post" action="{{ $user->exists ? route('admin.users.update', $user) : route('admin.users.store') }}" class="box" style="max-width:480px;display:grid;gap:6px">
  @csrf
  @if ($user->exists) @method('PUT') @endif

  @if ($errors->any())
    <div style="color:var(--err)">@foreach ($errors->all() as $e)<div>{{ $e }}</div>@endforeach</div>
  @endif

  @foreach ([
      'name' => ['Nama', 'text'], 'email' => ['Email', 'email'],
      'password' => [$user->exists ? 'Kata sandi baru (kosongkan jika tetap)' : 'Kata sandi', 'password'],
      'birth_date' => ['Tanggal lahir', 'date'], 'phone' => ['Telepon', 'text'],
      'school' => ['Sekolah', 'text'], 'class_name' => ['Kelas', 'text'], 'city' => ['Kota', 'text'],
  ] as $field => [$label, $type])
    <label for="{{ $field }}">{{ $label }}</label>
    <input id="{{ $field }}" name="{{ $field }}" type="{{ $type }}"
      @if ($type === 'password') autocomplete="new-password"
      @else value="{{ old($field, $field === 'birth_date' && $user->birth_date ? substr($user->birth_date, 0, 10) : $user->$field) }}" @endif>
  @endforeach

  <label for="level">Jenjang</label>
  <select id="level" name="level" style="font:inherit;padding:10px;border-radius:10px">
    <option value="">-</option>
    @foreach (['SMA', 'SMK', 'MA'] as $l)
      <option @selected(old('level', $user->level) === $l)>{{ $l }}</option>
    @endforeach
  </select>

  <button style="margin-top:10px">Simpan</button>
</form>
@endsection