import dictionary
import std

let COLORS = ['r', 'o', 'y', 'g', 'b', 'v']
let FILLER = "r"

// Read a file and return its lines (without line terminators).
// Prints an error and returns an empty list if the file cannot be read.
def read_lines(path: string) -> [string]:
    let content = read_file(path)
    if not content:
        print("Cannot read file: " + path)
        return []
    // "\n" terminates each line; "\r" is stripped to handle CRLF files.
    // Spaces are kept since they may be significant in puzzle input.
    return tokenize(content, "\n", "\r")


// Get the smallest program generating a pattern.
def get_minimal_program(pattern: string) -> string:
    // Removed the trailing "?"
    while pattern.length > 0 and pattern[pattern.length - 1] == '?':
        pattern = substring(pattern, 0, pattern.length - 1)

    // Count the different letters:
    let letter_set = dictionary<int, bool>(COLORS.length)
    for(pattern) c:
        if c != '?':
            if not (exists(COLORS) v: v == c):
                fatal_exit("Invalid color \"{c}\" found in the pattern \"{pattern}\"")
                // generate a parsing error
            letter_set.set(c, true)

    if pattern == "":
        return FILLER

    for_range_incl(letter_set.get_keys().length, pattern.length) program_size:
        var program_ = repeat_string("?", program_size)
        def find_program_() -> bool:
            for_range(0, (pattern.length + program_size - 1) / program_size) group:
                for_range(0, program_size) program_offset:
                    let pattern_index = group * program_size + program_offset
                    if pattern_index == pattern.length:
                        return true
                    let pattern_color = pattern[pattern_index]
                    let program_color = program_[program_offset]
                    if program_color == '?':
                        if pattern_color != '?':
                            program_ = "{substring(program_, 0, program_offset)}{unicode_to_string([pattern_color])}{substring(program_, program_offset + 1, -1)}"
                    elif pattern_color != '?' and pattern_color != program_color:
                        return false
            return true
        if find_program_():
            return program_  // program_ may still contain some '?', but we only use its length
    fatal_exit("Cannot find the program for \"{pattern}\"")


// Input file can be given as argument: lobster main.lobster -- input_test
def main() -> void:
    let args = command_line_arguments()
    let path = if args.length > 0: args[0] else: "input.txt"

    let lines = read_lines(path)
    // Part one:
    var program_count = 0
    for(lines) line :
        program_count += get_minimal_program(line).length
    print("The minimal number of instructions is: {program_count}")

    // Part two:
    let giant_barcode = concat_string(lines, "")
    print("The minimal number of instructions for the giant barcode is: {get_minimal_program(giant_barcode).length}")
main()
