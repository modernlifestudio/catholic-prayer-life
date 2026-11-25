# Adds the PrayerLifeWatch watchOS app target to ios/Runner.xcodeproj and
# embeds it in Runner. Idempotent. Run from ios/: ruby PrayerLifeWatch/add_watch_target.rb
# (The result is committed; this script documents how it was made.)
require 'xcodeproj'

proj = Xcodeproj::Project.open('Runner.xcodeproj')
runner = proj.targets.find { |t| t.name == 'Runner' } or abort 'Runner target missing'
if proj.targets.any? { |t| t.name == 'PrayerLifeWatch' }
  puts 'PrayerLifeWatch already present'
  exit 0
end

watch = proj.new_target(:application, 'PrayerLifeWatch', :watchos, '10.0', proj.products_group, :swift)
group = proj.main_group.new_group('PrayerLifeWatch', 'PrayerLifeWatch')
sources = %w[PrayerLifeWatchApp.swift WatchStore.swift ContentView.swift RosaryCounterView.swift CandleTimerView.swift]
refs = sources.map { |f| group.new_reference(f) }
watch.add_file_references(refs)
assets = group.new_reference('Assets.xcassets')
watch.add_resources([assets])
group.new_reference('Info.plist')
xcconfig = group.new_reference('Watch.xcconfig')

# Same configurations as the project (Debug, Release, Profile).
proj.build_configurations.each do |pc|
  cfg = watch.build_configurations.find { |c| c.name == pc.name }
  unless cfg
    base = watch.build_configurations.find { |c| c.name == 'Release' }
    cfg = watch.add_build_configuration(pc.name, :release)
    cfg.build_settings = base.build_settings.dup
  end
  cfg.base_configuration_reference = xcconfig
  s = cfg.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.modernlife.catholicPrayer.watchkitapp'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'PrayerLifeWatch/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['SDKROOT'] = 'watchos'
  s['SUPPORTED_PLATFORMS'] = 'watchos watchsimulator'
  s['ALLOW_TARGET_PLATFORM_SPECIALIZATION'] = 'NO'
  s['WATCHOS_DEPLOYMENT_TARGET'] = '10.0'
  s['TARGETED_DEVICE_FAMILY'] = '4'
  s['SWIFT_VERSION'] = '5.0'
  s['DEVELOPMENT_TEAM'] = 'S9T6GF59C6'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['ASSETCATALOG_COMPILER_APPICON_NAME'] = 'AppIcon'
  s.delete('ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME') # no accent colour asset
  s['SKIP_INSTALL'] = 'YES'
  s['ENABLE_PREVIEWS'] = 'YES'
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks']
end

# Embed in the iPhone app (…/Runner.app/Watch/PrayerLifeWatch.app).
runner.add_dependency(watch)
embed = proj.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
embed.name = 'Embed Watch Content'
embed.symbol_dst_subfolder_spec = :products_directory
embed.dst_path = '$(CONTENTS_FOLDER_PATH)/Watch'
bf = embed.add_file_reference(watch.product_reference)
bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# Before Flutter's "Thin Binary" script, avoiding the known Xcode build-cycle error.
thin = runner.build_phases.index { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
if thin
  runner.build_phases.insert(thin, embed)
else
  runner.build_phases << embed
end

proj.save
puts 'PrayerLifeWatch added'
