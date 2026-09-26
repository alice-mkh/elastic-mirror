elastic_sources = [
  'application.vala',
  'basic-view.vala',
  'export-view.vala',
  'graph-view.vala',
  'interactive-view.vala',
  'main.vala',
  'preferences-dialog.vala',
  'pride.vala',
  'properties-view.vala',
  'property-row.vala',
  'spring-params.vala',
  'transform-bin.vala',
  'transforms-view.vala',
  'window.vala',
]

elastic_blueprints = [
  'basic-view.blp',
  'export-view.blp',
  'graph-view.blp',
  'interactive-view.blp',
  'preferences-dialog.blp',
  'properties-view.blp',
  'property-row.blp',
  'shortcuts-dialog.blp',
  'transforms-view.blp',
  'window.blp',
]

elastic_deps = [
  config_dep,
  dependency('gtk4', version: '>= 4.17.5'),
  dependency('libadwaita-1', version: '>= 1.10.alpha'),
  dependency('gtksourceview-5'),
  dependency('template-glib-1.0'),
  cc.find_library('m', required : false)
]

elastic_ui = []
foreach blp : elastic_blueprints
  elastic_ui += fs.replace_suffix(fs.name(blp), '.ui')
endforeach

blueprints = custom_target('blueprints',
  input: elastic_blueprints,
  output: elastic_ui,
  command: [find_program('blueprint-compiler'), 'batch-compile', '@OUTDIR@', '@CURRENT_SOURCE_DIR@', '@INPUT@'],
)

elastic_sources += gnome.compile_resources('elastic-resources',
  'elastic.gresource.xml',
  source_dir: [meson.current_source_dir(), meson.current_build_dir()],
  c_name: 'elastic',
  dependencies: [appstream_file, blueprints]
)

executable('app.drey.Elastic', elastic_sources,
  dependencies: elastic_deps,
  include_directories: confinc,
  install: true,
)
