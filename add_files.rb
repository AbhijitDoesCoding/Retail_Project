require 'xcodeproj'

project_path = 'Retail.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Add directories and files
def add_files(dir, project, target, parent_group)
  Dir.foreach(dir) do |item|
    next if item == '.' or item == '..' or item == '.DS_Store'
    path = File.join(dir, item)
    if File.directory?(path)
      group = parent_group.find_subpath(item, true)
      group.set_source_tree('<group>')
      group.set_path(item)
      add_files(path, project, target, group)
    elsif path.end_with?('.swift')
      file_ref = parent_group.find_file_by_path(item) || parent_group.new_file(item)
      if !target.source_build_phase.files_references.include?(file_ref)
        target.add_file_references([file_ref])
      end
    end
  end
end

retail_group = project.main_group.find_subpath('Retail', true)
add_files('Retail', project, target, retail_group)
project.save
puts "Added files to Retail.xcodeproj"
