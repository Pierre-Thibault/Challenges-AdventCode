const std = @import("std");

const Row = std.ArrayList(usize);
const Grid = std.ArrayList(Row);

/// Reads `path` line by line and returns, for each line, the positions of its
/// '#' characters in increasing order (first character is position 0).
/// The caller owns the grid (see `freeGrid`).
fn readGrid(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !Grid {
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file.reader(io, &buffer);
    const reader = &file_reader.interface;

    var grid: Grid = .empty;
    errdefer freeGrid(allocator, &grid);

    while (try reader.takeDelimiter('\n')) |line| {
        var row: Row = .empty;
        errdefer row.deinit(allocator);
        // Scanning left to right yields positions already sorted
        for (line, 0..) |c, x| switch (c) {
            '#' => try row.append(allocator, x),
            '.' => {},
            else => return error.InvalidCharacter,
        };
        try grid.append(allocator, row);
    }
    return grid;
}

fn freeGrid(allocator: std.mem.Allocator, grid: *Grid) void {
    for (grid.items) |*row| row.deinit(allocator);
    grid.deinit(allocator);
}

fn compareUsize(target: usize, item: usize) std.math.Order {
    return std.math.order(target, item);
}

// Part 1

fn getHorizontalSquareCount(grid: *const Grid) usize {
    var square_count: usize = 0;
    const row_count = grid.items.len;
    for (grid.items, 0..) |row, y1| {
        for (row.items, 0..) |x1, x1_index| {
            for (row.items[x1_index + 1 ..]) |x2| {
                const square_length = x2 - x1 + 1;
                const y2 = y1 + square_length - 1;
                if (y2 >= row_count) {
                    break;
                }
                const y2_row = grid.items[y2].items;
                if (std.sort.binarySearch(usize, y2_row, x1, compareUsize) != null and
                    std.sort.binarySearch(usize, y2_row, x2, compareUsize) != null)
                {
                    square_count += 1;
                }
            }
        }
    }
    return square_count;
}

// Part 2

fn getInclinedSquareCount(grid: *const Grid) usize {
    var square_count: usize = 0;
    const row_count = grid.items.len;
    for (grid.items, 0..) |row, y1| {
        for (row.items) |x1| {
            // delta_y <= x1 keeps x1 - delta_y >= 0, and delta_y < row_count - y1
            // keeps the rows inside the grid
            for (1..@min(x1 + 1, row_count - y1)) |delta_y| {
                for (1..row_count - y1 - delta_y) |delta_x| {
                    // Corners: A = (x1, y1), B = A + (dx, dy), C = B + (-dy, dx), D = A + (-dy, dx)
                    const b_row = grid.items[y1 + delta_y].items;
                    const c_row = grid.items[y1 + delta_y + delta_x].items;
                    const d_row = grid.items[y1 + delta_x].items;
                    if (std.sort.binarySearch(usize, b_row, x1 + delta_x, compareUsize) != null and
                        std.sort.binarySearch(usize, c_row, x1 + delta_x - delta_y, compareUsize) != null and
                        std.sort.binarySearch(usize, d_row, x1 - delta_y, compareUsize) != null)
                    {
                        square_count += 1;
                    }
                }
            }
        }
    }
    return square_count;
}

pub fn main(init: std.process.Init) !void {
    // Debug allocator: reports leaks and double frees when deinit is called
    var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
    defer if (debug_allocator.deinit() == .leak) std.debug.print("Memory leak detected!\n", .{});
    const allocator = debug_allocator.allocator();

    // Input file: first argument, or input.txt by default
    var args = init.minimal.args.iterate();
    _ = args.skip(); // program name
    const path = args.next() orelse "input.txt";

    var grid = try readGrid(allocator, init.io, path);
    defer freeGrid(allocator, &grid);

    // Part 1
    const horizontal_square_count = getHorizontalSquareCount(&grid);
    std.debug.print("There are {d} horizontal squares.\n", .{horizontal_square_count});

    // Part 2
    const inclined_square_count = getInclinedSquareCount(&grid);
    std.debug.print("There are {d} squares (horizontal or inclined).\n", .{horizontal_square_count + inclined_square_count});
}
