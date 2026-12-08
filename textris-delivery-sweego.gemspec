# frozen_string_literal: true

require_relative 'lib/textris/delivery/sweego/version'

Gem::Specification.new do |spec|
  spec.name = 'textris-delivery-sweego'
  spec.version = TextrisDeliverySweego::VERSION
  spec.authors = ['Jonathan PHILIPPE']
  spec.email = ['jphilippe@fluence.eu']

  spec.summary = 'Sweego SMS delivery adapter for Textris'
  spec.description = "A Textris delivery adapter for sending SMS messages via the Sweego API. Provides seamless integration with Sweego's SMS service for Ruby on Rails applications."
  spec.homepage = 'https://github.com/fluence-eu/textris-delivery-sweego'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3.0'

  spec.metadata['allowed_push_host'] = 'https://rubygems.pkg.github.com/fluence-eu'
  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/fluence-eu/textris-delivery-sweego'
  spec.metadata['changelog_uri'] = 'https://github.com/fluence-eu/textris-delivery-sweego/blob/main/CHANGELOG.md'
  spec.metadata['github_repo'] = 'https://github.com/fluence-eu/textris-delivery-sweego'

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency 'activesupport', '>= 7.2'
  spec.add_dependency 'phonelib', '~> 0.11'
  spec.add_dependency 'textris', '~> 0.7'
end
