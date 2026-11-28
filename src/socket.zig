// https://docs.kernel.org/networking/packet_mmap.html
// https://man7.org/linux/man-pages/man7/raw.7.html

const Socket = @This();
const std = @import("std");
const Io = std.Io;

pub fn init() !void {
    const msg = "Hello via std.posix\n";
    _ = std.posix.system.write(std.posix.STDOUT_FILENO, msg, msg.len);

    std.posix.socket();
}
