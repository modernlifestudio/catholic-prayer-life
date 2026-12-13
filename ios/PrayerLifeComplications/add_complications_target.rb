# Adds the PrayerLifeComplications watchOS WidgetKit extension (watch face
# complications) to ios/Runner.xcodeproj and embeds it in PrayerLifeWatch.
# Idempotent. Run from ios/: ruby PrayerLifeComplications/add_complications_target.rb
# (The result is committed; this script documents how it was made.)
require 'xcodeproj'

proj = Xcodeproj::Project.open('Runner.xcodeproj')
watch = proj.targets.find { |t| t.name == 'PrayerLifeWatch' } or abort 'PrayerLifeWatch target missing'
if proj.targets.any? { |t| t.name == 'PrayerLifeComplications' }
  puts 'PrayerLifeComplications already present'
  exit 0
end

comp = proj.new_target(:app_extension, 'PrayerLifeComplications', :watchos, '10.0', proj.products_group, :swift)
group = proj.main_group.new_group('PrayerLifeComplications', 'PrayerLifeComplications')
sources = %w[PrayerLifeComplications.swift LiturgicalDay.swift ComplicationTexts.swift ComplicationShared.swift]
refs = sources.map { |f| group.new_reference(f) }
comp.add_file_references(refs)
group.new_reference('Info.plist')
group.new_reference('PrayerLifeComplications.entitlements')
xcconfig = group.new_reference('Complications.xcconfig')

# The Watch app writes the shared snapshot and reloads the complication timelines.
shared_ref = refs.find { |r| r.path == 'ComplicationShared.swift' }
watch.add_file_references([shared_ref])
watch_group = proj.main_group.children.find { |g| g.respond_to?(:path) && g.path == 'PrayerLifeWatch' }
watch_group.new_reference('PrayerLifeWatch.entitlements') if watch_group && watch_group.files.none? { |f| f.path == 'PrayerLifeWatch.entitlements' }

proj.build_configurations.each do |pc|
  cfg = comp.build_configurations.find { |c| c.name == pc.name }
  unless cfg
    base = comp.build_configurations.find { |c| c.name == 'Release' }
    cfg = comp.add_build_configuration(pc.name, :release)
    cfg.build_settings = base.build_settings.dup
  end
  cfg.base_configuration_reference = xcconfig
  s = cfg.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.modernlife.catholicPrayer.watchkitapp.complications'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'PrayerLifeComplications/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['SDKROOT'] = 'watchos'
  s['SUPPORTED_PLATFORMS'] = 'watchos watchsimulator'
  s['ALLOW_TARGET_PLATFORM_SPECIALIZATION'] = 'NO'
  s['WATCHOS_DEPLOYMENT_TARGET'] = '10.0'
  s.delete('IPHONEOS_DEPLOYMENT_TARGET')
  s['TARGETED_DEVICE_FAMILY'] = '4'
  s['SWIFT_VERSION'] = '5.0'
  s['DEVELOPMENT_TEAM'] = 'S9T6GF59C6'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  s['SKIP_INSTALL'] = 'YES'
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s.delete('ASSETCATALOG_COMPILER_APPICON_NAME')
  s.delete('ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME')
  # App Group entitlements are switched on only by ci/set_release_signing.rb,
  # and only when both watch profiles carry the group (see docs).
end

# Embed in the Watch app (…/PrayerLifeWatch.app/PlugIns/PrayerLifeComplications.appex).
watch.add_dependency(comp)
embed = proj.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
embed.name = 'Embed Foundation Extensions'
embed.symbol_dst_subfolder_spec = :plug_ins
embed.dst_path = ''
bf = embed.add_file_reference(comp.product_reference)
bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
watch.build_phases << embed

proj.save
puts 'PrayerLifeComplications added'
