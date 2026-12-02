import arrays
import os

const commands_to_values = {
	'r': 0
	'o': 1
	'y': 2
	'g': 3
	'b': 4
	'v': 5
}

struct ProcessState {
	position int
	count    int
}

fn main() {
	// Part 1

	program := read_program('input.txt') or {
		eprintln(err)
		exit(1)
	}
	instructions := to_instructions(program) or {
		eprintln(err)
		exit(1)
	}
	count1 := arrays.fold(instructions, ProcessState{}, step).count
	println('The robot would travel a distance of ${count1}.')

	// Part 2
	mut count2 := 0
	mut values_to_quantities := map[int]int{}
	count_quantities(instructions, mut values_to_quantities)
	n := commands_to_values.len
	mut previous_value := 0
	for value in []int{len: n, init: (n - index) % n} {
		count := values_to_quantities[value]
		if count == 0 {
			continue
		}
		count2 += step(ProcessState{ position: previous_value }, value).count
		count2 += (count - 1) * n
		previous_value = value
	}
	println('With a program rearrangement, the robot can travel a maximum distance of ${count2}.')
}

fn step(acc ProcessState, instruction int) ProcessState {
	distance := if acc.position < instruction {
		instruction - acc.position
	} else {
		commands_to_values.len - (acc.position - instruction)
	}
	return ProcessState{
		count:    acc.count + distance
		position: instruction
	}
}

fn read_program(path string) ![]string {
	program := os.read_file(path)!
	return program.trim_space().split('')
}

fn to_instructions(program []string) ![]int {
	mut instructions := []int{}
	for i, c in program {
		instructions << commands_to_values[c] or {
			return error('invalid command `${c}` at position ${i}')
		}
	}
	return instructions
}

// Part two

fn count_quantities(instructions []int, mut values_to_quantities map[int]int) {
	for instruction in instructions {
		values_to_quantities[instruction]++
	}
}
