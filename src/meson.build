spring_editor_sources = [
  'adjustment-row.vala',
  'main.vala',
  'transform-bin.vala',
  'view-basic.vala',
  'view-interactive.vala',
  'window.vala',
]

cc = meson.get_compiler('c')

spring_editor_deps = [
  dependency('gio-2.0', version: '>= 2.50'),
  dependency('gtk4'),
  dependency('libadwaita-1'),
  cc.find_library('m', required : false)
]

gnome = import('gnome')

spring_editor_sources += gnome.compile_resources('spring_editor-resources',
  'spring_editor.gresource.xml',
  c_name: 'spring_editor'
)

executable('spring-editor', spring_editor_sources,
  vala_args: '--target-glib=2.50',  dependencies: spring_editor_deps,
  install: true,
)
