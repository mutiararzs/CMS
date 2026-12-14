@extends('admin.layout')
@section('title', 'Siswa')
@section('content')
<h1>Siswa</h1>
<form class="tools">
  <input name="q" value="{{ request('q') }}" placeholder="Cari nama, email, sekolah" aria-label="Cari siswa">
  <a class="btn" href="{{ route('admin.users.create') }}">Tambah siswa</a>
  <a class="btn" href="{{ route('admin.export', request()->only('q')) }}">Unduh CSV</a>
</form>
<div class="scroll"><table>
  <tr><th>Nama</th><th>Email</th><th>Sekolah</th><th>Kelas</th><th>Aksi</th></tr>
  @forelse ($users as $u)
    <tr>
      <td><a href="{{ route('admin.users.show', $u) }}">{{ $u->name }}</a></td>
      <td>{{ $u->email }}</td>
      <td>{{ $u->school ?: '-' }}</td>
      <td>{{ $u->class_name ?: '-' }}</td>
      <td>
        <form method="post" action="{{ route('admin.users.destroy', $u) }}" onsubmit="return confirm('Hapus akun ini beserta hasil tesnya?')" style="display:flex;gap:8px">
          @csrf @method('DELETE')
          <a class="btn" href="{{ route('admin.users.edit', $u) }}">Ubah</a>
          <button class="danger">Hapus</button>
        </form>
      </td>
    </tr>
  @empty
    <tr><td colspan="5" class="note">Tidak ada siswa yang cocok.</td></tr>
  @endforelse
</table></div>
<p>
  @if ($users->previousPageUrl())<a href="{{ $users->previousPageUrl() }}">Sebelumnya</a>@endif
  Halaman {{ $users->currentPage() }} dari {{ $users->lastPage() }}
  @if ($users->nextPageUrl())<a href="{{ $users->nextPageUrl() }}">Berikutnya</a>@endif
</p>
@endsection