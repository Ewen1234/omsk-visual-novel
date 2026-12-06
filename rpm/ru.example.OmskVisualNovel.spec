Name:       ru.example.OmskVisualNovel
Summary:    Омск: Город между строк — визуальная новелла
Version:    0.1.0
Release:    1
License:    BSD-3-Clause
Source0:    %{name}-%{version}.tar.bz2

Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   qt5-qtdeclarative-import-multimedia
BuildRequires:  pkgconfig(auroraapp)
BuildRequires:  pkgconfig(Qt5Core)
BuildRequires:  pkgconfig(Qt5Qml)
BuildRequires:  pkgconfig(Qt5Quick)
BuildRequires:  cmake

%description
Небольшая визуальная новелла о культуре, истории и атмосфере Омска:
пролог, две локации (Любинский проспект и набережная Иртыша) и финал.

%prep
%autosetup

%build
%cmake
%make_build

%install
%make_install

%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%defattr(644,root,root,-)
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png

%changelog
* Sat Dec 05 2026 OmskVisualNovel developers <dev@example.ru> - 0.1.0-1
- Первая версия: пролог, Любинский проспект, набережная Иртыша, финал.
