const std = @import("std");
const log = std.log;
const net = std.net;

pub fn main() !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();
    defer {
        if (gpa.deinit() == .leak) {
            _ = gpa.detectLeaks();
        }
    }

    const ip = try net.Ip4Address.parse("127.0.0.1", 6767);

    const addr: net.Address = .{
        .in = ip,
    };
    var srv = try addr.listen(.{
        .reuse_address = true,
    });
    defer srv.deinit();

    var threads: std.ArrayList(std.Thread) = .empty;
    defer threads.deinit(allocator);

    var clients: std.ArrayList(net.Server.Connection) = .empty;
    defer clients.deinit(allocator);

    for (0..3) |_| {
        const conn = try srv.accept();
        const thread = try std.Thread.spawn(.{}, process_client, .{conn});
        try threads.append(allocator, thread);
        try clients.append(allocator, conn);
    }
    for (threads.items, clients.items) |thread, client| {
        thread.join();
        client.stream.close();
    }
}

fn process_client(conn: net.Server.Connection) void {
    var buf: [16]u8 = undefined;
    var n = conn.stream.read(buf[0..]) catch |err| {
        log.err("error: {t}", .{err});
        return;
    };
    log.info("Received: {s}", .{buf[0 .. n - 1]});
    n = conn.stream.read(buf[0..]) catch |err| {
        log.err("error: {t}", .{err});
        return;
    };
    log.info("Received: {s}", .{buf[0 .. n - 1]});
}
