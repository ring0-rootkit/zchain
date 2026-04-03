const print = @import("std").debug.print;
const std = @import("std");

const shared = @import("shared");

pub fn main() !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();
    defer {
        const deinit_status = gpa.deinit();
        if (deinit_status == .leak) {
            _ = gpa.detectLeaks();
        }
    }


    const str = try shared.hi.hello(allocator);
    defer allocator.free(str);

    print("{s}\n", .{str});
}
