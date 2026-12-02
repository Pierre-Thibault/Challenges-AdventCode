package main

import "base:intrinsics"
import "base:runtime"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"


// A line of the input file that is not a valid ID.
Parse_Error :: struct {
	line_number: int,
}

// Errors returned by `read_id_to_quantity`.
Read_Error :: union {
	os.Error,
	Parse_Error,
}

/*
Reads the IDs from `input.txt` and prints the product of the three IDs
that occur most often. Exits with status 1 on error.
*/
main :: proc() {
	id_to_quantity, err := read_id_to_quantity("input.txt")
	if err != nil {
		fmt.eprintfln("An error occurred while reading the input file: %v", err)
		os.exit(1)
	}
	defer delete(id_to_quantity)

	sorted_slice, sorted_slice_err := get_sorted_slice(id_to_quantity)
	if sorted_slice_err != nil {
		fmt.eprintfln("An error occurred: %v", sorted_slice_err)
		os.exit(1)
	}
	defer delete(sorted_slice, context.temp_allocator)
	entry_count := len(sorted_slice)
	if entry_count < 3 {
		fmt.eprintfln("Not enough values: only %d value(s) found", entry_count)
		os.exit(1)
	}
	most_used_ids := [3]int{sorted_slice[0].key, sorted_slice[1].key, sorted_slice[2].key}
	most_used_product, most_used_ok := get_product(
		most_used_ids[0],
		most_used_ids[1],
		most_used_ids[2],
	)
	if !most_used_ok {
		fmt.eprintfln("The product of the three most used IDs %v overflows an int.", most_used_ids)
		os.exit(1)
	}
	fmt.printfln("The multiplication result of three most used IDs is: %d", most_used_product)

	least_used_ids := [3]int {
		sorted_slice[entry_count - 1].key,
		sorted_slice[entry_count - 2].key,
		sorted_slice[entry_count - 3].key,
	}
	least_used_product, least_used_ok := get_product(
		least_used_ids[0],
		least_used_ids[1],
		least_used_ids[2],
	)
	if !least_used_ok {
		fmt.eprintfln(
			"The product of the three least used IDs %v overflows an int.",
			least_used_ids,
		)
		os.exit(1)
	}
	fmt.printfln("The multiplication result of three least used IDs is: %d", least_used_product)
}

/*
Returns the product of three integers, with overflow detection.

Inputs:
- value1: First factor.
- value2: Second factor.
- value3: Third factor.

Returns:
- product: The product `value1 * value2 * value3`, or 0 on overflow.
- ok: `false` if the product overflows an `int`.
*/
get_product :: proc(value1: int, value2: int, value3: int) -> (product: int, ok: bool) {
	overflow: bool
	product, overflow = intrinsics.overflow_mul(value1, value2)
	if overflow {
		return 0, false
	}
	product, overflow = intrinsics.overflow_mul(product, value3)
	if overflow {
		return 0, false
	}
	return product, true
}

/*
Reads a file containing one non-negative decimal ID per line and counts the
occurrences of each ID. Surrounding whitespace (including `\r`) is ignored,
and blank lines are skipped.

Inputs:
- filepath: Path of the file to read.

Returns:
- id_to_quantity: Map from ID to its number of occurrences, allocated with
  `context.allocator`. The caller must free it with `delete`.
  It is `nil` when an error occurs.
- err: The read error, or a `Parse_Error` with the 1-based number of the first
  line that is not a valid ID.
*/
read_id_to_quantity :: proc(filepath: string) -> (id_to_quantity: map[int]int, err: Read_Error) {

	data, read_err := os.read_entire_file(filepath, context.allocator)
	if read_err != nil {
		// could not read file
		return nil, read_err
	}
	defer delete(data, context.allocator)

	result := make(map[int]int)

	it := string(data)
	line_number := 0
	for raw_line in strings.split_lines_iterator(&it) {
		line_number += 1
		line := strings.trim_space(raw_line)
		if len(line) == 0 {
			continue
		}
		id, ok := parse_id(line)
		if !ok {
			delete(result)
			return nil, Parse_Error{line_number = line_number}
		}
		result[id] += 1
	}
	return result, nil
}

/*
Parses a non-negative decimal ID. Only the digits 0-9 are accepted:
no sign, no base prefix, no `_` separator.

Inputs:
- s: The text to parse, without surrounding whitespace.

Returns:
- id: The parsed ID.
- ok: `false` if `s` is empty, contains a non-digit character or overflows an int.
*/
parse_id :: proc(s: string) -> (id: int, ok: bool) {
	if len(s) == 0 {
		return 0, false
	}
	for c in s {
		if c < '0' || c > '9' {
			return 0, false
		}
	}
	return strconv.parse_int(s, 10)
}

/*
Returns the map entries sorted by quantity, in descending order.
Entries with equal quantities are sorted by ID, in descending order,
so the result is deterministic.

Inputs:
- id_to_quantity: Map from ID to its number of occurrences.

Returns:
- entries: The sorted entries, allocated with `context.temp_allocator`.
- err: An allocation error, if any.
*/
get_sorted_slice :: proc(
	id_to_quantity: map[int]int,
) -> (
	entries: []slice.Map_Entry(int, int),
	err: runtime.Allocator_Error,
) {
	entries, err = slice.map_entries(id_to_quantity, context.temp_allocator)
	if err != nil {
		return nil, err
	}
	slice.sort_by(entries, proc(a, b: slice.Map_Entry(int, int)) -> bool {
		return a.value > b.value || (a.value == b.value && a.key > b.key)
	})
	return entries, nil
}
