package import_cleanup

import "core:c/libc"
import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:text/regex"

//       D_colind:              [^]i32, // full inertia: column indices             (nD x 1)
//       mapM2D:                [^]i32, // index mapping from M to D                (nD x 1)
//       mapD2M:                [^]i32, // index mapping from D to M                (nC x 1)
//       B_rownnz: ^i32, // body-dof: non-zeros in each row          (nbody x 1)
//       B_rowadr: ^i32, // body-dof: row addresses                  (nbody x 1)
//       B_colind: ^i32, // body-dof: column indices                 (nB x 1)
//       M_rownnz: ^i32, // reduced inertia: non-zeros in each row   (nv x 1)
//       M_rowadr: ^i32, // reduced inertia: row addresses           (nv x 1)


main :: proc() {
	context.logger = log.create_console_logger()

	// As of MuJoCo 4.1.0, this is an empty file except for a conflicting
	// definition of mjMINVAL :: 1E-15
	libc.system(fmt.ctprintf("rm mjtnum.odin"))

	filenames, glob_err := os.glob("*.odin")
	if glob_err != nil {
		log.fatalf("Could not get files in the directory: %v", glob_err)
	}


	// for each Odin file
	for filename in filenames {

		file, file_err := os.read_entire_file_from_path(filename, context.allocator)
		if file_err != nil {
			log.errorf("Could not open file %v, %v", filename, file_err)
		}

		modified: bool = false
		file_str := string(file)

		file_str = convert_to_multipointer(file_str, &modified, context.temp_allocator)

		file_str = convert_type_integers(file_str, &modified, context.temp_allocator)

		if filename == "mujoco.odin" ||
		   filename == "mjrfilament.odin" ||
		   filename == "mjbatch.odin" {
			log.warnf("running special conversion on mujoco.odin")
			file_str = convert_foreign_blocks(file_str, &modified, context.temp_allocator)
		}

		if modified {
			write_err := os.write_entire_file_from_string(filename, file_str)
			if write_err != nil {
				log.errorf("Error writing file %v, %v", filename, write_err)
			}
		}

		// Run OLS's odinfmt on all the files
		log.debugf("Running $ odinfmt -v -w %v", filename)
		cmdstr := fmt.tprintf("odinfmt %v -w", filename)
		libc.system(strings.clone_to_cstring(cmdstr))

		free_all(context.temp_allocator)
	}
}


// Convert pointers to multi-pointers, relying on the (n x blah) comments
convert_to_multipointer :: proc(
	file_str: string,
	modified: ^bool,
	allocator := context.allocator,
) -> (
	revised_str: string,
) {
	file_str := file_str
	rx, rx_err := regex.create(" \\^.*, *\\/\\/ .*\\(.* x .*\\)")
	capture := regex.preallocate_capture()

	revised: strings.Builder
	strings.builder_init(&revised, allocator)

	for line in strings.split_lines_iterator(&file_str) {
		n, found := regex.match_with_preallocated_capture(rx, line, &capture)

		if found {
			// edit this line!
			range := capture.pos[0]
			strings.write_string(&revised, line[0:range[0] + 1])
			strings.write_string(&revised, "[^]")
			strings.write_string(&revised, line[range[0] + 2:range[1]])
			strings.write_string(&revised, "\n")

			modified^ = true

		} else {
			// if line does not match, add it back anyways
			strings.write_string(&revised, line)
			strings.write_string(&revised, "\n")
		}
	}

	revised_str = strings.to_string(revised)
	return
}


// Convert integers into their true enum types, relying on comment convention
convert_type_integers :: proc(
	file_str: string,
	modified: ^bool,
	allocator := context.allocator,
) -> (
	revised_str: string,
) {
	// Match a line with the pattern of having a custom type suggested
	file_str := file_str
	rx, rx_err := regex.create("[\\] ][a-zA-Z0-9]*, *\\/\\/.*\\(mjt[a-zA-Z]{3,20}.*\\)")
	capture := regex.preallocate_capture()

	revised: strings.Builder
	strings.builder_init(&revised, allocator)

	for line in strings.split_lines_iterator(&file_str) {
		n, found := regex.match_with_preallocated_capture(rx, line, &capture)

		if found {
			// TODO more robustly pull the types from the parsing rather than
			// rely only on the formatted comment.
			log.debugf("type phase to change: %v", line)

			// edit this line!
			range := capture.pos[0]

			comma_loc: int = -1
			type_loc_start: int = -1
			type_loc_end: int = -1

			// Dumb stuff to figure out the type and preserve the original comment
			for c := range[0] + 1; c < range[1]; c += 1 {
				if comma_loc == -1 && line[c] == ',' {
					comma_loc = c
				}

				if type_loc_start == -1 && line[c] == '(' {
					type_loc_start = c + 1 + 2 // skip the leading 'mj'
				}
				if type_loc_start >= 0 {
					if type_loc_end == -1 && (line[c] == ')' || line[c] == ' ') {
						type_loc_end = c
					}
				}
			}

			// write the start of the line
			strings.write_string(&revised, line[0:range[0] + 1])

			// write the type name
			strings.write_string(&revised, line[type_loc_start:type_loc_end])

			// write the remainder of the line
			strings.write_string(&revised, line[comma_loc:])
			strings.write_string(&revised, "\n") // split is stripping newlines

			modified^ = true

		} else {
			// if line does not match, add it back anyways
			strings.write_string(&revised, line)
			strings.write_string(&revised, "\n")
		}
	}

	revised_str = strings.to_string(revised)
	return
}


// Specific conversions for the mujoco file
convert_foreign_blocks :: proc(
	file_str: string,
	modified: ^bool,
	allocator := context.allocator,
) -> (
	revised_str: string,
) {

	file_str := file_str

	revised: strings.Builder
	strings.builder_init(&revised, allocator)

	rx, rx_err := regex.create("[\\t ]+_[a-zA-Z0-9]{2,20} :: proc\\(")
	capture := regex.preallocate_capture()

	once_per_file: bool = false

	nextline: for line in strings.split_lines_iterator(&file_str) {

		// Just paste in a template for the header stuff, user will have to edit
		// to get the versions to match
		if !once_per_file && strings.contains(line, "default_calling_convention") {
			strings.write_string(&revised, dll_import_statement)
			strings.write_string(&revised, line)
			once_per_file = true
			continue
		}

		// if the format is [whitespace]_[letter], then
		// emit a link prefix modifer and then the line but without the underscore
		n, found := regex.match_with_preallocated_capture(rx, line, &capture)
		if found {
			strings.write_string(&revised, "@(link_prefix=\"mj_\")\n")

			for c: int = 0; c < len(line); c += 1 {
				if line[c] == '_' {
					strings.write_string(&revised, line[c + 1:])
					strings.write_string(&revised, "\n")
					continue nextline
				}
			}
		}

		// If no special conditions were met, spit out the line as-is
		strings.write_string(&revised, line)
		strings.write_string(&revised, "\n")
	}

	modified^ = true
	revised_str = strings.to_string(revised)

	return
}


dll_import_statement: string : """

when ODIN_OS == .Windows {
	foreign import lib "mujoco.dll"
} else when ODIN_OS == .Darwin {
	foreign import lib "libmujoco.4.1.0.dylib"
} else {
	foreign import lib "libmujoco.so.4.1.0"
}	

"""
