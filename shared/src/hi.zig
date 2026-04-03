const std = @import("std");

pub fn hello(allocator: std.mem.Allocator) ![]u8 {
    const hello_str = "Hello world";
    const str = try allocator.alloc(u8, hello_str.len);
    @memcpy(str, hello_str);
    return str;
}
