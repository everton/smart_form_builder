require 'rake/testtask'

Rake::TestTask.new do |t|
  t.libs    << 'lib' << 'test'
  t.pattern = 'test/**/*_test.rb'
end

task default: :test

desc 'Report code statistics (lines, methods, classes) for lib and test'
task :stats do
  HEADERS = %w[Name Lines LOC Classes Methods].freeze

  def analyse(files)
    lines = methods = classes = 0

    files.each do |f|
      File.foreach(f) do |line|
        lines += 1
        stripped = line.strip
        next if stripped.empty? || stripped.start_with?('#')

        methods += 1 if stripped.match?(/\bdef\s+/)
        classes += 1 if stripped.match?(/\b(class|module)\s+/)
      end
    end

    loc = files.sum { |f| File.readlines(f).count { |l| s = l.strip; !s.empty? && !s.start_with?('#') } }

    { lines: lines, loc: loc, classes: classes, methods: methods }
  end

  lib_files  = FileList['lib/**/*.rb']
  test_files = FileList['test/**/*_test.rb']

  groups = {}

  lib_files.each do |f|
    name = f.sub('lib/', '').sub('.rb', '').tr('/', '::')
    groups[name] = analyse([f])
  end

  separator = true

  test_files.each do |f|
    name = f.sub('test/', '').sub('.rb', '').tr('/', '::')
    groups[name] = analyse([f])
  end

  col = HEADERS.map { |h| [h, h.length] }.to_h
  rows = groups.map do |name, s|
    row = [name, s[:lines].to_s, s[:loc].to_s, s[:classes].to_s, s[:methods].to_s]
    row.each_with_index { |v, i| col[HEADERS[i]] = [col[HEADERS[i]], v.length].max }
    row
  end

  fmt = "  %-#{col['Name']}s  %#{col['Lines']}s  %#{col['LOC']}s  %#{col['Classes']}s  %#{col['Methods']}s"
  sep = "  #{ '-' * col['Name'] }  #{ '-' * col['Lines'] }  #{ '-' * col['LOC'] }  #{ '-' * col['Classes'] }  #{ '-' * col['Methods'] }"

  puts
  puts fmt % HEADERS
  puts sep

  lib_rows  = rows.first(lib_files.size)
  test_rows = rows.last(test_files.size)

  lib_rows.each  { |r| puts fmt % r }
  puts sep

  test_rows.each { |r| puts fmt % r }
  puts sep

  lib_total  = analyse(lib_files)
  test_total = analyse(test_files)
  all_total  = analyse(lib_files + test_files)

  puts fmt % ['Code',  lib_total[:lines],  lib_total[:loc],  lib_total[:classes],  lib_total[:methods]]
  puts fmt % ['Tests', test_total[:lines], test_total[:loc], test_total[:classes], test_total[:methods]]
  puts sep
  puts fmt % ['Total', all_total[:lines],  all_total[:loc],  all_total[:classes],  all_total[:methods]]

  ratio = lib_total[:loc] > 0 ? (test_total[:loc].to_f / lib_total[:loc]).round(1) : 0
  puts
  puts "  Code to Test Ratio: 1:#{ratio}"
  puts
end
