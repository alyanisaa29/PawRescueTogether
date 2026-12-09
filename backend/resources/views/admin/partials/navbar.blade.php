<div class="navbar">
    <a class="brand" href="{{ route('admin.dashboard') }}">
        <img src="{{ asset('images/paw-logo.png') }}" alt="Paw Rescue logo">
        <span>
            Paw Rescue
            <small>Admin Panel</small>
        </span>
    </a>

    <div class="nav-links">
        <a href="{{ route('admin.dashboard') }}"
           class="{{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
            Dashboard
        </a>

        <a href="{{ route('admin.reports.index') }}"
           class="{{ request()->routeIs('admin.reports.*') ? 'active' : '' }}">
            Reports
        </a>

        <a href="{{ route('admin.shelters.index') }}"
           class="{{ request()->routeIs('admin.shelters.*') ? 'active' : '' }}">
            Shelters
        </a>

        <form method="POST" action="{{ route('admin.logout') }}">
            @csrf
            <button type="submit">Logout</button>
        </form>
    </div>
</div>
