spring_editor_sources = [
  'application.vala',
  'basic-view.vala',
  'export-view.vala',
  'graph-view.vala',
  'inline-stack-switcher.vala',
  'interactive-view.vala',
  'main.vala',
  'preferences-window.vala',
  'properties-view.vala',
  'property-row.vala',
  'spring-params.vala',
  'transform-bin.vala',
  'transforms-view.vala',
  'window.vala',
]

spring_editor_deps = [
  config_dep,
  dependency('gtk4'),
  dependency('libadwaita-1', version: '>= 1.3.beta'),
  dependency('gtksourceview-5'),
  dependency('template-glib-1.0'),
  cc.find_library('m', required : false)
]

spring_editor_sources += gnome.compile_resources('spring-editor-resources',
  'spring-editor.gresource.xml',
  c_name: 'spring_editor'
)

executable('spring-editor', spring_editor_sources,
  dependencies: spring_editor_deps,
  include_directories: confinc,
  install: true,
)
