require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name           = 'fab-native-tabs'
  s.version        = package['version']
  s.summary        = package['description'] || 'FabBar native tabs for Expo'
  s.license        = package['license'] || 'MIT'
  s.homepage       = 'https://github.com/ryanashcraft/FabBar'
  s.authors        = 'Zak'
  s.ios.deployment_target = '16.0'
  s.swift_version  = '5.9'
  s.source         = { :path => '.' }
  s.static_framework = true

  s.source_files = [
    'ios/*.swift',
    'ios/FabBarSource/*.swift',
    'ios/FabBarSource/Internal/*.swift'
  ]

  s.dependency 'ExpoModulesCore'
end
