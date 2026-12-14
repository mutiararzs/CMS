@extends('admin.layout')
@section('title', 'Masuk')
@section('content')
<form method="post" action="{{ url('admin/login') }}" class="box" style="max-width:360px;margin:8vh auto;display:grid;gap:12px">
  @csrf
  <h1 style="margin:0">Masuk Admin</h1>
  @error('email')<span style="color:var(--err)">{{ $message }}</span>@enderror
  <label for="email">Email</label>
  <input id="email" type="email" name="email" value="{{ old('email') }}" required autofocus>
  <label for="password">Kata sandi</label>
  <input id="password" type="password" name="password" required>
  <button>Masuk</button>
</form>
@endsection