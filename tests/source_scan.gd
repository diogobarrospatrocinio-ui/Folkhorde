class_name SourceScan
extends RefCounted
## Helpers of the tests that read the source files of the project.


## Every file under [param root] with one of the endings, folders included, in order.
static func files(root: String, endings: Array[String]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for name: String in DirAccess.get_files_at(root):
		for ending: String in endings:
			if name.ends_with(ending):
				out.append(root.path_join(name))
	for folder: String in DirAccess.get_directories_at(root):
		out.append_array(files(root.path_join(folder), endings))
	return out
