project('elastic', ['c', 'vala'],
          version: '1.0.1',
    meson_version: '>= 0.59.0',
  default_options: [ 'warning_level=2', 'werror=false', ],
)

i18n = import('i18n')
gnome = import('gnome')
fs = import('fs')

cc = meson.get_compiler('c')
valac = meson.get_compiler('vala')

prefix = get_option('prefix')
bindir = prefix / get_option('bindir')
datadir = prefix / get_option('datadir')
localedir = prefix / get_option ('localedir')

srcdir = meson.project_source_root () / 'src'

config_h = configuration_data ()
config_h.set_quoted ('GETTEXT_PACKAGE', meson.project_name ())
config_h.set_quoted ('GNOMELOCALEDIR', localedir)
config_h.set_quoted ('VERSION', meson.project_version ())

configure_file (output: 'config.h', configuration: config_h)

config_dep = valac.find_library ('config', dirs: srcdir)

confinc = include_directories('.')

add_project_arguments (
  '-DGETTEXT_PACKAGE="' + meson.project_name () + '"',
  # FIXME: Remove this once meson is fixed
  '-w',
  language: 'c'
)

add_project_arguments (
  '--disable-since-check',
  language: 'vala'
)

subdir('data')
subdir('src')
subdir('po')

gnome.post_install(
     glib_compile_schemas: true,
    gtk_update_icon_cache: true,
  update_desktop_database: true,
)
