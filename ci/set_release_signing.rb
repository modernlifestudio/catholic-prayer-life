# Sets manual App Store signing on the Release configuration of the five
# shipping targets, for the GitHub Actions build. Not used by local builds.
#
# Watch face complications (1.2.3 build 23): PrayerLifeComplications is a
# watchOS WidgetKit extension inside PrayerLifeWatch.app, bundle ID
# com.modernlife.catholicPrayer.watchkitapp.complications, profile
# "GHA Prayer Life Watch Complications AppStore" (secret PROFILE_WATCH_WIDGET_B64).
#
# Optional App Group (group.com.modernlife.catholicPrayer): when BOTH the Watch
# and the Complications profiles installed on the runner carry that group, the
# two targets are signed with it, so the complication also shows the phone's
# prayer of the day. Otherwise they are signed without it and the complication
# uses its built-in liturgical calendar only (still complete and correct).
require 'xcodeproj'
require 'json'
require 'open3'

APP_GROUP = 'group.com.modernlife.catholicPrayer'

proj = Xcodeproj::Project.open(File.join(__dir__, '..', 'ios', 'Runner.xcodeproj'))
profiles = {
  'Runner' => 'GHA Prayer Life AppStore GameCenter',
  'PrayerLifeWidget' => 'GHA Prayer Life Widget AppStore',
  'PrayerLifeStickers' => 'GHA Prayer Life Stickers AppStore',
  'PrayerLifeWatch' => 'GHA Prayer Life Watch AppStore',
  'PrayerLifeComplications' => 'GHA Prayer Life Watch Complications AppStore',
}

# Name -> application groups of each installed provisioning profile.
def installed_profile_groups
  dir = File.join(Dir.home, 'Library', 'MobileDevice', 'Provisioning Profiles')
  found = {}
  Dir.glob(File.join(dir, '*.mobileprovision')).each do |path|
    xml, st = Open3.capture2('security', 'cms', '-D', '-i', path)
    next unless st.success?
    json, st2 = Open3.capture2('plutil', '-convert', 'json', '-o', '-', '-', stdin_data: xml)
    next unless st2.success?
    info = JSON.parse(json)
    found[info['Name']] = Array(info.dig('Entitlements', 'com.apple.security.application-groups'))
  end
  found
rescue StandardError => e
  warn "could not read installed profiles: #{e.message}"
  {}
end

groups = installed_profile_groups
watch_group_ok = %w[PrayerLifeWatch PrayerLifeComplications].all? do |t|
  Array(groups[profiles[t]]).include?(APP_GROUP)
end
entitlements = {
  'PrayerLifeWatch' => 'PrayerLifeWatch/PrayerLifeWatch.entitlements',
  'PrayerLifeComplications' => 'PrayerLifeComplications/PrayerLifeComplications.entitlements',
}

profiles.each do |name, profile|
  t = proj.targets.find { |x| x.name == name } or abort("target #{name} missing")
  c = t.build_configurations.find { |x| x.name == 'Release' } or abort("#{name} Release missing")
  s = c.build_settings
  s.keys.grep(/\ACODE_SIGN_IDENTITY/).each { |k| s.delete(k) }
  s.keys.grep(/\APROVISIONING_PROFILE/).each { |k| s.delete(k) }
  s['CODE_SIGN_STYLE'] = 'Manual'
  s['DEVELOPMENT_TEAM'] = 'S9T6GF59C6'
  s['CODE_SIGN_IDENTITY'] = 'Apple Distribution'
  s['PROVISIONING_PROFILE_SPECIFIER'] = profile
  if entitlements.key?(name)
    if watch_group_ok
      s['CODE_SIGN_ENTITLEMENTS'] = entitlements[name]
    else
      s.delete('CODE_SIGN_ENTITLEMENTS')
    end
  end
  puts "#{name}: Release -> manual, #{profile}"
end
puts(watch_group_ok ?
  "Watch App Group #{APP_GROUP}: ON (Watch + Complications)" :
  "Watch App Group #{APP_GROUP}: off (not in both watch profiles); complications use the built-in calendar")
proj.save
