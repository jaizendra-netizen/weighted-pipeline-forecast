# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = 'weighted-pipeline-forecast'
  s.version = '1.0.0'
  s.summary = 'Weighted sales forecast and pipeline coverage from a deals CSV'
  s.description = 'Ruby CLI and library: each open deal counts at the probability of its stage; reports weighted forecast, pipeline coverage against a quota and the gap. Stage probabilities are yours to set.'
  s.authors = ['OneGTMLab']
  s.email = ['account@onegtmlab.dev']
  s.homepage = 'https://www.onegtmlab.dev/glossary/sales-forecast'
  s.license = 'MIT'
  s.required_ruby_version = '>= 2.7'
  s.files = Dir['lib/**/*.rb', 'bin/*', 'README.md', 'LICENSE']
  s.bindir = 'bin'
  s.executables = ['weighted-pipeline-forecast']
  s.metadata = {
    'homepage_uri' => 'https://www.onegtmlab.dev/glossary/sales-forecast',
    'source_code_uri' => 'https://github.com/jaizendra-netizen/weighted-pipeline-forecast',
    'documentation_uri' => 'https://www.onegtmlab.dev/glossary/sales-forecast'
  }
end
