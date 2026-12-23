# Orquesta las recetas modulares.

include_recipe 'wp_blog::platform'
include_recipe 'wp_blog::apache'
include_recipe 'wp_blog::mysql'
include_recipe 'wp_blog::wordpress'
