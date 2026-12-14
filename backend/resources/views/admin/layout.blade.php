<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>@yield('title') · Admin PIVOT</title>
<style>
:root{--bg:#F8F9FF;--card:#EFF4FF;--ink:#0D1C2F;--muted:#44474D;--line:#D5E3FD;--accent:#36B5FD;--link:#006493;--dark:#0D1C32;--err:#BA1A1A}
*{box-sizing:border-box}
body{margin:0;font:15px/1.5 system-ui,sans-serif;background:var(--bg);color:var(--ink)}
a{color:var(--link)}
nav{display:flex;gap:20px;align-items:center;flex-wrap:wrap;padding:14px 24px;background:var(--dark)}
nav a{color:#fff;text-decoration:none}
nav a.on{border-bottom:2px solid var(--accent)}
nav form{margin-left:auto}
main{max-width:1040px;margin:0 auto;padding:24px}
h1{font-size:24px;margin:0 0 20px}
h2{font-size:17px;margin:28px 0 12px}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:12px}
.box{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:16px}
.box b{display:block;font-size:30px}
.bar{display:grid;grid-template-columns:130px 1fr 40px;gap:10px;align-items:center;margin:8px 0}
.bar div{background:var(--line);border-radius:6px;height:12px;overflow:hidden}
.bar i{display:block;height:100%;background:var(--accent)}
.scroll{overflow-x:auto;background:#fff;border:1px solid var(--line);border-radius:14px}
table{width:100%;border-collapse:collapse}
th,td{text-align:left;padding:11px 14px;border-bottom:1px solid var(--line)}
input{font:inherit;padding:10px 12px;border:1px solid var(--line);border-radius:10px}
button,.btn{font:inherit;padding:10px 16px;border:0;border-radius:10px;background:var(--dark);color:#fff;cursor:pointer;text-decoration:none}
nav button{border:1px solid #fff}
.danger{background:var(--err)}
.tools{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:14px}
.note{color:var(--muted)}
</style>
</head>
<body>
@auth
<nav>
  <a href="{{ route('admin.dashboard') }}" @class(['on' => request()->routeIs('admin.dashboard')])>Dashboard</a>
  <a href="{{ route('admin.users') }}" @class(['on' => request()->routeIs('admin.users*')])>Siswa</a>
  <form method="post" action="{{ route('admin.logout') }}">@csrf<button>Keluar</button></form>
</nav>
@endauth
<main>
  @if (session('status'))<p class="box">{{ session('status') }}</p>@endif
  @yield('content')
</main>
</body>
</html>