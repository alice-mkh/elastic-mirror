spring_animation_sources = [
  'adjustment-row.vala',
  'bin.vala',
  'main.vala',
  'spring-animation.vala',
  'transform-bin.vala',
  'view-basic.vala',
  'view-interactive.vala',
  'window.vala',
]

cc = meson.get_compiler('c')

spring_animation_deps = [
  dependency('gio-2.0', version: '>= 2.50'),
  dependency('gtk4'),
  dependency('libadwaita-1'),
  cc.find_library('m', required : false)
]

gnome = import('gnome')

spring_animation_sources += gnome.compile_resources('spring_animation-resources',
  'spring_animation.gresource.xml',
  c_name: 'spring_animation'
)

executable('spring-animation', spring_animation_sources,
  vala_args: '--target-glib=2.50',  dependencies: spring_animation_deps,
  install: true,
)
