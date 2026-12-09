<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>Admin Login | Paw Rescue</title>

    <style>
        body {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }

        .login-box {
            background: var(--paw-white);
            width: 400px;
            max-width: 92%;
            padding: 35px;
            border-radius: var(--paw-card-radius);
            box-shadow: 0 6px 20px rgba(48, 33, 61, 0.12);
            border-top: 8px solid var(--paw-violet);
        }

        .logo {
            display: block;
            width: 96px;
            height: 96px;
            margin: 0 auto 10px;
            border-radius: 22px;
        }

        h2 {
            text-align: center;
            color: var(--paw-violet);
            margin: 0 0 6px;
            font-size: 28px;
        }

        .subtitle {
            text-align: center;
            color: var(--paw-ink-soft);
            margin: 0 0 25px;
        }

        label {
            margin: 15px 0 7px;
        }

        button {
            width: 100%;
            margin-top: 24px;
            padding: 13px;
            font-size: 16px;
        }
    </style>
</head>

<body>

<div class="login-box">

    <img class="logo" src="{{ asset('images/paw-logo.png') }}" alt="Paw Rescue logo">

    <h2>Paw Rescue</h2>
    <p class="subtitle">Administrator Login</p>

    @if ($errors->any())
        <div class="error-box">
            @foreach ($errors->all() as $error)
                <p>{{ $error }}</p>
            @endforeach
        </div>
    @endif

    <form method="POST" action="{{ route('admin.login.submit') }}">

        @csrf

        <label for="email">Email Address</label>
        <input
            type="email"
            id="email"
            name="email"
            value="{{ old('email') }}"
            placeholder="Enter your email"
            required
        >

        <label for="password">Password</label>
        <input
            type="password"
            id="password"
            name="password"
            placeholder="Enter your password"
            required
        >

        <button type="submit">Login</button>

    </form>

</div>

</body>
</html>
