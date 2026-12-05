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

	filenames, glob_err := os.glob("*.odin")
	if glob_err != nil {
		log.fatalf("Could not get files in the directory: %v", glob_err)
	}

	rx, rx_err := regex.create(" \\^.*, \\/\\/ .*\\(.* x .*\\)")

	// for each Odin file
	for filename in filenames {

		file, file_err := os.read_entire_file_from_path(filename, context.allocator)
		if file_err != nil {
			log.errorf("Could not open file %v, %v", filename, file_err)
		}

		file_edited: bool = false
		file_str := string(file)

		capture := regex.preallocate_capture()

		revised: strings.Builder
		strings.builder_init(&revised)

		for line in strings.split_lines_iterator(&file_str) {

			n, found := regex.match_with_preallocated_capture(rx, line, &capture)

			if found {
				log.debugf("found!: %v", capture)
				// edit this line!
				range := capture.pos[0]
				strings.write_string(&revised, line[0:range[0] + 1])
				strings.write_string(&revised, "[^]")
				strings.write_string(&revised, line[range[0] + 2:range[1]])
				strings.write_string(&revised, "\n")

				file_edited = true

			} else {
				// if line does not match, add it back anyways
				strings.write_string(&revised, line)
				strings.write_string(&revised, "\n")
			}
		}

		if file_edited {
			write_err := os.write_entire_file_from_bytes(filename, revised.buf[:])
			if write_err != nil {
				log.errorf("Error writing file %v, %v", filename, write_err)
			}
		}

		// Run OLS's odinfmt on all the files
		cmdstr := fmt.tprintf("odinfmt %v -w", filename)
		libc.system(strings.clone_to_cstring(cmdstr))
	}
}
