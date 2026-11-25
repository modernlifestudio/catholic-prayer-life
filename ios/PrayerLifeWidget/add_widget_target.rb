# Adds the PrayerLifeWidget WidgetKit extension to ios/Runner.xcodeproj and
# embeds it in Runner (PlugIns). Idempotent. Run from ios/:
#   ruby PrayerLifeWidget/add_widget_target.rb
require 'xcodeproj'

proj = Xcodeproj::Project.open('Runner.xcodeproj')
runner = proj.targets.find { |t| t.name == 'Runner' } or abort 'Runner target missing'
if proj.targets.any? { |t| t.name == 'PrayerLifeWidget' }
  puts 'PrayerLifeWidget already present'
  exit 0
end

w = proj.new_target(:app_extension, 'PrayerLifeWidget', :ios, '16.0', proj.products_group, :swift)
group = proj.main_group.new_group('PrayerLifeWidget', 'PrayerLifeWidget')
refs = %w[PrayerLifeWidget.swift WidgetTexts.swift].map { |f| group.new_reference(f) }
w.add_file_references(refs)
group.new_reference('Info.plist')
%w[WidgetKit SwiftUI].each { |fw| w.add_system_framework(fw) }

proj.build_configurations.each do |pc|
  cfg = w.build_configurations.find { |c| c.name == pc.name }
  unless cfg
    base = w.build_configurations.find { |c| c.name == 'Release' }
    cfg = w.add_build_configuration(pc.name, :release)
    cfg.build_settings = base.build_settings.dup
  end
  s = cfg.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.modernlife.catholicPrayer.widget'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'PrayerLifeWidget/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['SWIFT_VERSION'] = '5.0'
  s['DEVELOPMENT_TEAM'] = 'S9T6GF59C6'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['SKIP_INSTALL'] = 'YES'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s.delete('ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME')
  s.delete('ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME')
end

xcconfig = group.new_reference('Widget.xcconfig')
w.build_configurations.each { |c| c.base_configuration_reference = xcconfig }

runner.add_dependency(w)
embed = proj.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
embed.name = 'Embed Foundation Extensions'
embed.symbol_dst_subfolder_spec = :plug_ins
embed.dst_path = ''
bf = embed.add_file_reference(w.product_reference)
bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
thin = runner.build_phases.index { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
thin ? runner.build_phases.insert(thin, embed) : runner.build_phases << embed

proj.save
puts 'PrayerLifeWidget added'
