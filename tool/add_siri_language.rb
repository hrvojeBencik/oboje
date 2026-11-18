#!/usr/bin/env ruby
# Adds a language to the Siri phrases: copies en.lproj/AppShortcuts.strings to
# <code>.lproj/AppShortcuts.strings, registers it in the Runner target and
# the project's known regions. Then translate the VALUES in the new file
# (keys stay English; every phrase keeps ${applicationName}).
#
#   ruby tool/add_siri_language.rb de
#
# Siri supports de, fr, es, it, tr and pt (Brazil), not hr. Needs the
# `xcodeproj` gem (installed with CocoaPods). Run from the repository root.
require 'fileutils'
require 'xcodeproj'

code = ARGV[0] or abort('usage: ruby tool/add_siri_language.rb <code>')
dir = "ios/Runner/#{code}.lproj"
file = "#{dir}/AppShortcuts.strings"
abort("#{file} exists") if File.exist?(file)
FileUtils.mkdir_p(dir)
FileUtils.cp('ios/Runner/en.lproj/AppShortcuts.strings', file)

proj = Xcodeproj::Project.open('ios/Runner.xcodeproj')
group = proj.main_group['Runner']
variant = group.children.find { |c| c.display_name == 'AppShortcuts.strings' }
ref = variant.new_reference("#{code}.lproj/AppShortcuts.strings")
ref.name = code
ref.last_known_file_type = 'text.plist.strings'
proj.root_object.known_regions |= [code]
proj.save
puts "Added #{file}; translate its values."
