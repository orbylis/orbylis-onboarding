
Name:           oculus-onboarding
Version:        27.0
Release:        %autorelease -b 14
Summary:        Welcome screens shown after the first sign-in
License:        GPL-3.0-or-later
URL:            https://github.com/oculus-desktop/oculus-onboarding
# This spec lives in the source repository; the archive is "git archive" of the released commit
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  meson
BuildRequires:  xorg-x11-server-Xvfb
BuildRequires:  dbus-daemon
BuildRequires:  gcc
BuildRequires:  vala
BuildRequires:  gettext
BuildRequires:  desktop-file-utils
BuildRequires:  libappstream-glib
BuildRequires:  sassc
BuildRequires:  git
BuildRequires:  pkgconfig(gee-0.8)
BuildRequires:  pkgconfig(glib-2.0)
BuildRequires:  pkgconfig(json-glib-1.0)
BuildRequires:  pkgconfig(gobject-2.0)
BuildRequires:  pkgconfig(granite-9)
BuildRequires:  pkgconfig(marble-9)
BuildRequires:  pkgconfig(gtk4)
BuildRequires:  pkgconfig(libadwaita-1)
BuildRequires:  pkgconfig(pantheon-wayland-1)
Requires:       oculus-appcenter
Requires:       oculus-settings-daemon

%description
Shows a new account what is new and offers the first settings to choose.

It originated at elementary OS (https://github.com/elementary/onboarding) and
is now maintained by Oculus Desktop.

%prep
%autosetup

%build
%meson 
%meson_build

%install
%meson_install
%find_lang com.oculusdesktop.onboarding

%check
# as the repositories' CI runs them: a virtual X display, no accessibility bus, software rendering
export LANG=C.UTF-8 NO_AT_BRIDGE=1 GTK_A11Y=none GSK_RENDERER=cairo GSETTINGS_BACKEND=memory GDK_BACKEND=x11
export XDG_RUNTIME_DIR="$(mktemp -d)"
xvfb-run -a -s '-screen 0 1280x800x24' dbus-run-session -- meson test -C %{_vpath_builddir} --print-errorlogs --timeout-multiplier 3

%files -f com.oculusdesktop.onboarding.lang
%license COPYING
%config(noreplace) %{_sysconfdir}/guest-session/
%config(noreplace) %{_sysconfdir}/xdg/autostart/com.oculusdesktop.onboarding.desktop
%{_bindir}/com.oculusdesktop.onboarding
%{_datadir}/applications/com.oculusdesktop.onboarding.desktop
%{_datadir}/glib-2.0/schemas/com.oculusdesktop.onboarding.gschema.xml
%{_datadir}/icons/hicolor/128x128/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/128x128@2/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/24x24/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/24x24@2/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/32x32/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/32x32@2/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/48x48/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/48x48@2/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/64x64/apps/com.oculusdesktop.onboarding.svg
%{_datadir}/icons/hicolor/64x64@2/apps/com.oculusdesktop.onboarding.svg
%{_metainfodir}/com.oculusdesktop.onboarding.metainfo.xml

%changelog
%autochangelog
