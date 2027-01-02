Name:           pendule-chaos
Version:        1.1.0
Release:        1%{?dist}
Summary:        Chaos maps of the double pendulum, one pendulum per pixel
License:        MIT
URL:            https://github.com/glime32/pendule-chaos
Source0:        %{url}/releases/download/v%{version}/%{name}-%{version}.tar.gz

BuildRequires:  gcc
BuildRequires:  make

%description
Each pixel is a double pendulum released at rest. The program integrates all of
them and draws how soon they flip, how fast they drift apart, or where they are
after a given time.

%prep
%autosetup

%build
%make_build CFLAGS="%{optflags} -std=c11" LDFLAGS="%{?build_ldflags}"

%install
%make_install PREFIX=%{_prefix}

%check
make check

%files
%license LICENSE
%doc README.md
%{_bindir}/pendule

%changelog
* Sat Jan 02 2027 glime32 <205535516+glime32@users.noreply.github.com> - 1.1.0-1
- First package
