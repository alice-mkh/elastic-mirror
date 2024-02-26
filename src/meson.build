elastic_sources = [
  'application.vala',
  'basic-view.vala',
  'export-view.vala',
  'graph-view.vala',
  'inline-stack-switcher.vala',
  'interactive-view.vala',
  'main.vala',
  'preferences-dialog.vala',
  'properties-view.vala',
  'property-row.vala',
  'spring-params.vala',
  'transform-bin.vala',
  'transforms-view.vala',
  'window.vala',
]

elastic_deps = [
  config_dep,
  dependency('gtk4', version: '>= 4.11.2'),
  dependency('libadwaita-1', version: '>= 1.4.alpha'),
  dependency('gtksourceview-5'),
  dependency('template-glib-1.0'),
  cc.find_library('m', required : false)
]

elastic_sources += gnome.compile_resources('elastic-resources',
  'elastic.gresource.xml',
  c_name: 'elastic',
  dependencies: appstream_file
)

executable('app.drey.Elastic', elastic_sources,
  dependencies: elastic_deps,
  include_directories: confinc,
  install: true,
)
